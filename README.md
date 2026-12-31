<a href="docs/tour/drills.md"><img src="docs/images/banner.svg" alt="Maple Crypto Ops Lab. Keys, certificates and secrets. Six ways it breaks. Can you read the error?" width="100%"></a>

<p align="center">
  <a href="docs/tour/trust.md"><img alt="Take the call" src="docs/images/ui/button-oncall.svg" height="52"></a>
  <a href="https://github.com/jamierowe15/maple-crypto-ops-lab/actions/workflows/lab.yml"><img alt="See it run" src="docs/images/ui/button-run.svg" height="52"></a>
  <a href="docs/RUNBOOK_TLS_TROUBLESHOOTING.md"><img alt="Open the runbook" src="docs/images/ui/button-runbook.svg" height="52"></a>
</p>

<p align="center">
  <a href="docs/built-with/linux.md"><img alt="Ubuntu Linux" src="docs/images/ui/pill-linux.svg" height="34"></a>
  <a href="docs/built-with/linux.md"><img alt="Bash" src="docs/images/ui/pill-bash.svg" height="34"></a>
  <a href="docs/built-with/python.md"><img alt="Python" src="docs/images/ui/pill-python.svg" height="34"></a>
  <a href="docs/built-with/openssl.md"><img alt="OpenSSL" src="docs/images/ui/pill-openssl.svg" height="34"></a>
  <a href="docs/built-with/softhsm.md"><img alt="SoftHSM" src="docs/images/ui/pill-hsm.svg" height="34"></a>
  <a href="docs/built-with/vault.md"><img alt="Vault" src="docs/images/ui/pill-vault.svg" height="34"></a>
  <a href="LICENSE"><img alt="MIT license" src="docs/images/ui/pill-license.svg" height="34"></a>
</p>

<p align="center">
  <a href="https://github.com/jamierowe15/maple-crypto-ops-lab/actions/workflows/lab.yml"><img alt="Crypto lab status" src="../../actions/workflows/lab.yml/badge.svg?branch=main"></a>
</p>

## <a href="docs/tour/trust.md"><img src="docs/images/ui/head-story.svg" width="38" align="center" alt=""></a> Your phone rings

The payments site worked yesterday. This morning, every customer sees a warning. You connect to it and get one line back:

```
Verify return code: 21 (unable to verify the first certificate)
```

The certificate has not expired. The name is right. Nobody revoked it.

**So what is broken?**

<p align="center">
  <a href="docs/tour/trust.md"><img alt="Take the call" src="docs/images/ui/button-oncall.svg" height="52"></a>
</p>

**Maple Crypto Ops** is the daily work of the team that looks after a bank's keys and certificates, in one lab. It builds the certificate authorities, keeps keys in a safe, lends out secrets, renews what is about to expire, and breaks secure connections six ways on purpose, to repair them again.

*Maple is a made-up bank. Every key and password here is for practice only.*

## <a href="docs/tour/trust.md"><img src="docs/images/ui/head-inside.svg" width="38" align="center" alt=""></a> Look inside

<table>
<tr>
<td width="25%" align="center" valign="top"><a href="docs/tour/trust.md"><img src="docs/images/ui/tile-trust.svg" width="160" alt="Build trust"></a><br>Why does the middle one matter?</td>
<td width="25%" align="center" valign="top"><a href="docs/tour/drills.md"><img src="docs/images/ui/tile-drills.svg" width="160" alt="Break it"></a><br>Six errors. Can you name each fault?</td>
<td width="25%" align="center" valign="top"><a href="docs/tour/stolen.md"><img src="docs/images/ui/tile-stolen.svg" width="160" alt="A stolen key"></a><br>It passes every check but one</td>
<td width="25%" align="center" valign="top"><a href="docs/tour/renew.md"><img src="docs/images/ui/tile-renew.svg" width="160" alt="Renew it"></a><br>Two were left alone on purpose</td>
</tr>
<tr>
<td width="25%" align="center" valign="top"><a href="docs/tour/hsm.md"><img src="docs/images/ui/tile-hsm.svg" width="160" alt="Lock it away"></a><br>The right PIN is still not enough</td>
<td width="25%" align="center" valign="top"><a href="docs/tour/secrets.md"><img src="docs/images/ui/tile-secrets.svg" width="160" alt="Lend a secret"></a><br>Yours for ten minutes</td>
<td width="25%" align="center" valign="top"><a href="docs/tour/rotate.md"><img src="docs/images/ui/tile-rotate.svg" width="160" alt="Change the lock"></a><br>A new key, and nobody saw the data</td>
<td width="25%" align="center" valign="top"><a href="docs/tour/prove.md"><img src="docs/images/ui/tile-prove.svg" width="160" alt="Prove it"></a><br>52 checks from an empty machine</td>
</tr>
</table>

## <a href="docs/tour/renew.md"><img src="docs/images/ui/head-estate.svg" width="38" align="center" alt=""></a> Before anyone noticed

<a href="docs/tour/renew.md"><img src="docs/images/estate.svg" width="100%" alt="Five certificates before and after the monitor ran. Two were renewed."></a>

One certificate had already expired. Another had five days left. The monitor replaced both, and knew which ones to leave alone.

## <a href="https://github.com/jamierowe15/maple-crypto-ops-lab/actions/workflows/lab.yml"><img src="docs/images/ui/head-try.svg" width="38" align="center" alt=""></a> Try it

<p align="center">
  <a href="docs/tour/trust.md"><img alt="Take the call" src="docs/images/ui/try-oncall.svg" width="49%"></a>
  <a href="docs/tour/drills.md"><img alt="Name the fault" src="docs/images/ui/try-drills.svg" width="49%"></a>
  <a href="https://github.com/jamierowe15/maple-crypto-ops-lab/actions/workflows/lab.yml"><img alt="See it run on GitHub" src="docs/images/ui/try-runs.svg" width="49%"></a>
  <a href="docs/RUNBOOK_TLS_TROUBLESHOOTING.md"><img alt="Follow the runbook" src="docs/images/ui/try-book.svg" width="49%"></a>
  <a href="evidence/SUMMARY.md"><img alt="Read the results" src="docs/images/ui/try-results.svg" width="49%"></a>
  <a href="docs/built-with/linux.md"><img alt="Run it yourself" src="docs/images/ui/try-local.svg" width="49%"></a>
</p>

## <a href="docs/built-with/linux.md"><img src="docs/images/ui/head-fits.svg" width="38" align="center" alt=""></a> How it fits together

```mermaid
flowchart LR
  R["run_lab.sh"] --> A["Certificate<br/>authorities"] --> M["Monitor<br/>renews"]
  R --> H["HSM<br/>keeps keys"]
  R --> V["Vault<br/>lends secrets"] -->|its certificate too| M
  A --> D["Six TLS<br/>drills"]
  M --> E[("Results")]
  H --> E
  V --> E
  D --> E
  classDef a fill:#9cc9f5,stroke:#3f7dc2,color:#0c2f5c
  classDef b fill:#c0b8f4,stroke:#7066c6,color:#281e66
  classDef c fill:#9ddcbd,stroke:#3f9c74,color:#0b412b
  classDef d fill:#f8b0a0,stroke:#cd6650,color:#5b1c10
  classDef e fill:#fac39b,stroke:#d57b46,color:#592709
  class R e
  class A,H,V b
  class M,D a
  class E c
```

## <a href="run_lab.sh"><img src="docs/images/ui/head-run.svg" width="38" align="center" alt=""></a> Run it yourself

On Ubuntu 24.04, or on Windows inside WSL2:

```bash
git clone https://github.com/jamierowe15/maple-crypto-ops-lab.git
cd maple-crypto-ops-lab
./run_lab.sh
```

It asks for your password once, to install the free tools. After that, `./run_lab.sh --no-install` takes under a minute.

<details>
<summary><b>Starting from Windows</b></summary>
<br>

1. Open PowerShell as administrator, run `wsl --install`, restart, and choose a user name.
2. Open **Ubuntu** from the Start menu.
3. Run the three lines above in your home folder, not under `/mnt/c`.

</details>

<details>
<summary><b>What is in each folder</b></summary>
<br>

| | |
|---|---|
| [`run_lab.sh`](run_lab.sh) | The one command |
| [`scripts/`](scripts) | One script for each part |
| [`docs/tour/`](docs/tour) | The story, in eight stops |
| [`docs/RUNBOOK_TLS_TROUBLESHOOTING.md`](docs/RUNBOOK_TLS_TROUBLESHOOTING.md) | What to do when the phone rings |
| [`evidence/`](evidence) | Results saved from a real run |
| `work/` | Keys made during a run. Never uploaded |

</details>

## <a href="docs/built-with/softhsm.md"><img src="docs/images/ui/head-limits.svg" width="38" align="center" alt=""></a> What it is not

- **Vault runs in practice mode**, in memory, with a fixed master login. A real one does neither.
- **SoftHSM is software.** It works like the hardware from the outside, without the armour.
- **Large certificate platforms** such as Venafi are not here. The monitor does the same job in miniature.

## <a href="docs/RUNBOOK_TLS_TROUBLESHOOTING.md"><img src="docs/images/ui/head-more.svg" width="38" align="center" alt=""></a> Read more

- [The runbook](docs/RUNBOOK_TLS_TROUBLESHOOTING.md): the first five minutes, then one section for each fault
- [All 52 checks](evidence/SUMMARY.md), from a run on 26 November 2026
- [Discovery Bay Patch Lab](https://github.com/jamierowe15/discovery-bay-patch-lab): keeping Linux servers patched
- [Maple Host Release Lab](https://github.com/jamierowe15/maple-host-release-lab): one mainframe release, from build to backout

[MIT](LICENSE) © 2026 Jamie Rowe

<!-- SPDX-License-Identifier: MIT -->
