<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/01_ca.sh"><img src="../images/ui/hero-stolen.svg" width="100%" alt="Open the script"></a>

# A key is stolen

The key for `old-intranet` may have been copied. Its certificate is valid for another 90 days, properly signed, with the right name.

**To every normal check, it looks perfect.** Whoever holds that key can pretend to be the site.

So the authority cancels it and publishes a list of cancelled certificates.

| Check | Answer |
|---|---|
| Is it signed by someone we trust? | Yes |
| Is it still in date? | Yes |
| Is it on the cancelled list? | **Yes. Refuse it.** |

<details>
<summary><b>Why not just renew it?</b></summary>
<br>

Renewing hides the problem. The monitor in this lab **refuses** to renew a cancelled certificate. It raises an incident instead, because someone has to find out where the key went.

</details>

<p align="right"><a href="renew.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: Renew it in time"></a></p>

<p align="right"><a href="renew.md">Renew it in time</a></p>

## Open it

- [Where it is cancelled](../../scripts/01_ca.sh)
- [The published list](../../evidence/pki_inventory.md)
- [What to do when it happens](../RUNBOOK_TLS_TROUBLESHOOTING.md#6-revoked-certificate-still-deployed-code-23)

---

[Front page](../../README.md) · [Back: Six ways to break it](drills.md)
