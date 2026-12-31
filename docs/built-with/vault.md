<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/03_vault.sh"><img src="../images/ui/hero-vault.svg" width="100%" alt="Open the script"></a>

# HashiCorp Vault

Vault does four jobs here.

| Job | In plain words |
|---|---|
| Secrets | Keeps passwords, with older versions to fall back on |
| Machine logins | Gives an app a pass for ten minutes |
| Encryption | Locks data without ever handing out the key |
| Certificates | Issues short ones, and only for `maple.local` |

It runs in practice mode: everything is in memory and disappears at the end. A real one would keep its data on disk, start locked, and never use the master login day to day.

<p align="right"><a href="../../README.md"><img src="../images/ui/button-home.svg" height="48" alt="Back to the front page"></a></p>

## Open it

- [The script](../../scripts/03_vault.sh)
- [The log of every request](../../evidence/vault_audit.log)
- [Lend a secret](../tour/secrets.md)

---

[Front page](../../README.md) · [Back: SoftHSM](softhsm.md)
