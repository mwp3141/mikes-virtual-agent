---
tags:
  - session-record
project: mikes-virtual-agent
session: 4dc7ef05-a8f2-401e-ae40-4e7251934c54
captured: 2026-11-30T17:53:16.000Z
agent: claude-code
board-keys:
  - T-001
source: inbox/internal/processed/internal-20261130T175316Z-mikes-virtual-agent-master-takeover-profile-opencode.md
workspace: "[[mikes-virtual-agent]]"
---


# Master session: takeover of e457e133, cs001/cs002 ingest, kreature small-model idea, profile myagent/opencode

Session label: virtual-agent-master-2026-11-30-3 (host MIKES-WIN11).

## Request

The user loaded `virtual-agent-bootstrap`. Then they:

- confirmed the predecessor session was gone (they had said `goodbye` and relaunched);
- asked which models kreature exposes, and whether its OpenCode config uses a small model;
- asked to capture the small-model choice as a kreature ideas candidate, commit it and push it;
- asked to bucket new brain EA entities;
- debugged their PowerShell profile edit being lost;
- had `runagent` renamed to `myagent` and an `opencode` alias added;
- closed the session with `goodbye`.

## Work performed

- **Startup and takeover:**
  - The pull was skipped because the tree was dirty with the predecessor's uncommitted work.
  - The lock was held by `e457e133`, which had no close-out. The transcript showed its window closed before `goodbye` ran (last turn 16:33Z).
  - On the user's word, took over the lock (claimed as `2c2c3b3`, pushed) and posted reconstructed report `internal-20261130T170400Z` (`reconstructed: true`).
- **Admin pass:**
  - Committed the vault as `c6e365a`.
  - Ingested 6 reports:
    - extraction `-16`;
    - kreature `-30-4` and its addendum: cs002 leg 1 passed;
    - operations `-30-5` and its close-out: cs001 delivered, awaiting acceptance;
    - the reconstructed report.
  - T-001 got two inbox associations and a note.
  - Refreshed the attention list (the H11 leg-2 joint receipt and H9 added; the H4/H5 and unpushed items cleared).
  - Fired extraction minion `minion-generic-developer-2026-11-30-6`. Its close-out, `internal-20261130T170502Z-...-extraction-17.md`, has arrived and has not been ingested.
- **Kreature models:**
  - The live `/kreature/v1/models` lists `Qwen3-32B`, `DeepSeek-Coder-6.7B` and `Qwen3-14B`.
  - `resources/opencode.jsonc` sets `model` to `Qwen3-32B` and `small_model` to `DeepSeek-Coder-6.7B`.
- **Kreature ideas candidate:** added "Revisit the OpenCode `small_model` choice" to `docs/kreature-ideas.md` § Candidates. Committed as `d1fc6a6` and pushed to `next-gen` on the user's word.
- **Idea bucket:** added "Host, Cluster, Namespace entities" (three EA entities in the brain schema).
- **Profile diagnosis:**
  - `setup-workstation.ps1`'s `Install-File` overwrites `$PROFILE` from `Tools\user\shell\profile.ps1` at every startup pull, which reverted the user's hand edit.
  - `$PROFILE` is under OneDrive Documents.
  - `Copy-Item` keeps the source file's modified time, which hides the overwrite.
- **Profile changes:**
  - `runagent` is now `myagent`. Live references were renamed in the bootstrap SKILL.md §5, the README, the design doc, the guide, the `setup-workstation.ps1` messages and the attention list. cs019 and history were left as written.
  - Added `run-opencode-cli` with alias `opencode`. It runs the newest bundled OpenCode Desktop CLI and opens the current folder when run with no arguments.
  - Tested in a clean shell and deployed to MIKES-WIN11 (GREEN).

## Decisions

- **Profile model:** the user keeps deploy-from-repo. Profile edits go to the repo copy. The `~\.util\profile.ps1` plan was discussed, briefly decided, then superseded, and was never implemented.
- **Small-model change:** kept out of cs002 and filed as a candidate, client-disrupting.

## Board items

- T-001: added the inbox associations for `internal-20261130T165631Z` and `internal-20261130T170400Z`, plus a related-work note. No status change. It stays in Up Next.

## Follow-ups

- Ingest the extraction `-17` close-out at the next pass.
- The other hosts get `myagent` and `opencode` at their next startup pull. The first start there is `myagent`, not `runagent`.
- H11 leg 2 (client migration) is the joint cs001/cs002 receipt. Then come the cs002 Task 12 close and the cs001 Task 12 close.

## Open questions

- Bucket the setup warning before it overwrites `$PROFILE`? It's on the attention list.
- The rest are on the attention list.
