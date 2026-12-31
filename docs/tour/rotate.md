<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/03_vault.sh"><img src="../images/ui/hero-rotate.svg" width="100%" alt="Open the script"></a>

# Change the lock

You have a million encrypted card numbers, and it is time for a new key. Do you decrypt them all and start again?

No. Vault **re-wraps** each one with the new key. The card number is never shown to anyone on the way.

| | |
|---|---|
| Before | `vault:v1:...` |
| After | `vault:v2:...` |
| Decrypted | the same number |

Then version 1 is switched off.

<details>
<summary><b>What happens to a copy of the old data somebody took last year?</b></summary>
<br>

It is useless to them. Anything locked with version 1 is refused from now on, and the lab proves it by trying.

</details>

The card number is `4111111111111111`, the well-known test number. No real card is involved.

<p align="right"><a href="prove.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: Prove it"></a></p>

<p align="right"><a href="prove.md">Prove it</a></p>

## Open it

- [The script](../../scripts/03_vault.sh)
- [More on Vault](../built-with/vault.md)

---

[Front page](../../README.md) · [Back: Lend a secret](secrets.md)
