<a id="readme-top"></a>

<!-- polish:hero:start -->
<p align="center"><img src=".github/assets/banner.svg" alt="Maple Crypto Ops Lab" width="100%"></p>
<p align="center">
  <img alt="Top language" src="https://img.shields.io/github/languages/top/jamierowe15/maple-crypto-ops-lab?style=flat-square">
  <img alt="Last commit" src="https://img.shields.io/github/last-commit/jamierowe15/maple-crypto-ops-lab?style=flat-square">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue?style=flat-square"></a>
</p>
<p align="center"><b>Cryptographic services lab - OpenSSL CA, SoftHSM2, HashiCorp Vault, certificate auto-renewal and TLS break-fix drills</b></p>
<p align="center"><code>Python</code></p>
<!-- polish:hero:end -->

# Maple Crypto Ops Lab

A hands-on lab covering the day-to-day work of an enterprise **cryptographic services** team: PKI and certificate lifecycle management, HSM key management, secrets management with HashiCorp Vault, lifecycle automation, and TLS incident troubleshooting.

One command builds everything, runs **30+ automated checks**, and writes audit-style evidence to `evidence/`.

```bash
./run_lab.sh
```

<!-- polish:demo:start -->
<p align="center"><img src=".github/assets/terminal.svg" alt="Lab run: every check passing" width="85%"></p>
<p align="center"><sub>Real results from <a href="evidence/SUMMARY.md"><code>evidence/SUMMARY.md</code></a></sub></p>
<!-- polish:demo:end -->

<!-- polish:toc:start -->
## 📑 Contents

- [What the lab covers](#-what-the-lab-covers)
- [Running it on Windows (WSL2)](#-running-it-on-windows-wsl2)
- [Evidence produced](#-evidence-produced)
- [Scheduling the monitor](#-scheduling-the-monitor)
- [Scope and honest limits](#-scope-and-honest-limits)
- [Repository layout](#-repository-layout)
- [Related labs](#-related-labs)
- [Architecture diagram](#-architecture-diagram)
- [Roadmap](#-roadmap)
- [License](#-license)
<!-- polish:toc:end -->

## 🔹 What the lab covers

| Phase | Script | What it does | Operations skill |
|---|---|---|---|
| 1. PKI | `scripts/01_ca.sh` | Two-tier PKI with OpenSSL: RSA-4096 root, `pathlen:0` issuing CA, server certificates with SANs, revocation (`keyCompromise`), CRL publication | Certificate lifecycle management |
| 2. HSM | `scripts/02_hsm.sh` | SoftHSM2 token over **PKCS#11**: RSA and AES keys generated inside the token, signing a payment batch, tamper detection, blocked private-key export, wrong-PIN refusal, key rotation (v1 → v2) | Cryptographic key lifecycle, HSM administration |
| 3. Vault | `scripts/03_vault.sh` | KV v2 secret versioning and rollback, least-privilege policy, AppRole machine logins with 10-minute tokens, Transit encryption with key rotation, rewrap and `min_decryption_version`, Vault PKI (root + intermediate, role restrictions, revocation and CRL), file audit device | Secrets management, encryption as a service |
| 4. Automation | `scripts/04_cert_monitor.py` | Scans the certificate store, classifies each certificate (OK / WARN / CRITICAL / EXPIRED / REVOKED), writes CSV and JSON inventory, **auto re-keys and renews** expiring certificates, validates them before deploying, archives old pairs, and raises incidents for revoked or externally issued certificates | Lifecycle automation, monitoring |
| 5. TLS drills | `scripts/05_tls_breakfix.sh` | Six live break/fix scenarios on a real TLS server: missing intermediate, expired certificate, hostname mismatch, self-signed certificate, revoked certificate, key mismatch | Troubleshooting, incident response |
| Runbook | `docs/RUNBOOK_TLS_TROUBLESHOOTING.md` | Triage table by `Verify return code`, fix and verify steps, escalation, audit close-out checklist | Operational procedures, audit evidence |

## 🔹 Running it on Windows (WSL2)

1. In PowerShell **as Administrator**, run `wsl --install`, restart, and create your Ubuntu username and password.
2. Open **Ubuntu** and work in your Linux home folder, not under `/mnt/c`:

   ```bash
   cd ~
   git clone https://github.com/jamierowe15/maple-crypto-ops-lab.git
   cd maple-crypto-ops-lab
   chmod +x run_lab.sh scripts/*
   ./run_lab.sh
   ```

3. The first run asks for your Ubuntu password once, to install OpenSSL, SoftHSM2, OpenSC and Vault from the official HashiCorp apt repository. Later runs: `./run_lab.sh --no-install`.
4. Run a single phase with `./run_lab.sh hsm`, `./run_lab.sh vault tls`, and so on.

Also runs on any Ubuntu 22.04 or 24.04 machine or VM.

## 📊 Evidence produced

| File | Contents |
|---|---|
| `evidence/SUMMARY.md` | Every check with PASS / FAIL / SKIP; tool versions |
| `evidence/pki_inventory.md` | CA database (issued, revoked, expired) and the CRL |
| `evidence/hsm_inventory.md` | Token and key objects with their access attributes |
| `evidence/vault_audit.log` | Vault audit trail of every request (secret values HMAC-hashed) |
| `evidence/cert_inventory_before.csv` / `_after.csv` | Certificate estate before and after automated renewal |
| `evidence/tls_breakfix.md` | Symptom and fix for each TLS drill |
| `evidence/run_*.log` | Full console log |

## 🔹 Scheduling the monitor

```cron
0 6 * * *  /home/<you>/maple-crypto-ops-lab/scripts/04_cert_monitor.py --renew >> /home/<you>/maple-crypto-ops-lab/evidence/cert_monitor_cron.log 2>&1
```

The script exits `2` if any certificate is still CRITICAL or EXPIRED after the run, so a scheduler or monitoring tool can raise an alert.

## 📝 Scope and honest limits

- **Vault runs in dev mode:** in memory, auto-unsealed, with a fixed root token. Production Vault uses persistent storage, unseal or auto-unseal (often backed by an HSM), TLS listeners and no root token in daily use.
- **SoftHSM2 is a software HSM.** It uses the same PKCS#11 interface as network HSMs such as Thales Luna, so the key-management workflow carries over. It has no tamper-resistant hardware, partitions or HA groups. **Payment HSMs** (for example payShield) use their own host command set for PIN and card keys and are out of scope.
- **Enterprise certificate platforms** (for example Venafi) are not included. `04_cert_monitor.py` reproduces their core loop on a small scale: discover, inventory, alert, renew, validate, archive.
- **PINs, tokens and passwords in this repo are lab-only values.** All keys are generated at run time in `work/`, which git ignores.

## 📁 Repository layout

```
run_lab.sh                      one-command runner + summary
scripts/common.sh               shared helpers (PASS/FAIL checks, evidence)
scripts/00_install.sh           tool installation
scripts/01_ca.sh ... 05_*.sh    lab phases
scripts/04_cert_monitor.py      lifecycle automation (Python stdlib + openssl)
docs/RUNBOOK_TLS_TROUBLESHOOTING.md
evidence/                       generated reports (committed as proof of a run)
work/                           generated keys and certs (git-ignored)
```

## 🔹 Related labs

- [maple-ops-automation-lab](https://github.com/jamierowe15/zos-ops-automation-lab): REXX monitoring, automated recovery and a DR runbook on IBM Z

<!-- polish:diagram -->
## 🏗️ Architecture diagram

```mermaid
flowchart LR
  RUN["run_lab.sh"] --> PKI["01 PKI: OpenSSL root + issuing CA, CRL"]
  PKI --> HSM["02 HSM: SoftHSM2 over PKCS 11, key rotation"]
  HSM --> V["03 Vault: KV v2, AppRole, Transit, PKI, audit"]
  V --> AUTO["04 Cert monitor: classify, auto re-key and renew"]
  AUTO --> TLS["05 TLS break/fix: 6 live drills"]
  TLS --> EV[("evidence/: 30+ checks, inventories, audit log")]
  RB["TLS troubleshooting runbook"] -.-> TLS
```

<!-- polish:roadmap -->
## 🗺️ Roadmap

- [ ] More attack-path scenarios and detections
- [ ] One-click evidence export for audits
- [ ] Alert forwarding to a SIEM

## 📄 License

[MIT](LICENSE) © 2026 Jamie Rowe

<!-- polish:footer:start -->
---

<p align="center">Built by <a href="https://github.com/jamierowe15">Jamie Rowe</a> · <a href="https://github.com/jamierowe15?tab=repositories">More projects</a> · <a href="#readme-top">Back to top ↑</a></p>
<!-- polish:footer:end -->
