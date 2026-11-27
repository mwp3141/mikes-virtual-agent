---
tags:
  - analysis-report
question: standard baseline assessment
workspace: "[[home-lab-kreature]]"
session: "[[internal-20261127T175237Z-home-lab-kreature-minion-generic-analyst-2026-11-27-2]]"
captured: 2026-11-27T17:52:37.881Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261127T175237Z-home-lab-kreature-baseline.md
---

# home-lab-kreature - standard baseline assessment

- **Question:** standard baseline assessment (baseline-only run, no investigative questions)
- **Workspace:** `C:\Users\mwp31\source\repos\home-lab-kreature` (origin `github.com/mwp3141/home-lab-kreature`)
- **Session:** minion-generic-analyst-2026-11-27-2 (generic-analyst)
- **Captured:** 2026-11-27

## Method and scope

- **HEAD examined:** `4172f88` on branch `next-gen` ("Finalize cs002 and align it with hogwarts cs001.", committed 2026-11-08). The worktree was clean and level with `origin/next-gen`. Nothing was pulled.
- **Areas assessed:** all three baseline areas.
- **Sources:** the 54 tracked files (charts, values, presets, deploy scripts, README, docs), plus two GitHub API calls (the repo and its languages), authenticated with git's stored credential.
- **Limitations:**
  - The contents of the secret manifests (`secrets/litellm-*.yaml`) were not read; the permission guard blocked it. A pattern count found 2 `__REPLACE_ME__` placeholders, which fits the README's statement that both files are templates. No values were read.
  - Running state was not checked: no cluster queries, so what is actually deployed on SATURN and GANYMEDE is unknown.
  - The `home-lab-operations` prerequisites (cluster add-ons, root CA) were taken from this repo's description of them, not checked in that repo.

## Findings

### Baseline

#### 1. GitHub-maintained profile (condensed)

| Field | Value |
|---|---|
| owner | mwp3141 |
| description | Dedicated repo for home lab AI services. |
| language | PowerShell (100%, 37,371 bytes; Helm YAML is not counted) |
| topics | none |
| size | 193 KB |
| default_branch | main |
| visibility | private |
| license | none |
| homepage | none |
| pushed_at | 2026-11-08 22:23 UTC |
| open_issues_count | 0 |
| archived | false |

Work happens on `next-gen` (cs001 merged as PR #2; cs002 finalized). The profile describes the repo only loosely: it has no topics, and the description doesn't mention the LiteLLM/vLLM/Ollama stack.

#### 2. Deployment environment

- **Form:** three in-repo Helm charts (`apiVersion: v2`), each with a PowerShell deploy script and delete script. There is no Dockerfile: every image is an upstream image.
- **Targets:** two MicroK8s clusters, reached through explicit kube contexts.
  - **SATURN** (`saturn` context, namespace `kreature`): runs `vllm` (one large model on the RTX A6000, ClusterIP :8000, 8-10 CPU / 64 Gi / 1 GPU, 300 Gi hostpath HF cache, 8 Gi shm) and `litellm` (gateway, ClusterIP :4000, plus its own Postgres 17.5 key store on a 10 Gi PVC).
  - **GANYMEDE** (`ganymede` context, namespace `ollama`): runs `ollama` (small models on the RTX A4500, NodePort 31434, 4-8 CPU / 16-32 Gi / 1 GPU, 200 Gi hostpath).
- **Exposure:** the NGINX ingress (class `public`) serves `https://kreature.hogwarts/v1`, an OpenAI-compatible endpoint. TLS comes from cert-manager through the lab-wide `hogwarts-root` ClusterIssuer. Clients authenticate with per-client LiteLLM virtual keys stored as database records.
- **Cross-cluster link:** LiteLLM on SATURN reaches Ollama at `http://ganymede.hogwarts:31434`. This is plain HTTP over the NodePort, with no auth at that hop.
- **Model selection:** `models.psd1` is the single source of truth (currently `Vllm = qwen3-32b`, `Ollama = deepseek-coder-6.7b, qwen3-14b`). All three deploy scripts read it, and the LiteLLM `model_list` is generated from the selected presets. Deploy order: the backends first, then LiteLLM.
- **Operational guards in the scripts:** checks for the ingress class, the cert-manager CRDs, a Ready ClusterIssuer and the required secrets; a disk-pressure check before deploying vLLM (added after the 2026-07-16 eviction incident); a vLLM-vs-Ollama GPU exclusivity check on SATURN.
- **CI/CD:** none. There is no `.github/` folder and no pipeline definitions. Deploys are run by hand from a workstation with `helm` and `kubectl`.
- **IaC:** none in this repo. The hosts and clusters belong to `home-lab-operations`.
- **DNS:** a local entry (or hosts file) maps `kreature.hogwarts` to SATURN (192.168.10.6) and `ganymede.hogwarts` to 192.168.10.7.

#### 3. External dependencies

- **Container images:**
  - `ghcr.io/berriai/litellm:main-stable`: a floating tag with `pullPolicy: Always`, so every redeploy can pull a new build. The values file itself says to pin it.
  - `vllm/vllm-openai:v0.11.0`: pinned; presets can override the tag.
  - `ollama/ollama:0.40.8`: pinned.
  - `postgres:17.5`: pinned.
- **Model sources:**
  - Hugging Face: `Qwen/Qwen3-32B-AWQ` (active) and `cpatonn/Qwen3-Coder-30B-A3B-Instruct-AWQ-4bit` (a third-party quantization). An optional `HF_TOKEN` secret is supported for gated models.
  - Ollama registry: `deepseek-coder:6.7b`, `qwen3:14b`, `qwen3.5:9b`.
- **Peer repo `home-lab-operations`:** it must be cloned alongside this one. It provides the cluster builds (ingress and cert-manager in `SATURN/build/phases/04-k8s.sh`), the shared root CA and its trust scripts, the secrets convention (`Docs/Security.md`), and the old SATURN Ollama chart, which has to be removed before vLLM can schedule.
- **Platform and tooling:** MicroK8s (the `microk8s-hostpath` StorageClass, the `public` IngressClass), cert-manager, NVIDIA GPU scheduling (`nvidia.com/gpu`), Helm 3, kubectl, PowerShell 7, and `curl.exe`.
- **Clients:** OpenCode (`resources/opencode.jsonc`) and any OpenAI-compatible client, using `KREATURE_API_KEY`.
- **Package manifests:** none (no NuGet, pip or npm). The repo is scripts plus charts only.

### Observations (non-decisional)

- **Supply-chain drift:** the LiteLLM gateway is the only component on a floating tag, and it is the component that holds the keys.
- **Unauthenticated cross-cluster hop:** Ollama's NodePort is open to the LAN, so anything on the network can call it directly without a virtual key.
- **No CI:** chart linting and `helm template` checks would be cheap to add, and nothing validates presets before deploy.
- **Hostpath capacity:** the PVC sizes are only advisory on `microk8s-hostpath`. The vLLM values file documents this, and the disk-pressure check covers part of it.
