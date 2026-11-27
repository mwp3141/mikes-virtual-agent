---
category: internal
kind: artifact
project: mpennell-virtual-agent
title: The CS-by-CS build digest - what each change spec contributed to the second brain
summary: Ten change specs (cs006-cs015, 2026-11-19 to 2026-11-25) mapped to the store capability each contributed, the transferable principle it teaches, and the defect it cost or fixed - the evidence layer for the analysis report's layering sequence.
session: minion-generic-analyst-2026-11-25
captured: 2026-11-25T15:06:52.196Z
agent: generic-analyst
status: ingested
---

# The CS-by-CS build digest — what each change spec contributed to the second brain

The evidence layer for the analysis report "Building a session-fed knowledge brain: the distilled sequence" (session `minion-generic-analyst-2026-11-25`, 2026-11-25). Each entry: what the change spec contributed, the transferable principle it teaches, and the defect it cost or fixed. Composed from the CS documents read in full from git history (CS files are deleted at close per the D11 disposition — the text survives in git), the design doc's decision rows D15–D25, and the activity log's operational history.

## cs006 — the second brain (2026-11-19/20; board tracker EAT-2023)

- **Contribution:** the founding store — a standalone, repo-relative, git-versioned vault; one repo-local skill owning store contract + extraction + retrieval + memory; the flat layout with the dual-duty tag taxonomy; the two-stream separation (administrator vs extractor, fire-and-forget at the pass tail); the workspace entity and the recent-workspaces memory; the documented retrieval convention; reports-only conversion (git keeps documents); the delete-at-close traceability disposition; the `.obsidian` two-list config contract; non-null referential integrity; the idempotent backfill (42 records).
- **Principle:** the invariants first — one writer, flat classification, curated intake, convention-not-machinery retrieval, presentation-never-truth index.
- **Cost:** the workspace/repo one-note collapse (corrected by cs007); the capture stack it replaced was deleted outright, its disciplines mined as design input.

## cs007 — second-brain repairs (2026-11-20)

- **Contribution:** the entity-model split — workspace (the generic operational footprint) vs repo (the EA entity record); remote-anchored identity gating (objectivity); generated-snapshot bodies with curated-preservation; the frontmatter-wikilink cross-reference convention (no reciprocal links, bodies self-contained); board-key mining; lifecycle-state non-leak; single-source derived values; master-owned vault commits (the run never commits); wipe-and-regenerate as the young-corpus repair posture; the index's Repos section.
- **Principle:** split overloaded notes by *kind of fact* (machine-local operational vs enterprise entity); identity needs an objective anchor; curated content must survive regeneration.
- **Cost:** possible only because the corpus was one day old — wipe-and-regenerate does not scale to an edited vault; this is why the split belongs at birth in a fresh build.

## cs008 — the first sweep (2026-11-21; brain-relevant rows)

- **Contribution:** the converter's serializer fix — link-valued frontmatter quoted, unbounded blank-line growth stopped; the create path's shape became the round-trip invariant; the static agent registry; the generic-analyst persona.
- **Principle:** a mechanism must round-trip its own output byte-for-byte; the create path's shape is the invariant to property-test.
- **Cost:** the link defect had silently silenced workspace→repo graph edges since the prior rewrite — property-test the round trip from day one.

## cs009 — the repo relocation (2026-11-21; brain-relevant rows)

- **Contribution:** the self-healing path rule — the converter refreshes workspace `path:` facts at every run; work-then-move sequencing; the direct-to-main posture.
- **Principle:** derived state self-heals at every run; identity (the remote) and location (the path) are separate facts.

## cs010 — the analysis-report class (2026-11-22)

- **Contribution:** the first authored record class — the optionality criterion, authored-once immutability, live review before transport, the question-anchored body shape; the `kind:` router of record in the one producer lane; the locationless workspace (binding by relevance, not run-location); the duty map (declared once in the persona, defined once in the store contract, transported once in the collector); the session scratch space; the converter harness (47 assertions).
- **Principle:** authored knowledge is a different mutation authority than converted records; attribution is a binding decision, not a path derivation.
- **Cost:** `kind:` had to be retrofitted onto existing posts (kind-less posts grandfathered) — design the transport envelope's router from day one.

## cs011 — the repo-analysis skill (2026-11-23; brain-relevant rows)

- **Contribution:** the standardized baseline capture — three fixed areas (the GitHub profile, the deployment environment, the external dependencies) composed into the analysis report's Baseline subsection; one skill, two roles.
- **Principle:** standardized analysis flavors extend the authored class without new classes; the escalation doctrine governs any future data-file split.

## cs012 — the dot-name fix (2026-11-23)

- **Contribution:** one normalization rule at the converter's parse boundary (dot-prefixed names strip for derived surfaces; facts keep their true forms); the path probe's exact-then-dotted order; the `-MigrateDotNames` mode — generic, re-runnable, idempotent, DryRun-first, frontmatter-only rewrites.
- **Principle:** one rule at the mechanism boundary beats any rename map; migrations are mechanism modes, never one-off scripts; DryRun before every live run.
- **Cost:** the defect (a dot-prefixed workspace splitting its identity three ways) was invisible until the human's tool hid the dot-named note; reality teaches the edge cases, not design.

## cs013 — preserve-first artifact ingestion (2026-11-24)

- **Contribution:** the source-material seam (byte-identical raw text, taxonomy-free by construction, searchable, graph-excluded); the reference note (one knowledge record per artifact; the chain analysis → reference → seam); preserve-first with no size gate (the documented escape: a reference note alone + a `source:` pointer); supplements-as-artifacts; the taxonomy resolution (the `#reference` family dissolved, `#artifact-summary` added); the `-MigrateTaxonomy` mode; the artifacts-before-report conversion ordering.
- **Principle:** preservation dissolves intake friction ("careful about what raw stuff I would import" was a design defect, not user caution); the transport guarantee lives at the transport — what ships is what's preserved.
- **Cost:** none structural; the AshleyDirect import proved it live, then required a user-directed removal of the superseded analysis note.

## cs014 — artifact-session linkage (2026-11-24)

- **Contribution:** the session label as the mandatory join key — every post a session makes carries one stable self-chosen label, stamped identically; the reference note's always-on `session:` link resolved against the vault's session records; the exclusive one-anchor rule (set member → the analysis report only, no workspace; standalone → workspace + session; never unanchored); the hand-patch disposition for a one-note repair.
- **Principle:** provenance is a link, not a hope; when identity must be self-declared, mandate it — omit-when-unknown reproduces the bug for every session that cannot know its id (which is every spawned one).
- **Cost:** the bug itself — the first live artifact import shipped with no session linkage; discovered in acceptance, hot-fixed the same day.

## cs015 — the portable-pair bundle (2026-11-25; the process regime)

- **Contribution:** the governance layer around future brain changes — the five idea-status values, minting-at-assignment, the Sources section (the idea→CS linkage), the acceptance-to-proceed gate (no spend begins or ends without the user's word), the user-directed-hot-fix lane, the grill-skip hardening; piloted on itself (the self-application test).
- **Principle:** the discovery loop is governed, not just observed — the user's word gates both spend positions; transaction integrity is the synergy metric (the user's cs015-close verdict, in the open bucket).

## The phase mapping (to the analysis report's F2 sequence)

| Phase | Absorbs |
|---|---|
| 0 — Priors | the pre-cs006 state: the inbox producer contract, the activity log, the portable pair (cs005) |
| 1 — Event stream + join key + sole writer | cs006, with cs014's session label and cs010's `kind:` routing folded in from day one |
| 2 — Harden the entity model | cs007 (+ cs009's self-healing path rule; + cs008's round-trip invariant as a day-one property test) |
| 3 — Authored knowledge + honest binding | cs010 (+ cs011's standardized baseline) |
| 4 — Normalization + migrations-as-modes | cs012 (+ cs013's `-MigrateTaxonomy` as the pattern's second instance) |
| 5 — Preservation | cs013 |
| 6 — Steady state | the operational loop's evidence: D14 commits, pass-tail fires, backlog self-heals, live receipts, the hand-prunes |
| 7 — Domain enrichment | post-milestone (the 2026-11-24 "locked in for baseline knowledge capture" verdict marks the transition); cs015 governs everything from here |
