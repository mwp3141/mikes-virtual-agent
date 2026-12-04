# virtual-agent design

Current-state technical design for the virtual agent framework.

## Overview

The virtual agent is a single dedicated Claude Code session — plus the family
of session-variant skills it runs and spawns — that serves as the user's
primary interaction point for work management. It owns the local markdown
board (`Docs\board.md`), ingests session summaries through an inbox,
maintains the activity log, feeds the second brain, and spawns minion
sessions from a framework-owned agent roster for work in project
repositories. Everything is authored as skills; this repository holds their
canonical copies and the process documents. The framework runs in an
isolated environment since the 2026-11-27 migration from AshleyCode
(opencode) and Jira (D27).

## Scope

- **In scope:** the session lifecycle, admin workflows, board mechanics, and
  SDLC methodology skills; the `Tools\user\` collections that hold the
  framework's canonical copies (skills, agents, rules); their deployments to
  `~\.agents\` (skills junctioned into `~\.claude\skills\`, D28); this repository's process documents
  (README, guide, design, ideas, change specs).
- **Out of scope:** Claude Code's own configuration beyond the framework's
  deltas (`~\.claude\settings.json` and `~\.claude\CLAUDE.md` — changes the
  framework makes there are ledgered in `Docs\profile-change-log.md`);
  project repositories under development (worked through their own
  sessions); the user-personal `basic-docs` / `basic-sdlc` / `grill-me`
  skills in `~\.claude\skills\`, which predate the migration and are not
  framework-owned.

## Architecture / internals

### Session model

One virtual agent session at a time, enforced by
`.state\session-lock.json` (24-hour staleness default); a live lock is
refused with evidence (close-out received, transcript idle age), and a
takeover on the user's word posts a reconstructed close-out of the abandoned
session (cs017). The session runs only
in this repository and is launched with `claude.exe "Load the
virtual-agent-bootstrap skill"` (the `run-virtual-agent` profile function,
alias `myagent`; `pullagent`/`pushagent` wrap the workstation move). Minions launch with `claude.exe` from the repository they
work in, under `pwsh`: their own new window — one agent per window
(placement policy 2026-11-19). The extraction run is a minion too — a
`generic-developer` on this repo in its own window (corrected 2026-11-27;
the post-migration background-Agent form bypassed minion placement).

### Admin loop (virtual-administrator)

Standing maintenance alongside any user task:

- **Inbox ingestion** — `inbox\internal\` items posted `status: new` are
  captured to the activity log, associated with board tasks, flipped to
  `status: ingested`, and archived to `inbox\internal\processed\`.
- **Activity log** — `logs\activity-log.md`, append-only, newest first,
  rotated monthly to `logs\archive\`.
- **Board upkeep** — orchestration only; board mechanics belong to
  `board-manager` (`Docs\board.md` is the source of truth; `T-###` keys;
  lifecycle Up Next → In Progress → In Review → Done with Blocked as a side
  state; the agent promotes to In Review, Done is the user's assignment;
  dated notes replace board comments).
- **Attention list** — `Docs\attention-list.md`, derived from the board and
  session outcomes: what awaits the user's review, decision, or action.
- **Configuration ledger** — `Docs\profile-change-log.md`, the append-only
  record of changes to user-level configuration outside this repository
  (`~\.claude\`, `~\.agents\`).
- **Vault commits** — the master commits extraction-run changes to `brain\`
  at its admin passes (the run never commits — cs007 D14).
- **Open-work tracking** (cs020, D29) — every open numbered idea and CS in
  every owned repo is recorded in this repo, never read from the other
  repos' clones:
  - **The record:** the registry `Docs\virtual-agent-owned-repos.md` (one
    row per owned repo, plus the **Open work** table, one row per open
    `I-###` or `cs###`) and, for each open CS, a board task with `Source:`
    and `Stage:` lines.
  - **The update path:** minion close-outs carry a **Tracked work** section
    (`virtual-session-collector`); ingestion applies it to the board task
    and the Open work row, and stamps the repo's `Last confirmed`. The
    user's word is applied the same way. Stages only advance; a backward
    line is flagged, not applied.
  - **The drift check:** `Tools\scripts\survey-open-work.ps1` runs after
    ingestion on every admin pass. It reads a clone only after its guard
    passes (the path exists, `git fetch` succeeds, the tree is clean, the
    default branch is checked out, HEAD equals upstream), and reports a
    skipped row with the reason otherwise. It compares the clone's evidence
    to the record, and the Open work table to the board without any clone.
    It never writes; differences go to the user.
  - **Reporting:** the startup report and any "what's open" question copy
    the Open work table in full, never a count. Bucket lines and Candidates
    are bucket content and are never rows.

### Session flow

1. **Startup** — lock claimed, role stated, startup admin pass (ingest new
   inbox items, bring the board current), state reported.
2. **Work** — the user's request is the task; admin maintenance runs
   alongside under its own rules.
3. **Shutdown** — pending writes confirmed, the session submits its own
   report to `inbox\internal\` (ingested by the next session's admin pass),
   the lock is cleared, and what remains is reported. The `goodbye`
   keyword (case-insensitive contains-match) triggers the full shutdown
   without a clarifying question.

### The minion loop

The user asks the master to spawn a minion on a repository; the master selects
the agent from the static agent registry (`Tools\user\agents\registry.md`
canonical, `~\.agents\agents\registry.md` deployed — the roster's declared
surface; a two-layer menu, category → agent, with single-agent categories
collapsing to one selection; rows carry category, exclusions, and a
forward-declared profile selection, and the gate pairwise-checks every row
against the agent file beside it) and spawns the session
with the selection injected in the launch prompt.

1. Binding — `virtual-minion-bootstrap` binds the session to the repository,
   verifies the git context (repo root, branch, worktree state), and assumes
   the persona named in the launch prompt (frontmatter `model:` and
   `permission:` are declared intent, not runtime enforcement).
2. First task and routing per the six-stage SDLC methodology.
3. Guided work with ask-first behavior for externally visible changes.
4. Receipts for board and document writes.
5. Close-out — a session summary posted to this repo's `inbox\internal\` via
   `virtual-session-collector`, ingested by the next startup admin pass. When
   it posts is set by the session case (D31): a background run as its final
   act, a missioned minion at completion, at holds and at `goodbye`, an
   unmissioned one at `goodbye`.

### The six-stage SDLC methodology (portable-sdlc)

| # | Stage | Owning skill |
|---|---|---|
| 1 | Capture | the ideas doc |
| 2 | Design | the change spec (`brainstorming`, `multi-agent-brainstorming` for high stakes) |
| 3 | Plan | `writing-plans` — the plan spawns at CS Final on the user's accepted-to-proceed (the gate between Final and plan, D25) |
| 4 | Execute | `test-driven-development` + `subagent-driven-development` or `executing-plans` |
| 5 | Finish | `finishing-a-development-branch` |
| 6 | Close | the CS merge — fold decisions into current-state docs, mark the idea Done, move the CS and plan to `Docs\history\` with the traceability line in the activity log (cs016 D5, amending cs006 D11) |

The CS is the design, coordination, and closure record; the plan (spawned at
CS Final on the user's accepted-to-proceed — the gate between Final and plan,
D25) is the executable record. Ideas move through the five-value lifecycle
(Open / In progress / Done / Implemented / Dropped — D25), and the CS's
**Sources:** section declares its intake linkage (N:1 and 0:1, CS-side).
External asks become standalone change
requests (`cr###x-<branch>.md`). Actionable work from ideas is seeded to the
board as tasks that reference the idea or its CS.

## Decisions and rationale

| Decision | Choice | Why |
|---|---|---|
| D1 — Unified methodology | One process for every owned repo, six stages, one owning skill per stage; owned repos convert process-forward, grandfathered CSs stay readable as history, unowned repos are read-only inputs for CR verification. | Best practice per stage with a named owner; no per-repo precedence. |
| D2 — Isolation | The CS branch is the isolation and correlation unit; the plan and execution inherit it. Each CS branch runs in its own git worktree (`<repo>\.worktrees\<branch>`), and the main checkout stays on `main` (D30). | One isolation doctrine; preserves the branch-name correlation key. **[Amended by D30 (cs021): worktrees were optional mechanics; they are now standing per CS.]** |
| D3 — Finish and close are two steps | `finishing-a-development-branch` runs verification and merge options (stage 5); the CS merge performs closure — doc folding, idea completion, archive (stage 6) — run by the CS minion or a completion minion in the CS worktree, ending with `finishing-a-development-branch`'s `--no-ff` merge from the main checkout and the worktree and branch cleanup (D30). | Both rituals are real and ordered; neither replaces the other. |
| D4 — Implementation review | Two-stage review: spec compliance against the CS requirements (and plan task) first, then code quality. | The strongest quality mechanism in the profile set; CS + plan give it an exact spec to check against. |
| D5 — Decision records | Decisions live in CS design sections and, at merge, in design/architecture decision tables; the ADR skill is not used in converted repos. | One decision-record home per repo class. |
| D6 — Documentation tooling | Current-state docs are maintained incrementally through CS merges; wholesale generation (docs-architect) is out of process in converted repos. | Preserves sweep-don't-patch and doc-accuracy doctrine. |
| D7 — Changelog | CSs and their plans are the history; changelog files are not maintained in converted repos. | Resolves the direct conflict with the history doctrine. |
| D8 — First-pass boundary | cs001 changed repository resources only; user-level basic skills and managed-profile resources waited for the opencode-configuration inventory — satisfied 2026-11-18 by the preserved profile archive (I-002 superseded; cs003 then moved the framework's live dependencies out of the profile). | Unversioned resources must be inventoried before they are edited; repo changes are git-reversible. |
| D9 — Methodology home | The methodology is a skill pair (cs005): canonical `Tools\user\skills\portable-sdlc\SKILL.md` (the six-stage process) with the document standard `Tools\user\skills\portable-docs\SKILL.md`, both deployed to `~\.agents\skills\`. The interim `Docs\virtual-agent-sdlc.md` was retired. | A skill triggers in every owned repo without a machine-specific path; in-repo and versioned. **[Deployed to `~\.claude\skills\` since D27.]** |
| D10 — Formal design review | `multi-agent-brainstorming` is stage two's formal-review option for high-stakes or cross-repo designs; grill-me remains normal CS iteration. | Keeps normal iteration light. |
| D11 — What lives where | Ideas are improvements to the product that owns the repo; actionable work is seeded to the EA Kanban referencing the idea or CS. Product docs in `Docs\`; derived operational state (`kanban-summary.md`) regenerated, never hand-edited; transport/audit/runtime in `inbox\`, `logs\`, `.state\`. | Stops the lowest-friction write location from absorbing work items; keeps design with the product and execution on the board. **[Amended by D27: the EA Kanban is now the local board `Docs\board.md` (source of truth, not derived); `kanban-summary.md` retired.]** |
| D12 — Minion sessions | One universal `virtual-minion-bootstrap` binds spawned sessions; the master selects the agent from the framework roster and injects the selection in the launch prompt; the minion assumes the persona, works under the framework's session-lifecycle requirements (no session lock; board writes attach to board tasks through the invoking session), and delivers through `virtual-session-collector`. cs003 retired the two domain bootstraps (`virtual-developer-bootstrap`, `virtual-subagent-bootstrap`); domain behavior lives in the agent layer. | Selection at the layer with context; one bootstrap every future agent reuses; validated live on `gtm-customs-efiling` (cs003, 2026-11-18). |
| D13 — Skill placement and the profile end state (cs004) | Placement doctrine: framework canonical = cross-variant workflow capability; domain- or product-specific knowledge = user-personal (home only, no canonical — `grill-me`, the class's sole member since cs005); repo-specific guidance = repo-local. Externality doctrine: organization-specific knowledge delegates to the `ashley-standards` corpus channel when it adequately serves the need; general craft always keeps a local skill, and the local skill is the artifact that gets improved. End state: the profile `skills\` folder is zero by design — a rebuild generates zero skills; the profile carries no live skill dependency. | Correct placement prevents the misplacement class the 2026-11-19 audit measured; the two-case externality doctrine (user, 2026-11-19) bounds the offline risk (case-1 loss = cannot verify compliance, warn-and-continue); the normalization contract and migration checklist live in `writing-skills`, verified by `Tools\scripts\verify-skills.ps1`. **[The profile and the `ashley-standards` channel do not exist in the migrated environment (D27); the placement doctrine stands, with the home now `~\.agents\skills\` (D28).]** |
| D14 — The portable pair (cs005) | `portable-docs` (the document standard of record) and `portable-sdlc` (the six-stage methodology of record) replaced `basic-docs` and `virtual-agent-sdlc` — recreated, not rewritten: the change-file story integrated as one pipeline narrative (ideas → CS → plan → CR, the plan-document standard moved in from `writing-plans`), the applicability block making the owned-repo boundary explicit (unowned repos are read-only inputs; changes asked through standalone CRs), the stage cross-reference map with bidirectional framework-role lines across the 16 mapped skills, and the current-practice doctrine (the methodology describes today's practice; migrated skills never drive process creation). The old skills were deleted at merge with no preservation copies (user direction, 2026-11-19: neither came from the opencode profile corpus). | The old names said where the skills ran, not what they are; the plan conventions were scattered across three skills against the stated-once rule; the recreation absorbed the alignment audit's repairs instead of editing a day-old skill. |
| D15 — The second brain (cs006) | The knowledge layer is a standalone Obsidian vault at `brain\` in this repo, flat, classified solely by a dual-duty tag taxonomy (`#session-record`, `#workspace`, the nested `#ea/repo` family, `#reference` with optional `#list`, `#research-report` reserved); one repo-local `second-brain` skill carries the whole vault concern and is the sole mechanism-writer (the extractor stream, fired fire-and-forget at the ingestion pass's tail and at startup backlog); minions are read-only; retrieval is a documented convention (algorithm-class, no MCP surface); the backfill converted only the session reports — change files stay in source control, and `Docs\history\` retired with the delete-plus-traceability-line close disposition. The capture stack (`engineering-knowledge-capture`, `opencode-session-export`) was deleted outright; canonicals 28 → 26. | The scale-shifting rule assumes a retrieve-on-demand layer; the owner browses by tags in Obsidian (the dual-duty taxonomy, not folders); workspace entities keyed on repos guarantee mapping to any credible ecosystem model (repos are the join key); the one-writer doctrine is the least brittle shape; git already is the change record. **[Taxonomy superseded by D23 (cs013): `#list` and the `#reference` family retired, `#analysis-report` standalone, `#artifact-summary` added.]** **[The history clause is amended by D26 (cs016): the close disposition is now move-and-index — `Docs\history\` reinstated as the browsing archive.]** |
| D16 — The second-brain repairs (cs007) | The vault's records split into two classes: **workspace notes** (`<name>.md`, `#workspace`) carry generic-folder information — path, kind, derived launch history, session count, a derived Recent-sessions list (5 aliased wikilinks with titles), and the `repo:` link when one exists — and stay fully functional standalone; **repo notes** (`repo-<name>.md`, `#ea/repo`) are the EA entity records, **identity-gated on the remote** (a repo record exists only when a remote anchors it — the objectivity requirement), generated-snapshot bodies whose curated Relationships content survives regeneration, schema defined by the `enterprise-architect` skill. Cross-references are frontmatter wikilink properties within the vault (bodies stay self-contained); board keys are mined (`EAT-####`) onto session records and repo-note aggregates; the inbox `status` property no longer leaks into knowledge records; the extraction run never commits — the master session commits the vault on main at its passes; the vault was wiped and regenerated under the corrected contract (the backfill precedent). | User decisions 2026-11-20: remote-anchored identity (objectivity), the EA-snapshot repo shape, the schema owned by the enterprise-architect skill, master-owned commits; brain-test feedback produced the Recent-sessions window (D19 in the CS) and confirmed properties-only links. **[Board keys mined are `T-###` since D27.]** |
| D17 — The first sweep (cs008) | The first bucket sweep's five items landed as one batch: the **static agent registry** (`registry.md` — one declared surface carrying existence, category, exclusions, and forward-declared profile selections; both spawn menus present from it, no folder scan; the gate pairwise-checks rows against agent files); the **generic-analyst** persona (category `Analysis`, profile `research` — the out-of-band discussion/analysis agent, nothing changed, minimal input context); the **second-brain link fix** (the update-path serializer quotes link-valued frontmatter values and normalizes leading blank lines — the harness surfaced a second defect, unbounded blank-line growth per update pass, fixed in the same change; the create path's shape is now the round-trip invariant); the **Jira transition path** recorded in `jira-kanban-manager` §4 (Blocked → `blocker fixed` → Up Next → `Launch` → In Progress); the **CRLF cleanup** (seven home copies byte-copied from LF canonical, raw hashes match) with the **byte-copy deploy rule** in the deployment disciplines. The registry's Profile column forward-declares the design thread's session-profiles (work/research/master) without building the mechanism. | The sweep applies its batch as one unit (the I-009 posture); discovery-to-declaration removes token spend and drift risk ("agents declare; concerns define" — the design thread); the quote defect had silenced the workspace→repo graph edges since the D19 rewrite (8dfdb11); byte-copy deployment kills the CRLF drift's root cause rather than its symptom. **[The Jira transition path retired with Jira (D27); the local board has no workflow engine.]** |
| D18 — The repo relocation (cs009) | The host repository moves to GitHub — `https://github.com/afi-sandbox/mpennell-virtual-agent`, private (confirmed by evidence: the anonymous GitHub API 404) — and the working copy relocates from `source\projects\` to `source\repos\`: the **work-then-move sequencing** (all work at the old path; the physical move is the user's manual procedure after both sessions end — process handles hold the directory — with the profile launcher function repointed ahead of it and `myagent` not run until the move lands); the **reference sweep's inventory** (the README launcher, `virtual-agent-bootstrap` §1 binding + §5 launchers, the home-deployed `virtual-minion-bootstrap` vault location, `virtual-session-collector` paths including the two escaped permission forms, the shell-profile function; home deploys byte-copied and hash-verified; deliberate survivals: the converter's dual-root probe, the archive repo's path, historical records); the **converter path rule** (`Update-WorkspaceComputed` refreshes the workspace note's `path:` frontmatter property and body Path line for locally-present workspaces at every run; the empty-path remote-machine case preserved); direct-to-main commits stay (no PR flow, no branch protection); the `second-brain` branch deletes before the first push so the remote's initial state is the closed repo. | The move relocates the repo out from under the running sessions, so the machine-local procedure separates cleanly from the git work; the brain's live local-only identity case closes when origin exists and the next extraction run creates the repo note (the I-010 analysis's standing example); the path rule makes workspace notes self-heal instead of carrying a stale `path:` after the move. **[Superseded in location by D27: the repo is `mwp3141/mikes-virtual-agent` at `C:\Users\mwp31\source\repos\mikes-virtual-agent`.]** |
| D19 — The analysis report, the reference family, the locationless workspace (cs010) | The analysis session's refined output becomes a record class: **analysis reports** (`#reference/analysis-report`, plus `#list` when list-form) are authored once at the analysis close (the optionality criterion: bounded, decision-relevant output), live-reviewed in the analyst's window, posted as **artifact posts**, and converted write-once by the extraction run — **immutable thereafter**, no update path; `question:` groups a re-analysis series, supersession deferred until a second instance exists. The collector's contract gains the `kind:` router of record inside the **one `internal` producer lane** (folders key on producer contracts, never on post kinds or taxonomy); the inbox root is the **informal drop zone** (no auto-curation; the admin pass reports items awaiting curation). The document-kind side activates as the **`#reference` family** (`#reference/analysis-report`, `#reference/unfiled` catch-all; the bare prefix never a tag; `#research-report` retired unproduced), and the naming doctrine's first application renames `#ea/repo` → `#ea-entity/repo` — zero manual vault edits, the converter regenerates the generated classes. The **locationless workspace** (`locationless.md`, one shared, kind set by the binding, no path, no repo link) binds question-only work by the relevance rule instead of run-location; the no-location spawn option appears on **every spawn** and is decoupled from the artifact duty — the analyst persona alone carries artifact-at-close, declared pointer-not-copy per the flat-contract doctrine (the second-brain skill defines, the collector transports). The analyst's "nothing changes" posture gains two authorized writes: the artifact post and scratch inside its own `temp\<session-ref>\` subfolder (gitignored, host-repo-homed, no cleanup machinery). The conversion mechanics are harness-tested (`Tools\scripts\test-convert-to-brain.ps1`, 47 assertions). | The user grill, 2026-11-22: the one-producer-lane inbox with header discrimination; the flat model applied to contracts (declared once, defined once, transported once); the rename rides with the doctrine that begat it; the partial workspace redefinition (a total one would invent data — session records are never rewritten); the relevance binding rule; one shared locationless note; the option universal, binding decoupled from the artifact; the temp scratch space. **[Taxonomy and drop-zone routing superseded by D23 (cs013): the `#reference` family dissolved, `#list` retired, the drop zone routes preserve-first (artifact path or analysis session) — never pooled.]** |

| D20 — The repo-analysis skill (cs011) | The standardized repo-analysis run lives in **one home-deployed skill** (`Tools\user\skills\repo-analysis\`, canonical + home deploy) carrying both sides of the flow in one contract: the **master side** locates-or-clones (the standard path `C:\Users\mpennell\source\repos\<repo-name>`, now `C:\Users\mwp31\source\repos\<repo-name>` per D27; a locally-present target is reused as-is — never pulled, never mutated; the clone-then-bind flow overrides the §5 location ask) and spawns the `generic-analyst` minion with the run's investigative question(s); the **analyst side** is the **standardized baseline** — three fixed areas every run covers: the condensed GitHub-maintained profile (REST `GET /repos/{owner}/{repo}` + languages; auth via `GITHUB_TOKEN`/`GH_TOKEN` then `git credential fill`, graceful degradation without a token; a condensed field set recorded in the skill), the deployment environment, and the external dependencies (sources: the clone's own declarations — package, container/orchestrator, CI/CD, and IaC manifests — plus the user; unknowns marked as limitations) — pursued alongside the investigative questions, and composed in **one analysis-report artifact**: `findings` opens with a standardized `Baseline` subsection (fixed heading, fixed order), the cs010 class contract unamended, the repo note untouched (mechanism-generated; the authored/generated boundary holds). Runs are on-demand, user-initiated; re-runs produce new reports grouped by `question:` (no supersession machinery); the `generic-analyst` persona unchanged (its artifact-at-close duty already covers the output). | The user grill, 2026-11-23 (all seven open questions resolved in-window): one skill, two roles — home-deployed because the analyst's cwd is the clone, where repo-local skills don't load; the baseline lives in the skill (the analyst is the only consumer — the escalation doctrine governs any future data-file split); sections of one report beat splitting baseline into the repo note (the converter cannot author); the registration rides existing machinery (memory master-side, workspace/repo notes at the next extraction run). **First live use 2026-11-23:** `afi-internal/gtm-customs-api` — clone-then-bind, the analyst's baseline+cr002a artifact, and the four record classes verified in the vault (the workspace, session-record, analysis-report, and repo notes materialized with resolved graph joins; the user's Obsidian receipt). |

| D21 — The dot-name normalization (cs012) | One rule at the converter's parse boundary: a dot-prefixed workspace/project name (`.platform`) strips its leading dot for every derived surface — note names, `workspace:` wikilinks, `project:` properties, and the path probe — while disk paths, `remote:` URLs, and body text keep their true dotted forms; the path probe falls back to the dot-restored folder (`platform` → `…\platform`, then `…\.platform`), exact match first; a distinct-folders collision merges under the normalized name with exact-match winning the probe (accepted, recorded limitation); the phantom case (a dot-stripped note derived from a dot-dropped artifact slug) dissolves in the migration. | Dot-prefixed note names are invisible in Obsidian (dot-files), so the note name must be the visible normalized form while the facts stay true; one rule at the mechanism boundary avoids a second classification surface (a rename map) that would drift, and lets posts carry the true folder name at the source. |
| D22 — The dot-name migration mode (cs012) | `-MigrateDotNames` on the converter: generic over any dot-name family (scanned from dot-named workspace notes, `repo-.<name>.md` repo notes, and dot-valued `workspace:` links), re-runnable, idempotent, DryRun-supported; it relinks **mechanism-authored frontmatter property lines only** (`workspace:`, `project:` — bodies untouched, the authored-once rule intact; user-ruled 2026-11-23), renames-or-merges the repo note (curated Relationships/Key-docs lines carry over), retires the dot-named workspace note, then falls through to the normal pipeline, which recomputes counts, history, and recent sessions from the relinked records. Parse-time normalization is the no-regeneration guarantee; protection is normalization + re-runnability + master-owned vault commits (cs007 D14) keeping the pre-migration state in git history. First live use 2026-11-23: the `.platform` family reconciled — `platform.md` (kind repo, the real dotted path, `repo-platform` link, sessions 2), `repo-platform.md` (the true remote), the dot-named pair retired, the split record relinked. | The converter is the vault's sole mechanism-writer — a vault merge/rename/relink is mechanism work, so it belongs in the mechanism as a mode, not in a one-time owner-side script (unharnessable, dead at close) or a hand edit (the idea's own not-durable ruling); re-runnability covers any future dot-name family. |
| D23 — Preserve-first artifact ingestion (cs013) | The vault gains a **source-material seam**: `brain\artifacts\` holds raw text **byte-identical**, taxonomy-free by construction (no frontmatter, no tags), created lazily, full-text searchable, graph-excluded via the committed filter (`-path:artifacts`); one **reference note** per artifact (`<slug>.md`, `#artifact-summary`, flat at the root — the knowledge record: `workspace:` derived non-null including `[[locationless]]`, `artifact:` wikilink to the seam file, `source:` lineage, `captured:`, the authored `title:` as H1 and `summary:` as body) completes the chain analysis → reference → seam, the set relationship on the analysis note's `artifacts:` list, backlinks covering the reverse. The **`kind: artifact` transport post** (`artifact-<ts>-<project>-<slug>.md`, the body the artifact content) is **any-session transport** — the analyst's set-shipment at close (report plus artifacts, the temp scratch as staging-and-polishing space) and any session's standalone grab are the same post; the converter writes the seam + reference note before the analysis note (artifacts-before-report), the seam filename is the identity binding and idempotency check, a slug collision reports loudly and never overwrites. **Size policy:** no gate, no threshold — the ship decision is the judgment; the documented escape is a reference note alone + `source:` pointer for secrets/enormous material. **The taxonomy resolution:** `#reference/unfiled` retires (count 0 since birth), `#list` retires (the one instance dropped; the class migrates to artifacts), `#analysis-report` stands alone (5 notes retagged, the `#reference` family dissolved, the naming rule lands fully: form-words and function-words evicted), `#artifact-summary` added; the drop zone routes preserve-first (artifact path or analysis session) — never pooled. **The `-MigrateTaxonomy` mode** (the cs012 pattern: DryRun-first, idempotent, re-runnable, harness-covered) retags mechanism-authored frontmatter only, updates the committed `graph.json` (seam exclusion, retarget, new color group), regenerates the index (the retired count rows gone, the new rows + the seam-count `Artifacts` line added). **The first live use (user-directed):** the AshleyDirect inventory imported as the standalone test — the artifact post authored in-window, the receipt validated (seam byte-identical), the superseded analysis-report note then removed (one record of the material, not two); the harness grew 91 → 133 assertions. | The user grill, 2026-11-24 (all eight open questions resolved in-window across two sessions): preservation is format-free so the intake friction dissolves — expand the agents' capabilities without requiring every text resource to be reformatted to embed in Obsidian; the seam generalizes the `attachments\` precedent to text (a source-material seam, not a kind partition); the reference note gives the artifact its relationship to the brain (the attachments void is what the design refuses); the migration is mechanism work and belongs in the mechanism (the cs012 D22 rationale); the size gate would rebuild the friction the design removes, with a number on it. |

| D24 — Artifact session linkage + the session label (cs014 + the 2026-11-24 hot fix) | cs014's link configuration for reference notes: `session:` **always** — resolved from the transport post's `session:` id against the vault's session records (the map built before the seam pass so same-run records resolve), omitted only when unresolvable, never invented; `source:` never consulted — and **exactly one contextual anchor**: a set member (claimed by an analysis report's `artifacts:` list) links to its analysis report exclusively, carrying **no `workspace:`**; a standalone artifact's configuration is identical to an analysis report's (`workspace:` + `session:`); membership scanned at conversion, undeterminable → standalone (never unanchored), evaluated once at write time (authored-once); amends cs013 D2's non-null-workspace rule on this one point. The `kind: artifact` transport post template gains `session:`. **The acceptance hold** (the 2026-11-24 `portable-sdlc` hot fix, this CS its live test): stage 5 ends at *delivered — awaiting user acceptance* when any acceptance criterion is user-side (feature-branch posture holds the merge; direct-to-main holds stage 6); stage 6 gates on the user's receipt, executed by the master's admin pass when the originating window is gone **[superseded by D30 (cs021): the close is executed by a completion minion launched into the CS worktree]**; bugs found during the window ride the open CS — no fresh idea/CS/grill. **The session label** (the acceptance-window finding, hot-fixed same day): the join key is a **stable self-chosen label** (`minion-<persona>-<date>[-<n>]`) stamped identically in every post the session makes — the `virtual-session-collector` contract mandates it and retires the "if known" clause (omit-when-unknown reproduced the original bug whenever the id was unknown, which is every minion; the environment exposes `OPENCODE_PID` but no session id); the opencode-id stamping (the `ses_*` launcher capture) rides I-019 as the upgrade. First live receipts: the hand-patched AshleyDirect note (its cleanup retired the note) and the clean test — `test-hello-world-2026-11-24` resolved its `session:` wikilink **automatically** from the stamped label, no hand-patch. | The user grill, 2026-11-24 (three questions resolved in-window: the composite link frame — "always linked to the session that created it" with the exclusive anchor; the hand-patch for the one existing note — "the session relationship is broke and only that", no artifact synthesized; the bug-fix-now disposition), then the acceptance receipt in Obsidian ("it looks correct"); the label fix driven by the acceptance-window finding (the user: the attachment was "the whole point of the bug fix") and the live env check. |

| D25 — The portable-pair bundle (cs015) | Five idea-status values — Open / In progress / Done / Implemented / Dropped (marker shapes and section placement in `portable-docs`, transitions in `portable-sdlc`; the `✅ Implemented in csNNN` conflation retires); the bucket is the scratch pad — free capture into the open bucket, everything past it is promotion and promotion is the user's word, ONE question when capture-vs-talk is unclear (I-009's capture rule amended to the two-sided form; the `.state\` scratchpad third door retired); minting at assignment — `cs###` strictly sequential by initiation order, `I-###` minted only when the user assigns ideas to a CS, pre-mint ideas are unnumbered candidates in a `## Candidates` section, the CS gains a **Sources:** section (the linkage N:1 and 0:1, declared CS-side; I-001…I-020 grandfathered); the **acceptance-to-proceed gate** between CS-Final and plan — no spend begins (plan) or ends (close) without the user's word, the record a dated line in the CS status callout; rides-alongs: the user-directed-hot-fix lane (behavior-changing, user-commanded, self-validating same-day — conjunctive and complete), the master-pass close-execution duty mirrored into `virtual-administrator` §6 with both acceptance surfaces on the attention list, and the grill-skip hardening (a CS with no Acceptance section after the grill is a question to answer); migration: the ideas-doc reorganization is the only conversion a previously-used repo needs (legacy numbered ideas and new-regime candidates side by side; an in-flight CS completes under the regime it started with; an ideas-doc-less repo needs none). | I-021's converged design thread with the user (2026-11-25): the vocabulary separates Done-through-a-CS from Implemented-as-extension (I-009's class); the boundary corrects I-009's catch-everything rule, which converted talk into commitments; the gate makes the user's word explicit at both spend positions (the 2026-11-24 stage-5/6 hold and this gate are one pattern at two positions); the CS piloted its own design live — the Sources section and the Final→plan gate — delivered on the user's acceptance receipt with the formal test pass excepted as impractical (the branch would stay open too long; the self-application is the test, the next CS cycle runs the new mechanisms live). |

| D26 — The 2026-11-26 sweep bundle (cs016) | D1 the bucket-line format — `- <date> — **Title (≤5 words)**: <change> — <target>`, the full spec in `portable-docs`, `portable-sdlc`'s phrase synced, the cap author discipline; D2 the idea-authority rule — capture is user-initiated only (ask-first), the asked default the open bucket, a user-asked numbered/CS-ready idea bypasses the bucket and correlates to high priority, ask-first replaces the two-sided capture and dissolves the ONE-question capture move (the formal-or-extension test's clause survives), full text in `portable-sdlc` stage 1 + the ideas-doc bucket header + the guide §4; D3 the editorial-layer rule — the report is the shared output, the artifact set the internal evidence layer handed over on challenge, internal ≠ lesser, the preserved class the evidence-grade tier compounding as the citation bank — in the analyst persona (after ship-the-set) + the guide §6; D4 the milestone verdict — one sentence in this doc's brain line: the record classes and link configurations proven end-to-end live 2026-11-24 (the attachments test), the phase ahead knowledge-capture; D5 the document history — the close amends from delete-at-close (cs006 D11) to **move-and-index**: the CS and plan move to `Docs\history\` with the index README regenerated, `Tools\scripts\materialize-history.ps1` materializes the past from git on demand (idempotent); D6 the I-019 disposition — I-019 stays standing awaiting its spawn word, recorded not designed; D7 the vault-curation posture — a standing curation policy: the same-question collision surfaces to the user before converting (keep both / supersede / skip), the four-element per-workspace set (workspace, repo, session record, analysis report) written doctrine in the store contract, no converter change (D20's no-supersession-machinery note stands — the policy governs); D8 informal-item linking — discharged by cs013's routing + D23/D24's link configuration, verified by direct reads, disposition recorded. | The second bucket sweep's eight items, grilled to Final 2026-11-26 with all nine open questions resolved in-window; the acceptance-to-proceed gate passed in-window the same day. **[Amends D15's history clause and the D11 posture: delete-at-close becomes move-and-index; D20's re-run note gains the curation policy.]** |

| D27 — The environment migration (2026-11-27, ad hoc on the user's direction) | The framework moves from the work environment (AshleyCode/opencode, Jira, `C:\Users\mpennell\…\mpennell-virtual-agent`) to an isolated one: **runtime** — Claude Code replaces opencode; repo-local skills live in `.claude\skills\`, user-level canonicals deploy to `~\.claude\skills\` (Claude Code's native home), the roster and rules deploy to `~\.agents\` (no native slot: personas are adopted, not Claude Code subagents), the rules load through `@` imports in `~\.claude\CLAUDE.md`; launchers use `claude.exe` under `pwsh`; the extraction run stays a minion in its own window (briefly a background Agent, corrected the same day); `Tools\scripts\deploy-user.ps1` byte-copies the deployment and `verify-skills.ps1` gates it. **PowerShell 7 is a prerequisite** — the converter and harness use .NET Core APIs and fail under Windows PowerShell 5.1. **Board** — the Jira EA Kanban is replaced by `Docs\board.md`, owned by the new `board-manager` skill: the source of truth (not a derived summary), `T-###` keys, dated notes as comments, the lifecycle policy carried over unchanged (agent promotes to In Review, Done is the user's; status follows activity; 7-day progress and 14-day neglect cadences), assignee and workflow-engine rules dropped; `jira-kanban-manager`, `jira-cli-adapter`, `jira-updates`, and `kanban-summary.md` deleted; the converter mines `T-###`. **State** — the brain and inbox were wiped (all content originated in the prior environment; the brain's shape is generic and unchanged), the attention list reset, the AshleyCode integration doc and profile ledger archived to `Docs\history\`, and the ledger restarted for `~\.claude\` and `~\.agents\`. **[The user-level skill home moved to `~\.agents\skills\` in D28.]** | The prior tooling does not exist here and the prior git history did not survive the move; the CS history in `Docs\history\` is the only history the user keeps. Native homes where Claude Code has them avoid a discovery shim; the lifecycle policies are user policy and outlived their storage; wiping the brain lets the new self workspace (`mikes-virtual-agent`) materialize correctly from the first post-migration session report. |
| D28 — The deployed-skill home and ashley-standards retired (cs018) | Deployed framework skills live in `~\.agents\skills\<skill>\`, next to the roster and rules. `deploy-user.ps1` byte-copies each canonical there, then makes `~\.claude\skills\<skill>` a directory junction to it. A legacy real folder is replaced; an existing junction is deleted as a link only, never recursively. The junctions are per skill, so user-personal skills in `~\.claude\skills\` (`grill-me`, `synced`) are untouched. `verify-skills.ps1` gates the copy, checks that each junction resolves to its home, and runs the reference gate over both roots. Repo-local skills stay in `.claude\skills\`. The `ashley-standards` consultation is removed from `generic-developer.md` with no replacement. The root `.obsidian\` is gitignored. | User requirement (2026-11-27): the deployed skills sit with the agents and rules. Claude Code is not known to load `.agents\skills\` directly, and junctions need no admin rights. The ashley-standards server will never be reachable again, so the section only cost tokens (user ruling). The `brain\.obsidian\` untrack item was dropped: it was the agent's own idea and conflicted with the `second-brain` `.obsidian\` contract. |
| D29 — Open-work tracking (cs020) | The virtual agent tracks every open numbered idea and CS in every owned repo, with its `portable-sdlc` stage. **The record lives in this repo:** the static registry `Docs\virtual-agent-owned-repos.md` (repo, prefix, path, remote, default branch, `Last confirmed`; repos added or removed only on the user's word) with its **Open work** table (Repo \| Number \| Short description \| Status; Number exactly `I-###` or `cs###`; a row leaves when the idea is Done or Dropped or the CS closes), and a board task per open CS (`board-manager` §1 `Source:` and `Stage:` lines; created without asking, a §5 exception; stages 2–4 In Progress, 5–6 In Review, Done the user's). **Updates** come from close-out **Tracked work** lines and the user's word, applied at every ingestion; stages only advance, and several lines for one item resolve by the highest stage. **Stage evidence:** idea `**Open**` = 1; CS `Draft`, or `Final` without acceptance to proceed = 2; accepted, or a plan with nothing checked = 3; `Implementing` or any plan box checked = 4; `Delivered — awaiting user acceptance` = 5 (a `portable-docs` status value added by this CS); in `Docs\history\` = 6. Stages 2→3 and 5 also put an attention line up. **The drift check** `Tools\scripts\survey-open-work.ps1` (harness `test-survey-open-work.ps1`) reads only guarded, current clones, compares the record and the board, and never writes. **Reporting** is the Open work table in full, in the startup report and on demand, never a count. **The bucket is not tracked:** bucket lines and Candidates get no row, no startup line, and no sweep flag until the user pulls an item out as a numbered idea. | Before this, open work was visible only in each repo's ideas doc or CS file (of 21 open numbered ideas on 2026-11-30, one was reachable from the board). Other repos' clones are not synced and may be stale, dirty or on another branch on any workstation, so they can't be the source; this repo is synced by cs019. Three stage-5 rejections shaped the result (2026-11-30): show each item, not counts (D9); track every owned repo, not just this one (D10); and the bucket stays untracked until the user pulls from it (D12: "that's the point of the bucket"). |
| D30 — CS worktrees and required owning skills (cs021) | **Worktrees:** each CS runs on its own branch in its own git worktree, `<repo>\.worktrees\<branch>` (git-ignored in every owned repo, added by the master on first use); the main checkout stays on `main` for the master and admin minions, and the master commits its pending writes before launching an admin minion or giving a close its go-ahead. The master creates the worktree at spawn and launches the minion with `-d` set to it (`virtual-agent-bootstrap` §5); the minion stops unless it is in a linked worktree on its pinned branch (`virtual-minion-bootstrap` §4). **The close** runs in the worktree, by the CS minion or a completion minion, and ends with a `--no-ff` merge from the main checkout, worktree removal, and branch deletion locally and on the remote (`finishing-a-development-branch` Option 1's worktree form); the master only ingests the receipt. **Sync:** `sync-workstation.ps1 -Direction In` keeps the main checkout on `main` (warn and switch back when found elsewhere) and reports this repo's stale worktrees (merged off the first-parent chain, upstream gone, directory missing) — report only, cleanup on the user's word; other owned repos are checked at the next spawn there; CS branches travel through the remote. **Records** stay in the main checkout (close-outs posted by full path; the inbox slug names the repository). **Owning skills** load at every stage of every CS, and the close-out's **Stages** line is checked at ingestion (a miss is an activity-log line and a board note, never an attention item). | The cs017 first test (I-027): minions shared one dirty working tree, and owning skills were skipped for receipt-sized work. The user grill 2026-12-03 (Q2–Q9 in the master session, OQ1–OQ4 in the CS) settled the design; the fixture harness `test-sync-workstation.ps1` covers the sync change; cs021 was the first CS worked in a worktree and its own close was the live test of the merge-and-cleanup step. |
| D31 — Session handshaking (cs022) | **One close-out contract, three endings**, set by the minion's mission and mode (`virtual-minion-bootstrap` §5): case 1, a **background** run (the extraction run), launches in print mode (`claude.exe -p --permission-mode auto`, no `-NoExit`), posts its close-out as its final act and exits, so its window closes (open on a failure); case 2, a **missioned** minion, carries a `## Deliverables` checklist in its `.state\` brief (read-only to it) or confirmed in the window, posts a close-out auditing every item (delivered, held, not delivered) at completion, at each hold and at `goodbye` — never blocked by the checklist — and ends with the terminal line `Mission complete. Close-out posted. This window may be closed.` (or the `Mission incomplete` form); case 3, **unmissioned**, posts a plain summary at `goodbye`. **Session ids:** every launch carries a UUID (`--session-id`), stamped as `session-id:` in every post and recorded in the activity log as `launch: <label> <uuid> <utc>`. **The launch check:** `Tools\scripts\survey-launches.ps1` (read-only) matches launches to posts by `session-id:`; open launches past 24 h are reported in the pass output and the startup report — never the attention list; `launch-closed: <uuid> <reason>` clears one on the user's word. | The 2026-11-23 extraction runs finished without posting, and a finished window looked like a waiting one (I-019). The design was agreed 2026-11-24 on the user's three-case frame and grilled to Claude Code 2026-12-04 (cs022 Q1–Q6); the live acceptance test was a print-mode extraction run whose window closed itself, whose close-out carried its `session-id:`, and which the check showed as matched. |

## Implementation structure

- `Tools\user\` — the framework's canonical user-level resources, all
  deployed to `~\.agents\` (D27, D28):
  - `user\skills\` — canonical copies of the skills deployed to
    `~\.agents\skills\`, each junctioned into `~\.claude\skills\` so Claude
    Code loads it (D28; 26 canonicals as of 2026-11-27: the
    repo-analysis run skill; the
    portable pair — `portable-docs` (the document standard) and
    `portable-sdlc` (the six-stage methodology) — the execution stack,
    the review pair
    (`requesting-code-review`, `receiving-code-review`), the migrated
    domain skills — `mermaid-expert`, `systematic-debugging`,
    `using-git-worktrees`, `powershell-windows`, `python-testing-patterns`,
    `dotnet-backend-patterns`, `k8s-manifest-generator`,
    `github-actions-templates` — the `virtual-*` workflow skills,
    `enterprise-architect`). Edit canonical, deploy with
    `Tools\scripts\deploy-user.ps1` (byte copies), and run
    `Tools\scripts\verify-skills.ps1` — the standing verification
    instrument (normalized canonical↔home hashes, the reference-integrity
    gate, and the registry pairwise check). The home also holds
    user-personal skills that are not framework-owned (`basic-docs`,
    `basic-sdlc`, `grill-me`, `synced`).
  - `user\agents\` — the framework roster: the agent definitions plus the
    static registry (`registry.md`, the declared surface the spawn menus
    present from and the gate pairwise-checks), bound by
    `virtual-minion-bootstrap`; deployed to `~\.agents\agents\`. Personas
    are adopted by sessions, never registered as Claude Code subagents;
    `model: inherit` and `permission:` are declared intent.
  - `user\rules\` — the constitution (scale-shifting, delegation,
    command-altitude); deployed to `~\.agents\rules\` and loaded by every
    session through `@` imports in `~\.claude\CLAUDE.md`.
- `Tools\scripts\` — `deploy-user.ps1`, `verify-skills.ps1`,
  `convert-to-brain.ps1` (the extraction converter) with its harness
  `test-convert-to-brain.ps1`, `materialize-history.ps1`, and
  `survey-open-work.ps1` (the cs020 drift check, read-only) with its
  harness `test-survey-open-work.ps1`, and `survey-launches.ps1` (the cs022
  launch check, read-only) with its harness `test-survey-launches.ps1`. All require
  PowerShell 7, as do the workstation pair: `setup-workstation.ps1` (idempotent
  per-machine setup - the canonical shell profile `Tools\user\shell\profile.ps1`
  and `Tools\user\claude\CLAUDE.md` deployed, 5.1 profiles retired, Windows
  Terminal defaulted to pwsh, then `deploy-user.ps1` and `verify-skills.ps1`) and
  `sync-workstation.ps1` (the workstation sync, session-bound by cs019:
  `virtual-agent-bootstrap` runs `-Direction In -Session` at startup, then
  `-Direction Claim -Session` to commit and push the host-stamped lock alone,
  and `-Direction Out -Session` at shutdown to commit everything and push;
  session mode warns instead of refusing. The lock
  `.state\session-lock.json` is the one tracked file in `.state\`. The manual
  `pullagent` / `pushagent` keep the refusing guards).
- `.claude\skills\` — repo-local skills, loaded by sessions started in this
  repository: `virtual-agent-bootstrap`, `virtual-administrator`,
  `board-manager` (the board), `second-brain` (cs006 — the whole vault
  concern: store contract, extraction, retrieval, memory mechanics,
  execution contract).
- `brain\` — the second brain (cs006; restructured by cs007; the reference
  family and the locationless kind by cs010; the artifact seam, the
  reference notes, and the resolved taxonomy by cs013): a standalone
  Obsidian vault holding session records, workspace notes (generic-folder
  schema with the derived Recent-sessions list; the shared
  `locationless.md` binds by question — no path, kind set by the binding),
  repo notes (`repo-<name>.md` — remote-anchored EA entity records, tagged
  `#ea-entity/repo`), analysis reports (`#analysis-report` — authored once
  at an analysis close, immutable after conversion), reference notes
  (`#artifact-summary` — the knowledge record for one preserved artifact),
  the artifact seam (`artifacts\` — raw text preserved byte-identical,
  taxonomy-free), and the generated index. The `second-brain` extractor is
  the sole mechanism-writer (fired fire-and-forget at the ingestion pass's
  tail and at startup backlog; the run never commits — the master session
  commits the vault on main); minions are read-only; the owner edits
  directly; the conversion mechanics are harness-tested
  (`Tools\scripts\test-convert-to-brain.ps1`). The record classes and link
  configurations are proven end-to-end live (2026-11-24, the attachments
  test) — structure-building is done and the phase ahead is
  knowledge-capture (the user's milestone verdict, cs016 D4).
- `Docs\` — product documents (this design doc, the guide, the ideas doc,
  active CSs) and operational state (`board.md` — the board, the source of
  truth; `attention-list.md` — derived; `profile-change-log.md` — the
  configuration ledger; `virtual-agent-owned-repos.md` — the owned-repos
  registry and its Open work table, D29); closed CSs and plans move to `Docs\history\` at
  close (the archive README indexes them — cs016 D5) and the close records
  the traceability line in the activity log. `Docs\history\` also holds the
  documents retired by the migration (D27); git history before the
  migration did not survive it.
- `inbox\internal\` (`processed\` for ingested items), `logs\`
  (`archive\` for rotated months and the board's Done archive),
  `.state\` (`session-lock.json`, `recent-workspaces.json`) — transport,
  audit, and runtime records.

## Configuration

- `.state\session-lock.json` — the single-instance lock.
- `.claude\skills\` — the repo-local skills; no project `settings.json` is
  committed.
- `~\.claude\CLAUDE.md` — imports the deployed rules.
- `~\.claude\settings.json` — `permissions.additionalDirectories` grants
  other projects' sessions this repo's `inbox\` and `logs\` and the
  `~\.agents\` deployment (`virtual-session-collector` §4).
- The board format, keys, and lifecycle policy live in the `board-manager`
  skill.
- Session approval promotion into the user settings is procedure §4 of
  `virtual-session-tools`.

## Dependencies

- Claude Code (`claude` on PATH).
- PowerShell 7 (`pwsh`) — required by every framework script.
- Windows Terminal (`wt`) for window/tab placement.
- Git; the remote is `https://github.com/mwp3141/mikes-virtual-agent`.
- Obsidian (optional) for browsing `brain\`.

## Risks / known gaps

- **The post-migration lifecycle is unproven live.** Logging, session
  capture, and brain extraction are harness-tested and the skills are
  deployed GREEN, but no session has yet run start → `goodbye` → restart in
  this environment; the first such cycle materializes the `mikes-virtual-agent`
  workspace note and is the acceptance test. The pre-migration activity log
  is kept until that cycle passes, then truncated (user direction,
  2026-11-27).
- **Two docs/SDLC skill pairs are installed.** The user-personal
  `basic-docs` / `basic-sdlc` in `~\.claude\skills\` overlap the framework's
  `portable-docs` / `portable-sdlc`, and both pairs' descriptions can match
  the same request. Which pair is canonical is an open user decision.
- **`Docs\` vs the standard's lowercase `docs\`.** The folder name predates
  the conversion; renaming it would churn every skill-referenced path
  (`Docs\board.md`, inbox contract). Deferred to a later conversion pass.
- **Cross-project permission grants are user-applied.** Sessions in other
  repos can post to this repo's inbox only after the user adds the
  `additionalDirectories` grant to `~\.claude\settings.json` (the agent may
  not self-grant permissions).
- **Board edits outside a session are unlogged until the next startup.**
  The board is a plain file the user may edit directly; the startup pass
  detects the drift against the last commit and logs it.
