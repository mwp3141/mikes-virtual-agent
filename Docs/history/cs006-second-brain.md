# cs006-second-brain — the second brain: an Obsidian knowledge store for the virtual framework

> **Status:** Closed 2026-11-20 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `second-brain` · plan: [cs006-second-brain-plan.md](cs006-second-brain-plan.md) · implementation complete on the branch (2026-11-20, thirteen task commits, `756573e`→`033527f`); merge and stage-6 close pending the user's return — two runtime receipts open (the spawn-offer test at the next spawn; the fresh-session retrieval receipt)

## Addresses

- **I-005** — [virtual-agent-ideas.md](virtual-agent-ideas.md), "A second brain for the virtual framework"
- Board tracker: **EAT-2023** (Build the second brain: persistent knowledge layer for the virtual framework)

## Overview

The framework generates knowledge continuously — session reports, the activity
log, change specs and plans, board state — but stores it as scattered
narrative: rotated logs, an inbox of processed reports, archived CSs. The
scale-shifting constitution rule *assumes* a retrieve-on-demand layer exists;
nothing today provides it. This CS builds the **second brain**: a persistent,
retrievable knowledge layer — a standalone **Obsidian vault created inside
this repository** — fed by the framework's existing outputs, organized by a
tag taxonomy that serves both the owner's browsing and agent-side retrieval,
and retrievable in-session by convention.

**In scope:**

- The store contract: the in-repo vault location, the flat note layout, the
  tag taxonomy, Obsidian property mapping, the `.obsidian\` configuration
  contract, and the generated index view.
- The vault skill: **`second-brain`**, authored from scratch repo-local
  (D14) — one skill carrying the store contract, extraction, retrieval, and
  the memory mechanics; no other skill is created (D2).
- The capture stack dissolves: `engineering-knowledge-capture` and
  `opencode-session-export` are deleted (D14, D16).
- The **extractor stream** — the sole mechanism-writer to the vault —
  converting session reports, deriving workspace entities, ingesting ad-hoc
  documents, and regenerating the index; fired by the ingestion pass's tail
  and at startup backlog, fire-and-forget (D5).
- The **workspace entity** (D7): a first-class note per workspace the
  framework touches; every repo carries both the workspace and EA-repo
  entities on one note.
- The **recent-workspaces memory** (D6): machine-local recency state,
  master-side at spawn, feeding the spawn offer.
- The read-only minion relationship: minions read the brain, never write
  (D14, D17).
- One-time conversion of the processed session reports
  (`inbox\internal\processed\`) — the only backfill (D10).
- The history-folder disposition: `Docs\history\` retires — change files are
  deleted at close with a traceability line in the activity log; git history
  is the record (D11).

**Out of scope:**

- **Change-file conversion**: archived CSs and plans stay out of the brain —
  "what did we decide and why" is served by the source control system; brain
  notes restating it would be wasted information space (D10).
- Folders or any kind-partition in the vault: the store is flat; tags are the
  only classification (D3, D4).
- An MCP retrieval surface (deferred; retrieval starts as a documented
  search convention — D8).
- Stored sequence: session order is derived from timestamps, never
  written as edges (D17).
- Raw session transcripts: the bulk-export skill is deleted (D16); the brain
  carries curated knowledge, not transcript dumps.

**Dependencies:**

- ✅ The capture stack it replaces is identified: both capture skills are
  deleted by this CS (D14, D16).
- ✅ EAT-2023 tracks the work.
- ✅ The vault location is resolved: created in this repo at `brain\` (D1) —
  no external vault, no user-named path.

## Design changes

| Decision | Choice | Why | Status |
|---|---|---|---|
| D1 | The store is a **standalone Obsidian vault created in this repo** at `brain\` — an ordinary git-versioned folder that Obsidian opens as its own vault, with its own `.obsidian\` config; not a subtree of any existing vault, no `OBSIDIAN_VAULT` channel (the path resolves repo-relative) | User direction 2026-11-20: the vault is an asset of this repo — isolated, holding its own information set; the OneDrive vault and the ecosystem-knowledge-ai folder (shown as a genre example only) contributed nothing | **Decided** |
| D2 | **One repo-local `second-brain` skill carries the whole vault concern** — store contract, extraction, retrieval, memory mechanics; no framework canonical and no separate capture/retrieve pair | Review 2026-11-19: the two drafted skills overlapped almost entirely; one skill, one contract home; the name is the class standard for subsequent brains | **Decided** |
| D3 | **The tag taxonomy — dual-duty, flat-singletons plus one nested family**: `#session-record` (renamed from `#minion-export`, 2026-11-20); `#workspace` — first-class, framework-native, outside the EA family; `#ea/repo` — the EA family, nested (`#ea/app`, `#ea/team`, … reserved for other metamodel types; `#ea-entity` retired — searching `tag:#ea` matches every child); `#reference` with optional second tag `#list` (lists are the best reference type in this brain); `#research-report` — flat, **reserved, unused immediately** (defined now, produced by no feed; first use defines its shape). Tags are the **classification of record**: dual-duty — the owner's Obsidian tag-pane browsing/filtering AND agent-side retrieval scoping; tags say *what it is*, properties say *where from* | User direction 2026-11-19 (tags) and 2026-11-20 (nested shape adopted now — the backfill is the one free moment to fix the shape; the owner browses and filters by tags, so the taxonomy is a primary navigation surface); the one-note-multiple-tags precedent held from the card review | **Decided** |
| D4 | **Flat vault + generated index**: all notes at vault root — kind is never expressed by folder (a folder partition would duplicate the tags' job for a consumer that does not exist); a single generated `index.md` (frontmatter `generated: true`) is the orientation layer — note counts by tag, the workspace directory (name, repo/non-repo kind, `remote:` for repos, last-used, session count), the twelve most recent session records, reference/research counts — regenerated wholesale by every extraction run; **presentation, never truth**: fully derivable from the notes, never hand-edited, staleness breaks nothing; an `attachments\` seam exists only if non-Markdown material ever arrives | The owner browses by tags, not folder trees; the index is the context-size regulator — a session orients without bulk reads; flat maximizes unification of information | **Decided** |
| D5 | **Two process streams; duty separated, timing coupled**: stream 1 — the administrator (ingest → activity log → board) unchanged, the log its output; stream 2 — the **extractor** (`second-brain`), the sole mechanism-writer to the vault, consuming the same processed reports. The ingestion pass's tail **fires the offloaded background extraction run — fire-and-forget**: no await, no findings incorporated into the pass; the run's record is the vault's git diff; failures surface only as self-healing backlog at the next startup check. Additional triggers: startup backlog (idempotent re-run) and on-demand (ad-hoc, research). The administrator performs no extraction, formatting, or vault work | User direction 2026-11-19 (two streams) and 2026-11-20 (aligned timing, still async — the decoupling was about duty and context, not clock; the pass costs one launch line); the executor offloads to a spawned background session, keeping the master's context receipt-sized | **Decided** |
| D6 | **The recent-workspaces memory** (renamed from recent-folder-locations): machine-local `.state\recent-workspaces.json`, written **master-side at spawn** — entries: path, last-used, count; the spawn offer reads it and resolves workspace notes best-effort (a spawn with no converted report yet still offers correctly by path), most-recent/frequent first, falling back to asking. It points at workspace entities; it is **not** a brain entity | Carried from the idea (via cs003); machine-local operational state, not knowledge — the spawn event is the recency signal and the master is in-repo; minion-side writes would violate the read-only doctrine | **Decided** |
| D7 | **The workspace entity — first-class, extractor-derived**: one note per workspace the framework touches, created from the first session report bound to it. Every repo carries **`#workspace` + `#ea/repo` on one note** — encapsulate per subject, not per altitude (a repo is one thing at two altitudes; none is "the real one"); the note holds two cohesive sections: **operational** (path(s), kind, launch history, EAT keys, key docs) and **enterprise** — the mapping **anchor** (objective identity: `remote:` URL + name) plus EA observations from this brain's own work, **bounded**: the complete body of EA entities lives in the ecosystem knowledge base; this brain is not an EA repository. Non-repo workspaces carry `#workspace` alone. **Why repos are here**: the framework's most frequent point of contact and the most objectively definable entity for decomposing and mapping the enterprise — repo-keyed data maps to any credible ecosystem model; repos are the join key, not a destination | User direction 2026-11-20; the one-note-two-tags precedent (D3's card review) extended; the objective-identity requirement (`remote:`) is what makes the mapping guarantee real — a path is machine-local and mutable | **Decided** |
| D8 | **Retrieval = a documented search convention** — synchronous, inline, in the asking session; **algorithm-class** (single-actor deterministic recipe; "workflow" remains the house word for the escalation artifact if a repeated multi-step pattern ever earns one). The recipe: start at the index → scope by tag/property → read the self-contained notes → answers cite note references. **Out-of-band enrichment owns findability** (the extractor's tags, properties, index prepaid at capture); **inline retrieval owns the answer** (only the asker knows the question — answers cannot be precomputed). Sessions — including minions in other repos, read-only — search the plain-Markdown vault directly; no MCP surface yet | D9 doctrine — don't build process ahead of use; the user's EA classification (algorithm, not workflow) recorded 2026-11-20; the convention is the context-size discipline applied by judgment | **Decided** |
| D9 | **Write discipline stays thin**: capture only what the framework already produces (reports, workspaces, ad-hoc on request); no new capture rituals; migrated skills never drive unperformed process | The cs005 current-practice doctrine (D9 there) governs this CS too | **Decided** (carried) |
| D10 | **Conversion scope: session reports only.** The processed collector reports convert near-verbatim (they are already curated summaries). **Archived CSs and plans do not convert** — that concern is handled by the source control system; brain notes restating change files are a waste of information space. Fidelity principle: **the brain stores knowledge; git stores documents — conversion distills by the source's nature** | User direction 2026-11-20, rejecting both whole-document and distilled change-file notes; corroborated by the repo's own commit series (every CS lifecycle recoverable from commit messages) | **Decided** |
| D11 | **`Docs\history\` retires — delete + traceability line.** The folder-retirement premise (the brain carries the CSs) is void; the no-preservation-copies posture is instead applied fully: at implementation the archived files are deleted from the working tree (git history retains the text); the `portable-sdlc` **stage-6 disposition becomes: delete the change files at close and write a traceability line in the activity log** — source (CS/plan id, branch), timing (merge/close date), disposition ("removed; text in git history"); the ideas doc's Done callouts keep naming CS and merge date; dead `history\` links become plain references | User direction 2026-11-20 ("just maintain some traceability in a log — source and timing, etc."); three reinforcing traces remain: log line, git, ideas callout | **Decided** |
| D12 | **Ad-hoc ingestion in scope**: the brain ingests informational documents on demand, outside the structured feeds; tagged `#reference`, optionally `#list`; curated at intake | User direction 2026-11-19; tag settled 2026-11-20 | **Decided** |
| D13 | **The store must never become a second unqueryable dump** — retrieval is the point, not storage; every capture path lands notes retrievable by the D8 convention — now enforced structurally: one search space (flat), non-null associations (D17), and the prepaid enrichment layer | The activity log's lesson; the idea's constraint | **Decided** (carried) |
| D14 | **`engineering-knowledge-capture` is deleted; `second-brain` is authored from scratch, repo-local**: the capture skill is deleted outright (canonical + home copy); the brain skill is authored fresh in this repository's `.agents\skills\second-brain\` — not a canonical, not deployed. Unique to this vault, so only this repo's sessions see it (other repos' sessions lose it — intended). **The name is the standard**: `second-brain` is the framework's standard skill name for a project's knowledge brain — the contract is per-instance. **The minion relationship**: the card/memory duties originally drafted for `virtual-minion-bootstrap` are replaced by **one line** in the deployed skill — the brain's location and its read-only status for minions; without it, other repos' sessions have no way to find the vault | User direction 2026-11-19, revised in review (from-scratch over retrofit); the read-only doctrine 2026-11-20 ("they must be read only to the vault") | **Decided** |
| D15 | **The activity log and the vault are distinct, and both are needed** — the log is the record of virtual-agent actions (stream 1's output, in-repo); the vault is the knowledge repository (stream 2's). No feed, index, or replace between them. **Stream priority**: the administrator stream holds the **highest priority and the SLA**; the extraction stream is background best-effort — timed to ingestion's cadence but never competing with it: extraction never delays a pass, never blocks session close | User review direction 2026-11-19; priority doctrine 2026-11-20 | **Decided** |
| D16 | **The capture stack dissolves — `opencode-session-export` is deleted too** (canonical with `scripts\sync_sessions.py` + the home copy): unused in practice (its one run was the migration smoke test), its bulk raw-transcript function is superseded by the brain's curated extraction, and its schema-note referenced the now-deleted capture skill | User review direction 2026-11-19 | **Decided** |
| D17 | **Relationships and referential integrity**: every session record carries exactly one association — `workspace:` (wikilink property), **non-null**: every session has a working directory, so every session binds somewhere (a research session binds to wherever it ran). The separate `repo:` property is struck — whether the work was repo work is the **target note's `#ea/repo` tag** (type comes from the target, never a parallel field). Associations **must resolve** — no dangling links; the extractor creates the workspace note on first reference (a record whose target is missing is a conversion bug). **Sequence is derived, never stored**: no session-to-session edges; order comes from `captured` timestamps and workspace grouping; the index presents recency. The reverse directions (a workspace's sessions, a repo's history) are **Obsidian backlinks — never written** | User direction 2026-11-20 ("these relationships are required; can't be null"); the parallel-field argument is the same one that rejected folders | **Decided** |
| D18 | **The `.obsidian\` two-list contract**: **commit** the engine/material list — `app.json` (attachment folder location), `core-plugins.json` (the design depends on tag pane, backlinks, and search being enabled everywhere), `community-plugins.json` + `plugins\**` (capabilities and their settings), behavioral plugin configs, `graph.json`; **ignore** the desktop-UI list — `workspace*.json`, `appearance.json`, `hotkeys.json`, panel-state files, `snippets\`. Unlisted files go by **dominant nature** (a mixed file commits if its behavior dominates) | The vault's behavior must be identical on every machine; tab-churn stays local; user delegation 2026-11-20 ("apply your best judgement") | **Decided** |

### Sequencing

Single-repo CS; no cross-repo dependencies. Internal order matters only for
D11: the backfill (D10 — reports only) lands before `Docs\history\` retires,
and the stage-6 disposition edit ships in the same CS so the methodology and
the store change together. cs006's own close (stage 6) runs under the **new**
disposition: its CS and plan are deleted at close with the traceability line —
the first CS to close that way.

## Skills created and/or modified

### Deleted

- **`engineering-knowledge-capture`** — deleted outright (the canonical
  `Tools\user\skills\engineering-knowledge-capture\` and the home copy). Git
  history and the archive retain the text. Its proven discipline is **mined
  as design input**: the suitability check, the safety rules (no secrets, no
  raw-chat dumps, uncertainty marked rather than invented, never a guessed
  vault), and the anti-transcript-pile guard.
- **`opencode-session-export`** — deleted outright (see D16). Raw transcripts
  stay out of the store; the `opencode.db` read path survives in git history
  if ever needed. The reference sweep covers its name.

### Created (repo-local, D14)

- **`second-brain`** — authored **from scratch** as a repo-local skill
  (`.agents\skills\second-brain\`):
  - the **store contract** — the in-repo vault location (D1), flat layout
    and index (D4), the tag taxonomy (D3), property mapping, note formats
    (source filenames preserved, humanized H1), the `.obsidian\` two-list
    contract (D18), and the safety rules mined from the deleted capture
    skill (no secrets, no raw-chat dumps, uncertainty marked, never a
    guessed location — here fixed, not guessed);
  - the **extraction workflows** — report conversion (`#session-record`,
    near-verbatim), workspace create/update (one note, both tags, two
    sections, `remote:` anchor — D7), ad-hoc ingestion (D12), research
    reports (reserved), index regeneration (D4);
  - the **retrieve side** — the documented search convention (D8);
  - the **recent-workspaces memory mechanics** (D6) — the format and offer
    logic the master-side write follows;
  - the **execution contract** for offloaded runs (D5) — fire-and-forget,
    idempotent, backlog-tolerant.
  Counts after both deletions: canonicals 28 → 26, home 29 → 27, repo-local
  skills 4 → 5; this repo's advertised count 34 → 33; other repos' sessions
  no longer see either capture skill (intended).
  Frontmatter and references conform to the repo-local skill convention.

### Modified

- **`virtual-agent-bootstrap`** (§5 spawn, repo-local) — the location offer
  reads the recent-workspaces memory and resolves workspace notes
  best-effort: most-recent/frequent first, falling back to asking; the
  ingestion pass's tail fires the offloaded extraction run (fire-and-forget);
  the startup report's inbox check also detects unconverted backlog.
- **`virtual-minion-bootstrap`** (canonical) — **one line**: the brain's
  location and its read-only status for minions. Deployed hash-verified.
- **`portable-sdlc`** (canonical) — the stage-6 disposition: delete the
  change files at close and write the traceability line in the activity log
  (D11); the stage cross-reference map gains the `second-brain` rows
  (stage-1 board intake feeds the reports the extractor consumes; stage-6
  close writes the traceability line).

Deliberately **absent** from this list: `virtual-administrator`. Its stream
(ingest → activity log → board) is unchanged — the log is that stream's
output, and the vault stream belongs to the extractor (D5). The
administrator carries no knowledge extraction or formatting, and the pass's
only new duty is one fire-and-forget launch line.

## Implementation

- [x] **Batch 1 — the `second-brain` skill and store contract:** delete
      `engineering-knowledge-capture` and `opencode-session-export`
      (canonicals + home copies; counts verified; gate GREEN) and author the
      repo-local `second-brain` — the store contract first (D1, D3, D4,
      D18, index spec, safety rules), with the other four parts specified in
      skeleton; frontmatter and references conform to the repo-local skill
      convention.
      *(Executed: `756573e` + `2af992e` + `e3720c5` — pre-deletion hashes
      verified identical; counts 28→27→26 / 29→28→27; repo-locals 4→5.)*
- [x] **Batch 2 — the extractor's capture paths:** the extraction workflows
      authored — report conversion (frontmatter → properties,
      `#session-record`, near-verbatim), workspace create/update (one note,
      both tags, two sections, `remote:` anchor), ad-hoc ingestion, index
      regeneration — triggered per D5 (pass-tail fire-and-forget, startup
      backlog, on-demand), never inside the administrator's pass.
      *(Executed: `d6d448a`.)*
- [x] **Batch 3 — spawn-flow integration:** the recent-workspaces memory and
      offer logic in `virtual-agent-bootstrap` §5; the read-only location
      line in `virtual-minion-bootstrap` (deployed hash-verified).
      *(Executed: `e3f684b` + `24ad6d9`.)*
- [x] **Batch 4 — retrieval:** the documented search convention authored;
      validated against real questions ("what did we decide about X in repo
      Y" via git, "what is repo Y's owning team" via the vault).
      *(Executed: `95ee240` + Task-10 validation — index-alone orientation,
      workspace scope 13/13, `#ea/repo` scope 4/4.)*
- [x] **Batch 5 — backfill conversion:** the one-time converter over
      `inbox\internal\processed\` (reports only — D10); idempotent per
      source filename; dry-run mode; the vault created and populated; index
      regenerated.
      *(Executed: `a55df63` + `3faa8e8` — 42 session records + 4 workspace
      notes + index; two converter defects caught by dry-run and
      verification, fixed, vault regenerated clean.)*
- [x] **Batch 6 — methodology disposition and folder retirement:** the
      `portable-sdlc` stage-6 edit (delete + traceability line); remove
      `Docs\history\` after the backfill verifies; ideas-doc history links
      become plain references; reference sweep.
      *(Executed: `d82a3b9` + `a455dd2` — the sweep extended same-class to
      the README, design doc, `generic-developer`, `writing-plans`, and
      `portable-docs`' location convention; three canonicals deployed
      hash-verified.)*
- [x] **Docs (at merge):** ideas doc (I-005 → Done with the callout; the
      `#minion-export` → `#session-record` rename recorded in the
      tag-decisions bullet); virtual-agent-design.md (the store in the
      component view, a decision row, the canonical enumeration 28 → 26);
      ashleycode-integration.md (the capture-stack rows — both deletions);
      no profile deltas — no profile-change-ledger rows (verified: no cs006
      commit touches a profile path); README (documentation list, cs006 in
      the history list); the kanban summary and attention list as admin
      collateral.
      *(Executed: `033527f` — the design/integration/README folds landed;
      the `#session-record` rename recorded in the ideas doc at `a455dd2`.
      Residual for stage-6 close: the ideas-doc I-005 Done callout, the
      README history-list sweep of cs006 itself, and the admin collateral
      — the administrator's pass owns those.)*

## Migration scripts

- One-time converter: `Tools\scripts\convert-to-brain.ps1` — converts
  processed session reports into vault notes (properties + tags per D3/D7);
  creates workspace notes on first reference; idempotent per source filename
  (existence check — no ledger); a dry-run mode prints the mapping before
  writing; regenerates the index. One code path serves both the backfill and
  the stream-triggered runs.

## Manual procedures

- [ ] **Post-implementation retrieval receipt:** in a fresh opencode session,
      retrieve a known fact from the store (a workspace's owning team from
      its enterprise section, a session's key finding) and record it — the
      brain is only real if retrieval works.

## Validation

- [x] Gate GREEN, exit 0, after every canonical-touching batch.
      *(Every batch's commit carries its gate receipt.)*
- [x] Hash-verified deployment for every canonical change (`portable-sdlc`
      and `virtual-minion-bootstrap`); repo-local skills verified in-repo by
      the gate.
      *(Plus the sweep's `portable-docs`, `writing-plans`,
      `generic-developer` — all identical hashes, `a455dd2`.)*
- [x] Backfill: every processed report present in the store, correctly
      tagged and property-mapped (spot-check + count match); **negative
      check: zero change-file notes** — no CS/plan content in the vault.
      *(42/42; counts 21+13+5+3=42; zero cs-named files; `3faa8e8`.)*
- [x] Workspace derivation: a repo's first report creates its workspace note
      with both `#workspace` and `#ea/repo`; a non-repo workspace note
      carries `#workspace` alone; every `workspace:` link resolves.
      *(All four workspaces repo-typed, remote-anchored; zero dangling.)*
- [x] Index: regenerated after every run; its counts match the actual notes.
      *(42/4/0/0 verified against the vault.)*
- [x] `.obsidian\`: the two-list contract honored — config committed,
      UI-state ignored.
      *(The ignore list enforced by `brain\.gitignore`; the config side
      verifies at the first Obsidian open of the vault.)*
- [ ] Recent-workspaces memory: a spawn offer lists recent workspaces from
      the memory; a first-time workspace falls back to asking.
      *(Open — runtime receipt: the memory is written master-side at the
      next spawn; the offer logic is authored and gated.)*
- [ ] Retrieval receipt (manual procedure above) recorded.
      *(Open — fresh-session receipt; the in-session half passed in Task
      10: index-alone orientation, workspace scope, tag scope.)*
- [x] History-folder retirement: links retargeted, folder removed, reference
      sweep clean (historical mentions excepted).
      *(`a455dd2`; the folder is gone; remaining mentions are the CS/plan's
      own disposition text, historical records, and the ideas doc's
      superseded 2026-11-19 direction bullets.)*

## Open questions

All resolved in the grill of 2026-11-20:

1. ~~**Branch name.**~~ Resolved: `second-brain`.
2. ~~**Vault location.**~~ Resolved (D1): a standalone vault created in this
   repo at `brain\` — an asset of this repo, not an existing vault.
3. ~~**Skill shape.**~~ Resolved (D2, 2026-11-19).
4. ~~**Ad-hoc tag.**~~ Resolved: `#reference`, with optional `#list`.
5. ~~**Repo card shape and trigger.**~~ Superseded by the workspace entity
   (D7): extractor-derived from the first report; two sections; repos carry
   both tags on one note.
6. ~~**Retrieval mechanism.**~~ Resolved (D8): the documented convention;
   algorithm-class; MCP deferred.
7. ~~**Raw session exports.**~~ Resolved (D16): outside the brain.
8. ~~**Activity log relationship.**~~ Resolved (D15): distinct, both needed.
9. ~~**Note filenames.**~~ Resolved: source filenames preserved; humanized
   title in the H1.
10. ~~**Extractor trigger moments and executor.**~~ Resolved (D5): the
    ingestion pass's tail, fire-and-forget; startup backlog; on-demand;
    executor is a spawned background session bound to this repo; inline only
    for single trivial ad-hoc items.
