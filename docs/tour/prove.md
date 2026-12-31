<!-- SPDX-License-Identifier: MIT -->

<a href="https://github.com/jamierowe15/maple-crypto-ops-lab/actions/workflows/lab.yml"><img src="../images/ui/hero-prove.svg" width="100%" alt="See the runs"></a>

# Prove it

Anyone can say it works. So on every push, GitHub hands over an empty Ubuntu machine, and the lab is built from nothing.

- **52 checks**, and none may be skipped.
- Many of them pass only when something is **refused**: a wrong PIN, an expired certificate, an app reading another team's secret.
- One last check makes sure **no private key** ended up in the saved results.

<details>
<summary><b>Why test that things fail?</b></summary>
<br>

Because a lock that opens for everybody also opens for the right person. Testing only the happy path would never notice.

</details>

Now go back to the front page. Could you take that call?

<p align="right"><a href="../../README.md"><img src="../images/ui/button-home.svg" height="48" alt="Back to the front page"></a></p>

## Open it

- [Every run on GitHub](https://github.com/jamierowe15/maple-crypto-ops-lab/actions/workflows/lab.yml)
- [All 52 checks](../../evidence/SUMMARY.md)
- [What GitHub is told to do](../../.github/workflows/lab.yml)

---

[Front page](../../README.md) · [Back: Change the lock](rotate.md)
