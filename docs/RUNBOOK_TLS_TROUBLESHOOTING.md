<!-- SPDX-License-Identifier: MIT -->

<a href="tour/drills.md"><img src="images/ui/hero-runbook.svg" width="100%" alt="Practise the six faults"></a>

# Runbook: TLS and certificate incident troubleshooting

**Purpose:** Diagnose and restore service when a TLS connection fails because of a certificate, chain, trust or key problem.
**Audience:** 24/7 cryptographic services on-call analyst.
**Practised in:** `scripts/05_tls_breakfix.sh` (each scenario below is a live drill in the lab).

---

## 1. Triage (first 5 minutes)

1. Confirm scope: one client, one application, or everyone? Open or update the incident ticket and record the start time.
2. Capture what the server presents. Save the output, because it is your evidence:

   ```bash
   openssl s_client -connect HOST:443 -servername HOST -showcerts </dev/null 2>&1 | tee s_client_$(date +%s).txt
   ```

3. Read the `Verify return code` line near the end, then go to the matching section below.
4. If the certificate is a high-impact certificate (payments, customer-facing, shared CA) or the fix needs a change outside the standard pre-approved list, raise the priority and follow the emergency change process.

| Verify return code | Meaning | Section |
|---|---|---|
| `20` / `21` | Client cannot build the chain to a trusted root | 2 |
| `10` | Certificate has expired | 3 |
| `62` | Hostname does not match the certificate's SAN | 4 |
| `18` / `19` | Self-signed or untrusted root | 5 |
| `23` (from `openssl verify -crl_check`) | Certificate is revoked | 6 |
| Service will not start: *key values mismatch* | Private key does not belong to the certificate | 7 |

---

## 2. Incomplete chain (code 20 / 21)

**Cause:** the server sends only the leaf certificate, not the intermediate.
**Confirm:** `-showcerts` output contains a single certificate.
**Fix:** configure the server with the full chain (leaf first, then the intermediate). Do not include the root.

```bash
cat server.cert.pem intermediate.cert.pem > fullchain.pem
```

**Verify:** re-run `s_client` and expect `Verify return code: 0 (ok)` with two certificates shown.

## 3. Expired certificate (code 10)

**Confirm:** `openssl x509 -in cert.pem -noout -enddate`
**Fix:** renew with a new key, validate the new certificate *before* deploying it, deploy it, and restart or reload the service. Archive the old pair rather than deleting it.
**Prevent:** this should never reach production. Check why the monitor (`04_cert_monitor.py`) did not alert, or why the alert was not actioned, and record the root cause in a problem ticket.

## 4. Hostname mismatch (code 62)

**Confirm:** `openssl x509 -in cert.pem -noout -ext subjectAltName`. Modern clients ignore the CN and check only the SAN.
**Fix:** re-issue the certificate with every name clients use in the SAN. Do not tell clients to skip hostname verification.

## 5. Untrusted or self-signed issuer (code 18 / 19)

**Cause:** a self-signed or unknown-CA certificate is deployed, or the client trust store is missing the root.
**Fix:** replace the certificate with one from the approved enterprise CA. If the CA is approved, distribute the root to the client trust store through the standard trust-store change.

## 6. Revoked certificate still deployed (code 23)

**Confirm:**

```bash
openssl verify -crl_check -CRLfile ca.crl.pem -CAfile root.pem -untrusted intermediate.pem cert.pem
```

**This is a security incident, not just an outage.** The revocation reason (for example *keyCompromise*) matters.
**Fix:** re-issue with a **new** private key, deploy it, and confirm the old serial no longer appears on any endpoint. Notify cybersecurity if the reason is key compromise.

## 7. Key / certificate mismatch (service will not start)

**Confirm:** compare public-key fingerprints. They must be identical:

```bash
openssl x509 -in cert.pem -noout -pubkey | sha256sum
openssl pkey -in key.pem -pubout       | sha256sum
```

**Fix:** pair the certificate with its own key, which is usually a deployment or packaging error. If the key is lost, re-issue.

---

## 8. Close-out and audit evidence

- [ ] `s_client` output from before and after attached to the ticket
- [ ] Old and new certificate serial numbers, expiry dates and issuer recorded
- [ ] Change record referenced (standard or emergency)
- [ ] Certificate inventory updated (re-run `04_cert_monitor.py`)
- [ ] Root cause and prevention recorded in a problem ticket if this was an expiry or a repeat incident

**Escalate** to the platform owner or vendor (CA, HSM, Vault) if the fix needs a CA, HSM or Vault configuration change, or if service is not restored within the SLA.

---

[Front page](../README.md) · [Practise the six faults](tour/drills.md)
