<!-- SPDX-License-Identifier: MIT -->

<a href="../../scripts/03_vault.sh"><img src="../images/ui/hero-secrets.svg" width="100%" alt="Open the script"></a>

# Lend a secret

The payments app needs a database password. Where should it live? Not in the code, and not in a file.

It asks Vault, and gets a pass that lasts **ten minutes**.

```mermaid
flowchart LR
  P["Payments app"] -->|who I am| V["Vault"] -->|10-minute pass| P
  P --> Q{"What may it do?"}
  Q -->|read its own password| Y["Yes"]
  Q -->|change the password| N["No"]
  Q -->|read another team's| N
  classDef a fill:#9cc9f5,stroke:#3f7dc2,color:#0c2f5c
  classDef b fill:#c0b8f4,stroke:#7066c6,color:#281e66
  classDef c fill:#9ddcbd,stroke:#3f9c74,color:#0b412b
  classDef d fill:#f8b0a0,stroke:#cd6650,color:#5b1c10
  classDef e fill:#fac39b,stroke:#d57b46,color:#592709
  class P e
  class V b
  class Q a
  class Y c
  class N d
```

<details>
<summary><b>Somebody steals the pass. How bad is it?</b></summary>
<br>

They have ten minutes at most, can read one secret, and can change nothing. The pass can also be cancelled at once, and the lab checks that a cancelled one stops working.

</details>

Every request is written to a log. The passwords in that log are scrambled, so the log itself is safe to read.

<p align="right"><a href="rotate.md"><img src="../images/ui/button-next.svg" height="48" alt="Next: Change the lock"></a></p>

<p align="right"><a href="rotate.md">Change the lock</a></p>

## Open it

- [The script](../../scripts/03_vault.sh)
- [The log of every request](../../evidence/vault_audit.log)
- [More on Vault](../built-with/vault.md)

---

[Front page](../../README.md) · [Back: The key you cannot copy](hsm.md)
