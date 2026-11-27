---
tags:
  - analysis-report
question: standard baseline assessment
workspace: "[[home-lab-operations]]"
session: "[[internal-20261127T173937Z-home-lab-operations-minion-generic-analyst]]"
captured: 2026-11-27T17:39:37.136Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261127T173937Z-home-lab-operations-standard-baseline.md
---


# Standard baseline assessment — home-lab-operations

## The question

This is the framework's standard repo-analysis baseline for this workspace, per section 2 of the `repo-analysis` skill. It covers three areas in a fixed order: the condensed GitHub profile from the API, the deployment environment, and the external dependencies. No investigative questions came with this run, so it covers the baseline only. The vault has no earlier analysis report for this repo, so this is the first report in the series.

## Method and scope

- **Workspace:** `C:\Users\mwp31\source\repos\home-lab-operations`, used as it was. Origin is `https://github.com/mwp3141/home-lab-operations`. The run only read files and changed nothing.
- **HEAD examined:** `52c692d` ("Align cs001 with kreature cs002.", 2026-11-08T16:22:13-06:00) on `next-gen`. The worktree is clean and in sync with `origin/next-gen`.
- **Sources:** the repo's own files first (READMEs, `Docs/`, build phase scripts, Helm values, manifests, deploy scripts, `.gitignore`), then the GitHub REST API for the profile and language breakdown. The API calls used the stored git credential for `github.com`. The git history was also checked for branch divergence.
- **Excluded:** nothing was built or run, no live cluster or router was queried, and the sibling repo `home-lab-kreature` was not read. There was no security audit beyond what the files themselves showed. One serious exposure turned up anyway and is reported below.
- All three baseline areas were assessed. Limitations are listed at the end.

## Baseline

### 1. GitHub-maintained profile (condensed)

From `GET https://api.github.com/repos/mwp3141/home-lab-operations` and `/languages`, captured 2026-11-27:

- **Identity:** owner `mwp3141`. Visibility **private**, not archived, default branch `main`, created 2026-07-06.
- **Profile fields:** no description, no topics, no homepage, no license. Size 667 KB, 0 open issues, last push 2026-11-08T22:22:36Z.
- **Language bytes:** PowerShell 116,427 and Shell 68,401. Most of the content is Markdown and YAML, which GitHub doesn't count as languages.
- **Branch state:** `next-gen` is 36 commits ahead of `main`. `main` has one commit that is not in `next-gen`'s history: `65b992f` "Next gen (#14)", a squash-merge from 2026-11-06. So this branch has already been squash-merged once and then kept going.

What the repo is: a single repo of build notes and build automation for a home lab called "hogwarts". It has four hosts plus a router. Each host or component is a top-level subproject: `SATURN/`, `JUPITER/`, `GANYMEDE/`, `MIKES-WIN11/`, `OPNsense/`, and the new `EDGE/`. Lab-wide docs live in `Docs/` and follow the basic-docs / basic-sdlc standard (architecture, operations, ideas, kubernetes, and a single active change spec, `cs001-next-gen.md`). The AI service layer, Kreature, lives in a separate repo, `home-lab-kreature`. This repo owns the hosts, clusters, DNS, and edge that Kreature runs on.

### 2. Deployment environment

Nothing here builds containers. There is no CI/CD (no `.github/`, no pipelines) and no Terraform or Bicep. All deployment is **run by the operator from scripts**, either on the target host or from a Windows workstation with `kubectl`/`helm` contexts:

- **SATURN** (bare metal, Ubuntu Server 26.04, RTX A6000): `SATURN/build/install.sh` runs phases `01-base` → `05-kubectl`. These install the OS packages, NVIDIA driver `575-open` plus the Container Toolkit, MicroK8s `1.32/stable` with the GPU, registry, storage, ingress and cert-manager add-ons, csi-driver-smb `v1.17.0`, and kubectl/k9s. The scripts are idempotent and smoke-test as they go. There is also a standalone Ollama Helm chart in `SATURN/ollama/`, marked **not deployed**. Kreature's vLLM and LiteLLM run here, deployed from the other repo.
- **GANYMEDE** (Hyper-V Gen2 VM on JUPITER, RTX A4500 attached through Discrete Device Assignment, which gives the VM the whole GPU): PowerShell prerequisites create the VM and configure DDA. The bash phases mirror SATURN's, but with NVIDIA driver `590-open`, MicroK8s `1.33/stable`, and csi-driver-smb `v1.16.0`. A cs001 migration script (`build/migrations/cs001/add-edge-nic.ps1`) adds the edge's second network card. It runs Kreature's Ollama.
- **JUPITER** (Windows Server 2025, Hyper-V host): `JUPITER/build/install.ps1` runs phases `00-preflight` → `07-validate`: storage, Hyper-V, WSL, SMB shares, SQL Server 2025, and validation. Its README says the later phases, SQL Server among them, **have not been run or checked against the docs** (I-013 pending).
- **MIKES-WIN11** (Windows 11 dev VM on JUPITER): a VM-creation phase plus a delete script.
- **EDGE** (new in cs001): Traefik, installed by Helm (chart `42.1.3`, Traefik v3.7.x) into namespace `edge` on GANYMEDE by `EDGE/deploy-edge.ps1`, plus raw manifests. Those manifests cover the Let's Encrypt staging and production ClusterIssuers, middlewares, a NetworkPolicy, Kreature routes, a web-to-HTTPS redirect, TLS, and a LiteLLM upstream. Entrypoints are hostPorts tied to specific addresses: public `192.168.10.8:80/443`, internal `192.168.10.7:80`. No Service is created. The plan replaces the MicroK8s `ingress` add-on on GANYMEDE with Traefik and retires LiteLLM's ingress on SATURN.
- **OPNsense** (router/firewall on a fanless mini PC): set up through its GUI. The repo has design docs and one committed config backup (see the finding below), and no automation.
- **Network and rollout:** a flat `192.168.10.0/24` LAN, with DHCP reservations and Unbound DNS for `*.hogwarts`. **cs001 is in progress:** the MVP repo changes are written but not deployed or validated, and the Q17 `hostIP` check still has to happen before deployment. The Public phase (dynamic DNS, `cybertotem.net`, WAN port forwards, issuing the Let's Encrypt certificate) has open questions, including Q4 (DNS) and Q5 (inbound 443 and CGNAT).

### 3. External dependencies

- **Kubernetes and the platform layer:** MicroK8s (snap) and its add-ons, cert-manager (MicroK8s add-on), Helm (snap), the Traefik chart repo `traefik.github.io/charts` pinned to `42.1.3`, and the csi-driver-smb chart repo.
- **GPU stack:** Ubuntu `nvidia-driver-*-open` packages and the NVIDIA `libnvidia-container` apt repo (the `stable` channel, not pinned to a version).
- **Public services:** Let's Encrypt ACME (staging and production) for the coming public certificate. Public-IP echo services (`api.ipify.org`, `ipv4.icanhazip.com`, `checkip.amazonaws.com`, Cloudflare DoH) in `utilities/*/test-public-ip.*`. A Microsoft `SurveyDDA.ps1` script fetched from a GitHub `main` branch during GANYMEDE's DDA setup.
- **Microsoft stack:** Windows Server 2025 features (Hyper-V, WSL, OpenSSH), plus SQL Server 2025 Standard and SSMS from installer media staged on `S:\Shared\Temp\SQL\` (not yet installed).
- **Images:** `ollama/ollama:latest` with `pullPolicy: Always`, in the undeployed SATURN chart only.
- **Sibling repo:** `home-lab-kreature` (charts, models, virtual keys, client setup). cs001 is tied to **kreature cs002** across the two repos.
- **Storage outside the repo:** `L:\Computers\k8s-secrets` holds the filled-in copies of secrets under the split-file convention, and the `\\jupiter.hogwarts\Workspace` SMB share is used too.
- **Bootstrap:** `utilities/*/bootstrap.*` clones this repo from GitHub onto new hosts.

## Findings beyond the baseline

### Critical: a router config backup with credentials is committed

`OPNsense/config-OPNsense.hogwarts-20261104144828.xml` was committed in `4b67494` ("Downloaded a configuration backup from OPNSense."). It contains:

- the bcrypt hash of the router's **`root` password** (line 28)
- **three private keys** (`<prv>`) for the Web GUI TLS certificates (around lines 1148–1166)

The repo's own **I-010** says: "`config.xml` contains credentials and keys. Don't commit it to this repo unencrypted." The secrets threat model in `hogwarts-architecture.md` exists to defend against exactly this, git leakage: once a value is committed, it stays in history for good. No doc links to the file. The repo being private limits who can see it today, but the bootstrap scripts clone it onto every host and the repo is fed to tools.

*The change belongs to another session.* Deleting the file isn't enough. It also means rewriting history (or treating the exposure as permanent), changing the router's root password, regenerating the GUI certificates, and storing future backups as I-010 says: off the router, encrypted, or in `L:\Computers\k8s-secrets`.

### Version drift between the two clusters

The two clusters are built from scripts that mirror each other, but their pins differ:

| Component | SATURN | GANYMEDE |
|---|---|---|
| MicroK8s | `1.32/stable` | `1.33/stable` |
| NVIDIA driver | `575-open` | `590-open` |
| csi-driver-smb | `v1.17.0` | `v1.16.0` (hard-coded in the phase script) |
| kubectl | snap (floating) | `dl.k8s.io/release/stable.txt` (floating) |
| k9s | latest from the GitHub API | `v0.32.5` |

Some of this is reasonable (the GPUs and build dates differ), but nothing records it as intended. Because the edge on GANYMEDE will route to SATURN, keeping the two in step matters more after cs001.

### Docs and repo hygiene

- **Broken link:** the root `README.md` (line 115) points to `Docs/hogwarts-agent-coordination.md`, which doesn't exist. The cross-repo coordination content seems to have moved into the basic-sdlc skill (commits `8b705ef`, `152c774`).
- **Leftover component:** the `SATURN/ollama/` chart (`appVersion: latest`, not deployed) is still in the repo now that Kreature's Ollama runs on GANYMEDE. It's labeled correctly but is a candidate for removal or an ideas entry.
- **Leftover inventory row:** `secrets/README.md` still lists `hogwarts-root-ca` as "Retiring", which is accurate while cs001 is open. It needs closing out when cs001 merges, as does deleting the key pair from isolated storage.
- **Header mismatch:** `Docs/hogwarts-architecture.md` has the H1 "Ecosystem", which doesn't match the file name.
- **Floating upstream sources:** csi-driver-smb's chart repo URL points at `.../master/charts`, and `SurveyDDA.ps1` is fetched from a `main` branch. Neither is pinned to a commit.
- **GitHub profile empty:** no description, topics or license. For a private personal repo the missing license doesn't matter.
- **Merge mechanics:** `main` already has a squash-merge of an earlier `next-gen` (#14). Merging cs001 will need the same squash approach, or a rebase, to avoid conflicts against that commit.

## Limitations

- No live state was checked. Whether the clusters, router and DNS match the docs wasn't verified, and "Built"/"Deployed" statuses are taken from the docs.
- `home-lab-kreature` and kreature cs002 weren't read. Cross-repo findings cover only this side.
- No search for secrets beyond the OPNsense file, which a targeted grep found. A full history scan (e.g. with gitleaks) wasn't run. Given the finding above, one is advisable.
- Script logic was sampled (pins, installs, URLs), not reviewed line by line for correctness.
- The JUPITER phases after `03` are, by the repo's own account, not yet checked against reality. The SQL Server facts reflect intent, not an installed system.
