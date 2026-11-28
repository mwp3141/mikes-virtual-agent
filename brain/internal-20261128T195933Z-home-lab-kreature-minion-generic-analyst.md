---
tags:
  - session-record
project: home-lab-kreature
session: minion-generic-analyst-2026-11-28
captured: 2026-11-28T19:59:33.117Z
agent: claude-code
source: inbox/internal/processed/internal-20261128T195933Z-home-lab-kreature-minion-generic-analyst.md
workspace: "[[home-lab-kreature]]"
---


# Session summary - repo-analysis run, home-lab-kreature (available AI models)

## Request
Generic-analyst minion performing the repo-analysis run (section 2 standard baseline) on `home-lab-kreature`, plus the investigative question: what AI models are available - the models selected in `models.psd1`, every preset that could be selected, and for each its backend (vLLM on SATURN / Ollama on GANYMEDE), GPU and memory fit, and how it is exposed through the LiteLLM gateway.

## Work performed
- Bootstrapped as `generic-analyst`. Workspace verified: branch `next-gen`, clean, level with origin. HEAD examined: `4172f88`.
- Baseline: condensed GitHub profile (2 API calls, git credential), deployment environment (3 Helm charts + PS scripts, MicroK8s on both nodes, no CI), external dependencies (images, HF/Ollama model sources, home-lab-operations prerequisites).
- Investigative: read `models.psd1`, all 5 presets, chart values/templates, design docs, `opencode.jsonc`, cs002. Made read-only live checks against GANYMEDE Ollama (`/api/version`, `/api/tags`, `/api/ps`, `/api/show`). SATURN was not queried.
- Posted the analysis report `analysis-20261128T195933Z-home-lab-kreature-available-models.md`. The draft was presented for live review and the user closed with `goodbye` without corrections, so it is posted as drafted.

## Key findings
- Inventory: Qwen3-32B (vLLM, selected), Qwen3-Coder-30B-A3B (vLLM, catalogued), Qwen3-14B and DeepSeek-Coder-6.7B (Ollama, selected), Qwen3.5-9B (Ollama, catalogued, no longer in GANYMEDE's cache).
- Material, derived (not yet observed): the Ollama active pair does not fit the A4500's 20 GB at the configured 32k global context. DeepSeek-Coder-6.7B has no GQA (32 KV heads, 512 KiB/token KV) and a 16k native context. The pair needs ~27-36 GB, so eviction/reload thrash or CPU offload is expected. The design doc's "~6.9 GB headroom" counts weights only.
- DeepSeek-Coder-6.7B has no tools capability. `opencode.jsonc` overstates its context (32k vs 16k native).
- Qwen3-32B: only ~3 full 32k sequences fit in its KV pool (the doc says "comfortable at max-num-seqs 8"). Qwen3-Coder-30B-A3B fits ~8.

## Follow-ups (target repo, captured in the report only)
- Confirm the Ollama fit with `/api/ps` under load. Then cap DeepSeek `num_ctx` via `gateway.litellmParams` (fallback: q8_0 KV cache). Medium term: replace DeepSeek with a small GQA model that supports tools.
- Doc corrections: `ollama-design.md` budget, the stale `deepseek-coder-6.7b.yaml` comment, `opencode.jsonc` context, the `vllm-design.md` KV claim. Pin `curlimages/curl` in `deploy-vllm.ps1`.

## Open questions
- Does `ollama_chat/` pass `num_ctx` through? Does Ollama 0.40.8 clamp the global context to the native one?
- Qwen3-14B thinking separation through the gateway (the OpenCode replay risk) is untested.

## Notes
- A baseline-only report for the same HEAD exists (`analysis-20261127T175237Z-home-lab-kreature-baseline.md`). This report's question differs, so there is no curation collision. Its baseline section is kept consistent and short.
- No board items touched.
