# cs013 — Preserve-first artifact ingestion: the source seam, reference notes, and the taxonomy resolution

> **Status:** Closed 2026-11-24 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `artifact-ingestion` (work runs direct-to-main
> per the cs009 D8 precedent — the slug names the change, the commit series
> carries it). All eight grill questions resolved 2026-11-24; the plan is
> `cs013-artifact-ingestion-plan.md`.

## Addresses

- **I-017** — Preserve-first artifact ingestion (the idea record in
  `Docs\virtual-agent-ideas.md` is the source of truth; its eight open
  questions are this CS's grill agenda, restated below).
- Supersedes the open-bucket `#list`-semantics line (marked in the bucket).
- Composes with cs012's migration pattern (frontmatter-only rewrites,
  DryRun-first).
- Does **not** carry: the vault-curation-posture line and the
  informal-item-linking line (separate bucket items, not confirmed for
  bundling), the stale plan-archive line in `portable-docs` (separate bucket
  item, not in the Affects).

## Overview

The three intake paths today (session-record, analysis-report, unfiled)
preserve nothing raw: unfiled condenses at intake (lossy, provenance-light),
analysis-reports are authored, session records are session-bound.
Evidence-grade material — lists, rosters, documents handed over by
colleagues — has no faithful home, and the intake friction shapes behavior
("careful about what raw stuff I would import"). The trigger case: the
AshleyDirect inventory (2026-11-23), a 348-entry clean list whose natural
home is a preserved artifact, not a condensed note.

**In scope:** a source-material seam in the vault (byte-identical raw text
artifacts); one reference note per artifact (the knowledge record); the
analyst-shipped set (report + artifacts at close); the artifact transport
kind and drop-zone routing; the taxonomy resolution (`#reference/unfiled`
retires, `#list` retires, `#analysis-report` keeps its name); the vault
migrations; the converter mechanism + harness coverage.

**The fundamental goal (user framing at the grill):** expand the agents'
capabilities without requiring every text resource to be reformatted to
embed in Obsidian — preservation is format-free, so the intake friction
("careful about what raw stuff I would import") dissolves.

**Out of scope:** the vault-curation posture (re-run supersession),
informal-item linking logic, the EAD entity-catalog commissioning itself
(it becomes the artifact path's showcase case later), any retrieval workflow
beyond the documented convention.

**Dependencies:** none open — cs010's artifact-post plumbing and cs012's
migration pattern are landed (✅).

## Design changes

### D1 — The source-material seam *(form: resolved — `artifacts\`)*

Raw text artifacts land **byte-identical** in a dedicated seam folder in the
vault — taxonomy-free by construction: no frontmatter, no tags, no
properties. The `attachments\` precedent generalized to text: a
**source-material seam**, not a kind partition. The seam is graph-excludable
in Obsidian (committed settings — the graph filter, not the
search/quick-switcher exclusion, so full-text search still reaches the
files) while staying readable and grep-able on disk.

- Decided: byte-identical preservation; taxonomy-free by construction;
  graph-excludable via committed `.obsidian\` settings; full-text
  searchable.
- ~~Open (Q1): the seam's form — `artifacts\` vs extending `attachments\` vs
  the `artifact-` prefix at root.~~ Resolved: **`artifacts\`** — a dedicated
  seam folder, sibling in spirit to `attachments\`; Obsidian's attachment
  setting untouched; the graph filter excludes `-path:artifacts`; the name
  says what it holds.

### D2 — Reference notes *(tag: resolved — `#artifact-summary`; link shape: resolved — `artifacts:` list; binding: resolved — `workspace:` derived)*

One brain file per artifact — flat at the vault root, frontmatter
(`source:` the artifact's original lineage path, `captured:`, the
analysis/question links) and summary explanation(s) in the body. The note
is the knowledge record; the artifact is the evidence it cites. The tag
carries the note's substance and nothing else.

- Decided: one note per artifact, flat at root, frontmatter + summary body.
- ~~Open (Q2): the reference note's tag — `#artifact-summary` vs
  alternatives.~~ Resolved: **`#artifact-summary`** — a document kind beside
  `#session-record` and `#analysis-report`; the summary is the note's
  substance (the explanation is the knowledge; the artifact is the
  evidence).
- **Decided (the binding, the user's next question):** reference notes
  carry `workspace:` — derived from the post's `project:`, the same
  derivation analysis reports use, **non-null, `[[locationless]]`
  included**. A raw upload defaults `project:` to `locationless` unless the
  curating session names a binding — the binding is the curating session's
  declaration, not a mechanical default. No reference note is ever fully
  unanchored.
- **Decided (the grab flow):** the artifact post is **any-session
  transport**, not analyst-only — the analyst's set-shipment is the
  analysis-flavored use; a developer minion's in-session grab
  (`project:` = the workspace it works in, no analysis report) is the
  standalone use of the same post. `virtual-session-collector` generalizes
  accordingly.
- ~~Open (Q5): the multi-artifact shape on the analysis note — an
  `artifacts:` list property vs backlinks-only (and the reciprocal-link
  consequence: the cross-reference convention forbids writing both
  directions; backlinks cover the reverse).~~ Resolved: **`artifacts:` list
  property on the analysis note** (wikilinks to the reference notes, written
  when its set has artifacts); each reference note carries `artifact:` (a
  wikilink to its seam file, completing the chain analysis → reference →
  seam) and **no reciprocal `analysis:` link** — backlinks cover the
  reverse. The set relationship is recorded on the analysis note's
  frontmatter; the reference note sees it in the backlinks pane.
- ~~Open (Q6): the provenance signal — the polished/intact distinction rides
  summary text (the lean recorded at capture) vs a minimal property.~~
  Resolved in D4: the distinction dissolves — no signal; the transport
  guarantee lives at the transport.

### D3 — The transport: artifact posts and the drop zone *(Open — Q4)*

The analyst ships a **set** at close: the analysis report plus the
artifacts, each artifact its own post with a distinguishable `kind:`. The
converter writes artifact notes (and seam files) **before** the analysis
note so same-run links resolve (the session-before-artifact ordering,
extended to artifacts-before-report). The informal inbox-root drop zone
routes arrivals to the artifact path or an analysis session — never pooled
(`#reference/unfiled` dies with the pool).

- Decided: the set-shipment shape; same-run ordering
  (artifacts → analysis note); no pooling.
- ~~Open (Q4): the artifact post's transport `kind:` value, and the drop
  zone's exact routing rule.~~ Resolved: **`kind: artifact`**; post filename
  `artifact-YYYYMMDDTHHMMSSZ-<project-slug>-<slug>.md` (parallel to the
  `analysis-` prefix, one `internal` producer lane); the seam file is
  `artifacts\<post-filename>` — the filename is the identity binding and the
  idempotency check, the post's body is the artifact content; the reference
  note is bare `<slug>.md` at the vault root (the `artifact-<ts>-<project>-`
  prefix stripped; the analyst composes the slug as the artifact's unique
  name; a name collision reports loudly, never silently skipped). Drop-zone
  routing: informal inbox-root arrivals stay reportable by the admin pass;
  on the user's word a curating session routes each arrival — the
  preserve-first default authors an artifact post into the internal lane
  (the session becomes the producer); when refinement is wanted, the session
  becomes an analysis session that ships the set. Never pooled.

### D4 — Provenance and the transport guarantee *(Q6 resolved — the distinction dissolves)*

~~Two preservation modes, honest provenance~~ **Resolved at the grill: the
polished/intact distinction dissolves — no signal, no property, no summary
convention.** The guarantee lives at the transport, not the content's
history: *what ships is what's preserved* — the post body lands in the seam
byte-identical, whatever the session put in it. `source:` stays as the
lineage of record; the summary describes the artifact naturally, as part of
being the knowledge record. Whether the content was edited en route is not
a tracked concern.

- Decided: byte-identical transport; `source:` lineage; no mode signal.

### D5 — Analyst-shipped sets and the temp scratch

The temp scratch (`temp\<session-ref>\`) becomes the artifact
**staging-and-polishing** space; at close the analyst ships the set — the
report plus the artifacts (each artifact its own post). Links to the
artifacts reside in the analysis report (form per Q5). The standalone lift
(no analysis) defaults to artifacts — locationless with explicit paths is
the primary flow; normal workspaces take the identical mechanism.

- Decided: the staging-and-polishing role; the standalone lift defaults to
  artifacts; one mechanism, two bindings (locationless and path-bound alike).
- Decided (the first live use — user direction at the grill): the AshleyDirect
  inventory (2026-11-23) imports as the artifact path's **standalone test** —
  the artifact post authored by the working session (the grab flow's
  any-session transport), the converter producing the seam file + reference
  note; once the receipt validates, the previous record — the vault's
  `analysis-20261123T193733Z-locationless-ashleydirect-repo-inventory.md` —
  is removed for sanitary reasons: one record of the material, not two. The
  reference note takes over the knowledge role; its `source:` points at the
  original lineage (the analyst's processed post). This is a user-directed
  removal, not the general vault-curation posture (still out of scope).

### D6 — Supplemental analyses ship as artifacts, never as analysis-reports

Protects the `question:` series grouping (a supplement sharing the question
would be a false sibling). Classification rule: one question per piece — is
this THE answer to the session's question, or supporting material? One
report per question per session; re-runs are new reports, supplements are
artifacts.

- Decided.

### D7 — The taxonomy resolution

- **`#reference/unfiled` retires** — count 0, reserved-but-feedless since
  birth; the cs010 reserved-but-feedless argument applies one level down;
  zero migration of content (the two historical session-record mentions stay
  untouched).
- **`#list` retires** — its qualifying class (whole-form rosters) migrates
  wholesale to artifacts (the AshleyDirect case is the proof; the EAD entity
  catalog becomes an artifact by nature). One vault instance to migrate
  (drop the tag from the AshleyDirect inventory note); the plumbing retires
  with it (the store-contract row, the frontmatter spec, the collector
  flagging rule, the analyst guidance).
- **`#analysis-report` keeps its name** (user direction: less churn;
  `#analysis` was proposed and declined) — and **the `#reference` family
  dissolves** (resolved at the grill): `#analysis-report` stands alone —
  same compound name, the function-word prefix dropped. Five vault notes
  retag in the migration (mechanism-authored frontmatter); the graph color
  group retargets to `tag:#analysis-report`.
- **The naming rule:** the tag carries the note's substance and nothing
  else — form-words (`list`, `report` as packaging) and function-words
  (`reference` as purpose) evicted, kinds remain. With the family dissolved,
  the rule lands fully: no function-word survives in the taxonomy.

### D8 — The migrations *(Q8 resolved — the `-MigrateTaxonomy` mode)*

- The `#list` tag drop on the one vault instance (mechanism-authored
  frontmatter — the cs012 relink pattern applies; DryRun-first).
- The `reference/analysis-report` → `analysis-report` retag on the five
  `analysis-*` notes (verified at the grill: exactly five frontmatter
  instances; body mentions in historical session records stay untouched).
  The count is a state observation, not a hardcoded rule — if the
  AshleyDirect note's removal (D5) precedes the migration run, the real
  vault's retag covers the remaining four; the mode is generic and
  idempotent either way.
- The index spec: the `list` and `reference/unfiled` count rows retire; the
  `reference/analysis-report` row becomes `analysis-report`; the new
  `artifact-summary` count row appears; a seam-count `Artifacts` line joins
  the Counts section (files in `artifacts\`, zero when absent — the seam is
  taxonomy-free by construction, so no tag count can see it).
- The Obsidian settings: the committed `graph.json` gains the seam exclusion
  in the search filter (`-file:index -path:artifacts`); the `tag:#reference`
  color group retargets to `tag:#analysis-report`; a `tag:#artifact-summary`
  color group lands so the new kind is visible like every other kind.
- The retrieval scoping lines, the ad-hoc ingestion section (drop-zone
  routing per Q4), the store-contract taxonomy table, the collector's
  artifact-post contract, the analyst persona's artifact-at-close section.
- **Resolved (Q8):** the mechanism is a **`-MigrateTaxonomy` converter mode**
  on the cs012 pattern — DryRun-first (reports the acts, writes nothing),
  idempotent, re-runnable, harness-covered — covering the tag drop, the
  retag, the `graph.json` edits, and index regeneration. Not direct edits:
  they would skip harness coverage and leave nothing re-runnable.

### D9 — Size policy *(Q7 resolved — no gate)*

**Resolved at the grill: preserve-first with no gate and no threshold.** Every
shipped artifact preserves — a size cutoff would rebuild the intake friction
this design dissolves, with a number on it. The ship decision is the
judgment: the curating session decides artifact by artifact what is worth
preserving. One documented escape: for secrets/credentials that must never
land in the vault, and genuinely enormous material, the session ships a
**reference note alone** with a `source:` pointer to where the material
lives — never a mechanical rejection.

- Decided: no size gate; the escape documented in the store contract's seam
  section.

## Implementation

### `second-brain` skill (`.agents\skills\second-brain\SKILL.md` — repo-local canonical)

- [x] The store contract: the seam section (form per Q1; the Q7
      reference-note-alone escape documented here); the reference-note
      record class (tag per Q2, frontmatter per Q5/Q6); the taxonomy table
      (the `#list` row and `#reference/unfiled` row retire; the new tag row
      lands); the flat-layout section names the seam as the attachments-style
      exception.
- [x] Artifact conversion: the new transport path (kind per Q4) — write the
      raw artifact into the seam byte-identical, then the reference note,
      before the analysis note (same-run ordering); the standalone-lift path.
- [x] Ad-hoc ingestion: rewritten to the Q4 routing (artifact path or
      analysis session; never pooled).
- [x] The index spec: counts updated per D8.
- [x] The retrieval convention: scoping lines updated (the new tag, the
      retired ones gone).
- [x] The execution contract: migration-mode clause extended to name
      `-MigrateTaxonomy` (per Q8's resolution).

### `virtual-session-collector` skill (`Tools\user\skills\virtual-session-collector\`)

- [x] The artifact-post contract: the artifact post kind and naming (Q4);
      the set-shipment duty (report + artifacts); the `list:` flag line
      retires.
- [x] Home re-deploy hash-verified (`~\.agents\skills\virtual-session-collector\`).

### `generic-analyst` persona (`Tools\user\agents\generic-analyst.md`)

- [x] The artifact-at-close section: the set-shipment duty; the temp scratch
      as staging-and-polishing space; the grab flow (any-session transport).
- [x] Home re-deploy hash-verified (`~\.agents\agents\generic-analyst.md`).

### The converter (`Tools\scripts\convert-to-brain.ps1`)

- [x] TDD: harness coverage first (red), then the mechanism (green).
- [x] The artifact transport path (seam write + reference note, ordering
      before the analysis note).
- [x] The taxonomy changes in `New-Index` (counts per D8; the seam-count
      Artifacts line per the sub-point below).
- [x] The `-MigrateTaxonomy` mode (DryRun-first, idempotent, re-runnable —
      the cs012 pattern; scope per D8).

### The vault (`brain\`)

- [x] The migration runs (`-MigrateTaxonomy`; index regenerated).
- [x] The `.obsidian\graph.json` edits land (the seam exclusion, the color
      group retarget, the new color group — committed engine file per the
      two-list contract).
- [x] The seam folder is created lazily by the first artifact — the
      AshleyDirect import is that first artifact (no README ceremony).
- [x] The superseded AshleyDirect analysis-report note is removed after the
      import receipt validates (user-directed; D5).

### Docs (at merge)

- [ ] `Docs\virtual-agent-guide.md` §6: the seam + reference notes in
      "What's in it"; the `#list` sentence in the analysis-reports bullet
      retires; the unfiled bullet retires; the drop-zone row in §7 updated.
- [ ] `Docs\virtual-agent-design.md`: a new decision row for cs013; the D15
      taxonomy claim and D19's `#list`/unfiled claims amended.
- [ ] `Docs\virtual-agent-ideas.md`: I-017 marked Done at close (stage 6).

## Migration scripts

- [x] Resolved at the grill (Q8): the cs012 precedent holds — the mode is
      the `-MigrateTaxonomy` switch inside `convert-to-brain.ps1`
      (re-runnable, idempotent, DryRun-first), not a one-time
      `build\migrations\` script.

## Manual procedures

- [x] None anticipated — confirmed at the grill: all surfaces are
      mechanism- or session-writable (the vault writes included; the
      `graph.json` edits are the converter's act on a committed engine
      file). *(The cs010/cs012 pattern had the user's manual
      config/permission steps only where the central config was touched;
      cs013 touches none.)*

## Validation

- [x] The harness passes (assertion count grows; red→green discipline shown
      in the commit series).
- [x] A live migration receipt on the real vault (`-MigrateTaxonomy`:
      DryRun first, then the real run): the retag applied; no `list` tags
      remain (the AshleyDirect instance drops with its note if the removal
      precedes the run); the index counts correct; the graph settings carry
      the seam exclusion.
- [x] The end-to-end artifact receipt — decided at the grill: the **live
      AshleyDirect import**, the standalone lift with real data: the
      artifact post converts (seam file byte-identical to the inventory
      content, reference note linked), the receipt validates, and the
      superseded analysis-report note is then removed.
- [x] Gate GREEN (`Tools\scripts\verify-skills.ps1`) after canonical edits
      and home re-deploys.
- [x] Vault stays out of CS commits throughout (the cs010/cs012 posture);
      the master commits vault changes per D14.

## Open questions (the grill agenda — I-017's eight, never renumbered)

1. **The seam:** `artifacts\` vs extending `attachments\` vs the
   `artifact-` prefix at root — the contract amendment framed as the
   source-material seam.
2. ~~**The reference note's tag:** `#artifact-summary` vs alternatives.~~
   Resolved: **`#artifact-summary`** (standalone per Q3).
3. ~~**The `#reference` fork:** the family persists as analysis-report's
   home (churn-min, the user's lean at capture) vs dissolves (the "no
   notion of `#reference`" insight, full landing) — the prefix question was
   left open at capture.~~ Resolved: **dissolve** — the naming rule lands
   fully; `#analysis-report` stands alone (5 notes retag in the migration);
   the new tag is standalone.
4. ~~**The artifact post's transport kind,** and the drop zone's routing
   (informal-root arrivals route to the artifact path or an analysis
   session — never pooled).~~ Resolved: `kind: artifact`; the
   `artifact-<ts>-<project>-<slug>.md` post filename; seam file
   `artifacts\<post-filename>`; reference note bare `<slug>.md`; the drop
   zone routes preserve-first (curating session authors the artifact post)
   or to an analysis session — never pooled.
5. ~~**Multi-artifact shape on the analysis note:** an `artifacts:` list
   property vs backlinks-only.~~ Resolved: the `artifacts:` list property on
   the analysis note; `artifact:` on the reference note; no reciprocal
   `analysis:` link (backlinks cover).
6. ~~**The provenance signal:** summary-text (the lean) vs a minimal
   property.~~ Resolved: the distinction dissolves — no signal; `source:`
   lineage is the provenance of record; the transport guarantee
   ("what ships is what's preserved") lives at the transport.
7. ~~**Size policy:** always preserve vs intake judgment for large
   sources.~~ Resolved: **no gate, no threshold** — preserve-first; the
   ship decision is the judgment; one documented escape (reference note
   alone + `source:` pointer) for secrets/huge material.
8. ~~**The migrations:** the unfiled row, the `#list` tag drop, the index
   spec, the Obsidian exclusion settings.~~ Resolved: a
   **`-MigrateTaxonomy` converter mode** (the cs012 pattern — DryRun-first,
   idempotent, re-runnable, harness-covered): the `list` tag drop, the
   5-note retag, the `graph.json` edits (seam exclusion, retarget, new
   color group), index regeneration.
