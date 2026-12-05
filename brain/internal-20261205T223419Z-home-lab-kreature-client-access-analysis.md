---
tags:
  - session-record
project: home-lab-kreature
session: minion-generic-analyst-2026-12-05-1
captured: 2026-12-05T22:34:19.442Z
agent: claude-code
source: inbox/internal/processed/internal-20261205T223419Z-home-lab-kreature-client-access-analysis.md
workspace: "[[home-lab-kreature]]"
---


# Session summary — Kreature client-access analysis and client-guide draft

Case 3 (unmissioned) generic-analyst minion, bound to `home-lab-kreature`
(main checkout, `main`, clean). The recent activity log has no prior entries
on Kreature client access.

## Request

1. Analyze the repo for resources and docs about client access and using
   Kreature.
2. Draft `client-guide.md` so the client-side content can move to a
   different repo.
3. At close: "commit and push. do not create an analysis report. goodbye".

## Work performed

- Read-only analysis of `home-lab-kreature`. The client-facing material is
  `README.md` (provisioning, keys, OpenCode, troubleshooting),
  `docs/kreature-architecture.md`, `litellm/docs/litellm-design.md`,
  `secrets/README.md`, `secrets/new-virtual-key.ps1`,
  `resources/opencode.jsonc`, `resources/test-simple-chat.ps1`,
  `resources/test-tool-use.ps1`, `models.psd1`, and the two client-side
  Candidates in `docs/kreature-ideas.md`.
- Gaps found:
  - OpenCode Desktop's `KREATURE_API_KEY` failure isn't in the README.
  - No Linux/macOS or SDK client docs.
  - The README hardcodes one user's OpenCode config path.
  - Model discovery from `/v1/models` is untested, so every model switch
    means editing each client's config.
  - No guidance on which model to use for what.
  - Stale text: the ideas doc lists "Per-client virtual keys" as open though
    it's built; `library/README.md` and `litellm/values.yaml` cite a
    `todo.md` that doesn't exist; the key tool's comment mentions a "public"
    edge route that no other doc describes.
  - `library/` is empty apart from README files.
  - The smoke tests don't cover streaming and default to the vLLM model only.
  - Nothing tells clients how to see their own usage.
- Drafted the self-contained client guide at
  `C:\Users\mwp31\source\repos\mikes-virtual-agent\temp\minion-generic-analyst-2026-12-05-1\client-guide.md`
  (in the git-ignored `temp/`). It ends with "Migration notes" listing what
  moves, what stays and the open decisions.
- Nothing changed in `home-lab-kreature`. No commits.

## Decisions

- No analysis report, on the user's instruction.
- **The commit and push were not done.** The analyst persona doesn't edit
  repos. The draft sits in git-ignored scratch space, and its destination
  repo and file name haven't been chosen. The `goodbye` close-out rule
  allows no clarifying question, so the commit is a follow-up for a working
  session.

## Follow-ups

- Commit the client guide to its target repo (repo and path still to
  choose). Until then the only copy is the git-ignored scratch file above.
  It isn't shipped as an artifact post, so a scratch cleanup would lose it.
- During the move, change `resources/test-*.ps1` so they don't read
  `..\models.psd1` and `..\vllm\presets\`.
- Clean up the stale text in `home-lab-kreature`: the "Per-client virtual
  keys" open-bucket line, the `todo.md` references, and the key tool's
  "public route" comment.

## Open questions

- Which repo receives the client side, and should the file follow
  portable-docs naming (`docs/<project>-client-guide.md`)?
- How do model renames in `models.psd1` reach the new repo: a companion
  change each time, or the guide points to `/v1/models` and drops its model
  table?
- Keep the OpenCode config inlined in the guide or as a separate file, not
  both.
- Does a public route to Kreature exist on the lab edge?
- Is the OpenCode CLI the supported client until the Desktop key issue is
  fixed?
- Do the two client-side Candidates (Desktop key pickup, `small_model`) move
  with the client content?
