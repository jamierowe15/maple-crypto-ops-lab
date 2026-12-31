<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/02_hsm.sh"><img src="../images/ui/hero-softhsm.svg" width="100%" alt="Open the script"></a>

# SoftHSM

Banks keep keys in special hardware. SoftHSM is a free program that behaves the same way from the outside, through the same interface, PKCS#11.

| Same as the hardware | Not the same |
|---|---|
| Keys made and used inside | No physical protection |
| Two PINs, for two different people | No second unit to take over |
| Signing, rotation, refusing to export | No payment commands for PINs and cards |

<p align="right"><a href="vault.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: HashiCorp Vault"></a></p>

<p align="right"><a href="vault.md">HashiCorp Vault</a></p>

## Open it

- [The script](../../scripts/02_hsm.sh)
- [What is in the safe](../../evidence/hsm_inventory.md)

---

[Front page](../../README.md) · [Back: OpenSSL](openssl.md)
