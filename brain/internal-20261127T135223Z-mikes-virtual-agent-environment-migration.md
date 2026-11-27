---
tags:
  - session-record
project: mikes-virtual-agent
session: virtual-agent-master-2026-11-27
captured: 2026-11-27T13:52:23.000Z
agent: claude-code
source: inbox/internal/processed/internal-20261127T135223Z-mikes-virtual-agent-environment-migration.md
workspace: "[[mikes-virtual-agent]]"
---


# Environment migration — the framework moved to Claude Code and a local board

## Request

The user loaded `virtual-agent-bootstrap` in the cloned repo, then directed a migration:
the repo is now `mikes-virtual-agent` at `C:\Users\mwp31\source\repos\mikes-virtual-agent`
in an isolated environment with no Jira. Assess the patching, wipe the obsolete brain,
patch the runtime, replace Jira with a local markdown board, and update the design,
guide, and ideas docs.

## Work performed

- Assessed the migration: ~40 live files needed patching; ~270 historical files
  (brain, processed inbox, `Docs\history\`, logs) left as records.
- Wiped `brain\` (keeping `.obsidian\`), all processed and pending inbox reports, and the
  recent-workspaces memory — commit `8311ff2` on branch `migrate-isolated-env`.
- Runtime patch (commit `14fe9a5`): repo skills moved `.agents\skills\` →
  `.claude\skills\`; path and slug sweep; launchers now `claude` under `pwsh`; collector
  stamps `agent: claude-code`; approval-sync and collector permission guidance rewritten
  for `~\.claude\settings.json`; the extraction run is a background Agent;
  `opencode.jsonc` removed; `Tools\scripts\deploy-user.ps1` added; `verify-skills.ps1`
  retargeted and a PS7-only ternary fixed.
- Installed PowerShell 7.7.0 (winget) on the user's choice — the converter and harness
  require .NET Core APIs. `test-convert-to-brain.ps1` ALL PASSED.
- Board: new `board-manager` skill and `Docs\board.md` (`T-###` keys, lifecycle policy
  carried over); `jira-kanban-manager`, `jira-cli-adapter`, `jira-updates`, and
  `kanban-summary.md` deleted; the converter mines `T-###`.
- Archived `Docs\ashleycode-integration.md` and the AshleyCode profile ledger to
  `Docs\history\`; fresh `Docs\profile-change-log.md`; README rewritten.
- Deployed the user level: 26 skills to `~\.claude\skills\`, roster and rules to
  `~\.agents\`, `~\.claude\CLAUDE.md` importing the rules. `verify-skills.ps1` GREEN.
- Docs (commit `683a7a4`): design doc current-state sections rewritten with supersession
  notes and new decision D27; guide updated (board subsection, approval sync); ideas doc
  — I-011 Dropped, I-019 migration note, bucket renamed.

## Decisions

- Wipe the brain rather than migrate it — all content originated in the prior
  environment; the new self workspace should materialize from the first post-migration
  report (user).
- `Docs\` CS history is the only history kept; the activity log is truncated once
  logging, capture, and extraction are proven (user).
- Install PowerShell 7 rather than port the scripts to 5.1 (user).
- Local markdown board replaces Jira (user).
- Deploy homes: Claude Code native where one exists (`~\.claude\skills\`), `~\.agents\`
  for personas and rules (agent, recorded in D27).

## Board items

None — the board was created empty this session.

## Follow-ups

- Merge and push `migrate-isolated-env` (user's word owed).
- The user applies the `additionalDirectories` grant to `~\.claude\settings.json`.
- Run the acceptance cycle: next startup ingests this report, fires the first extraction
  run, and the `mikes-virtual-agent` workspace note should appear in `brain\`; then
  truncate the pre-migration activity log.

## Open questions

- Which docs/SDLC skill pair is canonical — `basic-*` or `portable-*`.
- Confirm the agent's I-011 drop and I-019 migration note.
