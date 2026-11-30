# cs014 — Artifact-path session linkage: the transport post and reference note carry the session

> **Status:** Closed 2026-11-24 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `artifact-session-linkage` (work runs
> direct-to-main per the cs009 D8 precedent — the slug names the change, the
> commit series carries it). All three grill questions resolved 2026-11-24;
> the plan is `cs014-artifact-session-linkage-plan.md`. Implemented
> 2026-11-24 — **delivered, awaiting user acceptance** (the stage-5 hold:
> the acceptance test is user-side, in Obsidian; stage 6 does not execute
> until the receipt lands, and the master's admin pass executes the close).

## Addresses

- **I-020** — Artifact-path session linkage (the idea record in
  `Docs\virtual-agent-ideas.md` is the source of truth; its three open
  questions are this CS's grill agenda, restated below). A **bug fix**
  against the cs013 mechanism: the implementation matches the contract as
  written; the contract is what dropped the leg.
- Completes cs013's chain (analysis → reference → seam) with the session
  leg the analysis-report path already has; the resolution rule matches
  the analysis-report `session:` semantics exactly, never alters them.
- **Amends cs013 D2 on one point:** the reference note's `workspace:` was
  non-null on every note ("no reference note is ever fully unanchored");
  under the resolved link configuration, set-membership artifacts drop
  `workspace:` and anchor via the analysis report instead. The
  never-unanchored property now belongs to the configuration, not the
  property: every reference note is anchored — by its workspace, or by
  its analysis report.
- Composes with cs012's migration precedent for any existing-note repair
  — resolved here as a hand-patch (D3); no migration mode is built.
- Vault and inbox writes stay out of this CS's commit series per the cs007
  D14 posture — the master commits them.

## Overview

The artifact path has no session linkage anywhere, while the
analysis-report path does. The analysis-report post carries
`session: <the producing session's id>` and its note resolves it to a
`session:` wikilink against the vault's session records (omitted when
unresolvable). The cs013 artifact transport post's envelope carries no
`session:` field, and the reference-note property mapping lists only
`workspace:` / `artifact:` / `source:` / `captured:` — so nothing ties a
preserved artifact or its reference note to the session that produced the
material. In the graph the artifact hangs off its workspace link and the
seam file only; the seam carries no frontmatter by design, so the
reference note is the only possible link home. The AshleyDirect import —
the artifact path's first live use — compounds it: the original
analysis-report note was removed at the user's direction during the
import, so the analyst session record
(`internal-20261123T193733Z-locationless-generic-analyst`) now has no
living link to the inventory material it produced.

The user's frame at the grill: the relationship to session is broken, and
only that. The fix restores the relationship — no artifact is synthesized
to do it (no replacement post, no transport re-run).

**In scope:** the `kind: artifact` transport post gains `session:`; the
reference note gains `session:` (always, resolved per the rule) and the
exclusive second-anchor configuration; the converter's reference-note
writer, session resolution, and set-membership scan; the harness; the
store contract's property mapping, link-configuration rule, and
cross-reference convention; the collector's artifact-transport contract;
the one existing reference note's hand-patch.

**Out of scope:** the seam stays frontmatter-free (by design, untouched);
any change to the analysis-report `session:` semantics (matched, not
altered); the vault-curation posture; informal-item linking logic; the
`source:` lineage semantics themselves (read only as the repair's
evidence, never as a resolution input); no reciprocal `analysis:`
property (cs013 Q5's decision stands — backlinks render the edge).

**Dependencies:** none open — cs013's artifact mechanism is landed (✅);
cs012's migration pattern is landed (✅, referenced as precedent only).

## Design changes

### D1 — The transport post carries the producing session's id *(Decided)*

The `kind: artifact` transport post's frontmatter template
(`virtual-session-collector`, the artifact-transport section) gains
`session: <the producing session's id>` — parallel to the
analysis-report post's field of the same name and semantics: the id of
the session that produced (shipped) the artifact, recorded at post
authoring, omitted by the collector only when unknown. The extraction
mechanism consumes it; the reference note is where it becomes a link.

- Decided (the fix direction, user-captured at I-020).

### D2 — The reference note's link configuration *(Q1 resolved)*

Every reference note is **always linked to the session that created it**,
and carries exactly one contextual anchor:

1. **Set member** — the artifact is associated with an analysis report
   (its slug appears in an analysis report's `artifacts:` list): the
   note links to the analysis report **exclusively** — that edge renders
   through the existing backlink mechanism (the analysis note's
   `artifacts:` list; no reciprocal property, cs013 Q5 stands) — and
   carries **no `workspace:` property**.
2. **Standalone** — the artifact is not associated with an analysis
   report: the note's link configuration is **identical to an analysis
   report's** — `workspace:` (derived from the post's `project:`,
   non-null, `[[locationless]]` included) plus `session:`.

The `session:` property itself:

- **Input:** the post's own `session:` value (D1). **Lookup:** matched
  against the vault's session map (id → session-record note basename,
  built from the vault's `#session-record` notes' `session:` properties —
  the same map the analysis pass already builds). **Resolved:** a map hit
  writes `session: "[[<session-record-note>]]"`. **Unresolvable:** no map
  hit, or no post value → the property is **omitted, never invented**.
- **No lineage consultation:** `source:` stays a recorded lineage value
  only; it is never read to resolve a session. One resolution mechanism
  vault-wide, identical to the analysis-report rule.
- The design intent is *always linked*; omit-when-unresolvable is the
  only escape, and it never fabricates.

Set membership is determined at conversion time: the run's
analysis-report posts **plus** the vault's existing analysis-report notes
are scanned for the reference-note slug in an `artifacts:` list.
Undeterminable → the standalone shape (the safe default — the note is
never unanchored). Membership is evaluated once, at write time — the
authored-once rule means a later claim does not rewrite an existing note
(the owner re-authoring in Obsidian is outside the mechanism).

- Decided: the composite rule (the user's two-configuration frame,
  confirmed at the grill).

### D3 — The one existing reference note: hand-patch *(Q2 resolved)*

`brain\ashleydirect-repo-inventory.md` — the vault's only existing
reference note — predates the fix and carries no `session:`. The repair
is a **hand-patch**: one frontmatter line,
`session: "[[internal-20261123T193733Z-locationless-generic-analyst]]"`,
added by this session. Under D2's configuration the note is standalone
(unclaimed — its analysis report was removed) → current state +
`session:` is exactly the case-2 shape; nothing else moves. No new
artifact is synthesized; no migration mode is built for a one-note
repair. The vault write stays out of the commit series (the master
commits it).

- Decided (the user's direction at the grill: the session relationship is
  broke and only that; fix it in place).

### D4 — Disposition *(Q3 resolved)*

The change jumps the queue as a bug fix (I-009's urgent-or-broken clause)
— the mission's launch itself is the disposition; confirmed at the grill.

- Decided.

## Implementation

### `second-brain` skill (`.agents\skills\second-brain\SKILL.md` — repo-local canonical)

- [x] The property mapping: the reference-note bullet gains `session:`
      (always, resolved per D2, omitted when unresolvable) and the
      conditional `workspace:` (standalone only — the D2 amendment of
      cs013's non-null rule recorded here).
- [x] The link-configuration rule: the two configurations (set-member
      exclusive; standalone = analysis-report shape) documented in the
      reference-note record-class section.
- [x] The cross-reference convention: the `session:` link joins the
      reference note's link set (the chain completes: session → analysis
      → reference → seam).
- [x] The artifact-transport converter-contract section: the reference
      note's frontmatter list, the membership scan, the authored-once
      caveat (membership evaluated once, at write time).

### `virtual-session-collector` skill (`Tools\user\skills\virtual-session-collector\`)

- [x] The artifact-transport post's frontmatter template gains
      `session: <the producing session's id>` (D1), omitted only when
      unknown — the summary template's known-or-omitted guidance.
- [x] Home re-deploy hash-verified (`~\.agents\skills\virtual-session-collector\`).

### The converter (`Tools\scripts\convert-to-brain.ps1`)

- [x] TDD: harness coverage first (red), then the mechanism (green).
- [x] The reference-note writer gains `session:` with the D2 resolution
      rule (the vault session map, built before the seam pass so this
      run's session records resolve).
- [x] The membership scan (run-input analysis posts + existing vault
      analysis notes, `artifacts:` lists) driving the conditional
      `workspace:`; standalone as the undeterminable default.
- [x] No migration mode (D3: the hand-patch wins).

### The vault (`brain\`)

- [x] The hand-patch per D3: `session: "[[internal-20261123T193733Z-locationless-generic-analyst]]"`
      added to `brain\ashleydirect-repo-inventory.md` — executed by this
      session, **never committed by this series** (the cs007 D14
      posture; the master commits vault changes).

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md`: a new decision row for cs014 (the
      link-configuration rule; the cs013 D2 amendment noted).
- [ ] `Docs\virtual-agent-ideas.md`: I-020 marked Done at close (stage 6
      — gated on the acceptance receipt, below).

## Migration scripts

- [x] Resolved at the grill (D3): none — the hand-patch wins; no
      migration mode is built for a one-note repair.

## Manual procedures

- [x] None anticipated — all surfaces are mechanism- or session-writable;
      the repair target is frontmatter-only and vault-side.

## Validation

- [x] The harness passes (assertion count grows; red→green discipline
      shown in the commit series), covering: session resolution
      (resolvable → link; unresolvable → omitted), the membership scan
      (claimed → no workspace; unclaimed → workspace), and idempotence.
- [x] A live receipt on the real vault: the hand-patched reference note
      carries `session: "[[internal-20261123T193733Z-locationless-generic-analyst]]"`
      with its `workspace:` intact (case-2 shape); a fresh conversion run
      leaves it intact (authored-once + idempotence).
- [x] Gate GREEN (`Tools\scripts\verify-skills.ps1`) after canonical
      edits and the home re-deploy.
- [x] Vault and inbox stay out of the commit series throughout (the
      cs007 D14 posture); the master commits vault changes.

## Acceptance

- **Who tests:** the user, in Obsidian (user-side — the 2026-11-24
  acceptance-hold posture).
- **What test:** the reference note shows the `session:` link to the
  analyst session record; in the graph view the artifact's reference
  note links home to the session that produced the material.
- **The receipt:** the user's word, given in the master's window.
  Stage 6 does not execute until the receipt lands — this session ends
  at **delivered — awaiting user acceptance**, the hold recorded in the
  close-out; the master's admin pass executes the close on the receipt.

## Open questions (the grill agenda — I-020's three, never renumbered)

1. ~~**The resolution rule for lineage-carrying artifacts:** the shipping
   session's own id vs through-lineage (`source:` → the referenced
   processed post's `session:`) vs own-session-first-with-lineage-fallback.~~
   Resolved: the user's composite frame — **always linked to the session
   that created it, plus exactly one contextual anchor** (see D2): the
   post's own `session:` id resolves against the vault's session records
   (omitted when unresolvable, never invented, no lineage consultation);
   set-members anchor exclusively via the analysis-report backlink (no
   workspace), standalone anchors match an analysis report's shape
   (workspace + session).
2. ~~**The stopgap for the one existing reference note:** hand-patch
   `brain\ashleydirect-repo-inventory.md` with
   `session: "[[internal-20261123T193733Z-locationless-generic-analyst]]"`
   now, vs leave it to the fix's own migration (the `-MigrateTaxonomy`
   precedent: DryRun-first, idempotent, frontmatter-only), vs both.~~
   Resolved: **hand-patch** (see D3) — the user's direction: the session
   relationship is broke and only that; no artifact synthesized; no
   migration mode for one note.
3. ~~**Disposition:** rides the weekly sweep default, or jumps the queue
   as a bug fix.~~ Resolved: **bug fix now** (see D4) — the mission's
   launch is the disposition, confirmed at the grill.
