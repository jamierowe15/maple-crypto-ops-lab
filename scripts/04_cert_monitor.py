#!/usr/bin/env python3
"""
Phase 4 - Certificate lifecycle automation.

Scans a certificate store, classifies every certificate (OK / WARN / CRITICAL /
EXPIRED / REVOKED), writes an inventory report, and - with --renew - automatically
re-keys and renews certificates issued by the lab CA. Certificates from other
issuers (e.g. Vault) are flagged for the owning platform instead of being touched.

Only uses the Python standard library + the openssl CLI.

Example (cron, daily 06:00):
  0 6 * * *  /path/to/04_cert_monitor.py --renew >> /path/to/evidence/cert_monitor_cron.log 2>&1
"""
import argparse, csv, datetime as dt, json, os, shutil, subprocess, sys
from pathlib import Path

LAB = Path(os.environ.get("LAB_DIR", Path(__file__).resolve().parent.parent))
WORK, EVID = LAB / "work", LAB / "evidence"
INT = WORK / "ca" / "intermediate"
ROOT_CERT = WORK / "ca" / "root" / "certs" / "ca.cert.pem"
INT_CERT, CRL = INT / "certs" / "ca.cert.pem", INT / "crl" / "ca.crl.pem"


def sh(*args, check=True):
    return subprocess.run(args, capture_output=True, text=True, check=check)


def cert_info(path: Path) -> dict:
    out = sh("openssl", "x509", "-in", str(path), "-noout", "-subject", "-issuer",
             "-enddate", "-serial", "-nameopt", "RFC2253").stdout
    f = dict(line.split("=", 1) for line in out.strip().splitlines())
    not_after = dt.datetime.strptime(" ".join(f["notAfter"].split()), "%b %d %H:%M:%S %Y %Z") \
        .replace(tzinfo=dt.timezone.utc)
    cn = next((p[3:] for p in f["subject"].split(",") if p.startswith("CN=")), f["subject"])
    return {"cn": cn, "issuer": f["issuer"], "serial": f["serial"], "not_after": not_after}


def issued_by_lab_ca(path: Path) -> bool:
    # chain check that ignores expiry, so expired lab certs are still recognised as ours
    r = sh("openssl", "verify", "-no_check_time", "-CAfile", str(ROOT_CERT),
           "-untrusted", str(INT_CERT), str(path), check=False)
    return r.returncode == 0


def is_revoked(path: Path) -> bool:
    if not CRL.exists():
        return False
    r = sh("openssl", "verify", "-no_check_time", "-crl_check", "-CRLfile", str(CRL), "-CAfile",
           str(ROOT_CERT), "-untrusted", str(INT_CERT), str(path), check=False)
    return "revoked" in (r.stdout + r.stderr).lower()


def classify(days_left: float, warn: int, crit: int) -> str:
    if days_left < 0:
        return "EXPIRED"
    if days_left <= crit:
        return "CRITICAL"
    if days_left <= warn:
        return "WARN"
    return "OK"


def renew(name: str, cn: str, store: Path, days: int) -> str:
    """Re-key and renew: new key + CSR, sign with the issuing CA, archive the old pair."""
    stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    arch = store / "archive" / stamp
    arch.mkdir(parents=True, exist_ok=True)
    key, cert = store / "private" / f"{name}.key.pem", store / f"{name}.cert.pem"
    new_key, csr, new_cert = INT / "issued" / f"{name}.{stamp}.key.pem", \
        INT / "csr" / f"{name}.{stamp}.csr.pem", INT / "issued" / f"{name}.{stamp}.cert.pem"
    sh("openssl", "genpkey", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048", "-out", str(new_key))
    os.chmod(new_key, 0o600)
    sh("openssl", "req", "-new", "-sha256", "-key", str(new_key), "-subj", f"/O=Maple Lab/CN={cn}",
       "-addext", f"subjectAltName=DNS:{cn}", "-out", str(csr))
    sh("openssl", "ca", "-config", str(INT / "openssl.cnf"), "-extensions", "server_cert", "-notext",
       "-batch", "-days", str(days), "-in", str(csr), "-out", str(new_cert))
    # post-renewal validation BEFORE deploying
    sh("openssl", "verify", "-CAfile", str(ROOT_CERT), "-untrusted", str(INT_CERT), str(new_cert))
    for f in (cert, key):
        if f.exists():
            shutil.move(str(f), str(arch / f.name))
    shutil.copy(new_cert, cert)
    shutil.copy(new_key, key)
    os.chmod(key, 0o600)
    return cert_info(cert)["serial"]


def scan(store: Path, warn: int, crit: int):
    now = dt.datetime.now(dt.timezone.utc)
    rows = []
    for path in sorted(store.glob("*.cert.pem")):
        name = path.name[: -len(".cert.pem")]
        info = cert_info(path)
        days_left = (info["not_after"] - now).total_seconds() / 86400
        ours = issued_by_lab_ca(path)
        status = "REVOKED" if ours and is_revoked(path) else classify(days_left, warn, crit)
        rows.append({"name": name, "cn": info["cn"], "serial": info["serial"],
                     "issuer": info["issuer"], "not_after": info["not_after"].strftime("%Y-%m-%d %H:%M UTC"),
                     "days_left": round(days_left, 1), "status": status,
                     "owner": "lab-ca" if ours else "external", "action": ""})
    return rows


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--store", type=Path, default=WORK / "certstore")
    ap.add_argument("--warn-days", type=int, default=30)
    ap.add_argument("--crit-days", type=int, default=7)
    ap.add_argument("--renew", action="store_true", help="auto-renew lab-CA certs at CRITICAL/EXPIRED")
    ap.add_argument("--renew-days", type=int, default=90)
    ap.add_argument("--report", type=Path, default=EVID / "cert_inventory.csv")
    a = ap.parse_args()

    rows = scan(a.store, a.warn_days, a.crit_days)
    for r in rows:
        if r["status"] == "REVOKED":
            r["action"] = "INCIDENT: revoked cert still deployed - remove and investigate (no auto-renew)"
        elif r["status"] in ("CRITICAL", "EXPIRED"):
            if r["owner"] != "lab-ca":
                r["action"] = "TICKET: renew via owning platform (e.g. Vault PKI)"
            elif a.renew:
                new_serial = renew(r["name"], r["cn"], a.store, a.renew_days)
                r["action"] = f"AUTO-RENEWED: re-keyed, new serial {new_serial}, old pair archived"
            else:
                r["action"] = "RENEW: run with --renew"
        elif r["status"] == "WARN":
            r["action"] = "SCHEDULE renewal"

    after = {r["name"]: r for r in scan(a.store, a.warn_days, a.crit_days)}
    print(f"{'CERTIFICATE':<28}{'STATUS':<10}{'DAYS':>7}  ACTION")
    for r in rows:
        print(f"{r['cn']:<28}{r['status']:<10}{r['days_left']:>7}  {r['action']}")
        r["status_after"], r["days_left_after"] = after[r["name"]]["status"], after[r["name"]]["days_left"]

    a.report.parent.mkdir(parents=True, exist_ok=True)
    with open(a.report, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()) if rows else ["name"])
        w.writeheader(); w.writerows(rows)
    with open(a.report.with_suffix(".json"), "w") as fh:
        json.dump({"scanned_at": dt.datetime.now(dt.timezone.utc).isoformat(), "certificates": rows}, fh, indent=2)
    print(f"\nReport: {a.report.relative_to(LAB) if a.report.is_relative_to(LAB) else a.report}")

    # exit 2 if any lab-CA cert is still CRITICAL/EXPIRED after the run (useful for alerting)
    bad = [r for r in after.values() if r["owner"] == "lab-ca" and r["status"] in ("CRITICAL", "EXPIRED")]
    sys.exit(2 if bad else 0)


if __name__ == "__main__":
    main()
