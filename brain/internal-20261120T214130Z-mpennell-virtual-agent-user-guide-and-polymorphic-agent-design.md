---
tags:
  - session-record
project: mpennell-virtual-agent
session: virtual-agent — the guide-and-design day (startup pass, the user guide, I-011/I-012, the commit batch, I-010 Done, and the polymorphic-agent design research); ended by the goodbye keyword
captured: 2026-11-20T21:41:30.000Z
agent: opencode
board-keys:
  - EAT-2023
source: inbox/internal/processed/internal-20261120T214130Z-mpennell-virtual-agent-user-guide-and-polymorphic-agent-design.md
workspace: "[[mpennell-virtual-agent]]"
---


# User guide, ideas I-011/I-012, the polymorphic-agent design — session report

## Request

Run the virtual agent session (fresh bootstrap, lock claimed 2026-11-20T18:28:53Z,
no prior lock — the fresh-restart test after the prior session's goodbye). Through
the session: the startup admin pass; board-state and workspace retrieval questions;
two new ideas; VS Code and a PowerShell tab; a commit batch; closing idea I-010;
a user-facing guide document; then an extended research-and-design thread on
templated content, dashboards, and polymorphic agent support; finally the direction
to carry that thread's two deliverables in this session report, and shutdown by the
close-out keyword.

## Work performed

- **Startup admin pass:** ingested the two reports the prior session left
  `status: new` (the cs007/I-010 minion close-out; the I-010-arc session report),
  verified live before ingestion (main at `7d81684` as reported), associated both
  with EAT-2023, no board changes. D14 vault step: the user's first Obsidian open
  had regenerated `brain\.obsidian\` — the engine files committed (`e11c555`,
  then `38f388a` adding `graph.json` after correcting my own misclassification —
  the second-brain contract's commit list names it explicitly). Ideas doc I-010
  delivery callout reconciled (the pending-Obsidian-open receipt resolved). Board
  summary and attention list refreshed 18:30:52Z — fresh read verified zero drift
  across all 9 issues; repaired the stage6-close report's missing Inbox line in the
  regeneration. Pass-tail extraction run fired fire-and-forget (generic-developer,
  own window); its close-out report arrived mid-session and was ingested
  same-session (`183408Z`), its vault writes committed as `793edef`.
- **Retrieval demonstrated:** listed the four known workspaces from the vault
  (cited per the retrieval convention).
- **Ideas recorded:** **I-011** — AshleyCode 0.3.7 upgrade: opt-in PAT tokens and
  resource reconciliation (release notes captured; the framework's exposed
  credential surface mapped; the example-scopes alignment observed); **I-012** —
  host the repo on GitHub afi-sandbox/mpennell-virtual-agent, moved to
  `source\repos` (path ambiguity asked once; consequences grounded: baked-in
  paths, stale workspace-note path, the identity view gaining its anchor).
- **Commit batch** (user direction — "commit everything"): four commits — `793edef`
  (the extraction run's vault writes), `2a81206` (the standing-routing edit),
  `e8de267` (ideas: I-010 callout reconcile + I-011 + I-012), `69b9279` (admin
  collateral + six processed reports); worktree clean after.
- **I-010 marked Done** (user direction: "i-010 is complete") — the
  standing-collector posture ends; future second-brain defects start as new ideas
  or bucket lines. EAT-2023 untouched (Done is the user's).
- **Created `Docs\virtual-agent-guide.md`** — the detailed, help-style companion
  to the README, organized around user experience (what the virtual agent is,
  the attention list, minions and the spawn flow, the SDLC and docs, shortcuts
  and keywords, the second brain, where everything lives, good-to-know); README
  gained the guide in its Documentation section and had one stale clause fixed
  (the spawn bullet's tab option, superseded by the one-agent-per-window policy).
  Standards consulted (`get_content_communication_standards`); the response
  carried no standard id or version.
- **The design thread (research mode, the day's substance):** the card concept in
  text content; the templated-table landscape (Adaptive Cards / Block Kit /
  MCP-UI — no chat-side standard; the template + data-contract pattern is the
  working practice); the portable-docs gap verified (instance tables only, no
  table-definition spec); the user's four-point table specification shaped with
  refinements; the lost basic-docs table-template convention investigated —
  unrecoverable (the archive holds the profile corpus only, this repo's history
  never carried the skill file, cs005 deleted the home copy with no preservation
  copies by design; cs005's fresh-rewrite is the likely loss point); dashboard
  ownership analyzed (bootstrap vs agent — "agents declare; concerns define");
  the static agent registry; the lifecycle base with master/minion
  inheritance-like hierarchy, the setup/teardown pairing invariant, goodbye
  defined once at the base; session-profiles (naming collision with the managed
  profile flagged); the persona test and lumpiness rule; count-invariance;
  generic-researcher named (user direction, matching the generic-developer
  family).
- **The session-record direction** (user): this report carries a dedicated section
  with (a) the clean table-specification explanation and (b) the final
  architecture recommendation — drafted in-session, reviewed by the user.

## The design thread — user-directed session-record section

**The table specification (user's four-point template definition):** a table
template is defined by (1) a **template name** — stable, referenceable;
(2) a **select definition** — which entities are queried, how they are selected
for inclusion, ordering, capped-or-complete (the "one line per issue, never
compressed" rule is a selection rule) — what makes agent-rendered tables
deterministic; (3) a **two-row example** — header row plus one representative
row; (4) **column definitions** — each column's cell content and format. A
template may also carry **rendering rules** (one line per row, single-line
cells, pipe escaping). The definition language lives in `portable-docs`
(restoring the convention lost from basic-docs at cs005 — the original text is
unrecoverable; this is the reconstruction); template instances live beside the
documents or skills that own them.

**Architecture recommendation — polymorphic agent support.** Principle:
**agents declare; concerns define.** Personas stay thin (identity and
boundaries only); every behavioral concern exists once and is selected, never
redefined per agent. Components: (1) the table-template language in
portable-docs; (2) named dashboard templates (`master-dashboard` extracted from
bootstrap §3 step 5, a work-minion face, a generic-researcher face) rendered by
the bootstrap at startup; (3) a **static agent registry** replacing filesystem
discovery — one declared surface carrying existence, category, exclusions, and
each agent's dashboard/profile selection, pairwise-checked by the gate; new
agent = a row; (4) a **lifecycle base discipline** (canonical home — open
decision) with an inheritance-like, exactly-two-level hierarchy: the base owns
the spine (bind → verify → assume → render; confirm → deliver → release →
report), the `goodbye` keyword semantic defined once, and the pairing invariant
(custom setup obligates custom teardown); master = control plane (lock, admin
pass, spawn authority, board writes), minion = bound worker (binding
verification, close-out delivery, read-only vault/board); **session-profiles**
(naming chosen to avoid colliding with the managed profile) sit as leaves —
work, research — and agents select one; (5) **governance**: the persona test (a
new persona requires recorded demand — an observed, repeated pattern;
speculative variants stay bucket lines), the lumpiness rule (distinct
boundaries → persona; differing posture → profile; different task → nothing),
and cheap deletion; the mechanism is count-invariant, so the roster's ultimate
size is an emergent, governed outcome, not a design decision; (6) **migration
and compatibility**: day-one behavior preserved via fallback defaults; the
policy records in bootstrap §3 step 5 (full-listing rule, bucket line I-009,
backlog line cs006 D5) and the goodbye policy text migrate faithfully; the gate
learns the new reference classes. Open decisions: the base discipline's
canonical placement; final naming of the profile concept; sequencing
(incremental — generic-researcher with one profile constant before the full
registry — versus one batched implementation). Architecture-break verdict:
extends along the framework's own grain; persona doctrine strengthened, work
methods untouched, two re-scopings (lifecycle ownership, spawn selection), no
contradictions.

## Decisions

- The design thread's two deliverables ride in **this report** (user direction) —
  no idea record created yet; the user chose the session record as the vehicle.
  The next session may capture the thread as a full idea on the user's word.
- I-011 and I-012 are **full ideas**, not bucket lines (explicit user direction
  in both cases).
- I-010 is **Done** — the standing-collector posture ends with the close.
- `graph.json` is engine configuration per the second-brain contract's commit
  list (my dominant-nature misclassification corrected in `38f388a`).
- The generic-researcher name matches the generic-developer family pattern
  (user direction).
- Post-19:07Z writes (the guide, README edits, ideas doc, log) ride uncommitted
  per the standing pattern — commit direction pending; the attention list
  carries the item.

## Jira items

- **None touched or created.** No board writes this session: the board summary
  stands refreshed 2026-11-20T18:30:52Z and consistent; EAT-2023 remains In
  Review with Done as the user's assignment; the three ingested reports
  associate with EAT-2023 in the summary's Inbox line only.

## Follow-ups

- **The next session's startup pass ingests this report** and reconciles state.
- **The uncommitted pile** awaits commit direction (guide, README, ideas doc, log).
- **The design thread awaits capture as a full idea** (the session-record section
  above is the seed) — components, open decisions, sequencing options; the
  portable-docs table-template section is a canonical skill edit (gated
  deploy).
- **EAT-2023's Done assignment** — the user's board review (the close-out
  reminds them).
- **Brain backlog:** two reports unconverted (the extraction run's close-out,
  this report) — self-healing; the next run converts them.
- **The runtime receipts** remain: the recent-workspaces spawn-offer test
  (unexercised) and the formal fresh-session retrieval receipt (in-session
  retrievals have run).
- **gtm-customs-efiling:** `81b9320`/`4f97fd8` push direction, the cr002a
  status-log "Issued" entry, the Q1 disposition.
- **I-011/I-012** await direction (AshleyCode 0.3.7 upgrade; GitHub hosting).

## Open questions

- None blocking the next session's startup.
