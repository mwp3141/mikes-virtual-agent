---
tags:
  - session-record
project: home-lab-tools
session: minion-generic-developer-2026-12-05-3
captured: 2026-12-05T23:25:13.495Z
agent: claude-code
source: inbox/internal/processed/internal-20261205T232513Z-home-lab-tools-generic-developer-3.md
workspace: "[[home-lab-tools]]"
---


# Session summary — home-lab-tools, generic-developer (case 3, unmissioned)

## Request

Capture a numbered idea in home-lab-tools to implement the content and tools
described in `home-lab-kreature/docs/client-guide.md` (changes to
home-lab-kreature out of scope); grill it; then build, accept, mark
implemented, commit and push.

## Work performed

- Launch: main checkout of home-lab-tools on `main`, clean, no branch pin;
  persona generic-developer; `portable-sdlc` loaded.
- Captured **I-001** in `docs/labtools-ideas.md` (commit `cdc9474`, pushed).
- Grilled I-001 (11 questions, grill-me); recorded decisions on the idea and
  added two bucket lines (commit `54617c2`).
- Built, as an extension (no CS), on `main`:
  - `docs/labtools-kreature-client.md` (new) — Windows-workstation Kreature
    client guide: shared connection layer (key, name resolution, store key,
    verify, model discovery), per-tool sections (what-works table,
    OpenCode, other OpenAI-compatible tools), model changes,
    troubleshooting, security notes.
  - `opencode/opencode.jsonc` (new) — master OpenCode config; comments
    re-pointed at the guide.
  - `README.md`, `opencode/README.md` — links.
  - `docs/labtools-design.md` — status callout "Partly built", scope
    defined, three decision rows, structure tree, risk line refreshed.
- Verified: config parses; 11 relative links and 5 anchors resolve;
  `KREATURE_API_KEY` set; `apps.hogwarts:80` reachable; verify call HTTP 200;
  live models (`Qwen3-32B`, `DeepSeek-Coder-6.7B`, `Qwen3-14B`) match the
  config.
- User accepted; I-001 marked ✅ Implemented; commit `929b34c`, pushed
  (`main` level with `origin/main`).

## Decisions

- I-001 is extension-class (additive in this repo only), no CS.
- Repo scope: workstation and host configuration and knowledge, for Windows
  workstations and Linux servers; server-side validation and operation of
  lab services out. `utilities/linux/` untouched.
- Kreature client material targets Windows workstations only.
- `opencode/opencode.jsonc` in home-lab-tools is the master copy and the
  only file naming models (static names for now); guide links, no inline.
- Kreature smoke tests not carried (they validate the server); no
  workstation check script for now.
- Guide states what works today (OpenCode CLI works; Desktop 2.x key bug)
  rather than naming one supported client — the repo aims at multiple tools.
- `small_model` stays DeepSeek-Coder-6.7B (a switch to Qwen3-14B was made
  and reverted on the user's word).
- Gateway direct address dropped from the guide; key rules and operator
  escalations kept.
- Acceptance: agent verifies mechanics; user reads the guide.

## Tracked work

- home-lab-tools I-001 Kreature client guide and config — Done (Implemented 2026-12-05, extension-class, no CS; commit 929b34c)

## Follow-ups

- Bucket (home-lab-tools): "Fix OpenCode Desktop key pickup", "Revisit
  OpenCode small_model".
- Deferred on I-001's Done entry: smarter model discovery once kreature
  model switching settles — offered as a bucket line, not added.
- home-lab-kreature's own work (out of scope here): README pointer to the
  new guide, retire `resources/opencode.jsonc`, decide on its copies of the
  two client-side ideas.
- Stale, flagged not fixed: home-lab-tools `README.md` Contents and the
  design doc's structure tree omit `utilities/`.

## Open questions

- I-001 reused the number I-001 (earlier I-001/I-002 removed from the doc
  by the user, visible in git history); the user did not ask to renumber.
