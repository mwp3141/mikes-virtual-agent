---
tags:
  - analysis-report
question: available AI models - selection, presets, backend, GPU fit, gateway exposure
workspace: "[[home-lab-kreature]]"
session: "[[internal-20261128T195933Z-home-lab-kreature-minion-generic-analyst]]"
captured: 2026-11-28T19:59:33.117Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261128T195933Z-home-lab-kreature-available-models.md
---


# home-lab-kreature - available AI models

- **Question:** What AI models are available? Cover the models currently selected in `models.psd1` and every preset that could be selected. For each one: its backend (vLLM on SATURN or Ollama on GANYMEDE), how it fits the GPU and memory, and how the LiteLLM gateway exposes it. The standard baseline is included.
- **Workspace:** `C:\Users\mwp31\source\repos\home-lab-kreature` (origin `github.com/mwp3141/home-lab-kreature`)
- **Session:** minion-generic-analyst-2026-11-28 (generic-analyst)
- **Captured:** 2026-11-28
- **Decision served:** whether the current model selection is sound, and which presets can actually be swapped in.

## Method and scope

- **HEAD examined:** `4172f88` on `next-gen`. The worktree was clean and level with `origin/next-gen`. Nothing was pulled.
- **Areas assessed:** all three baseline areas, plus the investigative question.
- **Sources:** `models.psd1`, every preset under `vllm/presets/` and `ollama/presets/`, all three charts' values and templates, the deploy scripts, the design docs, `resources/opencode.jsonc` and `docs/cs002-next-gen.md`. Two GitHub API calls (git's stored credential).
- **Live checks (read-only):** GANYMEDE Ollama `GET /api/version`, `/api/tags`, `/api/ps`, and `POST /api/show` (a metadata read) for the two pulled models. No model was loaded, pulled or changed. SATURN was not queried.
- **Derived numbers:** KV-cache sizes are worked out from the attention shapes. For the Ollama models those shapes come from the live `/api/show` metadata. For the vLLM models they come from published Qwen3 configs, and are marked as derived. KV is taken as fp16: 2 x layers x kv_heads x head_dim x 2 bytes per token.
- **Bias:** the work looks for fit and exposure problems that affect the selection decision. It is not a model-quality benchmark.

## Findings

### Baseline

#### 1. GitHub-maintained profile (condensed)

| Field | Value |
|---|---|
| description | Dedicated repo for home lab AI services. |
| language | PowerShell (100%: 37,371 bytes; chart YAML is not counted) |
| topics / license / homepage | none / none / none |
| size | 193 KB |
| default_branch | `main` (the work is on `next-gen`) |
| visibility | private |
| pushed_at | 2026-11-08 22:23 |
| open_issues_count | 0 |
| archived | false |
| owner | mwp3141 |

#### 2. Deployment environment

- Three independent Helm charts. Each has a PowerShell deploy and delete script, and each script pins its kube-context explicitly:
  - `vllm/` deploys to SATURN, context `saturn`, namespace `kreature`. The Service is ClusterIP `:8000` only.
  - `litellm/` deploys to SATURN, namespace `kreature`. It includes LiteLLM, a hand-rolled Postgres for virtual keys, and an NGINX Ingress with TLS at `kreature.hogwarts` (cert-manager `hogwarts-root` ClusterIssuer).
  - `ollama/` deploys to GANYMEDE, context `ganymede`, namespace `ollama`. It is exposed as NodePort `31434`.
- MicroK8s on both nodes. Model caches use `microk8s-hostpath` PVCs: vLLM 300Gi with `resource-policy: keep`, Ollama 200Gi. These sizes are not enforced. GANYMEDE's real root filesystem is about 58 GB.
- GPU-owning Deployments use the `Recreate` strategy and request `nvidia.com/gpu: 1`.
- No CI, no Dockerfiles, no IaC (I-015).
- cs002 (Final, not implemented) will remove the Ingress/TLS. LiteLLM will then be a plain-HTTP NodePort `30400` under `/kreature`, behind the GANYMEDE Traefik edge (`http://apps.hogwarts/kreature/v1`).

#### 3. External dependencies

- **Images:**
  - `vllm/vllm-openai:v0.11.0` (pinned)
  - `ollama/ollama:0.40.8` (pinned; live server reports 0.40.8)
  - `ghcr.io/berriai/litellm:main-stable` with `pullPolicy: Always`. This is a rolling tag, not pinned (I-010, planned in cs002).
  - `postgres:17.5`
  - `curlimages/curl` with no tag, used by the vLLM preflight and smoke pods
- **Model sources:** Hugging Face (`Qwen/Qwen3-32B-AWQ`, `cpatonn/Qwen3-Coder-30B-A3B-Instruct-AWQ-4bit`, a community quant) and the Ollama library (`qwen3:14b`, `deepseek-coder:6.7b`, `qwen3.5:9b`).
- **From `home-lab-operations`:** the `hogwarts-root` CA, the ingress and cert-manager foundation build, the `*.hogwarts` DNS names, and SATURN's own separate Ollama chart. That chart must be undeployed before vLLM can deploy.
- **Platform:** the NVIDIA GPU operator on both clusters. On GANYMEDE, the RTX A4500 is passed through with Hyper-V DDA from JUPITER.

### The model inventory

`models.psd1` selects `Vllm = 'qwen3-32b'` (exactly one) and `Ollama = @('deepseek-coder-6.7b', 'qwen3-14b')`.

| Compact name (client-facing) | Preset | Backend / GPU | Selected | Source / quant | Weights | Native ctx -> configured | Tools | Reasoning |
|---|---|---|---|---|---|---|---|---|
| **Qwen3-32B** | `vllm/presets/qwen3-32b.yaml` | vLLM, SATURN RTX A6000 48 GB | **yes** | `Qwen/Qwen3-32B-AWQ`, official AWQ 4-bit | ~19 GB | 40k -> 32,768 | hermes parser, auto tool choice | `--reasoning-parser qwen3` sends thinking to `reasoning_content` |
| Qwen3-Coder-30B-A3B | `vllm/presets/qwen3-coder-30b-a3b.yaml` | vLLM, SATURN RTX A6000 | catalogued | community AWQ 4-bit (official releases are FP8, which the A6000 cannot run) | ~17 GB | 256k -> 32,768 | `qwen3_coder` parser | none (non-thinking model) |
| **Qwen3-14B** | `ollama/presets/qwen3-14b.yaml` | Ollama, GANYMEDE RTX A4500 20 GB | **yes** | `qwen3:14b` Q4_K_M | 9.3 GB (live: 9.28 GB) | 40,960 -> 32,768 (global) | yes (live caps: completion, tools, thinking) | thinking capable; how it is separated through `ollama_chat/` is untested |
| **DeepSeek-Coder-6.7B** | `ollama/presets/deepseek-coder-6.7b.yaml` | Ollama, GANYMEDE RTX A4500 | **yes** (OpenCode `small_model`) | `deepseek-coder:6.7b` Q4_K_M | 3.8 GB (live: 3.83 GB) | **16,384** -> 32,768 (global) | **no** (live caps: completion only) | none |
| Qwen3.5-9B | `ollama/presets/qwen3.5-9b.yaml` | Ollama, GANYMEDE RTX A4500 | catalogued (deselected) | `qwen3.5:9b` Q4_K_M, includes a ~0.9 GB vision projector the gateway does not use | 7.6 GB | not measured | not measured | per the preset, a thinking model |

Live state on GANYMEDE: `/api/tags` lists only `qwen3:14b` and `deepseek-coder:6.7b`, so `qwen3.5:9b` has been removed from the cache. `/api/ps` was empty, meaning no model was resident at check time, even though `OLLAMA_KEEP_ALIVE=24h` is set.

### GPU and memory fit

#### vLLM on SATURN

One model at a time, `gpu-memory-utilization 0.90` (about 43 GB usable), `--max-num-seqs 8`, `max-model-len 32768`. Pod: 8-10 CPU, 64Gi RAM, 8Gi `/dev/shm`.

| Preset | Weights | KV pool (approx.) | KV per token (derived) | Full 32k sequences that fit at once |
|---|---|---|---|---|
| Qwen3-32B (64 layers, 8 KV heads, head dim 128) | ~19 GB | ~24 GB | 256 KiB, so 8 GiB per 32k sequence | **about 3** |
| Qwen3-Coder-30B-A3B (48 layers, 4 KV heads, head dim 128) | ~17 GB | ~26 GB | 96 KiB, so 3 GiB per 32k sequence | **about 8** |

- **Both presets fit.** The design doc calls Qwen3-32B "comfortable for 32k context at `--max-num-seqs 8`". That overstates it: eight concurrent sequences fit only if they average about 12k tokens or less. Past that, vLLM preempts and re-queues them. With the current ~3 clients this is fine, but the 5-10 agent target in the preset comment is not met at long contexts. The Coder MoE preset meets it, which is a second argument for it beyond the throughput already noted.

#### Ollama on GANYMEDE

20 GB VRAM. `OLLAMA_MAX_LOADED_MODELS=2`, `OLLAMA_NUM_PARALLEL=1`, `OLLAMA_CONTEXT_LENGTH=32768`. The context length is global and applies to every model. Pod: 4-8 CPU, 16-32Gi RAM.

| Model | Weights | KV per token (from live metadata) | KV at its effective context | Total resident |
|---|---|---|---|---|
| Qwen3-14B (40 layers, 8 KV heads, key length 128) | 9.3 GB | 160 KiB | 5.0 GiB at 32k (~5.4 GB) | **~14.7 GB** |
| DeepSeek-Coder-6.7B (32 layers, **32 KV heads**, no GQA, head dim 128) | 3.8 GB | **512 KiB** | 8 GiB at 16k (~8.6 GB) if Ollama clamps to the native context; 16 GiB at 32k (~17 GB) if not | **~12.4-21 GB** |
| Qwen3.5-9B | 7.6 GB | not measured | not measured | not measured |

- **Finding (material): the active pair does not fit together at the configured context.** Together they need roughly 27-36 GB against 20 GB.
  - The design doc says both models are resident with about 6.9 GB of KV headroom. That counts weights only, and it assumes DeepSeek's KV cache is as small as Qwen3's. It is not: DeepSeek-Coder-6.7B has no grouped-query attention, so its KV cache costs about 3x as much per token as Qwen3-14B's, even though the model is less than half the size. The doc itself notes this footprint "hasn't been separately measured".
  - In practice Ollama's scheduler will either evict one model to load the other, which defeats `MAX_LOADED_MODELS=2` and the 24h keep-alive and makes each switch a reload, or offload layers to the CPU, which is much slower. Either way, OpenCode's `small_model` calls and Qwen3-14B calls will thrash.
  - This is inferred from the architecture. It was not observed, because nothing was loaded at check time. It is confirmable with one `/api/ps` reading after a request to each model, comparing `size_vram` with `size` and checking whether both models stay listed.
- **Qwen3.5-9B** (catalogued) can't be sized from here. It isn't pulled, so its metadata can't be read without pulling it, and this read-only session did not do that.

### LiteLLM gateway exposure

- **Endpoint:** `https://kreature.hogwarts/v1`, OpenAI-compatible, through NGINX Ingress with TLS on SATURN. Proxy timeouts are 600s and the body limit is 20m. After cs002 the endpoint becomes `http://apps.hogwarts/kreature/v1`, and the model names do not change.
- **How `model_list` is built:** `deploy-litellm.ps1` passes the selected vLLM preset and every selected Ollama preset to the chart with `-f`. `templates/configmap.yaml` then renders:
  - `Qwen3-32B` -> `hosted_vllm/Qwen3-32B` @ `http://vllm:8000/v1`. This is in-namespace ClusterIP, and vLLM's `--served-model-name` matches the compact name.
  - `Qwen3-14B` -> `ollama_chat/qwen3:14b` @ `http://ganymede.hogwarts:31434`.
  - `DeepSeek-Coder-6.7B` -> `ollama_chat/deepseek-coder:6.7b` @ `http://ganymede.hogwarts:31434`. This hop crosses clusters on unauthenticated plain HTTP.
  - Each preset's `gateway.litellmParams` is merged over those defaults. Every preset currently sets it to `{}`, so no per-model tuning is in use.
- **Catalogued presets are not exposed.** Qwen3-Coder-30B-A3B and Qwen3.5-9B appear in the gateway only after a `models.psd1` edit, a backend redeploy, and a LiteLLM redeploy. Switching the vLLM preset renames the large model, so the name must also be changed in every client's `opencode.jsonc`.
- **Auth:** per-client virtual keys in Postgres. They are unscoped, so every key reaches all three models. The master key is never configured into a client. Settings are `drop_params: true`, with no fallbacks, no router or retry policy, and no `model_info`. Because there is no `model_info`, `/v1/models` carries no context or capability metadata.
- **Gaps in exposure:**
  - The gateway advertises the Ollama models whether or not GANYMEDE is up (a known gap).
  - DeepSeek-Coder-6.7B has no `tools` capability. Any client that sends a tool-bearing request to it through the gateway gets an Ollama error. OpenCode only uses it as `small_model` (titles and summaries), so the configured path is unaffected, but unscoped keys do not prevent the misuse.
  - `resources/opencode.jsonc` tells OpenCode that DeepSeek-Coder-6.7B has a 32,768-token context, which is twice its native 16,384.
  - Qwen3-14B's thinking output through `ollama_chat/` has not been checked. This is the same failure that demoted Qwen3-Coder-30B-A3B on the vLLM side: reasoning replayed into context because OpenCode has `compaction.prune: false`.

## Options

For the Ollama fit finding:

1. **Cap DeepSeek's context per model.** Set `num_ctx` (for example 4096-8192) in `deepseek-coder-6.7b.yaml`'s `gateway.litellmParams`. This costs about 2-4 GiB of KV and the pair then fits. It depends on the untested question of whether `ollama_chat/` passes `num_ctx` through (an open risk in the design doc). Titles and summaries don't need 16k.
2. **Quantize the KV cache globally.** Set `OLLAMA_FLASH_ATTENTION=1` and `OLLAMA_KV_CACHE_TYPE=q8_0`. This roughly halves every KV figure (Qwen3-14B ~2.7 GB at 32k, DeepSeek ~4.3 GB at 16k), for about 20 GB total. It is borderline, needs no client change, and needs re-validation.
3. **Replace DeepSeek-Coder-6.7B with a small GQA model that supports tools.** This fixes fit, tools and context together, but needs a new preset and validation.
4. **Lower `OLLAMA_CONTEXT_LENGTH` globally.** Simplest, but it also cuts Qwen3-14B's usable context.

## Recommendation

- First take the `/api/ps` reading under load to confirm the eviction or offload. It is cheap, and it turns the main finding from derived to observed.
- If it is confirmed, apply option 1 and keep option 2 as the fallback if `num_ctx` turns out not to pass through. In the medium term, plan option 3: DeepSeek-Coder-6.7B is the weakest fit in the catalog on all three counts.
- On the vLLM side the current selection is sound. If concurrency at long contexts starts to matter, Qwen3-Coder-30B-A3B has about 2.7x the KV headroom. That adds to the already-recorded "revisit once client-side pruning is confirmed".

## Follow-ups

- `ollama/docs/ollama-design.md` (Decisions "Context vs. parallelism", Resource budget): correct the "~6.9 GB headroom / same math applies" claim. DeepSeek-Coder-6.7B's KV cache is 512 KiB/token (no GQA), so about 8.6 GB at 16k.
- `ollama/presets/deepseek-coder-6.7b.yaml:4-5`: the stale comment still says it is resident alongside Qwen3.5-9B (~11.4 GB). The current pairing is Qwen3-14B.
- `ollama/presets/deepseek-coder-6.7b.yaml` (`gateway.litellmParams`): add a `num_ctx` cap, or record why none is needed.
- `resources/opencode.jsonc` (DeepSeek-Coder-6.7B `limit.context`): 32768 should be at most 16384.
- `vllm/docs/vllm-design.md` (Resource budget): qualify "comfortable for 32k context at `--max-num-seqs 8`". About 3 full-length sequences fit in the ~24 GB KV pool.
- `vllm/deploy-vllm.ps1:29,135`: pin the `curlimages/curl` image tag (it is unpinned).
- Validation backlog: test Qwen3-14B's thinking separation through `ollama_chat/`, and size Qwen3.5-9B before it is ever reselected.

## Limitations

- SATURN was not queried. The fact that vLLM is serving `Qwen3-32B` and the gateway's rendered `model_list` are both taken from the repo, not observed.
- The Ollama co-residency failure is derived from live model metadata and the configuration. It has not been observed under load.
- vLLM KV figures use published Qwen3 configs, not runtime logs. Usable VRAM at 0.90 utilization is approximate.
- Whether Ollama 0.40.8 clamps `OLLAMA_CONTEXT_LENGTH` to a model's native context was not verified, hence the 12.4-21 GB range for DeepSeek.
- Qwen3.5-9B could not be sized: it is not pulled, and its metadata is not in the repo.
- A baseline-only report for the same HEAD exists (`analysis-20261127T175237Z-home-lab-kreature-baseline.md`). The baseline here is kept short and consistent with it.
