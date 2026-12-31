<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/05_tls_breakfix.sh"><img src="../images/ui/hero-drills.svg" width="100%" alt="Open the drills"></a>

# Six ways to break it

Six real faults, with the message each one gives. Decide what is wrong, then look.

<details>
<summary><b>21 (unable to verify the first certificate)</b></summary>
<br>

**The middle certificate is missing.** Send the full chain.

</details>

<details>
<summary><b>10 (certificate has expired)</b></summary>
<br>

**Nobody renewed it.** Issue a new one, check it *before* putting it live, then ask why the monitor did not warn anyone.

</details>

<details>
<summary><b>62 (hostname mismatch)</b></summary>
<br>

**Right certificate, wrong name.** The site was opened as `portal.maple.local`, and the certificate only covers `app.maple.local`. Issue one that lists every name in use.

</details>

<details>
<summary><b>18 (self-signed certificate)</b></summary>
<br>

**It vouches for itself.** Somebody made a quick certificate for testing, and it went live. Replace it with one from the proper authority.

</details>

<details>
<summary><b>error 23 at 0 depth lookup: certificate revoked</b></summary>
<br>

**It was cancelled, and it is still in use.** This one is a security incident, not just an outage.

</details>

<details>
<summary><b>The service will not start at all</b></summary>
<br>

**The key belongs to another certificate.** Compare their fingerprints. If they differ, someone paired the wrong files.

</details>

All six are broken, diagnosed, repaired and tested again on every run.

<p align="right"><a href="stolen.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: A key is stolen"></a></p>

<p align="right"><a href="stolen.md">A key is stolen</a></p>

## Open it

- [The six drills](../../scripts/05_tls_breakfix.sh)
- [Before and after, from a real run](../../evidence/tls_breakfix.md)
- [The runbook](../RUNBOOK_TLS_TROUBLESHOOTING.md)

---

[Front page](../../README.md) · [Back: Build the chain](trust.md)
