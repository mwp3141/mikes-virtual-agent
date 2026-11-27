---
tags:
  - session-record
project: mpennell-virtual-agent
session: cs012-dot-name-fix minion window (I-016 developer minion)
captured: 2026-11-23T18:08:10.176Z
agent: opencode
source: inbox/internal/processed/internal-20261123T180810Z-mpennell-virtual-agent-cs012-dot-name-fix.md
workspace: "[[mpennell-virtual-agent]]"
---


# Session summary — cs012: the dot-name fix (I-016), implemented and closed

## Request

The master spawned this session as the I-016 developer minion (user direction recorded master-side at 17:54:19Z: "please connect the orphan repo in the brain to the correct workspace"): read idea I-016 in `Docs\virtual-agent-ideas.md` (the idea record the source of truth, its open questions the grill agenda), create the CS as cs012 (cs001–cs011 spent and deleted at close per D11), grill it to Final with the user in this window, generate the implementation plan per `writing-plans`, then implement, staging with explicit paths; the close-out report arrives for ingestion.

## Work performed

- **Bootstrap and context:** `virtual-minion-bootstrap` loaded; `generic-developer` persona assumed from the roster definition (Development category); working repo verified (main, ahead 17, dirty with expected runtime collateral). Read I-016; read the live state it names and confirmed both problem faces in the vault: `brain\.platform.md` (the hidden dot-file workspace note, kind repo, path and repo link correct), `brain\platform.md` (the phantom — kind folder, no path, derived from the analyst's dot-dropped artifact slug), `brain\repo-.platform.md` (the unified repo note on the hidden side), and the split links (one session record on `[[.platform]]`, the record + artifact on `[[platform]]`, each workspace note carrying a partial count of 1).
- **The CS:** created `Docs\cs012-dot-name-fix.md` in Draft (the five idea questions plus two surfaced in analysis: the authored-once bend for artifact frontmatter, and the branch name); marked I-016 In progress.
- **The grill:** all seven open questions resolved with the user in this window, one at a time with recommendations — (1) strip the leading dot as one rule at the converter's parse boundary (exact-then-dotted probe; distinct-folders collision merges under the normalized name, accepted recorded limitation); (2) `repo-platform.md` — the filename follows the normalized workspace name, the `remote:` property keeps the true URL; (3) a converter migration mode, generic/re-runnable/idempotent/DryRun-supported, parse-time normalization the no-regeneration guarantee; (4) converter + store contract mandatory, one collector pointer line, analyst persona untouched; (5) no bridge rule; (6) the migration may rewrite mechanism-derived frontmatter property lines only on analysis reports (bodies untouched); (7) branch `dot-name-fix`, direct-to-main. CS marked Final.
- **The plan:** `Docs\cs012-dot-name-fix-plan.md` per `writing-plans` (bite-sized TDD tasks, exact paths, commit points, explicit-path staging per CS D6), then executed in this session.
- **Implementation (TDD, all commits explicit-path staged):**
  - `bde4dc3` — the normalization rule: `Get-NormalizedName` at the parse boundary (explicit `project:` values mutated to normalized at parse; slug derivation normalized in both routing loops); the dot-restored fallback probe; harness coverage (new fixtures: explicit dot project, dot slug kind-less, collision probe order; three existing counts updated 4→7 session fixtures).
  - `5df6469` — the `-MigrateDotNames` mode: the dot-family scan (dot-named workspace notes, `repo-.<name>.md`, dot-valued `workspace:` links), the frontmatter-only relink (`Repair-FrontmatterProperty` — property lines only, bodies untouched by construction), repo-note rename-or-merge with curated-line carry, dot-note retirement, then the normal pipeline; DryRun reports; harness coverage with a seeded split-state fixture vault mirroring the live shape (DryRun writes-nothing → real run → idempotent re-run).
  - `8745182` — the store-contract clauses (workspace/repo naming normalization, property-mapping normalization, the migration-mode bullet in the execution contract) in `.agents\skills\second-brain\SKILL.md` (repo-local canonical — the skill has no home deploy; verified) and the collector pointer line in `Tools\user\skills\virtual-session-collector\SKILL.md`, byte-copied to the home deploy, SHA256 hash-verified, gate GREEN.
  - `8c2b9dc` — the live vault migration: DryRun reviewed (relink 1 record; repo note rename; retire `.platform.md` — exactly the predicted shape), the real run, then a regression run (0 written / all skipped, nothing regenerated); the end state verified: `platform.md` kind repo with the real dotted path, `repo: "[[repo-platform]]"`, sessions 2, launch history 17:23:02.899Z→17:34:56.604Z, both records in Recent sessions; `repo-platform.md` with the true remote; `.platform.md` and `repo-.platform.md` gone (git recorded the rename at 96% similarity); the `.platform`-side session record relinked (`workspace: "[[platform]]"`, `project: platform`, body untouched); the analysis artifact untouched (it already pointed at the normalized side).
  - `6630865` — docs at merge: design doc D21 (the normalization rule) and D22 (the migration mode, with the first-live-use receipt) rows; README history entry.
  - `983b147` + `0aa7551` — the close: I-016 moved to Done with the delivery callout; the CS and plan deleted per D11.
- **Verification:** the fixture harness ALL PASSED at every green checkpoint and at close (63 assertions after this CS's additions); the user's Obsidian receipt (the workspace note visible in the graph, joined to its repo note and both session records) is the standing validation receipt at the next vault open.

## Decisions

- All seven CS open questions resolved with the user (listed above) — the CS is the decision record; the grill's recommendations were all accepted as proposed.
- **Deviation 1 (disclosed):** the CS and plan were never committed mid-flight — discovered at close when `git rm` failed on untracked paths. Committed first (`983b147`) so the D11 disposition ("text in git history") holds, then deleted (`0aa7551`). The plan's Task 6 assumed they were already tracked; the fix preserves the intent exactly.
- **Deviation 2 (fixture faithfulness):** the migration harness fixture seeds a full source corpus (the A/B posts alongside the new post), mirroring the live inbox where every converted record's source post still exists — the plan's sketch under-specified this; without it the Recent-sessions and history-line derivations would not mirror live behavior.
- **Deviation 3 (arithmetic):** the plan said "6 session fixtures"; the true count is 7 (the collision fixture was miscounted) — corrected in the harness before the first green.
- The traceability line was written to `logs\activity-log.md` (top of the 2026-11-23 section) and rides **uncommitted** with the master's admin collateral per the cs006/cs011 precedent.

## Jira items

None touched or created — framework-internal idea-stage work (the cs001–cs012 posture; no board task).

## Follow-ups

- The two new `.platform`-family posts that landed in `inbox\internal\` mid-session (17:55:09Z artifact `analysis-20261123T175509Z-platform-baseline.md`, 17:56:56Z session `internal-20261123T175656Z-platform-baseline-r2.md`) are unconverted backlog — the next extraction run converts them; with normalization live they derive to the normalized `platform` side regardless of which slug they carry, so no further split is possible.
- The user's Obsidian receipt at the next vault open (the standing validation item).
- main is now ahead of origin by ~24 — the push remains the user's standing procedure.

## Open questions

None — the CS closed with all seven resolved; no new ones surfaced.
