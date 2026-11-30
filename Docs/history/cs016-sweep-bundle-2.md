# cs016 — The 2026-11-26 sweep bundle: the framework's open items consolidated

> **Status:** Closed 2026-11-26 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — accepted to proceed 2026-11-26 (branch `sweep-bundle-2`; grilled to Final with all nine open questions resolved in-window, then accepted in the same window per D25)

## Addresses

- [I-022](virtual-agent-ideas.md) — The 2026-11-26 sweep bundle: the framework's open items consolidated (all eight items below; item 6 is recorded as a disposition, not designed).

**Plan:** [cs016-sweep-bundle-2-plan.md](cs016-sweep-bundle-2-plan.md) (spawned at Final on the accepted-to-proceed 2026-11-26).

## Sources

- I-022 (the ideas doc — the 2026-11-26 sweep's consolidation; the linkage is N:1, declared CS-side). No Jira task — framework-internal work at idea stage (the cs015 posture).

## Overview

The second bucket sweep (2026-11-26) consolidated the framework's eight open bucket items into I-022. This CS turns that bundle into the design and implementation of record: seven items land as amendments to the framework's skills and current-state docs; the eighth (the I-019 carried line) is recorded as a disposition only.

**In scope:**

1. **The bucket-line format rule** — the bucket-line format gains a bold title (≤ 5 words) immediately after the date, codifying the bold-lead format the 2026-11-26 minion bucket edit introduced; the existing ideas-doc lines already comply.
2. **The idea-authority rule** (user direction, three parts) — the agent does not add ideas unless explicitly requested; when the user asks for an idea, the default destination is the open bucket; the user may ask for a numbered (I-###) or CS-ready idea, which generally correlates to high priority. This amends the bucket header's catch-everything default in every surface that carries it.
3. **The editorial-layer rule** — the artifact set's audience posture (the analysis report is the shared output; the artifacts are the internal evidence layer handed over on challenge; internal ≠ lesser — the preserved class is the evidence-grade tier whose referential detail compounds across the progressive-report series as the citation bank) becomes a written rule instead of an authorial habit.
4. **The milestone verdict** — the user's 2026-11-24 verdict at the attachments test ("the basic relationships and entities are locked in for baseline knowledge capture") is recorded where it can steer what lies ahead: the phase transition from structure-building to knowledge-capture.
5. **The document-history disposition** — how closed CSs/plans remain reachable for the user (not git-savvy; browsable in the editor). Decided in the grill: D11's delete-at-close amends to **move-and-index** with an on-demand materializer (D5). The item's embedded stale plan-line clause is already discharged (fixed ad hoc 2026-11-26; canonical `portable-docs` L427-429 rewritten, home redeployed, verify-skills GREEN).
6. **The I-019 disposition** — the bundle carried I-019's promoted-record line; the sweep's disposition is to leave I-019 standing, awaiting its spawn word. Recorded here; nothing designed.
7. **The vault-curation posture** — the user prefers minimal per-workspace record sets (exactly the four elements an initial repo-analysis run yields: workspace note, repo note, session record, analysis report); same-question re-runs currently *add* a report each (the r1→r2 pair was pruned by hand 2026-11-23). Decided in the grill: a **standing curation policy** with the four-element set as written doctrine (D7).
8. **Informal-item linking logic** — the 2026-11-22 follow-on to cs010's drop zone. cs013 (2026-11-24) since added the routing (preserve-first, never pooled; the curating session becomes the producer) and cs014/D24 the link configuration. Verified discharged in the grill — no residual scope (D8).

**Out of scope:** I-019 itself (standing, its own idea and grill agenda); I-011 (the AshleyCode 0.3.7 upgrade); the roadmap/themes layer (shape undecided — I-021 deliberately excluded it); any converter/harness code changes beyond what item 7's decision requires.

**Dependencies:** ✅ the portable pair current state (cs015's mechanisms live); ✅ the D24 link configuration (cs014); ✅ the cs013 routing. Nothing blocked.

## Design changes

Decisions recorded per item, grilled with the user. Status column: **Decided** (the user's captured direction or a grill resolution) / **Open** (on the grill agenda).

| # | Decision | Choice | Why | Status |
|---|---|---|---|---|
| D1 | Bucket-line format | Every bucket line reads `- <date> — **Title (≤ 5 words)**: <change> — <target>`; the title is the bold lead immediately after the date, capped at 5 words. **Surfaces:** the full spec in `portable-docs` (the format authority, L336); `portable-sdlc`'s capture phrase syncs minimally ("date, bold title, change, target") without restating the spec. **Cap enforcement: author discipline** — no mechanism | The bold lead makes the sweep's read-through scannable and the 5-word cap keeps the line one line; codifies the format already live in the ideas doc; the house pattern holds (formats in portable-docs, process in portable-sdlc); a format checker would be ceremony against the scratch-pad's nature | **Decided** (grill Q7, 2026-11-26) |
| D2 | Idea-authority | (1) capture is **user-initiated only** — the agent adds an idea only when the user explicitly asks; no agent-side judgment about whether an utterance "was" an idea request; (2) when asked, the default destination is the open bucket; (3) a user-asked numbered (I-###) or CS-ready idea bypasses the bucket and generally correlates to high priority (behavior guidance, `portable-sdlc` stage 1). **Ask-first replaces the two-sided capture outright** — the ONE-question ambiguity move dissolves with it (its territory was capture-vs-talk; the formal-or-extension test's separate one-question clause survives untouched). **Full text in three surfaces**, each in its own register: `portable-sdlc` stage 1, the ideas-doc bucket header, the guide §4 buckets paragraph | The catch-everything default (I-009) produced a high error rate distinguishing coding requests from discussion/exploration through questioning; the user's word is the only capture trigger; each surface already carries the old text, so each carries the new — no pointer indirection | **Decided** (grill Q8, 2026-11-26) |
| D3 | Editorial layer | A one-line rule stating the audience posture: the analysis report is the shared output; the artifact set is the internal evidence layer, handed over on challenge; internal ≠ lesser — the preserved class is the evidence-grade tier, and its referential detail compounds across the progressive-report series as the citation bank. **Placement: both** — the operating rule in the analyst persona (the artifact-at-close section, after "ship the set"), one user-facing sentence in the guide §6 | The set-shipment structure is codified (one report per question, supplements-ship-as-artifacts, the analysis → reference → seam chain) but the audience posture exists only as the analyst's authorial choice and the user's stated intent; codifying it makes the posture survive sessions; the cs015 pattern (duties in skills, explanations in the guide) | **Decided** (grill Q5, 2026-11-26) |
| D4 | Milestone verdict | The 2026-11-24 verdict is recorded as **one sentence in the design doc's brain section**: the record classes and link configurations proven end-to-end live (2026-11-24, the attachments test), the phase transition from structure-building to knowledge-capture riding in the same sentence | The verdict is current-state fact ("proven live") — exactly what the design doc describes; no new vault record class (consistent with D7's minimal doctrine); no dependency on the undecided roadmap layer | **Decided** (grill Q6, 2026-11-26) |
| D5 | Document history | At close, the CS and plan **move** to `Docs\history\` with an index README hyperlinking them (the pre-cs006 shape, as a move rather than a copy); D11's stage-6 procedure amends from delete-at-close to **move-and-index**; git history retains every version. The past materializes **on demand**: `Tools\scripts\materialize-history.ps1` recovers any retired CS/plan from git history into the archive and regenerates the index README (idempotent, re-runnable) | The user's need: closed CS/plan text browsable in the editor, no git or AI mediation; a move is not the preservation-copy the no-copies posture was aimed at (the posture's target was redundant backup copies, and git retains every version regardless); the script keeps the archive forward-only while making the past one command away ("materialize history if needed") | **Decided** (grill Q1+Q2, 2026-11-26) |
| D6 | I-019 disposition | I-019 stays standing, awaiting its spawn word; this CS records the bundle's carried line and designs nothing for it | The sweep note fixed this disposition; I-019 has its own grill agenda and must not be diluted into a bundle ride-along | Decided |
| D7 | Vault-curation posture | **Standing curation policy** (no converter change): when a run's set lands for a question already answered in the vault, the converting session surfaces the collision to the user **before converting** — keep both / supersede (prune the prior set: the note and its transport posts) / skip, on the user's word. The four-element minimal per-workspace set (workspace note, repo note, session record, analysis report) becomes **written doctrine** in the store contract; growth past it needs the user's word. Amends D20's "no supersession machinery" note at merge (the machinery stays absent — the policy now governs) | The hand-prune (2026-11-23) made doctrine without automating a destructive act; every vault mutation stays user-authorized, consistent with the authored-once and mutation-authority lines; automatic supersession would add a deletion authority the framework does not have | **Decided** (grill Q3, 2026-11-26) |
| D8 | Informal-item linking | **Discharged — no residual scope.** The 2026-11-22 line predates cs013 (2026-11-24) by two days; the linking logic it asked for is what cs013 + D23/D24 landed: the admin pass reports informal items awaiting curation (`virtual-administrator` §2.4), the routing on the user's word is preserve-first (artifact post — the curating session becomes the producer) or an analysis session, and the artifact path carries full linkage (workspace, session, reference note, seam) | Verified by direct reads of the live skill texts (2026-11-26); the item's subject is the artifact-post path's linking, which exists and is harness-covered | **Decided** (grill Q4, 2026-11-26) |

Design notes per item live in the sections below as they resolve.

### Item 5 — the document-history disposition (D5)

**Resolved (grill Q1, 2026-11-26): move-at-close to `Docs\history\` with an index README; D11 amends from delete-at-close to move-and-index.** The tension, verbatim from the sweep: D11's delete-at-close keeps the working tree clean and the text in git history — retrieval "needs the ai" (a session runs `git show`, as the brain-build analysis demonstrated); the user's need is a browsable record in the editor, no git required. The resolution is the pre-cs006 shape reinstated as a **move, not a copy**: the CS and plan relocate into `Docs\history\` at close, an index README hyperlinking them lives beside them, git history retains every version, and the traceability line names the history path. The no-preservation-copies posture (cs005) is amended on this point: its target was redundant backup copies of live content, and a relocated closed record at a documented path is the browsing surface, not a backup. The embedded stale plan-line clause of the original item was already discharged (fixed ad hoc 2026-11-26; canonical `portable-docs` L427-429 rewritten, home redeployed, verify-skills GREEN). The past materializes on demand via `Tools\scripts\materialize-history.ps1` (grill Q2: "a powershell script to materialize history if needed").

### Item 8 — informal-item linking logic (D8)

**Resolved (grill Q4, 2026-11-26): discharged — no residual scope.** The 2026-11-22 follow-on to cs010's drop zone predates cs013 by two days. Verified by direct reads (2026-11-26): `virtual-administrator` §2.4 carries the drop-zone reporting duty (count and names in the pass output; curation is second-brain's on-demand ingestion); `second-brain`'s ad-hoc-ingestion section carries the cs013 routing (preserve-first artifact post or analysis session, never pooled, on the user's word); D23/D24 give the artifact path its full linkage (workspace, session, reference note, seam). The linking logic the item asked for exists; the disposition is recorded here and in I-022's Done entry at merge.

### Item 7 — the vault-curation posture (D7)

**Resolved (grill Q3, 2026-11-26): standing curation policy; the four-element set becomes written doctrine.** The current state: re-runs of the same investigative question produce new report sets grouped by `question:` with "no supersession machinery" (D20), and the hand-prune (2026-11-23) is the only reconciliation that has occurred. The resolution makes the hand-prune doctrine: the converting session detects the same-question predecessor (match on `question:`) and surfaces the collision to the user **before converting** — keep both, supersede (prune the prior set: the note and its transport posts), or skip. No converter change; no automated deletion; the four-element minimal per-workspace set (workspace note, repo note, session record, analysis report) is written into the store contract as doctrine, growth past it needing the user's word. The policy text lands in `second-brain` (the curation clause) and `repo-analysis` (the re-run note); the design-doc fold amends D20's note at merge.

### Item 3 — the editorial-layer rule (D3)

**Resolved (grill Q5, 2026-11-26): both surfaces; wording as drafted.** The rule text:

> The analysis report is the shared output; the artifact set is the internal evidence layer, handed over on challenge — internal ≠ lesser: the preserved class is the evidence-grade tier, and its referential detail compounds across the progressive-report series as the citation bank.

The operating rule lands in the analyst persona's artifact-at-close section (immediately after step 4, "ship the set" — the point where the authorial choice is made); one user-facing sentence lands in the guide §6. The set-shipment structure was already codified (one report per question, supplements-ship-as-artifacts, the analysis → reference → seam chain); this closes the gap — the audience posture becomes written rule instead of authorial habit.

## Implementation

Grouped by affected surface. Exact before/after text is the plan's business (stage 3); this section is the what-and-where.

**Framework skills (canonical `Tools\user\skills\` + hash-verified home deploys):**

- [x] `portable-docs` — the bucket-line format (D1): amend the bucket-item line spec (L336) to the bold-title form with the 5-word cap. Also (D5): the `cs###-<branch>.md` and plan **Location** lines amended — "deleted at close" becomes "moved to `Docs\history\` at close".
- [x] `portable-sdlc` — the capture rules (D2): stage 1's capture text reconciled to the idea-authority rule (ask-first capture; bucket as the asked default; numbered/CS-ready on the user's word correlates to high priority); the two-sided-capture paragraph amended and the ONE-question capture move dissolved (the formal-or-extension test's one-question clause untouched); the "date, change, target" phrase synced minimally to "date, bold title, change, target" per D1's resolution (the format authority stays portable-docs). Also (D5): stage 6's close procedure amended from delete-at-close to **move-and-index** — the CS and plan move to `Docs\history\`, the index README updated, the traceability line names the history path.
- [x] `second-brain` (repo-local `.agents\skills\second-brain\SKILL.md`) — per D7's resolution: the curation policy clause (the collision surfaced before converting; keep-both / supersede / skip on the user's word; the four-element doctrine written into the store contract); per D3/D4: any brain-side notes.
- [x] `repo-analysis` (canonical `Tools\user\skills\repo-analysis\SKILL.md`, + home deploy) — per D7: the re-run note (a re-run's set is a curation event — the collision check runs at conversion).
- [x] The analyst persona (`Tools\user\agents\generic-analyst.md`, + home deploy) — per D3's placement resolution: the editorial-layer line.

**Repo docs:**

- [x] `Docs\virtual-agent-ideas.md` — the bucket header text reconciled to the idea-authority rule (the sweep's reconciliation, per D2); the existing open-bucket lines verified format-compliant (D1).
- [x] `Docs\virtual-agent-guide.md` — §4 buckets text reconciled to the idea-authority rule; §6 per D3's placement and D4's landing; per D5's resolution, any user-facing history note.
- [x] `Docs\virtual-agent-design.md` — new decision row D26 (the bundle's D1-Dn, the cs015 pattern); the brain section per D4's landing.

**History archive (D5):**

- [x] `Docs\history\` established with its index README (one row per closed CS: number, title, branch, merge date, link) — authored in implementation; populated at close-time per the amended procedure (self-application: cs016 itself moves there at its own close).
- [x] `Tools\scripts\materialize-history.ps1` — the on-demand materializer: recovers any retired CS/plan from git history into `Docs\history\`, regenerates the index README; idempotent, re-runnable; the past materializes only when the script is run. *(The verification run materialized the full past — 28 retired CS/plan files, byte-verified — committed on the user's approval.)*

**Vault (only if the design calls for it):**

- [x] Per D4/D7 resolutions — any vault note writes ride the branch per D14 and stay mechanism-authored. *(Nothing — D4 and D7 land outside the vault; no vault writes.)*

**No migration scripts expected** (no one-time conversions in the current design; revisited if the grill adds one).

## Docs (at merge)

- [x] `Docs\virtual-agent-design.md` — fold D26 (the bundle's decisions) into the decisions table; update any prose the decisions touch. *(Executed in implementation, Task 8 — D26, the D15 amendment note, the D4 sentence, the Docs bullet.)*
- [x] `Docs\virtual-agent-guide.md` — the sections above, already updated in implementation if the plan puts the text there directly. *(Executed in implementation, Task 7.)*
- [ ] `Docs\virtual-agent-ideas.md` — I-022 marked Done (the close's procedural act).

## Manual procedures

- [x] Skill redeploys for every touched canonical skill + the analyst persona (byte-copy, SHA256-verified, per the deployment contract).
- [x] `Tools\scripts\verify-skills.ps1` gate run — GREEN before and after the deploys.
- [ ] Any user-side receipt actions named by the Acceptance section. *(pending — the user's acceptance is the receipt)*

## Validation

- [x] `verify-skills.ps1` GREEN on the branch (and on `main` after merge — the post-merge run rides the close).
- [x] Deployed hashes match canonical for every redeployed skill/persona. *(verify-skills GREEN; the persona's SHA256 compared explicitly — `6A7982F2…` both sides.)*
- [x] The ideas doc's open-bucket lines all match the D1 format (the existing lines verified, not rewritten). *(All eight I-022 lines verified bold-led.)*
- [x] The reconciliation surfaces carry no contradiction: the bucket header, `portable-sdlc` stage 1, and the guide's buckets text all state the idea-authority rule consistently.
- [x] The design doc's D26 row present and consistent with the CS's decided text.
- [x] The D7 policy stated consistently in `second-brain` (the curation clause) and `repo-analysis` (the re-run note).
- [x] The D5 surfaces consistent: `portable-sdlc` stage 6, `portable-docs` Location lines, and the close-time procedure all state move-and-index; `Docs\history\` exists with its index README.
- [x] `materialize-history.ps1` verified idempotent (two consecutive runs produce an identical archive) and the recovery output byte-faithful to the git-history text. *(cs015's CS hash-matched its git blob — `e403dab…` both sides; post-commit re-run: zero drift.)*

## Acceptance

**Acceptance is user-side** (grill Q9, 2026-11-26). Who tests: the user. What test: the read of the amended surfaces in the editor — the ideas doc's bucket header and format lines first (the surfaces the user lives in), any other amended surface as desired. The receipt: the user's acceptance of the delivered state, given in the implementing session's window or later and ingested through the master's pass. Stage 5 therefore ends **delivered — awaiting user acceptance**: the branch stays open, no merge until the receipt, and the close executes on it — this CS's own close being the first live run of D5's move-and-index procedure (the CS and plan move to `Docs\history\`; the traceability line names the path).

## Open questions

1. ~~**D5 — the document-history disposition.**~~ Resolved: **move-at-close to `Docs\history\` with an index README; D11 amends from delete-at-close to move-and-index; `Tools\scripts\materialize-history.ps1` materializes the past on demand** (grill Q1+Q2, 2026-11-26 — the user's direction: "a powershell script to materialize history if needed").
2. ~~**D7 — the vault-curation posture.**~~ Resolved: **standing curation policy** (collision surfaced before converting; keep-both / supersede / skip on the user's word) and the **four-element set as written doctrine** in the store contract (grill Q3, 2026-11-26).
3. ~~**D8 — informal-item linking.**~~ Resolved: **discharged — no residual scope** (grill Q4, 2026-11-26); the disposition is recorded in the CS and in I-022's Done entry at merge.
4. ~~**D3 — the editorial layer's placement.**~~ Resolved: **both surfaces** — the operating rule in the analyst persona's artifact-at-close section, one user-facing sentence in the guide §6; wording as drafted (grill Q5, 2026-11-26).
5. ~~**D4 — the milestone verdict's landing.**~~ Resolved: **one sentence in the design doc's brain section** — proven end-to-end live (2026-11-24), the phase transition riding in the same sentence (grill Q6, 2026-11-26).
6. ~~**D1 — the format rule's surfaces and cap.**~~ Resolved: **full spec in portable-docs; portable-sdlc's phrase syncs minimally; the cap is author discipline, no mechanism** (grill Q7, 2026-11-26).
7. ~~**D2 — the reconciliation text.**~~ Resolved: **ask-first replaces the two-sided capture outright** (the ONE-question capture move dissolves; the formal-or-extension test's clause survives); **full text in three surfaces** (portable-sdlc stage 1, ideas-doc bucket header, guide §4); part 3 as behavior guidance (grill Q8, 2026-11-26).
8. ~~**Acceptance.**~~ Resolved: **user-side** — the user's read of the amended surfaces is the test; the receipt is the user's acceptance; stage-5 hold applies (grill Q9, 2026-11-26).
9. ~~**Board.**~~ Resolved: **no Jira task** — framework-internal, idea-stage (the cs015 posture); the ideas doc and this CS are the records (grill Q10, 2026-11-26).
