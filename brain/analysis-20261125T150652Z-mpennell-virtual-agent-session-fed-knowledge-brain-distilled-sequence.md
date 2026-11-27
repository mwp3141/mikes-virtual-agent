---
tags:
  - analysis-report
question: How do you build a session-fed knowledge brain as this framework has done - abstracted to the transferable invariants, with the optimal sequence for layering capabilities?
workspace: "[[mpennell-virtual-agent]]"
session: "[[internal-20261125T150652Z-mpennell-virtual-agent-minion-generic-analyst-2026-11-25]]"
artifacts:
  - "[[brain-build-cs-digest]]"
captured: 2026-11-25T15:06:52.196Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261125T150652Z-mpennell-virtual-agent-session-fed-knowledge-brain-distilled-sequence.md
---


# Building a session-fed knowledge brain: the distilled sequence

## The question

> Review the CS history and related sources and build an analysis report that describes
> how to build a brain as we have done. Abstract the viewpoint — maybe time tracking
> isn't important to another implementation, etc. Describe the optimal sequence for
> layering capabilities.

Context. This repository's "second brain" — a git-versioned, human-browsable knowledge
store fed by the framework's own session output — was built across ten change specs
(cs006 → cs015, 2026-11-19 → 2026-11-25). The store works and its record classes are
"locked in for baseline knowledge capture" (the user's milestone verdict, 2026-11-24,
captured in the ideas doc). The question asks for the *transferable* form: what another
implementation should copy, what it should ignore, and in what order the capabilities
should have been layered.

## Method and scope

**Examined.** The store contract as it stands (`second-brain` skill, the law of the
vault); the six brain change specs in full from git history — cs006 (founding, 18
decisions), cs007 (entity-model repairs, 18), cs010 (the analysis-report class,
binding, transport routing), cs012 (name normalization + migration mode), cs013
(preserve-first artifact ingestion), cs014 (artifact↔session linkage + the session
label); the adjacent CS rows that touched the brain — cs008 (the converter's
serializer round-trip defect), cs009 (the self-healing path rule), cs011 (the
standardized analysis baseline), cs015 (the process regime, adjacent); the design
doc's decision rows D15–D25; the user guide's brain section; the collector's transport
contract; the ideas backlog's open bucket (the known gaps); the activity log's
operational history (extraction runs, receipts, failures — the missing close-outs,
the ghost stub, the label bug, the resurrection hazard, the locationless prune); the
converter's function inventory (19 functions, 801 lines) and its harness (624 lines);
the live vault (125 files, ~718 KB: 97 session records, 9 workspaces, 8 repo notes,
5 analysis reports, 2 reference notes, 2 seam artifacts).

**Excluded.** The ecosystem knowledge base (the other brain — decoupled by design);
the board/admin mechanics except where they feed the brain; persona/roster mechanics
except the analyst's duty map; the specific board-key vocabulary.

**Bias, made explicit.** Solution-oriented: findings are organized toward a build
sequence another implementation can follow, not toward exhaustive description. The
"optimal" sequence is a rationalization of a demand-driven build — that framing is
part of the finding (F4), and its limitation is recorded in Limitations.

## Findings

### F1 — The invariant spine (what survives any reimplementation)

Seven properties carry the design. Abstract everything else away; copy these.

1. **The brain is fed by curated artifacts, never raw sessions.** Intake is
   producer-contracted posts (session summaries, artifact posts); extraction consumes
   *processed* posts only. The safety rules are absolute: no secrets, no transcript
   dumps, uncertainty marked rather than invented. (cs006; inherited from the deleted
   capture stack's mined disciplines.)
2. **One mechanism-writer.** A single extraction mechanism owns every write to the
   store; all other sessions — including minions in other repos — are read-only. The
   human owner's hand edits sit *outside* the mechanism and are never overwritten.
   (cs006 D14/D2; preserved through every later CS.)
3. **Four mutation authorities, one per record class.** This is the design's deepest
   abstraction — every safety property traces to it:
   - **Generated** — recomputed every run from the records (workspace notes, repo
     notes, the index). Curated content inside them survives regeneration.
   - **Converted** — written once from a source, near-verbatim (session records).
   - **Authored** — written once by a session, immutable thereafter (analysis
     reports, reference notes). The mechanism never rewrites them; re-analysis makes
     a new note.
   - **Preserved** — byte-identical evidence (the artifact seam). No frontmatter, no
     transformation, ever.
4. **Identity and presentation are separated everywhere.** The filename is the
   identity binding (and the idempotency ledger); tags are the classification of
   record; properties are provenance ("where from"); bodies are self-contained prose;
   the index is presentation-never-truth (stale breaks nothing); visible note names
   normalize while facts (paths, URLs) keep their true forms. (cs006 D3/D4, cs012.)
5. **Non-null referential integrity, resolved at write time.** Every record anchors
   at conversion: every session belongs to a workspace; every artifact links to the
   session that produced it plus exactly one contextual anchor (set-member → its
   analysis report exclusively; standalone → workspace). Unresolvable → omitted,
   never invented; a dangling link is a conversion bug. (cs006 D17, cs007, cs014.)
6. **Retrieval is a documented convention, not machinery.** Orient on the index →
   scope by tag or property → read the self-contained notes → answer with citations.
   Findability is prepaid at capture (out-of-band enrichment); the answer belongs to
   the asker — answers are never precomputed. (cs006 D8.)
7. **Idempotent, backlog-tolerant execution.** Filename-existence is the entire
   ledger — no state file, no mapping table. A failed or missed run surfaces as
   unconverted backlog, detected at the next pass and re-offered: self-healing, no
   alarm path. Runs never commit; a master session commits the store on its main
   line. (cs006 D5, cs007 D14.)

### F2 — The layering sequence (the direct answer)

Seven phases. For each: what it adds, and why it sits where it sits. The
rationalized order front-loads the lessons the actual build learned later — see F4
for the difference between this and what actually happened.

**Phase 0 — Priors (do not skip).** The brain feeds on curated transport, so the
transport must exist first: an inbox with a producer contract (structured, curated
session summaries with a stable schema), an append-only activity log, and a
methodology that records decisions. Without these, extraction has nothing curated to
consume — and the design's answer to "why not capture directly from raw sessions?" is
already settled: don't.

**Phase 1 — Event stream + join key + sole writer (the minimal viable brain).**
- Session records: the event stream, converted near-verbatim from processed posts.
- The **join-key entity**: a workspace note per workspace the framework touches —
  the machine-local operational footprint that every session record links to. Chose
  *workspace* (path-keyed, per-clone) as the join key, not the repo — any credible
  ecosystem model keys on repos, but sessions bind to folders; the entity split
  (Phase 2) resolves the tension.
- The sole-writer extractor, fired fire-and-forget at an existing pass's tail
  (never inside it; never delaying it; streams distinct in skill, context, labor).
- The generated index — the context-size regulator that lets any session orient
  with one small read.
- The retrieval convention (F1-6) and the safety rules (F1-1).
- **Commit ownership from day one** (cs007's lesson): the run never commits; a
  master session commits the store.
- **The session-label join key from day one** (cs014's lesson, learned late and
  paid for): every post a session makes carries one stable, self-chosen label,
  stamped identically — because omit-when-unknown reproduces provenance bugs for
  every session that cannot know its id (which is every spawned one).
- **The transport envelope carries `kind:` from day one** (cs010's retrofit cost):
  folders key on producer contracts, never on post kinds; the kind field routes.

**Phase 2 — Harden the entity model before the corpus grows.** The actual build's
expensive lesson: cs006 collapsed workspace and repo onto one note; cs007 split them
and had to wipe-and-regenerate. Fold the corrected shape in at birth:
- Separate the **operational footprint** (workspace: generic-folder facts only —
  path, derived history, session count) from the **entity record** (repo: the
  enterprise-facing snapshot — remote anchor, mined external keys, relationships).
- **Identity-gate entity records on objective anchors.** A repo note exists only
  when a remote anchors the repository — a local folder name is not an identity.
  The anchor is an observed property: it updates when it changes; the filename
  never does. Multi-instance clones converge on one entity note.
- **Generated snapshot + curated preservation**: entity characteristics regenerate
  every run; hand-curated content (relationships, key references) survives
  regeneration. This is how the one-writer doctrine and owner edits coexist.
- **Links are frontmatter properties within the store; external references are
  plain values; bodies stay self-contained; no reciprocal links** (the graph
  engine covers the reverse direction).
- **Single source of truth per derived value** — a body line and its property are
  written by the same recomputation, never maintained separately (the drift defect
  cs008 fixed).
- **Lifecycle state never leaks into knowledge records** — workflow status lives
  in the transport lane, not on the knowledge note.
- Do all of this while the corpus is young enough to **wipe-and-regenerate** (the
  repair posture that costs nothing at 45 records and nothing at all if folded in
  at birth).

**Phase 3 — Authored knowledge + honest binding.** The first authored class and the
mechanisms it forces:
- The **analysis-report class**: the refined output of an analysis session, gated
  by the **optionality criterion** (bounded, decision-relevant output — not every
  session earns one), authored at close, **live-reviewed with the user before it
  travels**, posted as its own transport kind, immutable after conversion.
  Question-anchored structure: the question in context → method/scope (examined
  vs excluded, bias made explicit) → findings toward the decision → options →
  recommendation → limitations. One report per question per session; the
  `question:` property groups re-runs.
- **Honest attribution**: a binding rule of *relevance*, not run-location — a
  session binds to a workspace when that workspace holds relevant context,
  otherwise to a reserved shared **locationless** binding (no path, never
  invented). This stops foreign work polluting a workspace's derived history.
- **The duty map** — declared once (in the persona that guarantees the session
  loads it), defined once (in the store contract), transported once (in the
  collector). Pointer-not-copy; one home per fact.
- A **sanctioned scratch space** per session (gitignored, host-repo-homed) — the
  staging-and-polishing space for drafts, so analysis never writes into a target
  repo.
- **Harness coverage for the mechanism** from this phase onward (the converter's
  test harness grew with every CS from here).

**Phase 4 — Normalization and the migration pattern.** Reality hits names: a
dot-prefixed folder splits its identity three ways. The answers generalize:
- **One normalization rule at the parse boundary** — never a rename map (a second
  classification surface that drifts). Derived surfaces (note names, links,
  properties) normalize; facts (disk paths, remote URLs, body text) keep true
  forms.
- **Migrations are mechanism modes, not one-off scripts**: re-runnable, idempotent,
  DryRun-first, harness-covered, generic over any family — and frontmatter-only
  rewrites (authored bodies untouched). The DryRun-before-live discipline caught
  a resurrection before it bit in live use.
- The standing posture this teaches: any store-shape change ships as a converter
  mode. Write the *pattern* into the design now; build specific modes when the
  specific edge appears.

**Phase 5 — Preservation (evidence-grade material).** The capability that dissolves
intake friction — the observed behavior "careful about what raw stuff I would
import" is a design defect, and the seam fixes it:
- A **source-material seam**: raw text preserved **byte-identical**, taxonomy-free
  by construction, full-text searchable, excluded from the human's graph view.
- **One reference note per artifact** — the knowledge record (summary, provenance,
  links) beside the preserved evidence; the chain runs analysis → reference → seam.
- **Preserve-first with no gate**: no size threshold — a cutoff would rebuild the
  friction it exists to remove. The ship decision is judgment; the documented
  escape (reference note alone + a `source:` pointer) covers secrets and enormous
  material — never a mechanical rejection.
- **Supplements ship as artifacts, never as second analysis reports** — protects
  the question-grouping invariant.
- The transport post's body *is* the artifact content — "what ships is what's
  preserved" lives at the transport, not in a provenance field.

**Phase 6 — Steady state (operations, not features).**
- The loop: pass ingests and moves posts → fires the extraction tail
  (fire-and-forget, spawned background session) → run converts, DryRun first →
  master commits the store → backlog check self-heals misses.
- **Receipts discipline**: every capability is validated by a live use case and the
  receipt recorded; tests deferred to actual use cases rather than built ad hoc;
  human-verified receipts (the user's Obsidian word) close the loop on the
  presentation side.
- The open edges left open *on purpose* (supersession/curation, reporting-backlog
  detection, analysis staleness) — recorded as future ideas, not built ahead of
  use.

**Phase 7 — (post-baseline) Domain enrichment.** Only now: standard analysis
flavors (the standardized repo-analysis baseline), domain-specific record classes
reserved by taxonomy (`#ea-entity/*` awaits its first instances), curated imports.
The structure precedes the content — the phase transition the user's milestone
verdict marks.

### F3 — What to abstract away (incidental, not essential)

- **Obsidian.** Substitute any human-browsable graph UI over plain markdown — or
  none at all for an agent-only implementation. The dual-duty taxonomy degrades
  gracefully to agent-side scoping; the graph/backlink rendering is presentation,
  and the two-list config contract ("engine config commits, UI state is ignored")
  generalizes to any UI's config split.
- **The PowerShell converter.** Any deterministic mechanism meets the bar — the
  requirements are: sole-writer, idempotent-by-existence, DryRun mode, harness
  coverage, parse-boundary normalization, migration modes.
- **Timestamps everywhere.** The user's instinct is right, and the decomposition:
  time is load-bearing only for (a) *stable, unique, sortable identities* — the
  filename timestamps exist because `:` is illegal in Windows filenames and
  uniqueness must be guaranteed without coordination; any monotonic counter
  substitutes — and (b) *one derived recency ordering* (the recent-sessions
  window). Everything else — `last-used`, launch-history lines, session counts,
  `first-captured` — is operational convenience, derivable, and droppable. The
  knowledge content itself is time-agnostic.
- **Board keys (`EAT-####`).** The generalizable piece is: mechanically minable
  *external references* stored as plain values (never links), per-record and
  aggregated on entity notes. The Jira-specific vocabulary is incidental.
- **The specific tag names.** The doctrine transfers: compound-noun kind names
  (the hyphen joins content words; no function-words or form-words), a bare
  family prefix usable only in queries (aggregation is a property of the prefix,
  not the data), one classification system (tags), state-named pools only where
  stratification hasn't happened yet (`locationless`, retired catch-alls when
  their emptiness proves them premature).
- **The exact filenames/prefixes** (`internal-`, `analysis-`, `artifact-`). What
  transfers: filename-prefix-as-human-sorting, folder-as-producer-lane, kind-as-
  router, one lifecycle (`new → ingested → processed`), processed items never
  rewritten.
- **The scale of this corpus.** ~718 KB / 125 files is small; nothing here was
  designed against a large-corpus failure mode (the index is the only token-
  economy mechanism). A bigger implementation should expect to revisit retrieval
  (the deferred MCP surface is the designed escape hatch).

### F4 — The discovery loop is part of the design

The actual chronology was demand-driven, and that is itself a finding — the
sequence that *produced* this brain is a loop, not a plan:

1. Live use exposes friction or a defect → 2. captured as one line in a bucket →
3. promoted (by the owner's word) to an idea → 4. grilled to a decision set →
5. a change spec with implementation checklist → 6. executed with harness-first
discipline → 7. closed with a live receipt (often the user's own verification) →
8. the docs fold, the CS is deleted, a traceability line remains.

Evidence that the loop, not the plan, drove the shape: migrations (cs012/cs013)
appeared only when real names hit real visibility rules; preservation (cs013)
appeared only when intake friction was observed in behavior; the label join key
(cs014) appeared only when a bug made artifacts unattributable. The founding spec
(cs006) got the *invariants* right — and its one structural miss (the collapsed
entity note) was corrected while the corpus was young enough to regenerate.

For a fresh build the recommendation (F6) front-loads the known lessons (Phases
1–2 absorb cs007/cs012/cs014's findings wholesale) and keeps the demand-driven
posture for everything past the spine — the escalation doctrine: no process ahead
of use.

### F5 — The known open edges (what another implementation should expect)

- **Supersession/curation.** Re-runs of the same analysis add notes; the
  question-property groups them; no supersession machinery exists (deliberately
  deferred until a second instance existed — it now has, and hand-prunes have
  already been needed: the timemodel r1→r2 pair, the AshleyDirect takeover, the
  locationless prune). A curation policy is the designated next design question.
- **The self-feeding loop and reporting-backlog detection.** Each run's close-out
  becomes the next run's input; detection exists for work-backlog, none for
  *reporting*-backlog (the I-019 three-case lifecycle is the open design).
- **Analysis-input staleness.** The detached-HEAD analysis recorded the state
  honestly but not the ref identity — the branch-context gap sits in the bucket.
- **Identity collision.** The normalization rule merges distinct folders that
  normalize to one name (recorded limitation; theoretical so far).
- **Converter fragility class.** The serializer's round-trip defect (cs008) and
  the wipe-regeneration crash (cs007) both trace to the same root: the mechanism
  must round-trip its own output byte-for-byte; the create path's shape is the
  invariant. A fresh implementation should property-test that from day one.

## Options

**Option A — replicate the actual chronology.** Build the founding store, meet the
same defects in the same order, repair each. Maximum learning fidelity, maximum
rework; the wipe-and-regenerate repair window closes as hand edits accumulate.

**Option B — front-loaded optimal sequence (F2).** Phases 0–2 absorb every lesson
the later CSs taught; authored knowledge and preservation arrive as clean
additions; the migration *pattern* is designed in but its instances wait for
reality. Lowest rework; the risk is over-building — the mitigation is the
escalation doctrine inside the sequence itself.

**Option C — minimal viable brain first (F2 Phase 1 alone), extend on demand.**
Smallest first spend; but it re-opens the door to the collapsed-entity defect
cs007 paid for, unless Phase 2's shape is still designed in on paper before the
first write.

**Recommendation — B, with C's posture for everything past the spine.** Build
Phases 0–2 with all lessons folded in (this is cs006+cs007+cs012+cs014's
cumulative shape, obtained at Phase-1 cost); then add each later phase only when
its friction appears — but build each layer to the full pattern (authored-once,
DryRun-first, harness-covered, receipt-validated) rather than a thinner version
that later needs its own cs007.

## Limitations

- **One implementation, one owner, one domain.** The invariants are argued from
  this build's coherence and its receipts, not from a second build. The
  "optimal" sequence is a rationalization — its ordering claims are validated by
  the failure history, not by counterfactual builds.
- **Small corpus.** ~718 KB across 125 notes; retrieval economics, index scaling,
  and run duration are unproven at larger sizes.
- **The open edges are real.** F5's items are unresolved here; an implementation
  inheriting this design inherits its open questions.
- **Process-context dependence.** The receipt-and-receipts discipline (F4) leans
  on a cooperative human owner willing to gate spends and verify presentations —
  a team-scale or unattended implementation would need that loop mechanized
  differently.
- **This report is itself authored-once.** Per the class contract: immutable after
  conversion; a re-analysis of this question would produce a new report grouped
  by the same `question:`, not an update of this one.
