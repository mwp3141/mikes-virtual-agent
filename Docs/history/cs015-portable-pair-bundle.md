# cs015 — The portable-pair bundle

> **Status:** Closed 2026-11-25 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — accepted to proceed 2026-11-25 — implementation
> complete; **delivered — awaiting user acceptance** — branch:
> `portable-pair-bundle`
> *(Pilot: this CS is I-021's self-application candidate. It adopts its own
> design live — the Sources section below is element 3's first use, and the
> Final→plan checkpoint above was element 4's first use: the user accepted
> to proceed in-session at the Final checkpoint, 2026-11-25, and the dated
> line above is the record. The stage-5 hold now applies: the receipt is
> the user's read of the reorganized ideas doc in the editor; stage 6
> executes on the receipt via the master's admin pass.)*

**Addresses:** [I-021](virtual-agent-ideas.md) — the portable-pair bundle
(status vocabulary, the scratch-pad boundary, minting at assignment, the
acceptance gate pair), plus its rides-alongs and migration. Absorbs the
2026-11-25 talk/command-boundary bucket line (its substance folds into
element 2's promotion boundary).

**Sources:** I-021 *(this section is element 3's design, applied to its own
CS — one intake stream used, no EAT-#### entries)*

**Plan:** [cs015-portable-pair-bundle-plan.md](cs015-portable-pair-bundle-plan.md) — spawned at Final on the accepted-to-proceed, 2026-11-25.

## Overview

Four changes to the portable skills pair — `portable-sdlc` (the process) and
`portable-docs` (the document standard) — from one converged design thread,
plus three smaller rides-alongs and the live ideas doc's normalization.

**In scope**

1. **The five-value status vocabulary** for ideas (Open / In progress /
   Done / Implemented / Dropped) — marker shapes and section placement in
   `portable-docs`, transitions in `portable-sdlc`.
2. **The bucket as scratch pad — the promotion boundary** (`portable-sdlc`
   stage 1, amending I-009's capture rule): free capture into the open
   bucket; everything past it is promotion and needs the user's word; the
   ambiguity move is ONE question, never a guess toward artifact-promotion.
3. **Minting at assignment** (both skills): `cs###` strictly sequential by
   initiation order; `I-###` minted only when the user assigns an idea to a
   CS; pre-mint ideas are unnumbered candidates; the CS declares its sources
   in a **Sources:** section; I-001…I-020 grandfathered.
4. **The acceptance gate pair**: the user's **acceptance to proceed** as an
   explicit in-window gate between CS-Final and plan generation — no spend
   begins (plan) or ends (close) without the user's word.
5. Rides-alongs: the **user-directed-hot-fix lane** in the
   formal-or-extension test; the **master-pass close-execution duty**
   mirrored into `virtual-administrator`; the **grill-skip hardening**.
6. **Migration**: the ideas-doc reorganization as the only conversion a
   previously-used repo needs, with its two boundary rules; this repo's own
   normalization pass over `Docs\virtual-agent-ideas.md`.

**Out of scope**

- The document history-handling design question and its stale plan-section
  line (`portable-docs` L406 defect) — open bucket lines; the design is
  still open.
- The roadmap/themes layer (explored 2026-11-25; shape undecided).
- The `.state\` scratchpad third door — retired by element 2 (the bucket
  already is the third door); nothing is built for it.
- The other open-bucket lines captured 2026-11-24/25 (analysis-staleness,
  milestone verdict) — they stay in the bucket, unrelated to this bundle.

**Dependencies**

- ✅ Canonical/deployed parity for both portable skills verified this
  session (SHA256 `87DA23B0…` / `C3610B56…`, match) — the byte-copy deploy
  rule's starting state.
- ✅ The verification gate exists: `Tools\scripts\verify-skills.ps1`
  (canonical↔home content-normalized hashes, reference integrity, roster
  pairwise).
- ✅ `virtual-administrator` is repo-local (`.agents\skills\`), no deploy
  step for its edit.

## Design changes

| # | Decision | Status |
|---|---|---|
| D1 | Five-value status vocabulary; shapes in `portable-docs`, transitions in `portable-sdlc` | Decided |
| D2 | The bucket is the scratch pad; promotion is the user's word; ONE question on ambiguity | Decided |
| D3 | Minting at assignment; candidates unnumbered; CS-side Sources section; grandfathering | Decided |
| D4 | Acceptance-to-proceed gate between Final and plan; stage-5 hold machinery by analogy; light record | Decided |
| D5 | Rides-along: the user-directed-hot-fix lane in the formal-or-extension test | Decided |
| D6 | Rides-along: master-pass close-execution duty mirrored into `virtual-administrator` | Decided |
| D7 | Rides-along: grill-skip hardening — a CS with no Acceptance section after the grill is a question to answer | Decided |
| D8 | Migration: ideas-doc reorganization is the only conversion; in-flight CS completes under its regime; ideas-doc-less repos need none | Decided |

**D1 — The status vocabulary.** Five values for an idea's lifecycle:
**Open / In progress (cs link) / Done (cs ref) / Implemented (extension,
date) / Dropped**. The split that motivates the fifth value: today
`portable-docs`' Done marker (`✅ Implemented in csNNN`) conflates two
different endings — work closed through a CS, and work applied as an
extension with no CS (I-009's class). The vocabulary separates them, and the
live doc's dominant shapes become the standard:

- **Open** — the entry's first body line reads `**Open** — <capture or
  promotion note>` (the existing de facto shape: I-019, I-021).
- **In progress** — `> **In progress:** [csNNN](csNNN-<branch>.md)` under
  the heading (existing shape, unchanged).
- **Done (cs ref)** — `**✅ Done <date>** (csNNN, <one-line disposition>)`
  as the first body line (the live doc's majority shape).
- **Implemented (extension, date)** — `**✅ Implemented <date>** —
  extension-class, no CS (<one-line disposition>)` (I-009's shape).
- **Dropped** — the entry moves to the Dropped section with a one-line
  reason (existing).

Section placement (`portable-docs`): open ideas above; the Done and Dropped
sections below. Transitions (`portable-sdlc`): CS started → In progress
(existing); CS merged → Done (stage 6's existing act, reworded to the new
marker); extension application → Implemented; abandonment → Dropped; the
sweep's dispositions map onto these transitions.

**D2 — The promotion boundary.** `portable-sdlc` stage 1's bucket text is
amended (this is I-009's capture rule, corrected by its own first big
absorption): the agent may capture **freely into the open bucket** —
scratch-grade by design; mix, match, and removal is the bucket's nature.
Everything past the bucket — the ideas doc proper, the attention list, board
writes — is **promotion, and promotion is the user's word**. The ambiguity
move: when capture-vs-talk is unclear, ask **ONE question** — never guess
toward artifact-promotion. This absorbs the talk/command-boundary line's
diagnosis: I-009's catch-everything rule converted talk into commitments
(the staleness musing, the milestone verdict, the struck attention item were
its instances); the corrected rule is two-sided — what the user *directs*
gets captured; what the user *says in passing* produces nothing without an
explicit handoff word. The boundary carries the **capture side** of that
contract; the command side (commands execute fully without check-backs)
stays governed by the framework's conduct rules — no rules-layer edit in
this CS. The `.state\` scratchpad third door is retired: the
bucket already is the third door.

**D3 — Minting at assignment.** The CS sequence is the only execution
ledger. `cs###` numbers are strictly sequential **by initiation order**
(codifying the existing de facto practice — a CS's number is spent when the
CS is initiated, not when it merges). `I-###` numbers are **not** minted at
capture or promotion: they are minted when the user assigns ideas to a CS —
the assignment act mints the numbers as its receipt. Pre-mint ideas are
**candidates**: named, unnumbered, scratch-grade. The linkage is **N:1 and
0:1**, declared on the CS side: a CS gains a **Sources:** section listing
its `I-###` and/or `EAT-####` entries (two intake streams — the ideas doc
and Jira tasks — one CS sequence). **Grandfathered:** I-001…I-020 keep their
numbers and their history.

**D4 — The acceptance gate.** The lifecycle gains the user's **acceptance
to proceed** as an explicit gate between CS-Final and plan generation: an
in-window checkpoint — the minion pauses at Final, states the CS is ready,
and the user accepts to proceed in the session. If the user disengages, the
stage-5 hold machinery applies by analogy: "awaiting your acceptance to
proceed" surfaces on the attention list until the word arrives. The record
is light — a dated accepted-to-proceed line **in the CS status callout**
(`> **Status:** Final — accepted to proceed <date>` — the receipt lives on
the artifact it releases); no new status value. The design
statement: **no spend begins (plan) or ends (close) without the user's
word** — the 2026-11-24 stage-5/6 hold and this gate are one pattern at two
positions. Text homes: `portable-sdlc` stage 3 (the plan spawns only on the
accepted-to-proceed) and `portable-docs`' plan section (the spawn condition
gains the acceptance).

**D5 — The user-directed-hot-fix lane.** The formal-or-extension test gains
a third lane: a change that is behavior-changing, user-commanded, and
self-validating the same day may be executed ad hoc without the ceremony —
the three conditions are **conjunctive and complete**: anything failing one
goes back through the normal test. The 2026-11-24 acceptance-hold hot fix
is the exhibit (the session-label contract, fixed same-day on the user's
word).

**D6 — The master-pass close-execution duty.** `portable-sdlc` stage 6
already assigns the close's execution to the master's admin pass on the
receipt (the 2026-11-24 hot fix). This CS mirrors that duty into
`virtual-administrator`'s own text so the admin skill owns what its passes
do: on an acceptance receipt — given in-session or arriving through an
ingested post — the pass executes the CS's close procedure, and the
attention list gains the "awaiting your acceptance" surfaces (both the
stage-5 hold and this CS's Final→plan gate).

**D7 — The grill-skip hardening.** After a grill, a CS with no Acceptance
section is a question to answer, not an omission to accept: the grill's last
checkpoint confirms the Acceptance section exists or records why it is
omitted (who verifies, what receipt). Text homes: `portable-sdlc` stage 2's
iterating-to-final rule and `portable-docs`' Acceptance section note.

**D8 — Migration.** Because CS creation and execution have been disciplined,
the only conversion a previously-used repo needs is the **ideas-doc
reorganization** — marker standardization, section placement, and the
coexistence representation: repos grandfathered under the old regime hold
numbered ideas with no CS (this repo's I-019 and I-011 — minted at
promotion), which the new system would call unnumbered candidates, so the
reorganized doc shows legacy numbered ideas and new-regime candidates side
by side without pretending they are the same thing. Two boundary rules: an
**in-flight CS completes under the regime it started with** (no mid-CS
conversion), and a **repo without an ideas doc needs no conversion at all**
— the new behavior is its first behavior. Everything else is
forward-looking: the bucket, board, vault, and `.state\` artifacts are
untouched; historical `I-###` references in logs, session records, and vault
notes stay valid under the grandfathering.

## Implementation

**1. `Tools\user\skills\portable-sdlc\SKILL.md` (canonical)**

- [x] Stage 1 — the promotion boundary: the capture rule amended to the
      two-sided form (directed → bucket; talk → nothing without a handoff
      word), the promotion boundary stated, the ONE-question ambiguity move,
      the third-door retirement.
- [x] Stage 1/2 — minting at assignment: candidates defined; the
      CS-creation step becomes the minting point; `cs###` initiation-order
      codified; the Sources section's linkage rule.
- [x] Stage 2 — the formal-or-extension test gains the hot-fix lane (D5).
- [x] Stage 2 — the grill-skip hardening in iterating-to-final (D7).
- [x] Stage 3 — the acceptance gate: the stage-table row and the stage body
      gain the accepted-to-proceed condition (D4).
- [x] Stage 1 sweep / stage 6 — the sweep dispositions and the close act
      reworded to the five-value transitions (D1).

**2. `Tools\user\skills\portable-docs\SKILL.md` (canonical)**

- [x] Ideas-doc section — the five-value vocabulary, the marker shapes, the
      section-placement rule, the candidates representation (OQ 4) (D1, D3).
- [x] CS section — the **Sources:** entry in the standard structure (D3).
- [x] Plan section — the spawn condition gains the accepted-to-proceed (D4).
- [x] Acceptance section — the grill-skip note (D7).

**3. Redeploy and gate**

- [x] Byte-copy both edited skills to `~\.agents\skills\`, SHA256-verified.
- [x] `Tools\scripts\verify-skills.ps1` → GREEN.

**4. `.agents\skills\virtual-administrator\SKILL.md` (repo-local)**

- [x] The close-execution duty and the attention-list "awaiting your
      acceptance" surfaces (D6).

**5. `Docs\virtual-agent-ideas.md` — the normalization pass (D8)**

- [x] I-020: retire the stale In-progress pointer; move the entry below
      `## Done` with its Done marker in the standard shape (resolved —
      moves with the other four).
- [x] Move I-009, I-005, I-007, I-008 below `## Done` (the
      implemented-but-unmoved set), markers in the standard shapes.
- [x] Remove the absorbed talk/command-boundary bucket line (I-021 carries
      its substance); the other bucket lines stay.
- [x] The coexistence representation for candidates (OQ 4).
- [x] I-021's In-progress pointer (added at CS creation, this step verifies
      it).

**Docs (at merge)**

- [ ] `Docs\virtual-agent-design.md` — the six-stage table's row 3 gains
      the gate; new decision row(s) for the bundle; the methodology section's
      prose where it names the plan spawn and the idea lifecycle.
- [ ] `Docs\virtual-agent-guide.md` — §4: the Plan bullet gains the
      acceptance step; the buckets text gains the promotion boundary; the
      capture examples stay true to the amended rule.

## Validation

- [x] `Tools\scripts\verify-skills.ps1` → GREEN (no MISSING/MISMATCH/DANGLING).
- [x] SHA256: both edited canonical skills == their deployed copies.
- [x] Ideas doc structure: every ✅-marked entry sits below `## Done`; no
      In-progress marker on any Done entry; exactly one In-progress marker
      (I-021 → this CS); markers match the D1 shapes; all relative links
      resolve.
- [x] The CS's own Sources section present and correct (self-application).

## Migration scripts

None — no one-time scripts; the normalization pass is a direct edit whose
before/after lives in git history.

## Manual procedures

None — the work is document and skill text, executable from the repo.

## Acceptance

- **Who tests:** the user.
- **What test:** a read of the reorganized `Docs\virtual-agent-ideas.md` in
  the editor — the open area (open ideas above, the Candidates section
  beside the grandfathered numbered ideas), the Done section's order and
  marker shapes, and the removed absorbed bucket line. The skill and design
  doc edits are covered by the minion's own verification (gate GREEN,
  hash-verified redeploy, structural checks).
- **The receipt:** the user's word that the reorganized doc reads right —
  given in-session or ingested later; stage 5 ends at *delivered — awaiting
  user acceptance* and stage 6 executes on the receipt (the master's admin
  pass if this window is gone).

## Open questions

1. ~~**Branch name.**~~ Resolved: `portable-pair-bundle` (user, 2026-11-25).
2. ~~**Rides-alongs in or out?**~~ Resolved: all three ride this CS (user,
   2026-11-25) — D5, D6, D7 stand as designed.
3. ~~**The marker shapes.**~~ Resolved: as drafted (user, 2026-11-25) —
   Done `**✅ Done <date>** (csNNN, <disposition>)`; Implemented
   `**✅ Implemented <date>** — extension-class, no CS (<disposition>)`;
   Open `**Open** — <note>`; In progress and Dropped unchanged. The
   `✅ Implemented in csNNN` conflation retires.
4. ~~**The candidates representation.**~~ Resolved: a `## Candidates`
   section in the open area holding named, unnumbered, scratch-grade
   entries; a candidate graduates to `## I-###` when the user assigns it to
   a CS (user, 2026-11-25). Folded into D3 and D8.
5. ~~**What does Open mean under minting-at-assignment?**~~ Resolved: as
   drafted (user, 2026-11-25) — Open = a minted numbered idea with no CS
   yet; its population is the grandfathered set (I-019, I-011) plus the
   transient between minting and CS start. The normal forward path is
   candidate → minted at assignment.
6. ~~**The accepted-to-proceed record's home.**~~ Resolved: the CS status
   callout (user, 2026-11-25) — folded into D4.
7. ~~**I-020's placement.**~~ Resolved: I-020 moves below `## Done` with the
   other four (user, 2026-11-25) — the placement rule is mechanical.
8. ~~**The `?` prefixes.**~~ Resolved: dropped as a stale description (user,
   2026-11-25) — no `?` prefix exists on those headings in HEAD or the
   working tree (verified against both); the rest of the normalization
   stands.
9. ~~**The amended capture rule's coverage.**~~ Resolved: the capture side
   only (user, 2026-11-25) — folded into D2; the command side stays with
   the framework's conduct rules.
10. ~~**The rules-layer mirror.**~~ Resolved: out of this CS (user,
    2026-11-25) — no `~\.agents\rules\` edit.
11. ~~**The hot-fix lane's bounds.**~~ Resolved: the three conditions are
    conjunctive and complete (user, 2026-11-25) — folded into D5.
12. ~~**This CS's acceptance.**~~ Resolved: the user's read of the
    reorganized ideas doc in the editor is the receipt (user, 2026-11-25) —
    written into the Acceptance section; minion verification covers the
    rest.
