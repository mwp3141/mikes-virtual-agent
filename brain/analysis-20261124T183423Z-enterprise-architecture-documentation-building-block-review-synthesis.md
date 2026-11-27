---
tags:
  - analysis-report
question: What did the 2026-11-15 building-block review (B01–B26) establish, and what does it ask of the corpus?
workspace: "[[enterprise-architecture-documentation]]"
session: "[[internal-20261124T183423Z-enterprise-architecture-documentation-minion-generic-analyst-2026-11-24-3]]"
artifacts:
  - "[[building-block-review-20261115]]"
captured: 2026-11-24T18:34:23.152Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261124T183423Z-enterprise-architecture-documentation-building-block-review-synthesis.md
---



# Building-block review B01–B26 — synthesis (review of 2026-11-15, captured 2026-11-24)

## The question

The 26 building-block cards of the `enterprise-architecture-documentation` repo — the target architecture's decomposition into blocks — underwent an independent, agent-assisted review on 2026-11-15 by mpennell, verified against the repo's data files (`data/capability-map.json`, `data/logical_components.yaml`, `data/building_blocks.yaml`, `data/block_rationale.yaml`). The review produced two documents in the repo's `docs\working\mpennell\`: the working notes (`building-block-review-notes-20261115.md`, findings N1–N92, 1,555 lines) and the author-facing deliverable (`building-block-review-20261115.md`), which ships as this analysis's artifact, `building-block-review-20261115`. The question this report answers for the brain: what did the review establish, and what does it ask of the corpus and its owners?

## Method and scope

- Examined: both review documents in full. The review's own method, from its header: the reviewer initiated each point of analysis; every selection rule and count was recomputed from the capability map rather than read from the cards; findings carry the repo's evidence tags; review judgements are marked as the reviewer's own.
- This synthesis adds no re-verification: counts and rule results below are the review's, dated 2026-11-15; the map may have moved since. Claims about the corpus inherit the tags cited in the artifact.
- Excluded from the synthesis: per-block detail below the decision level (the N-note specifics live in the two source documents), and the review's retired-from-scope items (today-list completeness, named-system observations), which the notes preserve as history but no longer pursue as findings.

## Findings — organized toward the decision the review serves

The decision served: what the corpus owners change next — which block responses close the open verdicts, and which corpus-level mechanics get fixed in what order.

### 1. The verdict line: 20 agreed, 6 TBD

Twenty of 26 blocks agreed — several with recorded reservations or conditions (B01 pending definitions; B03 with L08 flagged as the challenge; B05 reservations on L15; B10 on substance; B11 on intent; B16 in the historical-data context; B17 noting challenges; B26 "the devil is in the details"). Six TBD, each with a named closer (the review's ask-back list):

| Block | TBD condition (the ask-back) |
|---|---|
| B06 Process-state read model | a verdict awaits the replica-obligation framing and the unified-view principle being adopted or explicitly rejected (N38–N40) |
| B09 Decision services | promote DecisionType and AuthorityAssignment to the card; state application scope; add scope variations of the authority (one active authority per resource × scope); support subject sets; rename L23; draw the B09↔B17 boundary on the card |
| B13 Master data | adopt the B01-specialisation framing; define master data (authoring-created + existence-independent + multi-domain-referenced); state the B04 temporal corollary; rename the block "Master data"; run the class-taxonomy pass (B13+B01+B14) |
| B14 Shared meaning | add the international dimensions (language, currency, units of measure, legal entity, jurisdiction calendars and enums); draw the B14↔B25 seam; state the B14↔B15 boundary sentence |
| B22 Privacy and regulatory controls | make access authorisation structural (B22 supplies column classification as policy attributes; B20 decides; purpose-limited access; break-glass with mandatory audit); specify purge mechanics (fan-out with receipts, mechanism taxonomy with crypto-shred against the immutable store, derived-copy fan-out, purpose-expiry purge, deletion-evidence retention) |
| B24 Delivery platform | decompose the software-delivery capability space at factory grain (or annex a W13-derived requirements map); pilot the three-tier abstraction (cards=principles, standards=choices as B17 items, record=installed-base facts); make the CI/CD automation principle a must-satisfy |

Standing items across blocks: the decision-offload examination (B17/B26 — an execution-mode dimension per decision class: engine-only / agent-under-tier / human), the B26 maturity model (L0–L4, levels defined by what may be delegated, gates = control-plane component readiness), the block-dependency pass, the naming-hygiene PR.

### 2. The trust result: the rule engine and the data are trustworthy; hand-maintained prose drifts

The block-selection rule engine verified exact on ten of the eleven cards tested — population = selection, zero violations, zero gaps. The single deviation (B03) is a definable nuance: five exclusions carry `partners=[employee]` (the selection treats employee as not-an-external-partner; the tag does not encode it), and three `partners=[customer]` exclusions stand against 13 selected customer-partner capabilities, with the criterion recorded nowhere [evidenced: the review's recounts over `capability-map.json`, 2026-11-15]. The drift-prone part is prose: stale deep-dive count quotes (B01's "90 required" against the current 105; B03's "31 business" against the current 43), the "In Ashley today" text maintained in three places that drift independently, and card↔deep-dive divergence where the deep-dives repeatedly carry answers the cards omit (B06's late-event policy, B12's compliance control set, B17's accepted B09 boundary, B18's definition and temporal contract). Decision implication: fixes belong in the generator and single-source data, not in card prose.

### 3. The rule vocabulary is now fully computable — only the legend is missing

The review cracked every derived flag from documented fields: `shares_events` (emits/consumes overlap), `customer_facing` (partners contains customer), `external_partner` (partners non-empty, with the employee nuance), `agent_soon` (agent ∈ {first, next}). The undefined debt is quantified: ~11 shape tags + 15 quality tags — eight q-tags (`avail, consent, consist, fresh, offline, order, region, version`) appear in no definition and no deep-dive statistic — plus the object vocabulary, one undefined vocabulary serving all 26 selection rules. One trap recorded: the data field `fanout_to` is outbound while the rules' `fanout` means inbound readers — computing from the field gives the wrong population. Ask (C1): the legend (`attributes_help`-style) on the capability map; define `master`/`emits_master`, the derived flags, "business object" (B01/B14) and "master data" (B13/B14).

### 4. The synthesis-level structures the review converged on

These recur across blocks and are the review's most transferable conclusions:

- **The centralisation-vs-autonomy axis, stated**: centralise what can be *claimed* (write rights, commit authority, contracts, canonical ids, contested-resource decisions, identity issuance); federate everything about *execution and knowing* (sites, regions, projections, replicas as a right — obligations, not permissions: source from events, never claim authority, register in the record). The corpus decides this piecewise everywhere and states it nowhere — candidate principle F17 (C3). B09 operationalises it: centralise exactly where a resource is contested (N48). The unified-view/monolith distinction is its companion: a unified contract or view to consumers is not monolithic; technical unification and governance-over-knowing are (N40).
- **The card↔deep-dive divergence** (C5) as a corpus pattern, sharpest where the block's function *is* compliance (B12, B18, B21).
- **Shared components with undivided duties** (C4): L54 (in B15's and B23's tables, identical text), L35 (B14/B15), L21 (B08/B11), L22 (B09/B17 — the boundary undrawn on the cards). Fix: a one-line division of labour on both cards per shared pair, plus a generator lint ("component served by N blocks: division of labour required").
- **Missing seams** — the block-dependency pass (C2) has most of its content already assembled: B17→B14 (citations are only as stable as the id scheme), B07→B17 (definitions are governed artifacts), B15→B14 (metrics are terms), B16→B14 (canonical ids as join keys — the lake currently keys on system-internal keys), B08/B12→B19/B13 (identity predicates — proposer≠approver and consent lookup both stand on identity resolution), B04↔B20 (the pre-authorized envelope — offline execution is not local authorisation; offline transactions carry their authorisation basis and are ratified on reconnect), B04↔B14 (id autonomy: pre-allocated ranges or structured ids embedding site/node identity; legally-sequential document numbers need gap-accounted ranges), B04↔B06/B07 (site sequences arrive late and in per-site order; offline sites are step latency, not failure), B21's boundary table omitting B08/B09/B03 (capture vs retention; the customs filing as the joint object of signature + ack + retention).
- **The derivation contract spread across four blocks with one clause homeless** (C8): every derived artifact carries its derivation — inputs (frozen/versioned, as-of), logic (rule/model version), time basis (occurred_at/recorded_at/cycle id), and re-derivability. B06 carries rebuildability, B10 reproducible runs, B16 lineage/freshness/contracts — but re-derivability has no home; B16 is the natural one, with the blocks instantiating it.
- **The naming-hygiene PR** (C7): L13/L14 (domain-bound names for generic functions), L23 (tenant-named — "Promise and allocation authority" for the generic "Decision authority per contested resource"), L31 (product-named, carrying three functions), L21 ("inbox and approvals" bundling), B13's and B16's block titles ("Data foundation" is the only metaphor title). Products, tenants and instances move to today/candidates; names state function.
- **The learned-layer problem** (N74/N75): a rule baked into model weights has no owner, no expiry, no citation. B17 must state which architecture layers it applies to — authored/implemented/learned — with obligations per layer: norm-source binding (model version bound to rule version, re-qualified on rule change; the APAC HS-classifier is the named first instance), conformance tests as the contract mechanism, runtime citation of the norm not the model, and the extraction gate for learned-only behaviours. Registry + signed attestation, with B17 owning the attestation schema — the model contract, the fifth class in the extended catalogue (actions, events, documents, feeds, learned artifacts).
- **The strategic thread — the software factory** (C9): W13 (~300 engineers, ~3,000 repositories) exists as a workload, but the capability grain beneath it is absent (one "Development & deployment" IT-plane capability covers the whole factory value stream). Two TBDs are one thread: B24's factory-grain decomposition determines what the map must serve; B18's agent-context sentence determines what design agents ground on — context freshness is a design-validity parameter (N89/N90). Neither closes without the other.

### 5. Smaller mechanical asks, worth their PRs

- C6 (generated-content mechanics): dedup card-list/rationale-list restatements on render (all 26 cards render both forms) while preserving dated updates; single-source the today lists; declare an English variant at the EA record — the block layer writes British, the capability registry American, and B20's own README carries both.
- B20's granularity ladder stops at object/amount + ReBAC-for-screens; field/column-level authorisation — common practice in the estate's systems — is absent (N79, the strongest single per-block finding): store-level column controls do not follow the read, so the read-model transition silently weakens field-level policy unless it is re-homed at the seams (B02 contract field-filtering, B06 read-model field exposure), with fields as first-class policy subjects in the ontology-keyed attribute catalogue, classified by B22's L50.
- B15's six absent musts (freshness first-class, the explanation path, the no-recompute rule promoted from prose, metric lifecycle governance, the agent seam, L54 generalised); B12's compliance control set promoted to the card; B24's CI/CD must ("every change travels the automated road — built, tested, validated, signed, promoted"); B18's definition, temporal contract and agent-context sentence promoted from deep-dive.

## Options (the order-of-work choice)

1. **Per-block first** — send each block owner its feedback; the six ask-backs close the TBDs. Highest owner engagement; the corpus-level debt waits.
2. **Corpus mechanics first** — the PR-shaped fixes that unblock everything: C1 legend, C6 dedup/single-source, C7 naming, C4 lint, C2 dependency pass, C8 derivation contract. Per-block responses then land on cleaner cards.
3. **Strategic thread first** — B24/B18 (C9) — if the software-factory objective is the near-term programme, its two TBDs gate it.

## Recommendation

Sequenced 2 → 1, with 3 gated by programme timing. The mechanical PRs are cheap, de-risk every per-block response, and are exactly what the review's trust result points at (the engine and data are sound; the prose and the generated surfaces need the mechanics). The six ask-backs are owner work that proceeds in parallel once the cards are clean. The B24/B18 thread joins when the factory programme is scheduled. The standing items ride the corpus PRs: the execution-mode dimension lands with B09's DecisionType promotion, and the maturity model with B26's owner response.

## Limitations

- This synthesis re-verifies nothing: all counts, rule results and quoted evidence are the review's, dated 2026-11-15; the capability map may have moved since.
- The review is reviewer-selective by its recorded working mode: the assistant's value was follow-on analysis on the reviewer's points; per-block notes cover only what the reviewer raised or confirmed.
- The review's own judgements (e.g., N16's appetite concern, N17's blockchain cut) are marked in the artifact as the reviewer's, not as evidenced claims.
- The working notes' evidence tags govern their claims; this report preserves attribution rather than restating a tag on every line.

## The set

- Artifact: `building-block-review-20261115` — the author-facing review deliverable (verdict summary, corpus-level findings C1–C10, per-block findings, the ask-back list), preserved byte-identical in the vault's artifacts seam; original at `docs/working/mpennell/building-block-review-20261115.md` in the `enterprise-architecture-documentation` repo.
- Companion (not shipped; in the source repo): `docs/working/mpennell/building-block-review-notes-20261115.md` — the full working notes (N1–N92) behind every finding above.
