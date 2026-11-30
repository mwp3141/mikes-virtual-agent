# cs007 — Second brain repairs: entity-model split, cross-references, vault defects

> **Status:** Closed 2026-11-20 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — implementation complete on branch `second-brain-fixes`
> (cut from `main` @ `da40a79`; commits `c9f9ac0`…`d51ff65` + the sync
> commit). Merge/close per stage 5/6.
> **Plan:** [cs007-second-brain-fixes-plan.md](cs007-second-brain-fixes-plan.md)

## Addresses

- [I-010](virtual-agent-ideas.md) — Second brain bug fixes — all four items:
  the entity-model split (with its 2026-11-20 analysis block), the
  cross-reference-links item, the additional high-priority defects, and the
  correct-existing-records direction.
- Standing rule (user direction, 2026-11-20): **the repairs correct the
  existing records** — the 44 session records and 4 workspace notes were
  created under the defective contract, so the fix pass corrects the live
  vault, not just the converter going forward. The brain the user tests must
  be the corrected one.

## Overview

The second brain (cs006) is live and functionally sound but carries one
structural defect (the workspace/repo one-note collapse), an
under-delivered ambition (cross-reference links), and a set of verified
defects (uncommitted engine config, dual sources of truth in workspace
bodies, no vault commit owner, empty population slots, lifecycle state
leaking into knowledge frontmatter). This CS repairs the contract, the
converter, the supporting skills, and the existing vault so the brain is
testable.

**In scope:**

- The entity-model split: workspace notes and repo notes become separate
  records — workspace primary, repo the specialized EA entity.
- The cross-reference convention: record-to-record links as frontmatter
  wikilink properties (self-containment respected), populated where the
  data exists mechanically.
- The defect repairs: commit the `.obsidian\` engine pair; single-source
  the workspace body/frontmatter; define the vault commit owner (the
  master session, on main); mine `EAT-####` board keys from the report
  corpus; drop the inbox-lifecycle `status` property from session records.
- The repo-record schema defined in the `enterprise-architect` skill
  (canonical edit + redeploy + gate).
- The repair pass over the existing vault (wipe-and-regenerate precedent).

**Out of scope:**

- The ecosystem knowledge base (the other brain) — untouched; the
  cross-vault relationship stays decoupled (cs006).
- Retrieval mechanics beyond the documented search convention; no MCP
  surface.
- New feeds (research reports stay reserved); curation beyond what is
  mechanically minable here.
- The spawn flow and `.state\recent-workspaces.json` — unchanged; the
  workspace note (plain name) remains the spawn-offer resolution target.

**Dependencies:**

- cs006 merged to `main` (2026-11-20) ✅
- The vault live at `brain\` ✅
- No external dependencies.

## Design changes

| # | Decision | Choice | Why |
|---|---|---|---|
| D1 | Repair posture | The repairs correct the existing vault — a repair pass regenerates the live records under the corrected contract. | User direction (I-010): the brain the user tests must be the corrected one. |
| D2 | Entity-model split | Workspace primary, repo the specialized entity: **separate notes**. The workspace carries generic-folder information; the repo note is the EA entity record carrying the specialized schema. | The workspace is the machine-local operational footprint (path-bound, per-clone); the repo is the enterprise entity. The one-note collapse traced to cs006's tags-not-cards refinement (D3 as implemented) versus the idea's original two-record shape. |
| D3 | Repo-record-ness — **identity view** | A repo note exists only when a **remote anchors it** (the objectivity requirement). The host repo `mpennell-virtual-agent` (local-only) has no repo note until it gains a remote; the current three remoted repos get repo notes. | User decision, 2026-11-20: "it doesn't qualify as a repo without a remote because of the objectivity requirements" — the remote URL is the objective identity; a local folder name is not. |
| D4 | Repo-record shape — **EA snapshot** | The repo note is a **generated EA snapshot**: identity characteristics (name, remote), mined board keys, a curated key-docs slot, and a curated **Relationships** section whose slots come from the enterprise-architect metamodel (realizes Application/Component, serves Domain, built on Software). No change history in the repo note. The curated Relationships content is preserved across regeneration; everything else regenerates. | User guidance, 2026-11-20: a repo record is an EA entity — enumerate characteristics and relationships; its details are a generated snapshot. |
| D5 | Schema ownership — **enterprise-architect** | The `enterprise-architect` skill defines the repo record's schema (a new section: the Repo entity's characteristics and relationships as the brain implements them). | User direction: "there will be a correlation between the enterprise-architect skill and a repo record. the skill should define schema for this record." |
| D6 | Workspace shape | The workspace note carries only generic-folder information: tags `#workspace`, `kind:` (folder mechanism fact: `repo`/`folder`), `path:`, `first-captured:`, `last-used:`, `sessions:`, the frontmatter `repo:` link (when a repo note exists), and a **readable launch-history line** in the body (derived in the same update that recomputes `last-used`/`sessions` — one source of truth). The `#ea/repo` tag, the Enterprise section, and the board-keys/key-docs slots leave the workspace note. | User guidance: workspace info must be generic for any folder with any conceivable organization or contents; keep a readable recent activity history. Board keys and EA schema are not generic-folder facts. |
| D7 | Note naming | Workspace notes keep their plain names (`<name>.md` — the spawn-offer resolution target; recent-workspaces pointers unchanged). Repo notes are `repo-<name>.md`. | Flat vault: one filename per note; the workspace name is load-bearing in the spawn flow and the memory. User decision, 2026-11-20. |
| D8 | The anchor story | `remote:` is an observed property, read from `origin` at capture and updated when it changes; the note filename never changes with it. A workspace **gaining** a remote gets its repo note created at the next run. Multi-clone: workspaces whose remotes match link to the same repo note (dedupe by remote-URL match; local-only workspaces have no repo note to collide). | Origin URLs move (migration, rename, host change) — the anchor is tracked, not baked into the name; identity gating makes dedupe objective. |
| D9 | Workspace↔repo link | Single frontmatter wikilink property on the workspace note: `repo: "[[repo-<name>]]"`, present only when the repo note exists. No reciprocal body link — Obsidian backlinks cover the reverse. Session records keep their non-null `workspace:` link. | The `workspace:` property is the precedent; links live in properties (the convention below). |
| D10 | Cross-reference convention | Record-to-record links are **frontmatter wikilink properties, within this vault only**. External references are plain values or URLs in properties (board keys as plain `EAT-####` keys; remotes as URLs). Body text stays self-contained prose. The `#ea/*` reservation stands; future entity types reuse the convention. | Self-containment rule intact (bodies never require other notes); properties are Obsidian's link surface (graph, properties pane, backlinks). |
| D11 | Board keys | Mined mechanically from report bodies (`\bEAT-\d+\b`): a **per-session-record** `board-keys:` property (the keys that record's report mentions) and a **repo-note aggregate** (the union across the repo's linked workspaces' records). Plain keys, not URLs. | The converter can mine these; the first retrieval questions any test asks ("what work happened in this repo?") hit the empty slots today; per-record keys make the host repo's work retrievable despite having no repo note. |
| D12 | Key docs | A curated slot on the repo note (`key-docs:` property + body line); stays "none recorded" until curated. Not mechanically mined. | No mechanical rule for "key docs" exists; curation is the owner's or an extraction judgment. |
| D13 | Body/frontmatter drift | The body Launch-history line is **derived** at every workspace update from the same recomputation that writes `last-used`/`sessions` — the vault's own session records are the single source. | Dual sources of truth in one note today; user guidance keeps the readable history line, derived rather than dropped. |
| D14 | Vault commit owner | **The master session commits the vault, on main.** The extraction run never commits. At startup the master's pass commits uncommitted vault changes to its current branch (normally main); during CS branch work vault changes ride that branch and merge with it. | User decision, 2026-11-20: the run is simultaneous to the virtual agent — "i would prefer to commit to main in the master session." Ends the uncommitted-vault limbo (the first run's changes sat until a closing ceremony committed them as a side effect). |
| D15 | `status` property | Dropped from session-record frontmatter — inbox lifecycle (`status: ingested`) no longer leaks into knowledge records; `source:` already points at the inbox record where lifecycle lives. | The idea's minor defect; the repair pass regenerates every record without it. |
| D16 | Tag placement under the split | The repo note carries `#ea/repo`; the workspace note carries `#workspace` only. `kind:` stays on the workspace (it describes the folder — a mechanism fact, independent of identity gating). | Tags say what the note is; after the split the workspace is not the EA element. |
| D17 | Repair mechanism | **Wipe-and-regenerate** (the backfill precedent): the repair deletes all vault notes and regenerates them under the corrected contract. Hand-edit safety: verified first — all tracked notes match `HEAD` (no owner hand edits exist; `git status brain\` shows only the untracked engine pair). The owner-edit protection resumes after the repair. | The converter is idempotent-by-existence; regeneration was the direction recorded in the idea; the vault is one day old with no hand edits to preserve (verified, not assumed). |
| D18 | Index shape | The index gains a **Repos** section (repo name, remote or local-only note, linked workspace names) beside Workspaces; counts updated (`ea/repo` counts repo notes). | The index is the orientation surface; the split adds a second entity class. |
| D19 | Workspace recent-sessions list | The workspace note body gains a derived **Recent sessions** section: the workspace's 5 most recent session records as **aliased wikilinks** (`[[<record>|<title>]]`), most recent first — regenerated every run like the index. Amends cs006 D17's reverse-direction doctrine with this bounded window; the full enumeration remains Obsidian backlinks (never written). Rationale (user guidance): retrieval flows workspace→sessions; titles are the thematic anchors; "when did I do X" is a rare query — no chronological dump. | Brain-test feedback, 2026-11-20: the one-to-many relationship appeared only as a count on the one side; the user's earlier "readable activity recent history" direction + thematic-search guidance resolve it as a derived recent-5 list. |

## Implementation

- [x] **Converter** (`Tools\scripts\convert-to-brain.ps1`) — committed
      `08a11bf` + `a954cda` + the Task-7 fix:
  - [x] Repo-note generation: `repo-<name>.md` for remoted workspaces only;
        generated snapshot body (identity, mined board keys, key-docs slot,
        Relationships section with curated-preservation).
  - [x] Workspace-note slimming: generic-folder schema; `repo:` link;
        derived launch-history line; Enterprise section and specialized
        slots removed.
  - [x] Board-key mining: per-record `board-keys:` property; repo-note
        aggregate. *(Execution found and fixed two PowerShell StrictMode
        traps: empty-array function returns unwrapping to `$null`, and an
        `if` whose taken branch emits an empty array assigning `$null` —
        the second was the live crash during the first repair run.)*
  - [x] `status` dropped from session-record property mapping.
  - [x] `remote:` refresh on existing repo notes (observed-property
        semantics).
  - [x] Index: Repos section; updated counts.
- [x] **Skill** (`.agents\skills\second-brain\SKILL.md` — repo-local) —
      committed `4d4f47b` (335 lines, under the ceiling):
  - [x] Store contract: the split (workspace/repo record definitions), the
        identity view, naming, the anchor story, the cross-reference
        convention, the generated-snapshot rule for repo notes (curated
        Relationships preserved).
  - [x] Property mapping: workspace schema (slimmed), repo schema (new),
        session-record changes (`board-keys:` added, `status` dropped,
        `source` retained).
  - [x] Workflows: workspace create/update, repo create/update, index.
  - [x] Execution contract: the run never commits; the master session
        commits the vault on main at its passes.
- [x] **Enterprise-architect skill** (canonical) — the Repo-record schema
      section; deployed hash-verified; gate GREEN (`db294db`).
- [x] **Virtual-administrator skill** (repo-local) — the startup pass's
      step 0 commits uncommitted vault changes (`4a2f374`).
- [x] **Vault repair**: `build\migrations\cs007\repair-vault.ps1` — wipe
      and regenerate under the corrected contract (`d51ff65`). *The engine
      pair could not be staged: see the Validation note below.*

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md` — the cs007 decision row (D-table);
      the `brain\` implementation-structure description (two record
      classes); D15's "keyed on repos" wording corrected to the split's
      identity view (remote-anchored repo records are the join key).
- [ ] `README.md` — the history list gains the cs007 line.
- [ ] `Docs\virtual-agent-ideas.md` — I-010 marked Done with the cs007
      callout.

## Migration scripts

- `build\migrations\cs007\repair-vault.ps1` — the one-time vault repair
  (wipe-and-regenerate under the corrected contract; engine-pair commit).
  Deleted at close per the stage-6 rule.

## Manual procedures

- **First Obsidian open of `brain\`** — the engine pair (`app.json`,
  `core-plugins.json`) was lost to `git clean` during the repair's crash
  recovery (untracked, uncommitted — the defect's own cost); Obsidian
  regenerates both at first open, and the D14 pass step commits them. This
  open is also the two-list contract's standing receipt (the content
  verifies there).
- **The brain test** (the user's) — retrieval receipts against the
  corrected vault; this CS's trigger condition ("repairs needed before the
  brain can be effectively tested").

## Validation

- [x] Zero dangling wikilinks across all link classes (`workspace:`,
      `repo:`, index links) — the cs006 D17 integrity check, extended:
      **0 dangling** (mechanical sweep over all 53 notes).
- [x] Counts: **45** session records (the live corpus grew during
      execution — the cs006 stage-6-close report landed in the inbox
      mid-flight and converted with the repair), 4 workspace notes, 3 repo
      notes; index regenerated with the Repos section (53 notes total).
- [x] No body/frontmatter drift in any workspace note (mechanical scan:
      derived line matches recomputed values everywhere).
- [x] Board keys present: per-record properties on 34 session records;
      repo-note aggregates on the three remoted repos (gtm-customs-efiling
      9 keys; monitor-agent and EAD per their corpora).
- [x] `status` absent from every session record (scan: 0).
- [x] The host repo's workspace note: no `#ea/repo` tag, no Enterprise
      section, no `repo:` link; its board keys retrievable via session
      records (spot-check passed).
- [ ] Engine pair committed — **not yet**: during the first repair run's
      crash recovery, `git clean` removed the untracked engine pair
      (`app.json`, `core-plugins.json`) whose seed content is in no commit
      (the very defect this CS fixes). The pair regenerates at the vault's
      first Obsidian open and is committed by the D14 pass step — the
      contract's own receipt model ("the pre-seeded content verifies only
      at the first Obsidian open"). *Open item, user's first open.*
- [x] `Tools\scripts\verify-skills.ps1` gate GREEN (the
      enterprise-architect canonical edit redeployed hash-verified).
- [x] Converter dry-run on the repaired vault — idempotent (all session
      records SKIP; workspaces and repo notes UPDATE with no content
      change beyond recomputed values).
- [x] Retrieval spot-checks against the corrected vault (the brain test's
      mechanical half): index-alone orientation; workspace → repo →
      sessions walk on `gtm-customs-efiling` (`repo:` link resolves);
      `board-keys:` property search (EAT-2023 → the cs006 session records).
- [x] D19 (brain-test feedback, added in flight): every workspace note
      carries the derived Recent sessions section — 5 aliased wikilinks
      with titles, most recent first; the update path rewrites it without
      duplication (second-run receipt); alias-aware dangling sweep: 0.

## Open questions

1. ~~**Repo-record-ness.**~~ Resolved: **identity view** — a repo note
   requires the remote anchor (objectivity requirement; user decision
   2026-11-20). The host repo has no repo note until it gains a remote.
2. ~~**Repo-note naming.**~~ Resolved: `repo-<name>.md`; workspace notes
   keep their plain names (user decision 2026-11-20).
3. ~~**The anchor story.**~~ Resolved: remote as observed property
   (D8) — updated at capture, filename stable, repo note created when a
   remote first appears, multi-clone dedupe by remote-URL match.
4. ~~**Workspace↔repo link.**~~ Resolved: single frontmatter wikilink
   `repo: "[[repo-<name>]]"`, no reciprocal body link (D9).
5. ~~**Board keys.**~~ Resolved: per-record + repo-note aggregate, plain
   keys (D11; confirmed in the EA-snapshot shape decision).
6. ~~**Key docs.**~~ Resolved: curated slot on the repo note, not mined
   (D12).
7. ~~**Mapping anchor.**~~ Resolved: the repo note *is* the anchor — the
   workspace's Enterprise section is removed with the split (D6, D4).
8. ~~**Session-to-session lineage.**~~ Resolved: skipped — derivable from
   `captured` + `project` ordering.
9. ~~**Body Launch-history line.**~~ Resolved: derived in the same update
   (D13; user guidance keeps the readable history line).
10. ~~**Vault commit owner.**~~ Resolved: the master session commits the
    vault on main; the run never commits (D14; user decision 2026-11-20).
11. ~~**`status` property.**~~ Resolved: dropped (D15).
12. ~~**The cross-reference convention.**~~ Resolved: frontmatter
    wikilink properties within the vault; external references as plain
    values/URLs (D10).
13. ~~**Index shape.**~~ Resolved: Repos section added (D18).
14. ~~**Schema placement under the identity view.**~~ Resolved: the
    EA-snapshot shape — repo note = generated EA snapshot with curated
    Relationships preserved; workspace = generic-folder info + readable
    activity history; the enterprise-architect skill defines the schema
    (D4, D5, D6; user guidance 2026-11-20).
15. ~~**The one-to-many workspace↔sessions relationship on the note.**~~
    Resolved: derived Recent sessions list — 5 most recent records as
    aliased wikilinks with titles, regenerated every run; full
    enumeration stays backlinks (D19; brain-test feedback 2026-11-20).
