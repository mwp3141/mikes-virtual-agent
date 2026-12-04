---
name: second-brain
description: Use when a session needs the framework's knowledge brain - applying the store contract, extracting knowledge into the vault (session reports, workspace entities, ad-hoc documents, analysis artifacts), retrieving from it by convention, or running the offloaded extraction stream. Triggers include "second brain", "the brain", "the vault", "extract", "convert reports", "workspace note", "backfill".
metadata:
  category: knowledge
  triggers: second brain, the brain, the vault, extract, extraction run, convert reports, workspace note, repo card, backfill, retrieve from the brain, analysis artifact, analysis report
---

# Second Brain

This skill carries the whole vault concern for this repository's second brain:
the store contract, the extraction workflows, the retrieval convention, the
recent-workspaces memory mechanics, and the execution contract for offloaded
runs. The contract below is the law of the store it governs; everything the
brain holds is written through this skill's paths and nothing else.

## 1. The store contract

### The vault

- Location: `<repo>\brain\` — a **standalone Obsidian vault**: an ordinary
  git-versioned folder inside this repository that Obsidian opens as its own
  vault, with its own `.obsidian\` configuration inside it.
- The path resolves **repo-relative**. It is never guessed and never
  external — no environment variable, no user-named path.
- The vault is **isolated**: it holds this framework's knowledge and nothing
  else. It is not a subtree of any other vault and shares none.

### Flat layout

- All notes live at the vault root. **Kind is never expressed by folder** —
  the tag taxonomy is the only classification system.
- An `attachments\` folder exists only if non-Markdown material (images,
  PDFs) is ever ingested; it is a binaries seam, not a kind partition.
- An `artifacts\` folder holds text artifacts: the **source-material seam**
  (cs013) — raw text preserved **byte-identical**, taxonomy-free by
  construction (no frontmatter, no tags, no properties), full-text
  searchable (search reaches the files), graph-excluded via the committed
  filter (`-path:artifacts`). Created lazily by the first artifact. The
  size-policy escape (cs013): for secrets/credentials that must never land
  in the vault, and genuinely enormous material, the session ships a
  reference note alone with a `source:` pointer to where the material
  lives — never a mechanical rejection. No size gate, no threshold; the
  ship decision is the judgment.

### The tag taxonomy — the classification of record

| Tag | Kind | Meaning |
|---|---|---|
| `#session-record` | document kind | an extracted collector session report |
| `#workspace` | thing-type (framework-native) | a workspace the framework has touched — the machine-local operational footprint |
| `#ea-entity/repo` | thing-type (EA family, nested) | the EA repo entity — a **remote-anchored** repository record (`repo-<name>.md`), schema per the `enterprise-architect` skill's Repo-record definition. `#ea-entity/app`, `#ea-entity/team`, … are reserved for other metamodel types; searching `tag:#ea-entity` matches every `#ea-entity/*` child |
| `#analysis-report` | document kind | the refined output of an analysis session — authored once, immutable after conversion (cs010); standalone since cs013 (the `#reference` family dissolved) |
| `#artifact-summary` | document kind | the knowledge record for one preserved artifact — one per artifact, flat at the vault root (cs013); the summary is the note's substance, the artifact is the evidence it cites |

- **The bare family prefix is never a tag.** `#ea-entity` exists only as a
  prefix in queries: `tag:#ea-entity` matches every child even when no note
  carries the bare tag. The `#reference` family dissolved at cs013 —
  `#analysis-report` stands alone.
- **Naming doctrine:** a tag's hyphen is a productive compound joiner (content words
  fused into one concept — `session-record`, `analysis-report`); loanword orthography
  (`ad-hoc`) is rejected as a different meaning of the same character inside one
  taxonomy. Family prefixes are full compound nouns naming the kind. The rule
  lands fully at cs013: form-words (`list`, `report` as packaging) and
  function-words (`reference` as purpose) are evicted — kinds remain.

- **Dual duty:** the taxonomy serves the owner's Obsidian tag-pane browsing
  and filtering AND agent-side retrieval scoping. It is a primary navigation
  surface, not an implementation detail.
- **Tags are the classification of record.** Folder placement, if it ever
  exists, is presentation and may drift without harm; tags carry the truth.
- Tags say *what it is*; properties say *where from*.
- Tags are attributes, not note kinds. Since cs007 the workspace and repo
  records are **separate notes** — a repo note carries `#ea-entity/repo` alone;
  its workspace note carries `#workspace` alone.

### The record classes

- **The workspace note** (`<name>.md`, named for the workspace's folder —
  a **dot-prefixed folder name normalizes**: the leading dot strips from the
  note name (cs012 — dot-files are invisible in Obsidian), while the `path:`
  property and the body Path line keep the true dotted path)
  carries **generic-folder information only** — the facts any folder could
  have regardless of its organization or contents: path, `kind:` (`repo`,
  `folder`, or `locationless` — the third set by the binding, never derived
  from a path test), `first-captured:`, `last-used:`,
  `sessions:`, and the `repo:` link when a repo note exists. Its body keeps
  a **readable launch-history line**, derived in the same update that
  recomputes `last-used`/`sessions` (one source of truth: the vault's own
  session records), plus a derived **Recent sessions** section — the
  workspace's 5 most recent session records as aliased wikilinks
  (`[[<record>|<title>]]`), most recent first, regenerated every run. The
  recent-5 window is the one side's visible slice of the one-to-many
  workspace↔sessions relationship (cs007 D19, amending cs006 D17's
  reverse-direction doctrine): titles are the thematic anchors for the
  workspaces→sessions retrieval flow, and the full enumeration remains
  Obsidian backlinks — never written. The workspace is the machine-local
  operational footprint (path-bound, per-clone) and must stay fully
  functional standalone — a missing or stale `repo:` link never breaks a
  workspace's operational duties; the spawn-offer resolution and the
  recent-workspaces memory point at workspace notes by their plain names.
  **The locationless exception (cs010):** one shared note, `locationless.md`,
  flat at the vault root, kind `locationless` — it binds by question rather
  than by path, carries no `path:` property (omitted, never invented) and no
  `repo:` link (identity-gated on remotes; there is none), and its body
  states the binding (`- Binding: by question - no location.`) in place of
  the Path line. The binding rule: a session binds to a workspace when that
  workspace contains relevant context for the work; otherwise it binds
  locationless. The note still accumulates its own launch history and
  `sessions:` count from its session records — no path, but "sessions ran"
  is still history — and it never enters the path-keyed recent-workspaces
  memory. A state-named pool by nature: named children emerge only if
  locationless work ever stratifies into domains.
- **The repo note** (`repo-<name>.md` — `<name>` is the **normalized workspace
  name**: a dot-prefixed workspace strips its dot from the repo-note filename
  too (cs012), while the `remote:` property keeps the true URL, a dot in the
  remote path untouched) is the **EA entity record** for the
  repo — schema defined by the `enterprise-architect` skill (its Repo-record
  definition). **Identity-gated on the remote:** a repo note exists only
  when a remote anchors the repository (the objectivity requirement — a
  remote URL is objective; a local folder name is not). A local-only
  repository has no repo note until it gains a remote; a workspace that
  gains a remote gets its repo note at the next run. The note body is a
  **generated snapshot** — characteristics regenerate every run; curated
  content (Relationships entries, Key docs) is preserved across
  regeneration; **no change history lives in the repo note** (the work's
  history is the linked session records). Multi-clone: workspaces whose
  remotes match link to the same repo note.
- **The analysis report** (`analysis-<timestamp>-<project>-<slug>.md`,
  `#analysis-report`, cs010; standalone tag since cs013) is the **refined
  output of an analysis session**, authored for human **and** machine
  consumption.
  *Authored once, at the only moment the refined form exists:* authored at
  analysis-close in the analyst session, gated by the optionality criterion
  (bounded, decision-relevant output — not every session earns one);
  live-reviewed in the analyst's window (corrections fold in before the
  artifact travels); posted as an artifact post; converted by the run into
  `brain\<same-filename>.md`. **Immutable thereafter** — the structural
  difference from every other class: workspace/repo notes are *generated*
  (regenerated per run), session records are *converted* (near-verbatim),
  the analysis report is **authored** — the mechanism never rewrites it,
  and no update path exists; owner edits remain welcome outside the
  mechanism. Re-analysis of the same question produces a new note; the
  `question:` property groups the series; no supersession machinery until a
  second instance exists. The class semantics are load-bearing: *analysis*
  is guided, solution-oriented work — findings organized toward the decision
  served — inherited from the `generic-analyst` persona's posture;
  question-anchored structure; exhaustive enumeration out of scope; an
   unbounded-discovery practice would earn its own class later, never inherit
   this one. Body shape (the human read): the question in full context →
   method/scope (examined vs. excluded; the solution-oriented bias made
   explicit) → findings organized toward the decision served → options →
   recommendation → limitations (uncertainty marked, never invented).
   Supplemental material from the same session ships as **artifacts**
   (cs013), never as second analysis reports — one report per question per
   session; re-runs are new reports, supplements are artifacts.
- **The reference note** (`<slug>.md`, `#artifact-summary`, cs013; link
  configuration cs014) is the **knowledge record for one preserved
  artifact** — one per artifact, flat at the vault root. The artifact is
  the evidence; the note is the knowledge: the note is **always linked to
  the session that created it** (`session:` — a wikilink resolved from the
  post's `session:` id against the vault's session records; omitted when
  unresolvable, never invented) and carries exactly one contextual anchor
  (cs014's exclusive either/or): a **set member** (its slug appears in an
  analysis report's `artifacts:` list) links to the analysis report
  exclusively — through the existing backlink mechanism, no reciprocal
  property, and **no `workspace:` property**; a **standalone** artifact's
  link configuration is identical to an analysis report's — `workspace:`
  (derived from the post's `project:`, non-null, `[[locationless]]`
  included) plus `session:`. Plus `artifact:` (a wikilink to its seam
  file), `source:` (the artifact's original lineage path), `captured:` —
  and summary explanation(s) in the body (the post's `title:` becomes the
  H1, the `summary:` the body — missing values omitted, never invented).
  Authored-once like the analysis report. The chain is analysis → reference
  → seam; the set relationship lives on the analysis note's `artifacts:`
  list and reaches the reference note through backlinks — no reciprocal
  link is written. The **standalone lift** (the grab flow, cs013): the
  artifact post is **any-session transport**, not analyst-only — a
  developer minion's in-session grab (`project:` = the workspace it works
  in, no analysis report) is the standalone use of the same post; the
  analyst's set-shipment is the analysis-flavored use.

### Property mapping

- **Session records** (`#session-record`): `project`, `session`, `captured`,
  `agent`, `source` (the repo-relative path of the processed report) —
  mapped from the report's frontmatter; a missing value is
  omitted, never invented. Project values **normalize at the mechanism
  boundary** (cs012): a dot-prefixed project value (`.platform`) binds to the
  dot-stripped workspace, in the `project:` property and the `workspace:`
  link alike. Plus `board-keys:` — the `T-###` keys mined
  from the report body (sorted, deduplicated; omitted when none); plus
  `workspace:` — a wikilink property to the session's workspace note,
  **non-null**: every session belongs to a workspace. The property says
  **what the work belongs to**, not where the process ran (cs010): a
  question-only session binds to `[[locationless]]`, and the incidental
  run-location stops masquerading as the binding. Inbox lifecycle state
  (`status`) is never copied into a knowledge record — it lives in the
  inbox record the `source:` property points at.
- **Workspace notes** (`#workspace`): `kind` (`repo`, `folder`, or
  `locationless` — the third set by the binding), `path` (omitted for the
  locationless kind, never invented), `first-captured`, `last-used`,
  `sessions`, and `repo:` — a wikilink property to the workspace's repo
  note, present only when the repo note exists. The body's Operational
  section carries the path — or, for the locationless kind, the binding
  line — and the derived launch-history line.
- **Repo notes** (`#ea-entity/repo`): `remote:` — the objective identity anchor,
  observed from `origin` at capture and updated when it changes (the
  filename never changes with it); `board-keys:` — the aggregate across the
  repo's linked workspaces' session records. The body carries the
  **Characteristics** section (remote, board keys, key docs) and the
  **Relationships** section (the enterprise-architect schema's slots:
  realizes Application/Component, serves Domain, built on Software).
- **Analysis reports** (`#analysis-report`, cs010; standalone since cs013):
  `question:` (short form), `workspace:` (derived from the post's project,
  `[[locationless]]` included), `session:` — a wikilink to the producing
  session record, resolved by matching the post's session id against the
  vault's session records and omitted when unresolvable, `artifacts:` —
  the set's reference notes as wikilink list items, copied from the post
  when present (cs013), `source:` (the processed artifact post),
  `captured:`, `agent:`, `board-keys:` (mined from the body; omitted
  when none).
- **Reference notes** (`#artifact-summary`, cs013; cs014): `session:` —
  always, a wikilink to the creating session's record, resolved from the
  post's `session:` id against the vault's session records and omitted
  when unresolvable (never invented; `source:` is never consulted to
  resolve a session); plus exactly one contextual anchor — a set member
  (claimed by an analysis report's `artifacts:` list) carries **no
  `workspace:`** (the analysis-report link is the exclusive anchor, via
  backlinks) and a standalone carries `workspace:` (derived from the
  post's `project:`, non-null, `[[locationless]]` included) — the
  analysis-report shape (cs014 amends cs013's non-null workspace rule:
  the never-unanchored guarantee belongs to the link configuration, not
  to a single property); `artifact:` (a wikilink to the seam file — the
  identity binding), `source:` (the artifact's original lineage path —
  the post's declared lineage when it carries one, else the artifact
  post), `captured:`. The body carries the authored `title:` as the H1
  and the `summary:` beneath it; missing values omitted, never invented.

### The cross-reference convention (cs007)

- **Record-to-record links are frontmatter wikilink properties, within
  this vault only.** The `workspace:` link on session records, the `repo:`
  link on workspace notes, the `session:` link on analysis reports **and
  on reference notes** (cs014 — the reference note's session link
  completes the chain: session → analysis → reference → seam), the
  `artifacts:` list (analysis → its reference notes) and the `artifact:`
  link (reference → its seam file) are the pattern (cs013 completes the
  chain analysis → reference → seam); future entity types (the
  `#ea-entity/*` reservation) reuse it.
- **External references are plain values or URLs in properties** — board
  keys as plain `T-###` keys, remotes as URLs. No cross-vault links;
  the ecosystem-KB relationship stays decoupled.
- **Body text stays self-contained prose** — the store's self-containment
  rule is untouched; links live in properties, never as body dependencies.
- Obsidian's backlinks cover the reverse direction; no reciprocal links
  are written.

### Note formats

- **Source filenames are preserved** on converted and ingested notes — the
  filename is the identity binding note to source, and the converter's
  idempotency check is filename existence.
- The **H1 carries the humanized title**; the file carries the lineage.
- Every note is **self-contained**: readable without dragging in other
  notes, traceable to its source.

### The `.obsidian\` contract

Two lists, by file; an unlisted file goes by **dominant nature** (commits if
its behavior dominates):

- **Commit (engine / materially important):** `app.json` (attachment folder
  location), `core-plugins.json` (the design depends on tag pane, backlinks,
  and search being enabled everywhere), `community-plugins.json` and
  `plugins\**` (capabilities and their settings), behavioral plugin configs
  (`templates.json` and the like), `graph.json`.
- **Ignore (desktop UI affecting):** `workspace*.json`, `appearance.json`,
  `hotkeys.json`, panel-state files (`backlink.json`, `outline.json`, …),
  `snippets\`.

The vault's behavior must be identical on every machine; tab-churn stays
local. The enforced form is `brain\.gitignore` carrying the ignore list.

### The index

- One `index.md` at the vault root; frontmatter `type: index` and
  `generated: true`.
- Contents: note counts by taxonomy tag; the **workspace directory** (each
  workspace: name, kind (`repo`/`folder`/`locationless`), `last-used`,
  session count); the **repo directory** (each repo note: name, remote); the
  **twelve most recent session records** (title, date, workspace); the
  document-kind counts (`analysis-report`, `artifact-summary`) and the
  seam-count **Artifacts** line (the seam is taxonomy-free, so no tag count
  can see it; zero when the folder is absent) (cs013).
- Regenerated **wholesale** by every extraction run — never hand-edited.
- **Presentation, never truth:** fully derivable from the notes; staleness
  breaks nothing.

### Safety rules

- No secrets go into notes.
- No raw-chat dumps — the brain carries curated knowledge, not transcripts.
- Uncertainty is marked, never invented — a missing fact is omitted, not
  guessed.
- The vault location is fixed by this contract; never write to a guessed or
  external location.

## 2. Extraction workflows

The extractor consumes the same source material the administrator's pass
consumes — the processed collector reports in `inbox\internal\processed\` —
and is the **sole mechanism-writer** to the vault.

### Report conversion

- **Input:** a processed collector report (`inbox\internal\processed\*.md`).
- **Routing (cs010/cs013):** the post's frontmatter `kind:` is the router of
  record — `analysis-report` takes the artifact conversion path below;
  `artifact` takes the artifact transport path (cs013); everything else
  (including kind-less posts, the grandfathered default) converts as a
  session record here.
- **Output:** a note at `brain\<source-filename>` — the source filename is
  preserved; if the target already exists, **skip** (idempotent — the
  existence check is the whole ledger; no mapping table, no state file).
- **Body:** near-verbatim — the collector report is already a curated
  summary; the humanized H1 comes from the report's title.
- **Frontmatter:** tags `[session-record]`; properties mapped from the
  report's frontmatter (`project`, `session`, `captured`, `agent`) plus
  `source` (the repo-relative path of the processed report) and the mined
  `board-keys:`; a missing value is omitted, never invented; `workspace:`
  set to the report's project/repo as a wikilink — **non-null** (every
  session belongs to a workspace; a question-only session binds to
  `[[locationless]]` — the reserved binding name).

### Artifact conversion (cs010)

- **Input:** a processed artifact post — an `analysis-report`-kinded
  internal post (the analyst's artifact at close; transport per the
  `virtual-session-collector` contract).
- **Output:** a note at `brain\<same-filename>` — filename identity
  binding, as with session records; if the target already exists, **skip**.
- **Write-once — the authored-once rule:** the note is written once and
  **never rewritten by the mechanism**; no update path exists (the owner's
  edits in Obsidian are outside the mechanism and are never overwritten).
  Re-analysis of the same question produces a new note; the `question:`
  property groups the series.
- **Frontmatter:** tags `[analysis-report]`; `question:` copied from the
  post; `workspace:` derived from the post's `project:`
  (`[[locationless]]` included); `session:` resolved by matching the
  post's session id against the vault's session records and **omitted when
  unresolvable**; `artifacts:` copied from the post's list when present
  (cs013); `source:`, `captured:`, `agent:`, mined `board-keys:` — a
  missing value is omitted, never invented. Inbox lifecycle state
  (`status`) is never copied.
- **Body:** verbatim — the authored content travels untouched.
- **Excluded from workspace derivation:** artifact posts never join the
  workspace grouping, launch-history ranges, session counts, or repo-note
  board-key aggregates — those derive from session posts only.

### Artifact transport (cs013)

- **Input:** a processed artifact post — a `kind: artifact` internal post
  (the analyst's set-shipment at close, or any session's in-session grab;
  transport per the `virtual-session-collector` contract).
- **Output:** the seam file `brain\artifacts\<post-filename>` — the post's
  body written **byte-identical** (the filename is the identity binding and
  the idempotency check; if it exists, skip) — plus the **reference note**
  `<slug>.md` at the vault root (the `artifact-<ts>-<project>-` prefix
  stripped; the post's slug is the artifact's unique name; a name collision
  reports loudly and never overwrites). The seam folder is created lazily.
- **The reference note's link configuration (cs014):** `session:` always —
  resolved from the post's `session:` id against the vault's session
  records (the map is built before the seam pass, so this run's session
  records resolve), omitted when unresolvable, never invented; `source:`
  is never consulted to resolve a session. The contextual anchor is
  exclusive: a slug claimed by an analysis report's `artifacts:` list
  (this run's analysis posts plus the vault's existing analysis-report
  notes) is a set member and carries **no `workspace:`** — the
  analysis-report backlink is the anchor; unclaimed → the standalone
  shape (`workspace:` + `session:`, identical to an analysis report's).
  Undeterminable → standalone — the note is never unanchored.
- **Ordering:** the seam pass runs before the analysis-note pass so
  same-run links resolve (the artifacts-before-report ordering).
- **Authored-once:** the reference note is written once and never
  rewritten by the mechanism; membership is evaluated once, at write
  time — a later claim does not rewrite an existing note; the seam file
  is the preserved original.
- **Excluded from workspace derivation** like artifact posts.
- **The size-policy escape (cs013):** for secrets/credentials and
  genuinely enormous material, ship the reference note alone with a
  `source:` pointer — never a mechanical rejection (see Flat layout).

### Workspace create/update

- On **first reference** from any session report, create
  `brain\<workspace-name>.md` (named for the workspace's folder; a
  dot-prefixed folder name normalizes — the note is the dot-stripped name,
  cs012):
  - tags: `#workspace` — the `#ea-entity/repo` tag belongs to the repo note, not
    the workspace (cs007);
  - properties: `kind:` — `repo` when the path is a git repository
    (`Test-Path <path>\.git`), `folder` otherwise, and `locationless` when
    the workspace is the reserved binding name (set by the binding, never a
    path test; the probe is skipped for it), plus `path:` (omitted for the
    locationless kind), `first-captured:`, `sessions:`, and `repo:` — the
    wikilink to `repo-<name>.md` when the repo note exists (identity-gated:
    remoted repositories only);
  - body: the **Operational** section — the path, or for the locationless
    kind the binding line (`- Binding: by question - no location.`), and the
    derived launch-history line — plus the derived **Recent sessions**
    section (the 5 most recent session records, aliased wikilinks with
    titles, most recent first). Generic-folder information only; no EA
    content.
- On every subsequent run, update `last-used` and `sessions` — recomputed
  from the vault's own session records — and refresh the derived
  launch-history line and the Recent sessions section in the same update
  (D13: one source of truth).

### Repo create/update (cs007)

- **Identity gate:** a repo note exists only for a workspace with a remote.
  On first observation of a remote, create `brain\repo-<name>.md`:
  - tags: `#ea-entity/repo`;
  - properties: `remote:` (from `git -C <path> remote get-url origin` — the
    objective anchor), `board-keys:` (the aggregate across the repo's
    linked workspaces' session records);
  - body: the generated snapshot — **Characteristics** (remote, board
    keys, key docs) and **Relationships** (the enterprise-architect
    schema's slots, defaulting to "none recorded").
- On every subsequent run, regenerate the characteristics and frontmatter;
  **preserve curated content** — existing Relationships entries and a
  curated Key-docs line survive regeneration (generated defaults do not).
- **The anchor story:** `remote:` is an observed property — when origin
  changes (migration, rename, host change), the property updates and the
  filename never changes. Workspaces whose remotes match share one repo
  note. The converter reads `origin` only; a clone carrying several
  remotes records its origin.
- A local-only repository (no remote) has no repo note — its work remains
  retrievable through its session records' `board-keys:` properties.

### Ad-hoc ingestion (cs013)

- **The inbox root is the drop zone (cs010):** a document with no producer
  contract may be dropped by the user directly at the inbox root; the
  administrator's pass reports informal items awaiting curation so nothing
  sits silently.
- **The routing (cs013):** on the user's word, a curating session routes
  each arrival — **never pooled** (the `#reference/unfiled` catch-all is
  retired with cs013). The preserve-first default authors an **artifact
  post** into the internal lane (the session becomes the producer; the raw
  material preserves byte-identical in the seam, a reference note carries
  the knowledge). When refinement is wanted, the session becomes an
  analysis session that ships the set (the report plus the artifacts).
- The owner's own edits in Obsidian are outside the mechanism and are never
  overwritten by a run.

### Curation (cs016)

- **The four-element doctrine.** A workspace's record set stays minimal —
  exactly the four elements an initial repo-analysis run yields: the
  workspace note, the repo note, the session records, and the analysis
  report. Growth past the four elements needs the user's word.
- **The same-question collision check.** When a run's set lands for a
  question already answered in the vault (match on `question:`), the
  converting session surfaces the collision to the user **before
  converting**: keep both, supersede (prune the prior set — the note and
  its transport posts), or skip. The choice is the user's word; the
  mechanism never deletes. The D20 note "no supersession machinery" stands
  — the machinery stays absent; this policy governs the recurrence.

### Index regeneration

- **Every run ends** by regenerating `index.md` wholesale from the vault's
  notes (the store contract's index spec). The index is presentation, never
  truth.

## 3. Retrieve side

Retrieval is a **documented search convention**, not a workflow —
algorithm-class: a single-actor, deterministic recipe applied by judgment.

**The recipe:**

1. **Orient** — read `index.md` first (one small read; it exists so that no
   session scans the vault blind).
2. **Scope** — narrow by tag or property: `tag:#ea-entity/repo` for repo
   entity records, `tag:#workspace` for workspaces (including the
   locationless note), `tag:#session-record` with a `project:` match for a
   repo's history, `board-keys:` for the work tied to a board key,
   `tag:#analysis-report` for analysis reports, `tag:#artifact-summary`
   for reference notes (cs013). The seam's `artifacts\` files carry no
   tags by construction — full-text search reaches them (the graph view
   excludes them by design). Obsidian search and file grep both
   work — the vault is plain Markdown.
3. **Read** — the self-contained notes the scope selects; each note stands
   alone.
4. **Answer with citations** — every answer cites its note references.

**The division of labor:** out-of-band enrichment — the tags, properties,
and index the extractor writes at capture — owns **findability**; the asking
session owns **the answer** (only the asker knows the question; answers are
never precomputed).

**Escalation:** if the same multi-step retrieval dance keeps repeating, that
pattern earns the name *workflow* and is written down as one — until then,
no process is built ahead of use.

**Availability:** any session may retrieve, including minions bound to other
repositories — **read-only** (the brain's location is published in
`virtual-minion-bootstrap`; writes belong to this skill alone).

## 4. Recent-workspaces memory

- **Location and shape:** `.state\recent-workspaces.json` at this
  repository's root — machine-local operational state, **not** a brain
  entity. Entries: `path`, `last-used` (ISO 8601 UTC), `count`.
- **Written master-side at every spawn:** the spawn flow updates the chosen
  workspace's entry after the user selects a location. No minion ever writes
  it.
- **Read by the spawn offer** (`virtual-agent-bootstrap` §5): entries are
  offered most-recent/frequent first; each entry resolves to its workspace
  note in `brain\` **best-effort** — a workspace whose first report has not
  converted yet is offered by bare path, and the offer still works.
- **Purpose:** the recency index for the offer — the card-like knowledge
  lives in the workspace notes; the memory only says where and when last.

## 5. Execution contract

- **Fire-and-forget:** the ingestion pass's tail fires an offloaded
  extraction run and moves on — no await, no findings incorporated into the
  pass.
- **The run never commits (cs007 D14).** The vault's changes stay
  uncommitted when the run ends; **the master session commits the vault on
  main** — at its startup pass the master commits uncommitted vault changes
  to its current branch (normally main; during CS branch work, vault
  changes ride that branch and merge with it). (User decision,
  2026-11-20: the run is simultaneous to the virtual agent — commits belong
  to the master session, on main.)
- **Failure mode:** a failed or missed run surfaces as **unconverted
  backlog**, detected by the startup report's inbox check and re-offered —
  self-healing, no alarm path.
- **Executor:** batch volume (the report stream, the backfill) always runs
  in a **spawned minion bound to this repository, in its own window** (the
  extraction launch line in `virtual-agent-bootstrap` §5; never an
  in-session background Agent). The run is a print-mode session (cs022
  D2, D6): it posts its close-out as its final act, then exits, and its
  window closes with it. Inline
  execution in a this-repo session is permitted only for a single trivial
  ad-hoc item (bounded, known, receipt-sized work).
- **Never inside the administrator's ingestion pass** — the pass's only new
  duty is the launch line; the streams stay distinct in skill, context, and
  labor.
- **Idempotent and backlog-tolerant:** runs may repeat harmlessly; the
  filename-existence check makes every run converge.
- **The dot-name migration mode (cs012):** the converter carries
  `-MigrateDotNames` — generic over any dot-name family, re-runnable,
  idempotent, DryRun-supported — that reconciles a vault split by the old
  dot-named derivations: it relinks mechanism-authored frontmatter property
  lines only (`workspace:`, `project:`; bodies untouched, the authored-once
  rule intact), renames-or-merges the repo note, retires the dot-named
  workspace note, then the normal pipeline recomputes state. Parse-time
  normalization prevents any future regeneration of dot-named notes.
- **The taxonomy migration mode (cs013):** the converter carries
  `-MigrateTaxonomy` — DryRun-first, idempotent, re-runnable, harness-
  covered — that retags the taxonomy to the resolved form: the
  `reference/analysis-report` → `analysis-report` retag and the `list`
  tag drop act on mechanism-authored frontmatter only (bodies untouched,
  the authored-once rule intact), the committed `.obsidian\graph.json`
  gains the seam exclusion and the retargeted/new color groups, and the
  index regenerates. The migration never depends on the feed (an empty
  source still completes the acts).
- **Stream priority:** the administrator stream holds the highest priority
  and the SLA — extraction never delays a pass, never blocks session close,
  and waits its turn.

## Scope boundaries

| Concern | Owner |
|---|---|
| The vault and everything in it | `second-brain` (this skill) — the sole mechanism-writer |
| The activity log — the record of virtual-agent actions | `virtual-administrator`; distinct from the vault, no feed between them; the administrator stream holds the highest priority and the SLA |
| Extraction labor | never the administrator's pass — the pass's tail fires this skill's offloaded run, fire-and-forget |
| Minions | **read-only** to the vault; retrieval by this skill's convention, from any repo |
| The ecosystem knowledge base (the complete EA element body) | the other brain — this brain describes ecosystem things without coupling to its data |
| The owner's direct edits in Obsidian | outside the mechanism — the owner's hand is always welcome |
