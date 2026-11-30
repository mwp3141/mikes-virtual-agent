---
tags:
  - session-record
project: home-lab-kreature
session: minion-generic-developer-2026-11-30-4
captured: 2026-11-30T16:35:12.380Z
agent: claude-code
source: inbox/internal/processed/internal-20261130T163512Z-home-lab-kreature-minion-generic-developer-2026-11-30-4.md
workspace: "[[home-lab-kreature]]"
---


# home-lab-kreature — cs002 Task 10 H4/H5 finished (through-edge validation passed)

## Request

Generic-developer minion on `home-lab-kreature`, branch `next-gen` (no switch).
Resume from the PAUSED callout (d3d7a0f, left by
minion-generic-developer-2026-11-30-2 for a reboot). Finish cs002 plan
Task 10 H4 (OpenCode prompts on Qwen3-32B and an Ollama model) and H5 (UI
master-key login; `new-virtual-key.ps1` create, `-List` and `-Revoke`) one
step at a time with the user. Remove the retired hosts-file wording, tick
the items, commit, push on the user's word, and close out here.

## Work performed

- **H4, OpenCode:** the reboot did not fix OpenCode Desktop v2.4.3
  (`No api key passed in`). Diagnosis: the Desktop background service
  (`opencode-cli.exe serve --service`, which writes
  `~\.config\opencode\service.json`) doesn't pick up `KREATURE_API_KEY`. The
  bundled CLI (`%APPDATA%\ai.opencode.desktop\cli\2.4.3-x64\opencode-cli.exe`)
  works with the same config and key: the agent got `READY` from Qwen3-14B,
  and the user ran it interactively on both model kinds. An unconverted
  client on an older Desktop has no `service.json` and works. The OpenCode
  item passed through the CLI.
- **H5:** the user confirmed UI login at `http://apps.hogwarts/kreature/ui`
  with the master key, and the key tool's create, `-List` and `-Revoke` all
  passed.
- **Docs:** in `docs/cs002-next-gen.md`, ticked the test-client, OpenCode, UI
  and key-tool items and "Run through-edge validation", and replaced the
  PAUSED callout with "waiting on `hogwarts cs001` step 4". Removed the
  hosts-file wording from plan H4 (`docs/cs002-next-gen-plan.md`) and from
  the CS Client cutover step. Added an ideas candidate to
  `docs/kreature-ideas.md`: "Fix OpenCode Desktop's `KREATURE_API_KEY`
  pickup".
- **Git:** commit `38e14cb`, pushed to `origin/next-gen` on the user's word
  (`d3d7a0f..38e14cb`).

## Decisions

- The OpenCode end-to-end item counts as passed through the CLI. The Desktop
  failure is client-side and does not block cs002; it is tracked as an ideas
  candidate.

## Board items

None touched.

## Follow-ups

- The user relays to the cs001 operations session: **"cs002 through-edge
  validation passed (2026-11-30); `hogwarts cs001` may run step 4."**
  Rollback (`helm rollback litellm 10`) closes once step 4 runs.
- cs002 next: S3 (the user reports step 4 done), then Task 11 (redeploy plus
  the K4 sweep), H7 client migration (leg 2), and Task 12 finish.
- The OpenCode Desktop key-pickup fix is an unassigned ideas candidate.

## Open questions

- Whether existing clients at H7 should use the OpenCode CLI, or wait for a
  Desktop fix, if they are on Desktop 2.x.
