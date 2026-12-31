<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/02_hsm.sh"><img src="../images/ui/hero-hsm.svg" width="100%" alt="Open the script"></a>

# The key you cannot copy

If a key is a file, it can be copied, and you would never know.

So the most important keys are made **inside** a safe, called an HSM, and never come out. You hand the safe a document, and it hands back a signature.

| We tried | Result |
|---|---|
| Signing a payment file | Signed |
| Changing 104,250 to 904,250 afterwards | Signature no longer matches |
| Logging in with the wrong PIN | Refused |
| Copying the key out, **with the right PIN** | Refused |

<details>
<summary><b>The key is replaced by a new one. What about last year's signatures?</b></summary>
<br>

The old key stays in the safe, so everything it signed can still be checked. New work is signed with version 2.

</details>

This lab uses SoftHSM, which is software. It speaks the same language as the hardware ones (PKCS#11), but it does not have their armour.

<p align="right"><a href="secrets.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: Lend a secret"></a></p>

<p align="right"><a href="secrets.md">Lend a secret</a></p>

## Open it

- [The script](../../scripts/02_hsm.sh)
- [What is in the safe](../../evidence/hsm_inventory.md)
- [More on SoftHSM](../built-with/softhsm.md)

---

[Front page](../../README.md) · [Back: Renew it in time](renew.md)
