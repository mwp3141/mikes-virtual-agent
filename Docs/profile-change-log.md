# User-level configuration changes ledger

An append-only record of changes to the user-level Claude Code configuration and the
framework's deployed homes - state that lives outside this repository and outside git
(`virtual-administrator` §4; user policy, 2026-11-16). The AshleyCode-era ledger is
archived at [history/profile-change-log-ashleycode.md](history/profile-change-log-ashleycode.md).

Rules:

- Append at the moment a change is made - deletions, edits, and additions alike. Newest
  entries first, one dated row each: what, where, why.
- The activity log (`logs\activity-log.md`) stays the session narrative; this ledger is
  the surviving delta list. Changes reported in ingested inbox items get a row here at
  ingestion.
- The `Last verified` line under each section states when the section was last checked
  against the live tree.

## ~\.claude\ (settings.json, CLAUDE.md, skills\)

Last verified: 2026-11-27 (`verify-skills.ps1` GREEN)

| Date | What | Where | Why |
|---|---|---|---|
| 2026-11-27 | Replaced the 26 deployed framework skill folders with per-skill directory junctions to `~\.agents\skills\<skill>\` (legacy copies removed by the deploy); `grill-me`, `synced` untouched; `verify-skills.ps1` GREEN | `~\.claude\skills\` | cs018 D1-D2: deployed skills move to `~\.agents\`; the junctions keep Claude Code discovery |
| 2026-11-27 | Redeployed `repo-analysis` (§2 "The artifact": optional `Follow-ups` subsection), SHA256-verified; `verify-skills.ps1` GREEN | `~\.claude\skills\repo-analysis\` | cs017 D4 - target-repo follow-ups captured in the analysis report |
| 2026-11-27 | Redeployed `virtual-session-tools` (§3 launch-command example now `claude.exe`); full deploy re-run, other skills byte-identical | `~\.claude\skills\virtual-session-tools\` | Launch lines call `claude.exe` directly - pwsh 7 minion windows carry no profile (user direction: fix the minion command) |
| 2026-11-27 | **Pending - the user applies it:** add `permissions.additionalDirectories` for this repo's `inbox\` and `logs\`, and `~\.agents\` (the agent's write was denied as a permission self-grant) | `~\.claude\settings.json` | Collector posts and activity-log reads from other projects; minions read the deployed roster (`virtual-session-collector` §4) |
| 2026-11-27 | Created, importing the three framework rules | `~\.claude\CLAUDE.md` | Replaces opencode's `instructions` glob: always-apply rules in every session |
| 2026-11-27 | Deployed the 26 canonical framework skills (first deployment) | `~\.claude\skills\` | Environment migration: Claude Code's user skill home replaces `~\.agents\skills\`; existing `basic-docs`, `basic-sdlc`, `grill-me`, `synced` untouched |

## ~\.agents\ (agents\, rules\, skills\)

Last verified: 2026-11-27 (`verify-skills.ps1` GREEN)

| Date | What | Where | Why |
|---|---|---|---|
| 2026-11-27 | Deployed the 26 canonical framework skills to the new skill home; redeployed `generic-developer` (Standards consultation removed) and `portable-sdlc`, `virtual-minion-bootstrap`, `virtual-session-collector` (deployment-path lines) | `~\.agents\skills\`, `~\.agents\agents\` | cs018 D1, D4 |
| 2026-11-27 | Deployed the agent roster (3 personas, registry, README) and the rules (3 rules, README) - first deployment | `~\.agents\agents\`, `~\.agents\rules\` | Environment migration: framework-only assets with no Claude Code native slot |
