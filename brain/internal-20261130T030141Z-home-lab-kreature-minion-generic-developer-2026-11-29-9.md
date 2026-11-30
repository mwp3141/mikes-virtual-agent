---
tags:
  - session-record
project: home-lab-kreature
session: minion-generic-developer-2026-11-29-9
captured: 2026-11-30T03:01:41.527Z
agent: claude-code
source: inbox/internal/processed/internal-20261130T030141Z-home-lab-kreature-minion-generic-developer-2026-11-29-9.md
workspace: "[[home-lab-kreature]]"
---


# home-lab-kreature — cs002 execution, paused mid-window (RESUME REQUIRED)

## ⏸ Resume required: home-lab-kreature cs002

**The user must resume kreature cs002 work.** The MVP window is paused
between `hogwarts cs001` step 3 and step 4.

- **Resume at:** cs002 plan Task 10 / H4–H5. These are the user's
  through-edge checks:
  1. Set up the test client with `resources/opencode.jsonc`.
  2. Log in to the UI at `http://apps.hogwarts/kreature/ui` with the master key.
  3. Run `new-virtual-key.ps1` create, `-List` and `-Revoke` on alias
     `curltest-workstation-cs002`.
  4. Use OpenCode with one vLLM model and one Ollama model.
- **Then:** relay "cs002 through-edge validation passed" to the cs001
  operations session. Only then may it run step 4 (CA retirement).
- **hogwarts cs001 must hold step 4 until then.**
- **Impact while paused:** existing clients are down until they are
  migrated, because their `kreature.hogwarts` name was retired at step 3.
- **Rollback is still possible:** `helm rollback litellm 10 --kube-context saturn -n kreature`,
  plus the cs001 side restoring the `kreature.hogwarts` OPNsense override.
- The resume point is also recorded in the status callout of
  `home-lab-kreature/docs/cs002-next-gen.md`, at commit `68abfea`.

## Request

Execute the cs002 plan (`docs/cs002-next-gen-plan.md`, accepted
2026-11-29) as the generic-developer minion. Start at Phase A H1/H2, stay on
branch `next-gen`, and coordinate with the cs001 operations session at the
plan's sync points.

## Work performed

`home-lab-kreature`, branch `next-gen`, not pushed. Local HEAD is `68abfea`.

- **Phase A, complete.**
  - H1/H2: tooling and the agent key were verified. Environment variables
    were reloaded from the registry; no restart was needed.
  - Task 1: image tag chosen.
  - Task 2 (`4e4945f`): chart moved to NodePort 30400 under `/kreature`
    with `SERVER_ROOT_PATH`, prefixed probes, a pinned image, and no Ingress.
  - Task 3 (`dd6b04a`): deploy and delete scripts.
  - Task 4 (`1b88992`): clients and the key tool point at
    `http://apps.hogwarts/kreature`.
  - Task 5 (`4130f3a`): docs (K4).
  - Task 6: subagent code review. No critical findings; fixes in `e1cef10`.
  - Task 7 (`78de6b2`): pre-window cluster checks. NodePort free, Secrets
    present, rollback target revision 10.
- **Phase B, through S2.**
  - S1 confirmed: edge up.
  - Task 8: LiteLLM deployed as revision 11, the `kreature-tls` Secret
    deleted, no Ingress or Certificate left.
  - Task 9 / H3 (`b85174e`): all at-the-NodePort checks passed, including
    the user's UI login and 0 restarts after 5 minutes.
  - "cs002 step 2 complete" was relayed, and cs001 ran step 3.
  - S2 confirmed: `apps.hogwarts` resolves to 192.168.10.7.
  - Task 10, agent half (`9bddfb4`): passed.
    - models: 200
    - UI assets under `/kreature`: all 200
    - simple chat: completions from vLLM and Ollama
    - tool use: passed
    - stream: 95.5 s, not cut off
- Pause recorded in the CS status callout (`68abfea`).

## Decisions

- **LiteLLM image is `v1.108.9` (LTS).** Upstream stopped publishing
  `-stable` tags after v1.83.14 (May 2026), so "stable" in the CS now means
  the LTS line. The user asked for my recommendation; this was it. The CS
  decision row, plan Task 1 and the render check were amended to match.
- **Favicon links outside the prefix are a cosmetic known gap, not a K2
  failure.** `/favicon.ico` and `/get_favicon` return 404 through the edge,
  so there's no tab icon. Every script, stylesheet and font is under
  `/kreature` and returns 200. Recorded in the CS validation item.
- **`test-simple-chat.ps1` counts as passing.** It returns completions but
  no `READY` text, because its 50-token cap runs out during Qwen3's
  thinking. That behavior predates cs002.
- **The cs002 doc links point at `docs/history/`.** That path is valid after
  Task 13 moves the CS there before the merge.

## Board items

None touched. This session doesn't write the board.

## Follow-ups

- Finish H4/H5, then cs001 runs step 4.
- Task 11: redeploy after step 4 and run the K4 sweep.
  - `secrets/README.md` was already fixed.
- H6: push `next-gen`, on the user's word.
- H7: client migration on both clients. That is the acceptance receipt for
  both CSs.
- Task 12: finish.
- Task 13: close.
  - Move I-010 to Done.
  - Move the CS and plan to `docs/history/`.
  - cs002 merges first, then cs001.

## Open questions

- Should `test-simple-chat.ps1` raise `max_tokens` or disable thinking, so
  it can check for `READY` on Qwen3 models? This is optional and out of
  cs002's scope.
- Optional: guard `nodePort` in `litellm/templates/service.yaml` by service
  type. The Ollama chart has the same pattern.
