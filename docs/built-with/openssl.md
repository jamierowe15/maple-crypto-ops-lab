<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/01_ca.sh"><img src="../images/ui/hero-openssl.svg" width="100%" alt="Open the script"></a>

# OpenSSL

The tool behind most of the padlocks on the internet. Here it plays the authority, the server and the browser.

One command answers most certificate calls:

```bash
openssl s_client -connect HOST:443 -servername HOST -showcerts </dev/null
```

Look for the line `Verify return code`. The number tells you where to look.

<p align="right"><a href="softhsm.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: SoftHSM"></a></p>

<p align="right"><a href="softhsm.md">SoftHSM</a></p>

## Open it

- [The authorities](../../scripts/01_ca.sh)
- [What each number means](../RUNBOOK_TLS_TROUBLESHOOTING.md)
- [Try reading six of them](../tour/drills.md)

---

[Front page](../../README.md) · [Back: Python](python.md)
