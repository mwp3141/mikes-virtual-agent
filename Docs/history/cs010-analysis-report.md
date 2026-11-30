# cs010 — analysis-report

> **Status:** Closed 2026-11-22 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `analysis-report`

## Addresses

- [I-014](virtual-agent-ideas.md) — the analysis-report: an optional refined-analysis artifact in the reference family.
- Plan: [cs010-analysis-report-plan.md](cs010-analysis-report-plan.md) — spawned at Final, executed per the standing routing.

## Overview

The framework's analysis sessions produce real analytical substance that today dies with
the session: the session-report contract conveys the narrative, not the analysis (the
EAD analyst test session, 2026-11-21, is the evidence). This CS standardizes an optional
refined output — the **analysis report** — as a new second-brain record class,
`#reference/analysis-report`, intended for human **and** machine consumption, and
activates the document-kind side of the taxonomy as a `#reference` family. It also lands
the **locationless workspace** — the binding counterpart of the analyst's
minimal-input-context doctrine — so question-only analysis stops being misattributed to
whatever folder the session happened to run in.

**In scope:**

- The `#reference` family in the tag taxonomy (`#reference/analysis-report`,
  `#reference/unfiled`); the reserved `#research-report` retires unproduced.
- The analysis-report record class: optionality criterion, authored-once lifecycle,
  frontmatter and body shape.
- The artifact post: a new collector post kind — `kind:` in the header, the
  `analysis-` filename, frontmatter, the status lifecycle — in the one `internal`
  producer lane, and its ingestion.
- The informal intake: the inbox root as the drop zone for producer-less documents
  (`#reference/unfiled`), the admin pass's awaiting-curation report line.
- The converter's artifact path (kind-routed within the one source,
  `inbox\internal\processed\` → `brain\`).
- The locationless workspace kind and its spawn-flow binding (master §5 option, minion
  bootstrap verification variant, the reserved binding name).
- The `generic-analyst` persona's artifact-at-close duty and its two posture
  carve-outs.
- Documentation: the guide's second-brain section (the loose-artifact gap), the design
  doc's decision record.

**Out of scope:**

- Supersession machinery for re-analyzed questions (open question 5).
- The ecosystem knowledge base (the other brain) — untouched.
- Any board task — idea-stage work (I-014 posture; seeded to Jira when actioned).

**Dependencies:** none open — every mechanism the class needs outside the new surfaces
already exists (inbox transport, converter idempotency, the cs007 cross-reference
convention, retrieval scoping). ✅

## Design changes

### The record class

`#reference/analysis-report` is the refined output of an analysis session. The class
semantics are load-bearing: *analysis* is guided, solution-oriented work — findings
organized toward the decision served — inherited from the `generic-analyst` persona's
name and by-construction posture (minimal input context, the question posed directly,
findings as the deliverable). Consequences: question-anchored structure; exhaustive
enumeration out of scope; the artifact fires only for bounded decision-relevant output.
An unbounded-discovery practice, if one ever emerges, earns its own class later (the
escalation doctrine) — it never inherits this one. The reserved `#research-report` dies
unproduced: it named a feed with the wrong bias.

**Lifecycle — authored once, at the only moment the refined form exists:**

1. **Authored at analysis-close** in the analyst session, gated by the optionality
   criterion (bounded, decision-relevant output — not every session earns one).
2. **Live review in the analyst's window** — the user-facing aspect's first surface;
   refinement is judgment and the user is the judge; corrections fold in before the
   artifact travels (the dry-run-gate pattern applied to authored content).
3. **Posted as an artifact post** — a new collector post kind (not a session summary);
   transport contract below.
4. **Converted by the extraction run** into `brain\<same-filename>.md` — identity
   binding and filename idempotency as with session records.
5. **Immutable thereafter.** The structural difference from every existing class:
   workspace/repo notes are *generated* (regenerated per run), session records are
   *converted* (near-verbatim), the analysis report is **authored** — the mechanism
   never rewrites it; owner edits remain welcome outside the mechanism. Re-analysis of
   the same question produces a new note; the `question:` property groups the series.

**Location and shape.** Flat at the vault root (kind is never expressed by folder).
Filename `analysis-<timestamp>-<project>-<slug>.md` — lineage and production moment
visible at a glance; the project component is the bound workspace's slug, `locationless`
for question-only analyses (the binding is honest lineage).

- **Frontmatter (the machine handle, atomic values only):** `tags:
  [reference/analysis-report]` (plus the `list` tag when list-form), short-form
  `question:`, `workspace:` wikilink (derived from the post's project, `[[locationless]]`
  for question-only work), `session:` wikilink to the producing session record (the
  cs007 cross-reference convention — the graph edge from artifact to session), `source:`
  (the processed artifact post), `captured:`, `agent:`, `board-keys:` where relevant
  (mined from the body, as with session records).
- **Body (the human read):** the guided path as structure — the question in full
  context → method/scope (examined vs. excluded; the solution-oriented bias made
  explicit) → findings organized toward the decision served → options → recommendation →
  limitations (uncertainty marked, never invented).

The split is the human+machine answer in one file: the properties are the machine
handle, the body is the human read, no duplication.

**Honest boundaries.** *Latency:* the vault copy lands at the next extraction run's tail
— possibly days later; the live surface is the analyst's window (lifecycle step 2).
*Audience:* the brain is the framework's memory (cross-repo by design, joined by the
`workspace:` link); a deliverable *inside* the target repo is a separate, explicit,
user-directed act — one canonical artifact, no silent copies, no drift.

### The taxonomy change

The document-kind side nests as a `#reference` family (the `#ea` pattern extended to
document kinds):

- `#reference/analysis-report` — the refined output of an analysis session.
- `#reference/unfiled` — the catch-all child: ad-hoc ingested informational documents
  (curated at intake), state-named as a pre-classification pool from which future named
  children emerge when material stratifies.
- The bare `#reference` is never used as a tag — it exists only as the family prefix in
  queries. Aggregation is a property of the prefix, not of the data: `tag:#reference`
  matches every child even when no note carries the bare tag (the `#ea` precedent), and
  the symmetric named catch-all is the only shape in which the catch-all is exactly
  filterable in Obsidian's graph view.
- `#list` stays an optional second tag (applies to any family note — a list-form
  analysis report carries both).
- **Naming doctrines (extracted in-session, recorded here):** a tag's hyphen is a
  productive compound joiner (content words fused into one concept — `session-record`,
  `analysis-report`); loanword orthography (`ad-hoc`) is rejected as a different meaning
  of the same character inside one taxonomy. Family prefixes are full compound nouns
  naming the kind: `reference` complies.
- **The doctrine's first application rides this CS (user direction, 2026-11-22):**
  `#ea/repo` renames to `#ea-entity/repo` (the reservations `#ea/app`, `#ea/team`, …
  become `#ea-entity/*`), applying the family-prefix doctrine to the EA family — 4
  notes, zero functional delta. The converter regenerates repo notes every run, so the
  vault applies the rename wholesale at the next extraction run after merge; the
  taxonomy table, retrieval recipes, converter tag emission, index count key, and the
  guide's What's-in-it change in the same edit as the reference family.
- Migration cost: zero (the vault holds 0 `#reference`, `#list`, and `#research-report`
  notes). The converter is the migration mechanism for the generated classes: repo notes
  and the index are regenerated by every run, so the next extraction run after merge
  applies any taxonomy change wholesale — no hand-edits to the vault, which stays out of
  CS commits.

### The locationless workspace

The workspace entity gains a **locationless** kind — a real workspace note that binds by
question rather than by path. Some analysis relies only on a question for initial
context; no repository is implicated, and binding the session to the folder it happened
to run in would misattribute the work, polluting that workspace's launch history, session
counts, and Recent-sessions list with work that is not its own.

- The note: `#workspace`, `kind: locationless` (a third kind value alongside `repo` and
  `folder` — set by the binding, not derived from a path test), no `path:` property
  (omitted, never invented), no `repo:` link (identity-gated on remotes; there is none).
  One shared note, named `locationless` (`locationless.md`, flat at the vault root —
  user direction, 2026-11-22): a state-named pool on the `#reference/unfiled` model,
  with named children emerging only if locationless work ever stratifies into domains.
- Binding: the spawn flow's location question gains an explicit "no location" option;
  the session record's `workspace:` property points at the locationless note. The store
  contract's non-null rule survives intact — the property's meaning sharpens from *where
  the process ran* to *what the work belongs to*; the incidental run-location stops
  masquerading as the binding. The process still needs a cwd (decided at spawn; the host
  repo is the natural default), but the cwd is no longer the attribution.
- **The binding rule (user direction, 2026-11-22):** analysis binds to a workspace when
  that workspace contains relevant context for the question; otherwise it is
  locationless. The spawn flow's location offer frames the choice in relevance terms —
  the user judges whether the workspace holds relevant context, and "no location" is
  the honest answer when none does.
- Derived data stays honest: the locationless note accumulates its own launch history
  and `sessions:` count from its session records — no path, but "sessions ran" is still
  history; the host workspace's derived data no longer absorbs foreign work. The body's
  Operational section states the binding (`- Binding: by question — no location`) in
  place of the Path line.
- The recent-workspaces memory is untouched: it is path-keyed and a locationless
  workspace has no path — it never enters the memory and is never offered by it.
- Spawn mechanics: `virtual-agent-bootstrap` §5's location question gains the option
  (chosen → no memory update; the launch prompt carries the locationless binding; the
  minion's cwd defaults to the host repo); `virtual-minion-bootstrap`'s binding
  verification gains a locationless variant (verify "no repo expected" rather than
  verifying a repo). The option is universal — every spawn (user direction,
  2026-11-22) — and **binding is decoupled from the artifact**: a locationless session
  is not expected to produce an analysis report; the artifact-at-close duty belongs to
  the analyst persona alone, still gated by the optionality criterion.
- The doctrine tie: the analyst's minimal-input-context doctrine already makes "a
  question for initial context" the canonical intake — the locationless workspace is
  that doctrine's operational binding counterpart. Question-only analysis gets
  question-only binding; an analysis that does implicate a repo keeps that repo's
  workspace (the EAD case).

### The analyst's scratch space

A `temp\` folder at this repository's root gives analysis sessions a sanctioned place
for transient artifacts (user direction, 2026-11-22): the analyst creates an empty
subfolder tied to its session (`temp\<session-ref>\`) when it needs scratch —
intermediate extracts, working notes, the analysis report's draft. Design points:

- **Host-repo-homed, any binding.** The scratch always lives in the framework's host
  repo regardless of the session's workspace binding — a workspace-bound analysis reads
  its target repo but never writes scratch into it (no `.gitignore` edits in target
  repos, no untracked pollution of a target workspace's git status).
- **Gitignored.** `temp/` joins `.state/` in the repo's ignore list — runtime state,
  session-specific, never committed; the CS's explicit-path staging never touches it.
- **The draft workflow.** The analysis report is drafted in the session's temp
  subfolder, live-reviewed there (lifecycle step 2), and posted from it — the post is
  the transport, the temp holds the working copy.
- **Posture.** The analyst's "nothing changes" gains its second carve-out: scratch
  writes inside its own temp subfolder (the first is the artifact post).
- **No cleanup machinery.** Subfolders are transient by nature but left behind at
  close — gitignored, invisible to git; a cleanup habit (a sweep rule, an age flag)
  waits for a demonstrated need (the escalation doctrine).
- **Permission.** A session running outside the host repo writes its scratch across a
  directory boundary — the config's `external_directory` allow gains `temp\**` beside
  the `inbox\**`/`logs\**` entries (the collector §4 pattern; ledger-recorded —
  manual procedure).

### The transport: the artifact post

A new collector post kind beside the session summary, in the one producer lane:

- **The lane doctrine (user direction, 2026-11-22):** `inbox\internal\` is the one
  producer lane — everything a framework contract posts lands there, and the header
  explains exactly what it is. Folders key on producer contracts, never on post kinds
  or vault taxonomy; the collector's "other categories may appear beside it later"
  language is retired. Every internal post carries `category: internal` (the lane)
  plus `kind:` — `session-summary` (added to session summaries going forward) or
  `analysis-report`. The `kind:` field is the router of record.
- **Filename:** `analysis-YYYYMMDDTHHMMSSZ-<project-slug>-<slug>.md`, inside
  `inbox\internal\` — the folder says the producer, the prefix says the kind (human
  sorting). The project slug is the bound workspace's slug, `locationless` for
  question-only analyses. Session summaries keep the `internal-` prefix (57 processed
  files and their vault `source:` provenance never move).
- **Frontmatter:** `category: internal`, `kind: analysis-report`, `project:` (the bound
  workspace's slug — the converter's binding key, `locationless` included), `question:`
  (short form), `session:` (the producing session's id — the converter resolves it to
  the session-record note), `captured:`, `agent: generic-analyst` (the persona is the
  author), `list: true` when list-form, `status: new`.
- **Status lifecycle:** like every post — `new` → `ingested` → `processed`. The admin
  pass ingests artifact posts exactly as it ingests session summaries (a log line
  capturing what it is — title/question/project; board keys associate where present;
  status flips; the file moves to `inbox\internal\processed\`). No administrator
  contract change beyond wording: an artifact post is an internal post.
- **Immutability in transport:** one file per artifact, never appended or rewritten —
  the posted artifact is the authored artifact.

### The informal intake

The inbox root is the drop zone for informal items — documents with no producer
contract, dropped by the user directly. Informal items flow to the vault as
`#reference/unfiled`, curated at intake (the second-brain skill's ad-hoc ingestion,
unchanged in nature); curation stays the on-demand judgment act — no automatic
drop-to-curate pipeline in this CS (escalation doctrine: no process ahead of use; the
informal items' linking logic lands outside this CS — captured as a bucket line). The
admin pass gains a report line listing informal items awaiting curation (count and
names), so nothing sits silently.

### The converter's artifact feed

`convert-to-brain.ps1` keeps one source — `inbox\internal\processed` — and routes
internally on the post's `kind:` frontmatter: `session-summary` (or kind-less, the
grandfathered default) converts as today; `analysis-report` takes the artifact path.
Per artifact post: skip when `brain\<same-filename>.md` exists (the filename-existence
ledger, as with session records); otherwise write the note once — tags
(`reference/analysis-report` plus `list` when flagged), `question:` copied from the
post, `workspace:` derived from the post's project (`[[locationless]]` included),
`session:` resolved by looking up the vault's session records for a matching `session:`
id and omitted when unresolvable (a missing value is omitted, never invented),
`source:`/`captured:`/`agent:`/`board-keys:` as specified — and never touch it again:
no update path exists for authored notes. The converter also learns the locationless
kind: the reserved binding name `locationless` (carried as a post's `project:` value) is
the trigger — the workspace note is created/updated with `kind: locationless`, the path
probe and the repo-note gate are skipped for it, and the body's Path line is replaced by
the binding line. The reserved name is a converter-level reservation: any post carrying
`project: locationless` binds locationless regardless of what folders exist.

### The duty map (declared once, defined once, transported once)

The flat-vault principle applied to the contracts — one home per fact, no duplication
(user direction, 2026-11-22: the original second-brain design chose the flat model for
optimization; the contracts optimize the same way):

- **Declared in the persona** (`generic-analyst`): the artifact-at-close duty — at
  analysis-close, when the optionality criterion holds, author the analysis report,
  live-review it with the user, post it per the collector's artifact contract — plus
  the posture carve-outs ("nothing changes" gains two authorized writes: the artifact
  post, and scratch inside its own `temp\` subfolder). The persona
  is the only surface guaranteed loaded in the analyst session, so the declaration must
  live there; it carries a pointer to the contract, never a copy of the spec.
- **Defined in the second-brain skill**: the class and feed contract — the optionality
  criterion, the authored-once rule, the frontmatter and body shape, the conversion
  feed. The converter and the retrieval docs read this spec.
- **Transported in the collector**: the posting mechanics — lane, kind, filename,
  frontmatter, status lifecycle — beside the session-summary contract it extends.

### Mechanism inventory

Every mechanism the class needs already exists (inbox transport, converter idempotency,
the cross-reference convention, retrieval scoping — `tag:#reference/analysis-report` is
a scope in waiting). Genuinely new: the artifact-post kind in the collector contract,
the converter's artifact feed, the authored-once immutability rule, and the guide's
second-brain section documenting the family (its "What's in it" list currently omits the
reference family entirely — the loose-artifact gap: the precise tags existed in the
taxonomy but were never documented for the user).

**First live use:** the EAD entity catalog (the analyst's standing offer, on the
attention list) — a derived entity catalog is literally list-form
(`#reference/analysis-report` + `#list`), and it is a projection of the data files, not
the metamodel the 2026-11-17 reviewers asked for.

### Consequences recorded during the grill

These follow from the decided shape and the grill's answers; recorded so the plan is
unambiguous:

- The **binding carrier** for the locationless kind is the reserved name itself: a
  post's `project: locationless` is the binding signal — no new frontmatter property is
  added to the collector's session-summary contract.
- The **`session:` resolution** on analysis-report notes: the artifact post carries the
  session id; the converter matches it against vault session records' `session:`
  properties at conversion time (the analyst posts the artifact and the session summary
  in the same close, so both convert in one run); unresolvable → the property is
  omitted.
- ~~**The analyst's posture carve-out:**~~ superseded by the duty map and the
  scratch-space section: the persona's "nothing changes" gains two authorized writes —
  the artifact post at close, and scratch inside its own `temp\` subfolder.
- **The index** gains count keys for the family's children and loses the retired
  `reference`/`research-report` keys; no new index section — retrieval scopes by tag.

## Implementation

- [x] `second-brain` skill (`.agents\skills\second-brain\SKILL.md`, repo-local):
  taxonomy table (the `#reference` family rows, `#research-report` retired, the
  `#ea` → `#ea-entity` rename), the analysis-report record class
  (optionality criterion, authored-once rule, frontmatter/body spec), the artifact feed
  workflow, the locationless kind in the workspace class and workspace create/update,
  ad-hoc ingestion → `#reference/unfiled`, the retrieval recipe's new scopes, the index
  spec's count keys, the property-mapping additions.
- [x] `virtual-session-collector` (`Tools\user\skills\virtual-session-collector\SKILL.md`,
  canonical + home deploy): the artifact-post contract (the `kind:` field, the
  `analysis-` filename, frontmatter, status lifecycle) in the one internal lane; the
  lane doctrine replacing the "other categories may appear beside it later" language;
  session summaries gain `kind: session-summary` going forward.
- [x] `virtual-administrator` (`.agents\skills\virtual-administrator\SKILL.md`,
  repo-local): §2's "are session summaries" wording generalized to internal posts
  (artifact posts flow through the existing pass unchanged); the informal-items report
  line (inbox root, awaiting curation).
- [x] `generic-analyst` persona (`Tools\user\agents\generic-analyst.md`, canonical +
  home deploy): the artifact-at-close duty (author at close when the optionality
  criterion holds, live review, post via the collector's artifact contract), the two
  posture carve-outs (artifact post; scratch in its own `temp\` subfolder).
- [x] `.gitignore`: `temp/` joins `.state/` under the runtime-state comment.
- [x] `registry.md` (`Tools\user\agents\registry.md`, canonical + home deploy): the
  `generic-analyst` row's description mentions the artifact-at-close duty.
- [x] Converter (`Tools\scripts\convert-to-brain.ps1`): `kind:`-based internal routing
  (the artifact write-once path), the locationless kind and reserved-name handling, the
  index count keys.
- [x] `virtual-agent-bootstrap` (`.agents\skills\virtual-agent-bootstrap\SKILL.md`,
  repo-local): §5 step 4's location question gains the "no location" option (no memory
  update; launch prompt carries the binding; host-repo cwd default).
- [x] `virtual-minion-bootstrap` (`Tools\user\skills\virtual-minion-bootstrap\SKILL.md`,
  canonical + home deploy): §4's binding verification gains the locationless variant.
- [x] `Docs\virtual-agent-guide.md` §6: the reference family in "What's in it" (the
  loose-artifact gap), the authored-once/latency honesty, the locationless kind; §7's
  path table row for `inbox\` gains the informal drop zone.
- [x] `second-brain` skill, informal intake: the inbox-root drop zone doctrine in the
  ad-hoc ingestion section (informal items → `#reference/unfiled`, curated at intake).
- [x] Deploy gate: canonical edits redeployed byte-copied and hash-verified;
  `Tools\scripts\verify-skills.ps1` GREEN.

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md`: new decision row (the analysis report, the
  reference family, the locationless workspace); the Implementation-structure `brain\`
  paragraph gains the family and the kind; the `.agents\skills\` list is unchanged.
- [ ] `Docs\virtual-agent-ideas.md`: I-014 → Done with the cs010 marker (the close
  procedure's act).
- [ ] `Docs\virtual-agent-guide.md`: merged-state check of §6 (no planned wording).

## Manual procedures

- **The scratch permission (ledger-recorded profile delta):** the user config's
  `external_directory` allow gains
  `"C:\\Users\\mpennell\\source\\repos\\mpennell-virtual-agent\\temp\\**": "allow"`
  after the broad deny rule (the collector §4 pattern), so analyst sessions running in
  other repos can write their scratch; opencode restarts to apply. The
  profile-changes ledger records the delta.
- None otherwise. The first live use (the EAD entity catalog) is an analyst session the
  user initiates when they want it — not a procedure of this CS.

## Validation

- [x] `Tools\scripts\verify-skills.ps1` → GREEN after every canonical deploy.
- [x] Converter dry-run (`-DryRun`) with fixture posts in a scratch source dir: a
      `kind: analysis-report` fixture produces the artifact note with the specified
      frontmatter (tags, `question:`, `workspace:`, resolved or omitted `session:`,
      `source:`, mined `board-keys:`), the body verbatim; a kind-less fixture still
      converts as a session record (the grandfathered default holds).
      *(Executed by the repeatable harness `Tools\scripts\test-convert-to-brain.ps1`
      — 47 assertions, ALL PASSED; dry-run against the real inbox/vault confirmed a
      clean no-op: 57 existing reports all SKIP.)*
- [x] Idempotency: a second conversion pass skips existing artifact notes
      (authored-once observable as skip).
- [x] Locationless: a fixture session report with `project: locationless` produces /
      updates a `locationless` workspace note with `kind: locationless`, no `path:`,
      no `repo:`, the binding line in the body, and correct derived counts; the host
      workspace's counts are not inflated by it.
- [x] No vault writes from this CS's commits: `git status --porcelain -- brain` clean
      at every commit boundary; the vault's taxonomy self-applies at the next
      extraction run after merge (converter-emitted tags).
- [x] `temp\` is ignored: creating `temp\<test>\` leaves `git status --porcelain`
      clean of it, and explicit-path staging never touches it.

## Open questions

1. ~~**The artifact post's exact contract.**~~ Resolved: `inbox\internal\` is the one
   producer lane — everything a framework contract posts lands there, and the header
   explains exactly what it is: `category: internal` plus `kind:`
   (`session-summary` / `analysis-report`), the `kind:` field the router of record;
   status lifecycle like every post (`new → ingested → processed`), the admin pass
   ingests uniformly, the run consumes from `processed\`. User direction, 2026-11-22.
2. ~~**The converter's routing key.**~~ Resolved: frontmatter `kind:` — the converter
   keeps one source (`inbox\internal\processed`) and routes internally; filename
   prefixes (`internal-`, `analysis-`) stay human-facing only. Follows from question 1's
   resolution, 2026-11-22.
3. ~~**Where the artifact-at-close duty lives.**~~ Resolved: the flat model applied to
   contracts — declared once in the persona (the only surface guaranteed loaded in the
   analyst session; pointer, not copy), defined once in the second-brain skill,
   transported once in the collector. User direction (the flat-model principle),
   2026-11-22.
4. ~~**The `#ea` → `ea-entity/*` rename.**~~ Resolved: rides this CS — the doctrine's
   first application ships with the doctrine; 4 notes, zero functional delta, and the
   converter's per-run regeneration makes the vault cost zero manual edits. User
   direction, 2026-11-22.
5. ~~**Supersession.**~~ Resolved: deferred — no supersession machinery until a second
   instance exists (the escalation doctrine); the `question:` property groups the
   series today, and the second instance of the same question is the trigger to design
   supersession as its own idea. User direction, 2026-11-22.
6. ~~**The `workspace:` property's meaning.**~~ Resolved: partial — the meaning
   sharpens to work-belonging in the store contract's language, but only the
   locationless case behaves differently; the binding rule is relevance (a workspace
   binds when it contains relevant context for the question, otherwise locationless).
   A total redefinition is mechanically impossible to apply honestly — session records
   are never rewritten, so re-attributing the existing corpus would invent data. User
   direction, 2026-11-22.
7. ~~**The locationless workspace's cardinality and name.**~~ Resolved: one shared,
   named `locationless` (`locationless.md`, flat at the vault root) — a state-named
   pool on the `#reference/unfiled` model; session records stay self-describing, and
   the reserved-name binding mechanism stays exact. User direction, 2026-11-22.
8. ~~**The no-location option's scope.**~~ Resolved: every spawn — the relevance
   rule is not analyst-specific, and the master cannot predict which spawn lacks a
   relevant workspace. Binding is decoupled from the artifact: every spawn is *not*
   expected to produce an analysis report; the artifact-at-close duty belongs to the
   analyst persona alone, gated by the optionality criterion. User direction,
   2026-11-22.
