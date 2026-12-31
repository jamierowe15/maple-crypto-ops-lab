<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/01_ca.sh"><img src="../images/ui/hero-trust.svg" width="100%" alt="Open the script"></a>

# Build the chain

Your browser does not know `app.maple.local`. It trusts a short list of **root** authorities, and nothing else.

So the site has to show a chain that leads back to one of them.

```mermaid
flowchart LR
  R["Root<br/>10 years"] -->|signs| I["Issuing authority<br/>5 years"] -->|signs| S["app.maple.local<br/>90 days"]
  B["Your browser"] -.->|trusts only this| R
  classDef a fill:#9cc9f5,stroke:#3f7dc2,color:#0c2f5c
  classDef b fill:#c0b8f4,stroke:#7066c6,color:#281e66
  classDef c fill:#9ddcbd,stroke:#3f9c74,color:#0b412b
  classDef d fill:#f8b0a0,stroke:#cd6650,color:#5b1c10
  classDef e fill:#fac39b,stroke:#d57b46,color:#592709
  class R c
  class I b
  class S e
  class B a
```

The root is used once and then put away. The issuing authority does the daily work, and it is **not allowed to create another authority** below itself.

<details>
<summary><b>So what was error 21 on the front page?</b></summary>
<br>

The certificate was fine. The server simply **forgot to send the one in the middle**. The browser saw a site signed by a stranger, and stopped. The fix is to send the site's certificate together with the issuing one. Nothing has to be issued again.

</details>

<p align="right"><a href="drills.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: Six ways to break it"></a></p>

<p align="right"><a href="drills.md">Six ways to break it</a></p>

## Open it

- [How the chain is built](../../scripts/01_ca.sh)
- [What was issued](../../evidence/pki_inventory.md)
- [The fix, step by step](../RUNBOOK_TLS_TROUBLESHOOTING.md#2-incomplete-chain-code-20--21)

---

[Front page](../../README.md)
