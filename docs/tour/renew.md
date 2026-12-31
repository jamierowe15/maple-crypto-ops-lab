<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/04_cert_monitor.py"><img src="../images/ui/hero-renew.svg" width="100%" alt="Open the monitor"></a>

# Renew it in time

Most certificate outages are not attacks. Somebody forgot a date.

<a href="../../evidence/cert_inventory_after.csv"><img src="../images/estate.svg" width="100%" alt="Five certificates before and after the monitor ran"></a>

The monitor looks at every certificate, every day. For the ones it is allowed to touch, it makes a **new key**, gets a new certificate, **tests it before using it**, and files the old pair away.

<details>
<summary><b>Two were left alone on purpose. Which, and why?</b></summary>
<br>

**old-intranet** was cancelled after its key leaked, so it becomes an incident. **vault-api** was issued by another system, so its owner gets a ticket. Knowing what *not* to touch is half the job.

</details>

<p align="right"><a href="hsm.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: The key you cannot copy"></a></p>

<p align="right"><a href="hsm.md">The key you cannot copy</a></p>

## Open it

- [The monitor](../../scripts/04_cert_monitor.py)
- [Before](../../evidence/cert_inventory_before.csv)
- [After](../../evidence/cert_inventory_after.csv)

---

[Front page](../../README.md) · [Back: A key is stolen](stolen.md)
