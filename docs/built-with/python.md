<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/04_cert_monitor.py"><img src="../images/ui/hero-python.svg" width="100%" alt="Open the monitor"></a>

# Python

The certificate monitor is one Python file. It needs no extra packages.

| Days left | It says |
|---|---|
| More than 30 | OK |
| 30 or fewer | Plan the renewal |
| 7 or fewer | Running out |
| Below zero | Expired |

To run it every morning at six, add this line to cron:

```cron
0 6 * * *  /home/<you>/maple-crypto-ops-lab/scripts/04_cert_monitor.py --renew
```

It exits with `2` while anything it owns is still in trouble, so an alarm can be tied to it.

<p align="right"><a href="openssl.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: OpenSSL"></a></p>

<p align="right"><a href="openssl.md">OpenSSL</a></p>

## Open it

- [The monitor](../../scripts/04_cert_monitor.py)
- [What it is tested for](../../scripts/04_lifecycle.sh)
- [Its report](../../evidence/cert_inventory_after.csv)

---

[Front page](../../README.md) · [Back: Ubuntu and Bash](linux.md)
