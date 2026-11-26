# Maple Crypto Ops Lab - run summary

- Run: 2026-11-26T09:18:53Z (39s) on `Linux 6.18.58.1-microsoft-standard-WSL2`
- Tools: OpenSSL 3.5.5, SoftHSM 2.6.1, Vault v2.2.2
- Result: **52 passed, 0 failed, 0 skipped**

| Phase | Result | Check |
|---|---|---|
| install | PASS | OpenSSL available |
| install | PASS | SoftHSM2 available |
| install | PASS | pkcs11-tool available |
| install | PASS | Vault available |
| pki | PASS | Root CA is self-signed and valid |
| pki | PASS | Intermediate chains to the Root |
| pki | PASS | Intermediate is restricted (pathlen:0) |
| pki | PASS | app.maple.local verifies against the chain |
| pki | PASS | SAN carries the DNS name |
| pki | PASS | Key matches certificate (public key compare) |
| pki | PASS | Expired certificate is rejected |
| pki | PASS | Revoked certificate fails CRL check |
| pki | PASS | Good certificate passes CRL check |
| hsm | PASS | Signature verifies with the public key |
| hsm | PASS | Tampered batch file fails verification |
| hsm | PASS | Private key export is blocked (sensitive / non-extractable) |
| hsm | PASS | Login with a wrong PIN is refused |
| hsm | PASS | Token now holds signing keys v1 and v2 |
| vault | PASS | Vault is up and unsealed |
| vault | PASS | Audit device enabled |
| vault | PASS | Secret rotated to version 2 |
| vault | PASS | Version 1 still retrievable (rollback) |
| vault | PASS | App token can READ its secret |
| vault | PASS | App token CANNOT WRITE the secret |
| vault | PASS | App token CANNOT read other teams' secrets |
| vault | PASS | App token expires within 10 minutes |
| vault | PASS | Revoked app token is refused |
| vault | PASS | Key rotated to version 2 |
| vault | PASS | Rewrapped ciphertext uses key v2 |
| vault | PASS | Decrypts back to the original value |
| vault | PASS | Old v1 ciphertext refused after min_decryption_version=2 |
| vault | PASS | Vault-issued cert chains to the Vault root |
| vault | PASS | Role blocks names outside maple.local |
| vault | PASS | Revoked serial appears on Vault's CRL |
| lifecycle | PASS | Monitor alerts (exit 2) while lab certs are expiring/expired |
| lifecycle | PASS | No lab-CA certificate left CRITICAL or EXPIRED (exit 0) |
| lifecycle | PASS | Renewed payments-api cert verifies against the chain |
| lifecycle | PASS | Renewed cert matches its new private key |
| lifecycle | PASS | Old certificate/key pairs were archived, not deleted |
| lifecycle | PASS | Revoked cert was NOT auto-renewed (flagged as incident) |
| tls | PASS | Diagnosed as error 21/20 (unable to verify / no local issuer) |
| tls | PASS | Fixed by serving the full chain (code 0) |
| tls | PASS | Diagnosed as error 10 (certificate has expired) |
| tls | PASS | Fixed by deploying a renewed cert (code 0) |
| tls | PASS | Diagnosed as error 62 (hostname mismatch) |
| tls | PASS | Fixed by issuing a cert with the correct SAN (code 0) |
| tls | PASS | Diagnosed as error 18 (self-signed certificate) |
| tls | PASS | Fixed by using a CA-issued certificate (code 0) |
| tls | PASS | Diagnosed as error 23 (certificate revoked) |
| tls | PASS | Fixed by re-issuing with a new key (OK) |
| tls | PASS | Server refused to start with mismatched key |
| tls | PASS | Fixed by pairing the correct key |

Full console log: `run_20261126T091814Z.log`
