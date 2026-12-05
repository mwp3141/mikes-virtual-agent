---
tags:
  - session-record
project: home-lab-kreature
session: minion-generic-developer-2026-12-05-4
captured: 2026-12-05T23:40:39.563Z
agent: claude-code
source: inbox/internal/processed/internal-20261205T234039Z-home-lab-kreature-minion-generic-developer-2026-12-05-4.md
workspace: "[[home-lab-kreature]]"
---


# Session summary — home-lab-kreature: prune client content (I-020)

Minion session, persona `generic-developer`, case 3 (unmissioned). Bound to
the main checkout of `home-lab-kreature` on `main` (clean at launch).

## Request

Create an idea to remove the workstation/client-focused content from
home-lab-kreature, using `docs/client-guide.md` as the map (that draft was
used to implement the content in home-lab-tools, its I-001), and do the
work without a CS. Then drop the two client-side candidates, commit, and
push.

## Work performed

- Verified home-lab-tools holds the migrated content
  (`docs/labtools-kreature-client.md`, `opencode/opencode.jsonc`) and read
  its I-001 decisions (smoke tests declined there as server validation).
- Added **I-020 — Remove workstation/client content** to
  `docs/kreature-ideas.md`, marked Implemented 2026-12-05 (no CS, on the
  user's word).
- Removed `docs/client-guide.md` (recoverable:
  `git show 8dfabfb:docs/client-guide.md`) and `resources/opencode.jsonc`.
- README: removed "Provisioning a Windows 11 Client" and "Client setup";
  added a short **Clients** section pointing to the home-lab-tools guide
  and master config; model-change steps and the "model not found"
  troubleshooting row now say to update home-lab-tools' master
  `opencode.jsonc`; tree comment for `resources/` now "operator smoke-test
  scripts".
- `docs/kreature-architecture.md`: added a home-lab-tools dependency
  bullet (owns the workstation side); `resources/` row retitled; static
  client-config risk names the master copy. `litellm/docs/litellm-design.md`
  risk line likewise.
- Script messages only (no behavior change): `resources/test-simple-chat.ps1`,
  `resources/test-tool-use.ps1`, `secrets/new-virtual-key.ps1` now point to
  the home-lab-tools guide. All three parse clean.
- Dropped the two client-side Candidates ("Fix OpenCode Desktop's
  `KREATURE_API_KEY` pickup", "Revisit the OpenCode `small_model` choice")
  on the user's word; each Dropped entry names its home-lab-tools bucket
  counterpart and the recovery command
  (`git show 8dfabfb:docs/kreature-ideas.md`). Candidates now "(None.)".
- Committed `7ecf321` ("I-020: remove workstation/client content moved to
  home-lab-tools") and pushed to `origin/main`.

## Decisions

- Smoke tests stay in `resources/` as operator tools (home-lab-tools
  declined them); folder not renamed.
- I-020 numbered and marked Implemented, mirroring home-lab-tools I-001's
  no-CS precedent.

## Tracked work

- home-lab-kreature I-020 Remove workstation/client content — Done (created and Implemented 2026-12-05, no CS; commit 7ecf321)

## Follow-ups

- None required. The home-lab-tools bucket lines for the two dropped
  candidates carry that work forward.
