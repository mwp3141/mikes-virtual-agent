# cs008 — first-sweep

> **Status:** Closed 2026-11-21 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `first-sweep` (grilled to Final in-session 2026-11-21; 12 decisions, all 10 open questions resolved)

**Plan:** [cs008-first-sweep-plan.md](cs008-first-sweep-plan.md) — spawned at Final; the execution record.

## Addresses

- **I-013** — the first bucket sweep: second-brain link fix, transition path, static agent registry, generic-analyst, CRLF drift. All five open-bucket items consolidated into one idea by the sweep (user direction, 2026-11-21); this CS is the batch the sweep applies.

## Overview

The first bucket sweep consolidated five small framework changes into one idea; per the sweep posture they apply as one batched pass — one branch, one commit series, one gate run. Four of the five are skill/framework-content edits; one is a defect fix in the second-brain converter.

**In scope:**

1. The second-brain workspace→repo link defect in `Tools\scripts\convert-to-brain.ps1` (the update-path serializer).
2. The observed Jira transition path recorded in `jira-kanban-manager` §4 (repo-local skill).
3. The static agent registry replacing filesystem roster discovery, with gate coverage.
4. The `generic-analyst` roster persona (renamed from generic-researcher, user direction 2026-11-21) and its spawn routing.
5. CRLF-only canonical↔home drift cleanup across the deployed skill set.

**Out of scope:** the design thread's remaining components — the table-template language in portable-docs, named dashboard templates and their extraction from bootstrap §3, the lifecycle base discipline, and session-profiles as a mechanism. They stay with the design thread (the session record at `brain\internal-20261120T214130Z-mpennell-virtual-agent-user-guide-and-polymorphic-agent-design.md`) until captured as a full idea on the user's word. The registry and the analyst persona are the two components of that recommendation the user pulled forward into this sweep; where they need forward-declared surfaces (a profile selection column), this CS declares the columns but builds no mechanism behind them.

**Dependencies:** none external. The gate (`Tools\scripts\verify-skills.ps1`) and both deploy disciplines (skills: canonical `Tools\user\skills\` → home `~\.agents\skills\`; agents: `Tools\user\agents\` → `~\.agents\agents\`, the D13 discipline) are ✅ in place.

## Design changes

### 1. Second-brain link fix — the update-path serializer

**Defect (verified this session):** `Update-WorkspaceComputed` stores the workspace note's `repo:` frontmatter value unquoted (`$props["repo"] = "[[repo-$($Ws.Name)]]"`) and the emit loop serializes every prop as `${key}: $($props[$key])`. The file therefore carries `repo: [[repo-x]]`, which YAML parses as a nested flow sequence (PyYAML probe: `{"repo": [["repo-gtm-customs-efiling"]]}`) — Obsidian never sees a link: no graph edge, no properties-pane link. The create path (`New-WorkspaceNote`) and the session records' `workspace:` property emit quoted and render correctly, which is why session→workspace edges render while workspace→repo edges do not. Git archaeology (from the master session's diagnosis, recorded in the activity log 2026-11-21): the quotes landed with the cs007 vault repair (`d51ff65`) and were stripped by the first post-repair update (`8dfdb11`, the D19 rewrite).

**Fix direction (decided in the idea):** quote link-valued strings in the update-path serializer. The design choice was minimal vs. generic; **resolved (D2): generic** — normalize at serialization time inside `Update-WorkspaceComputed`'s emit loop: strip a surrounding double-quote pair from the stored value if present (values read back by `Split-Frontmatter` keep literal quotes), then wrap in quotes when the value is wikilink-shaped (`[[...]]`). This is idempotent against both create-path round-trips and update-path writes, and covers any future link-valued frontmatter property, not just `repo`.

**Second serializer defect found by the harness (same fix surface, folded into D2):** `Split-Frontmatter`'s body capture includes the blank line(s) after the closing fence, while the update path's emit adds its own blank separator — so every update pass appended one more blank line after the frontmatter (the extraction-run close-out's "extra blank line" observation was the first iteration; unbounded growth). The update path now strips leading blank lines from the parsed body before processing, which both stops the growth and brings the update output to the same one-blank shape the create path emits. The three remoted notes currently carry two blanks; the master's next extraction run rewrites them to one (whitespace-only, zero content change) in the same pass that applies the quote repair.

**Repair of the existing vault:** the three remoted workspace notes carry the defect today; the next workspace-note rewrite (any extraction run after the fix) repairs them — no manual vault surgery. The create path is untouched.

### 2. The Jira transition path in jira-kanban-manager §4

Record the observed transition path in §4, alongside the observed-workflow-states paragraph (2026-11-18): from **Blocked**, the offered transition is `blocker fixed`, which lands the issue in **Up Next**; from **Up Next**, the offered transition is **Launch**, which lands it **In Progress**; there is **no direct In Progress hop** from Blocked or Up Next. This complements the existing observation (Backlog's offered transitions) so the skill's state knowledge covers both entry and exit paths of the working states.

*Correction to the idea record:* `jira-kanban-manager` is a **repo-local** skill (`.agents\skills\jira-kanban-manager\`, no home deployment — verified this session). The idea's "deployed hash-verified" phrase does not apply; the work is a canonical (repo-local) edit plus the gate run.

### 3. The static agent registry

**Problem:** roster discovery is filesystem scanning in two places — `virtual-agent-bootstrap` §5 step 2 ("Read the roster from `Tools\user\agents\`") on the master side, and `virtual-minion-bootstrap` §3's fallback menu ("Read the agent definitions in `~\.agents\agents\`") on the minion side. The design-thread recommendation: a static, declared surface — no dynamic filesystem discovery, no tokens spent scanning.

**Recommendation (from the design thread, shape open):** one declared registry file carrying, per agent: existence, category, exclusions, and the dashboard/profile selection. Both menus read the registry instead of scanning; the master persona's never-offered rule becomes a recorded exclusion on its row rather than prose in two skills; a new agent is a row plus its definition file. The gate learns the surface: pairwise-check every registry row against the actual agent file (existence, frontmatter name and category match) and flag any agent file with no row — so the registry cannot silently drift from the folder.

**Placement (open):** the natural home is `Tools\user\agents\registry.md` (canonical) deployed to `~\.agents\agents\` under the same D13 hash-verified discipline as the agent definitions — the master menu reads the canonical copy, minion sessions read the deployment, exactly as the agent files themselves work today.

### 4. The generic-analyst persona

The new minion type: the **out-of-band discussion/analysis agent** — nothing changed, minimal input context, context builds from the discussion. Named `generic-analyst` (renamed from generic-researcher, user direction 2026-11-21; matches the generic-developer family pattern).

- **Roster agent:** `Tools\user\agents\generic-analyst.md` (canonical) deployed hash-verified to `~\.agents\agents\`. Persona per the design-thread doctrine — identity and boundaries only, no behavioral concerns: the out-of-band discussion/analysis agent; makes no changes (declared `edit: deny`); context builds from the discussion rather than a prepared brief; delivers findings back through the session-collector pattern.
- **Spawn routing:** the registry row makes it selectable in both menus automatically; the row's description carries the "when to spawn this" signal (out-of-band discussion/analysis).

### 5. CRLF-only canonical↔home drift cleanup

**Verified this session (audit reproduced):** seven canonical files are normalized-equal but raw-hash-divergent from their home copies — canonical is LF (enforced by `.gitattributes` `* text=auto eol=lf`), the home copies are CRLF:

1. `enterprise-architect\SKILL.md`
2. `subagent-driven-development\implementer-prompt.md`
3. `subagent-driven-development\spec-reviewer-prompt.md`
4. `virtual-minion-bootstrap\SKILL.md`
5. `writing-skills\SKILL.md`
6. `writing-skills\testing-skills-with-subagents.md`
7. `writing-skills\references\cso\README.md`

*Delta from the idea record:* the idea lists five files; the live audit found seven (the two `subagent-driven-development` prompt files drifted since the idea was written). Same defect class, same fix.

**Fix:** rewrite the home copies from canonical bytes (LF), so raw hashes match; the gate run confirms GREEN (it is content-normalized by design — cs004 D12 — so it never failed on this drift; the raw-hash match is the cleanup's own acceptance). Deployment mechanics note: the drift's root cause is deploy steps that rewrite files (CRLF on Windows) instead of byte-copying them; a prevention line in the deployment discipline keeps it from recurring (open question).

### Decisions

| # | Decision | Choice | Why | Status |
|---|---|---|---|---|
| D1 | Batch shape | All five items in one CS, one branch, item-scoped commits | The sweep posture; items are small and independent | Decided 2026-11-21 |
| D2 | Link-fix shape | Generic emit-side quote guard in `Update-WorkspaceComputed`, plus leading-blank-line normalization of the parsed body (a second serializer defect the harness surfaced — unbounded blank-line growth per pass) | Idempotent round-trip; covers future link props; output shape matches the create path | Decided 2026-11-21 |
| D3 | Vault verification posture | Harness-only verification, **amended at user direction 2026-11-21: the live converter run executed in this session** — the three remoted notes repaired, one backlog session record converted, vault left dirty for the master's D14 commit | The user checked the graph before the master's next scheduled run; the repair could not wait | Decided 2026-11-21 (amended) |
| D4 | Transition-path placement | §4, adjacent to the observed-workflow-states paragraph | Where the workflow knowledge lives | **Open** |
| D5 | Registry placement | `Tools\user\agents\registry.md` + home deploy | Roster data lives with the roster; D13 discipline already covers the folder | Decided 2026-11-21 |
| D6 | Registry shape | Markdown table: Agent, Category, Profile, Exclusions, Description — descriptions live in the registry; menus present from it without reading agent files | New agent = a row; the menu never scans the folder | Decided 2026-11-21 |
| D7 | Gate extension | `verify-skills.ps1` pairwise-checks registry rows ↔ agent files (existence, frontmatter name + category) and flags agent files with no row | The gate learns the roster surface (the idea's "pairwise-checked by the gate"), concretized by D6 | Decided 2026-11-21 |
| D8 | Analyst category | `Analysis` | Not development; the menu groups by category | Decided 2026-11-21 |
| D9 | Analyst profile selection | Forward-declared: `research` for generic-analyst, `work` for generic-developer, `master` for virtual-agent — dormant names until session-profiles exist | Declares the design-thread shape without building the mechanism | Decided 2026-11-21 |
| D10 | CRLF scope | Seven files (the live audit reproduced this session), not the idea's five | The audit is the truth; same defect class | Decided 2026-11-21 |
| D11 | CRLF prevention | Byte-copy deploy rule added to the deployment discipline (`writing-skills`, the agents README) | Kills the root cause, not the symptom | Decided 2026-11-21 |
| D12 | Commit discipline | Explicit-path staging only; item-scoped commits; no vault commits; the ideas doc commits with the CS-creation commit (its pending content is the addressed I-013 record); the activity log and remaining master collateral ride uncommitted | Spawn direction; D14; the CS and its idea record land together | Decided 2026-11-21 |

## Implementation

- [x] **1. Link fix:** `Tools\scripts\convert-to-brain.ps1` — `Update-WorkspaceComputed` emit loop gains the link-value quote guard; leading blank lines normalized (the harness-surfaced second defect). *Receipt: `adfa954`.*
- [x] **2. Transition path:** `.agents\skills\jira-kanban-manager\SKILL.md` §4 gains the observed Blocked/Up Next exit path. *Receipt: `10db289`.*
- [x] **3. Registry:** `Tools\user\agents\registry.md` created (3 rows, exclusions + forward-declared profiles); `virtual-agent-bootstrap` §5 steps 2–3 and `virtual-minion-bootstrap` §3 rewritten to read it; `Tools\scripts\verify-skills.ps1` gains the roster pairwise check; registry, analyst, and minion bootstrap deployed hash-verified. *Receipt: `ee7f671`.*
- [x] **4. Analyst:** `Tools\user\agents\generic-analyst.md` created and deployed hash-verified; registry row added. *Receipt: `ee7f671`.*
- [x] **5. CRLF cleanup:** the seven home copies rewritten from canonical bytes; raw-hash audit re-run clean (0 divergent pairs); gate run GREEN. *Receipt: `67a4f0b`.*
- [x] **Gate:** `Tools\scripts\verify-skills.ps1` — Result: GREEN after all edits (final run, roster check live).

### Docs (at merge)

- [x] `Tools\user\agents\README.md` — the deployment section names the byte-copy rule; the roster status gains generic-analyst and the registry; the roster-identity bullet names the registry as the menu surface. *(Done in `67a4f0b`, ahead of merge.)*
- [ ] `Docs\virtual-agent-guide.md` — the minions/spawn-flow section reflects the registry. *(Master's uncommitted file — verify at merge; its pending edits already touch spawn-flow text.)*
- [x] `.agents\skills\jira-kanban-manager\SKILL.md` — carries the transition path as part of item 2 itself (current-state skill content, not a merge-time edit).
- [x] Second-brain contract description wherever it describes the update path — the quote guard is converter behavior, contract text unchanged (verified: the `second-brain` skill's contract describes outcomes and shapes, not the serializer's emit loop; no text change needed).

## Migration scripts

None — no one-time data transforms. (The vault repair rides the standing extraction run; the CRLF cleanup is deploy mechanics, documented in the plan.)

## Manual procedures

- [ ] The user confirms the workspace→repo edges render in their Obsidian graph (the link fix's user-side acceptance). *The live repair ran 2026-11-21 at user direction — all three remoted notes now carry quoted `repo:` wikilinks, PyYAML-verified as strings; the vault diff (4 workspace notes, 3 repo notes, index, 1 new session record) rides uncommitted for the master's D14 commit.*

## Validation

- [x] Link fix: harness run — a workspace note with a remoted repo processed through `Update-WorkspaceComputed` emits `repo: "[[repo-x]]"` (quoted); idempotency check — a second pass over the output changes nothing. *`build\migrations\cs008\verify-link-fix.ps1`: HARNESS PASS (exit 0).*
- [x] YAML probe: the emitted line parses as a string (PyYAML: `type(repo) == str`). *HARNESS PASS includes it.*
- [x] Registry gate: bogus-row test (`REGISTRY row without agent file` finding, exit 1) and category-mismatch test (`CATEGORY mismatch: generic-analyst`, exit 1); restored, GREEN.
- [x] Raw-hash audit: all canonical↔home file pairs raw-equal (0 divergent pairs).
- [x] Gate: `Tools\scripts\verify-skills.ps1` Result: GREEN.
- [x] Deploy: every changed canonical file hash-verified against its home copy (registry, analyst, minion bootstrap, the seven CRLF files).

## Open questions

1. ~~**Batch shape**~~ Resolved: one batched CS (D1).
2. ~~**Link-fix shape**~~ Resolved: generic emit-side quote guard (D2).
3. ~~**Vault verification posture**~~ Resolved: harness-only; live repair at the master's next extraction run (D3).
4. ~~**Registry placement**~~ Resolved: `Tools\user\agents\registry.md`, home-deployed under D13 (D5).
5. ~~**Registry shape**~~ Resolved: full table with description in the registry; menus present from it alone (D6); the gate checks name+category pairing (D7).
6. ~~**Analyst category**~~ Resolved: `Analysis` (D8).
7. ~~**Analyst profile selection**~~ Resolved: forward-declared selections — research/work/master per row, dormant until session-profiles exist (D9).
8. ~~**CRLF scope**~~ Resolved: the live audit's seven files (D10).
9. ~~**CRLF prevention**~~ Resolved: the byte-copy deploy rule rides this CS (D11).
10. ~~**Ideas-doc commit**~~ Resolved: the ideas doc rides the CS-creation commit; the rest of the master's collateral stays uncommitted (D12).
