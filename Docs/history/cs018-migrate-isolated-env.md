# cs018 — Framework layout cleanup

> **Status:** Closed 2026-11-27 (acceptance: the user's close direction) — branch `migrate-isolated-env`

**Addresses:** [I-024](../virtual-agent-ideas.md#i-024--framework-layout-cleanup-skills-to-agents-ashley-standards-retired-obsidian-ui-state-untracked)

**Sources:** I-024 (three consolidated bucket items, 2026-11-27). No board task.

**Plan:** [cs018-migrate-isolated-env-plan.md](cs018-migrate-isolated-env-plan.md)

## Overview

Layout items left in the 2026-11-27 open bucket. They move or remove files
rather than change how a skill behaves.

- **In scope:**
  - Deployed framework skills move out of `~\.claude\skills\` into
    `~\.agents\skills\`, next to the deployed agents and rules.
  - The `ashley-standards` consultation contract is removed.
  - The stray root `.obsidian\` is ignored.
- **Out of scope:**
  - Repo-local skills (`.claude\skills\`) stay where they are.
  - User-personal skills in `~\.claude\skills\` (`grill-me`, `synced`) are
    not deployed by the framework, so they are untouched.
  - The dual-runtime idea stays separate (not captured).
  - Historical records (`Docs\history\`, `brain\`, `inbox\`, `logs\`,
    `temp\`, earlier idea text) that mention ashley-standards stay as written.
- **Dropped:** "Untrack Obsidian UI state" (`brain\.obsidian\`, D14). The user
  ruled on 2026-11-27 that it was the agent's own idea and conflicts with the
  `second-brain` `.obsidian\` contract, so it is dropped. Only the root
  `.obsidian\` ignore survives.
- **Dependencies:** none outstanding.

## Design changes

| # | Decision | Rationale | Status |
|---|---|---|---|
| D1 | **Deployed skills live in `~\.agents\skills\<skill>\`**. `deploy-user.ps1` byte-copies each canonical `Tools\user\skills\<skill>\` there. `~\.claude\skills\<skill>` becomes a **directory junction** to that folder, one per canonical skill, so Claude Code still discovers the skills. | User requirement (2026-11-27): the deployed skills sit with the agents and rules. Claude Code is not known to load from `.agents\skills\` directly. Per-skill junctions (not a whole-folder junction) leave the user-personal skills in `~\.claude\skills\` untouched. Junctions need no admin rights. | Decided |
| D2 | **Deploy replaces legacy folders.** On deploy, a real folder at `~\.claude\skills\<skill>` (from the old copy-deploy) is removed and replaced by the junction. An existing junction is deleted as a link only (`[IO.Directory]::Delete(path, $false)`), never recursively, so its target survives. | Makes the migration a single re-runnable deploy. Removing a junction recursively would delete the target's contents. | Decided |
| D3 | **`verify-skills.ps1` follows.** The home root becomes `~\.agents\skills\`. A new check confirms each canonical skill's `~\.claude\skills\<skill>` is a junction resolving to its `~\.agents\skills\<skill>`. The reference gate's known-skill set includes both roots. | The verification gate tracks the deployed shape. A missing or wrong junction means Claude Code would not load the skill, so it is a finding. | Decided |
| D4 | **The ashley-standards consultation is removed** from `generic-developer.md`, with no replacement section. | User ruling (2026-11-27): the server will never be reachable again, and the section only wastes tokens. | Decided |
| D5 | **Root `.obsidian\` is ignored** with `/.obsidian/` in the root `.gitignore`. The folder stays on disk. | It is untracked UI state from opening the repo root as a vault (user choice). | Decided |
| D6 | **Order:** D4, then D1–D3 (scripts, then deploy and verify), then D5, then the docs. | The ashley edit is canonical, so the deploy carries it. | Decided |

## Implementation

- [x] `Tools\user\agents\generic-developer.md` — delete the "Standards consultation" section.
- [x] `Tools\scripts\deploy-user.ps1` — `SkillsHome` becomes `~\.agents\skills`. Add `LinkHome` (`~\.claude\skills`) and per-skill junction creation (D1, D2). Update the header comment.
- [x] `Tools\scripts\verify-skills.ps1` — `HomeSkillsRoot` becomes `~\.agents\skills`. Add the junction check and both roots in the known-skill set (D3).
- [x] Run the deploy (DryRun first), then verify: GREEN.
- [x] `.gitignore` — add `/.obsidian/`.
- [x] Path references to the deployment home: `Tools\README.md`, `README.md`, `Docs\virtual-agent-guide.md`, `portable-sdlc` §maintenance, `virtual-minion-bootstrap` §6, `virtual-session-collector` maintenance, `virtual-administrator` (repo-local). The canonical edits are redeployed afterwards.
- [x] **Docs (at merge):** `Docs\virtual-agent-design.md` — add D28 (deployed-skill home and junctions; ashley-standards retired), and update the deployment lines (≈23, ≈169) and the D13 annotation. `Docs\virtual-agent-ideas.md` — mark I-024 Done (the Obsidian item dropped).

## Validation

- [x] `deploy-user.ps1 -DryRun` lists `~\.agents\skills\` targets and junction actions.
- [x] After the deploy, `~\.agents\skills\` holds the 26 canonicals. Each `~\.claude\skills\<canonical>` is a junction to it. `grill-me` and `synced` are untouched.
- [x] `verify-skills.ps1` → GREEN. Negative check: removing one junction yields a finding, and restoring it returns GREEN.
- [x] A second deploy run is idempotent (junctions recreated, targets intact).
- [x] `git status` no longer lists `.obsidian/`.
- [x] No live `ashley-standards` reference remains outside the historical records.

## Acceptance

User-side: the next new Claude Code session lists the framework skills
(e.g. `portable-sdlc`, `virtual-minion-bootstrap`) as available, which shows
Claude Code follows the junctions. The receipt is the user's confirmation;
it closes stage 6. Until then the CS holds at Implementing. Rollback is one
command: run the previous `deploy-user.ps1` with `-SkillsHome ~\.claude\skills`
after removing the junctions.

## Open questions

1. ~~Skills move mechanism and scope~~ — resolved: D1–D3 (user, 2026-11-27).
2. ~~Dual-runtime idea~~ — resolved: kept separate; not part of this CS.
3. ~~ashley-standards~~ — resolved: removed (D4).
4. ~~Obsidian state~~ — resolved: the `brain\.obsidian\` item is dropped; root ignored (D5).
5. ~~Order~~ — resolved: D6.
