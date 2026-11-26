# TLS break/fix drill results - 2026-11-26T09:18:49Z

| # | Fault | Symptom (before fix) | After fix |
|---|---|---|---|
| 1 | Missing intermediate | `21 (unable to verify the first certificate)` | `0 (ok)` |
| 2 | Expired certificate | `10 (certificate has expired)` | `0 (ok)` |
| 3 | Hostname / SAN mismatch | `62 (hostname mismatch)` | `0 (ok)` |
| 4 | Self-signed / untrusted issuer | `18 (self-signed certificate)` | `0 (ok)` |
| 5 | Revoked certificate | `error 23 at 0 depth lookup: certificate revoked` | `intranet-new.cert.pem: OK` |
| 6 | Key / certificate mismatch | `cert pubkey dbbeea7ef4e78f10 != key pubkey 3fe8c568ab2aa4de` | `cert pubkey dbbeea7ef4e78f10 == key pubkey dbbeea7ef4e78f10` |
