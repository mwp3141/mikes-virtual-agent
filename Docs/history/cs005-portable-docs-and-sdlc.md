# cs005 — Portable docs and SDLC

> **Status:** Closed 2026-11-19 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `portable-docs-and-sdlc`
> **Plan:** [cs005-portable-docs-and-sdlc-plan.md](cs005-portable-docs-and-sdlc-plan.md) — spawned at Final; 22 tasks in five gated batches; referenced both ways.

## Addresses

- **I-007** — Portable docs and SDLC: recreate `basic-docs` and
  `virtual-agent-sdlc` as `portable-docs` and `portable-sdlc`.
- **Absorbs:** `virtual-agent-sdlc`'s **pass two** gated follow-up (the
  doc-standard conversion of basic-docs). The recreation is that conversion's
  vehicle: the recreated `portable-docs` is written fresh against the current
  doctrine rather than patched incrementally.
- **Dispositions:** `virtual-agent-sdlc`'s **pass three** gated follow-up —
  moot. Its subject (consolidating the managed profile's duplicate stage-owner
  skills) was deleted with cs003 and cs004; the profile `skills\` folder is at
  zero by design, and the conflicting profile rules it named (review-checklist,
  changelog conventions) were removed with the profile `rules\` folder. The
  delegation rule survives as framework constitution, outside this CS's scope.
- Also resolves the minion-flagged leftover recorded in the cs004 archive:
  `virtual-agent-sdlc`'s frontmatter description does not open "Use when…" —
  this CS is the future pass that normalizes it.

## Overview

**What's changing:** the two methodology-of-record skills are recreated under
names that say what they are — **`portable-docs`** (the document standard) and
**`portable-sdlc`** (the six-stage process) — with the change-file story
(idea → CS → plan → CR) integrated as one coherent narrative instead of
conventions scattered across a docs skill, an SDLC skill, and a plan skill,
and with the ownership boundary (owned repos vs. unowned) stated explicitly in
both.

**In scope:**

- Author `portable-docs` and `portable-sdlc` as framework canonicals,
  normalized per the cs004 contract (`writing-skills`), gate-scanned.
- Move the plan-document standard (naming, location, lifecycle) from
  `writing-plans` into `portable-docs` as a first-class change-file section
  beside CS and CR; `writing-plans` keeps the writing mechanics and points at
  the standard.
- State the ownership boundary in both skills (D4).
- Build the stage cross-reference map, bidirectionally (D8).
- Repair the alignment drift the 2026-11-19 audit found, in the D9
  direction (D10).
- Sweep every live reference to the old names across the framework; retire
  the old skills.

**Out of scope:**

- No change to the six stages, their owning skills, the artifact model, or
  the CS/CR content structures — a rename and integration, not a process
  redesign. (The alignment repairs are absorbed — D10 — and conform the
  skills to the methodology; they change no stage, artifact, or structure
  definition.)
- `grill-me`, the roster, the constitution rules, the session-variant skills.

### Design-verification findings (2026-11-19 alignment audit)

An explore-agent audit compared the methodology's flows and practices against
the twelve stage skills and the routing table (full-file reads; line-referenced
evidence). Purpose: verify that the SDLC defines coherent flows aligned with
the skills before the recreation bakes them in. **Interpretation is governed
by D9** (the SDLC describes current practice): drift resolves skills →
methodology; findings that would elaborate process beyond the user's practice
are resolved by removal or optional-marking, never by adoption.

**Coherent (verified):** the two-option execution model is stated identically
in substance in three places (methodology stage-4 row, `generic-developer`'s
routing table, `writing-plans`' handoff); plan conventions match everywhere
they appear (`cs###-<branch>-plan.md`, spawned at CS Final, archived beside
the CS); `writing-plans`' minion-dispatch handoff is current; the review
templates and `verification-before-completion` reinforce each other;
`executing-plans` → `finishing-a-development-branch` chaining matches;
the routing table is a faithful restatement of the methodology's.

**Drift — the minion-model rewrite stopped at writing-plans:** exactly one
skill in the home mentions minions/cs003/cs004 (`writing-plans`, rewritten
2026-11-19). `subagent-driven-development` teaches the retired parallel-session
alternative three times with pre-minion frontmatter ("in the current session");
`executing-plans`' frontmatter says "in a separate session" (the retired
raw-parallel framing); `requesting-code-review` dispatches reviewers via bare
Task-tool with no hosting context (receipt-sized work, compatible with the
reservation — but unstated); the methodology's own stage-3/stage-4 rows
describe dispatch options with no hosting model.

**Broken chain:** worktree creation has no owner — `writing-plans` ("created
by brainstorming skill") and `using-git-worktrees` ("Called by: brainstorming
(Phase 4)") both credit a brainstorming step that does not exist; the
methodology never mentions worktrees.

**Contradictions:** `writing-plans`' mandatory plan header hard-codes
"REQUIRED SUB-SKILL: executing-plans" against its own minion routing section;
`brainstorming` (hand off the finalized design to multi-agent) and
`multi-agent-brainstorming` (brainstorming runs inside its Phase 1) each claim
the other runs first; `brainstorming`'s implementation handoff never mentions
the CS, the CS-Final gate, or `writing-plans`.

**Policy tensions (one clarifying sentence each):** the methodology's "Commit
only when the user asks" vs the execution stack's autonomous per-task commits;
the close procedure's "Mark the addressed ideas as Done" vs the ideas-doc
ownership principle and the board policy "Done is the user's" (the status-move
authorizations at stage 1 already reconcile most of this).

**Smaller drift:** CR bracket style inside the methodology
(`cr###x-<branch>` vs `cr###x-[branch]`); `generic-developer`'s
`docs/history/` casing; `finishing-a-development-branch`'s stale "(Step 7)"
citation; stages 3 and 5 have table rows but no body sections; the
implementer template makes TDD conditional on the task text; the spec
reviewer receives task text only, never the CS; `requesting-code-review`
claims an executing-plans integration that executing-plans doesn't teach;
`writing-plans`' version field is stale after its substantive rewrite.

### The current-practice shape (user, 2026-11-19)

The user fixed what the SDLC solidly covers today: the core pipeline
**idea → CS → plan → code**, plus **exactly two cross-repo variations**:

- **Both repos owned** — the CR form is not used; the request is minimalized
  and embedded in the CS's owned-dependencies subsection, and the peer repo
  runs its own agent, reads the primary CS, and authors its own companion CS
  from inside that repo.
- **An external owner involved** — the formal, thorough standalone CR
  establishes the contract.

Verified against the current text: the methodology already defines exactly
this (the owned path's embedded what-not-how request with companion-CS
authoring from inside the peer repo; the external path's self-contained CR
with verify-before-writing, user approval, and the dated status log) — the
statement is confirmation, not change, and `portable-sdlc` states it as the
definition of scope. The OQ-6 repairs are what make the core pipeline
"solid" (the CS-gate handoff and dispatch-model fixes). Beyond the pipeline,
the two variations, and the supporting activities already enumerated in this
skill (the stage-2 gate, ideas management, CS mechanics, the artifact model,
in-flight rules, close, doc-truth, doc moves, what-lives-where, the core
principles, the read-only policy), nothing is defined — deliberately, per D9
(no release/deploy/operations process, no portfolio ceremony, stages 3/5
bodyless by delegation).

**Dependencies:**

- ✅ cs003 and cs004 merged (2026-11-19). The cross-reference sweep already
  rewrote SDLC references once; this CS retargets on top of the settled
  state. (Resolves I-007's "sequencing against cs003's reference sweep"
  open question by events.)
- ✅ The normalization contract lives in `writing-skills`;
  `Tools\scripts\verify-skills.ps1` scans all canonical folders.

## Design changes

| # | Decision | Choice | Why | Status |
|---|---|---|---|---|
| D1 | Recreation map | `basic-docs` → **`portable-docs`** (the document standard: layouts, README/operations/architecture/design/specialized docs, ideas doc, CS, CR, plan conventions). `virtual-agent-sdlc` → **`portable-sdlc`** (the six-stage methodology, CS lifecycle, formal-or-extension test, sweep rules, cross-repo coordination). Dependency direction preserved: `portable-sdlc` depends on `portable-docs`. | The idea's own terms; both skills keep their distinct concerns (documents vs. process). | Decided |
| D2 | Canonical home | Both are cross-variant workflow capabilities → framework canonical at `Tools\user\skills\portable-docs\` and `Tools\user\skills\portable-sdlc\`, deployed hash-verified to `~\.agents\skills\`, scanned by the gate. `basic-docs` leaves the user-personal class (its only remaining member becomes `grill-me`). | The D13 placement doctrine (cs004): framework canonical = cross-variant workflow capability; these two are loaded by every working session variant in every owned repo. | Decided (per D13 doctrine) |
| D3 | Change-file integration | The **plan document standard** (the `cs###-<branch>-plan.md` naming, the shared location/lifecycle rule — active in `docs\`, archived beside its CS in `docs\history\`, one CS one plan) moves into `portable-docs` as a first-class change-file section beside CS and CR. The consolidated story: **naming and document shapes** live in `portable-docs` (one section per file type, cross-linked); **lifecycle and process** (when a CS exists, Draft→Final→merge, the formal-or-extension test, the external-CR path) live in `portable-sdlc` — each convention stated once, in the skill that owns it, with a one-block pointer in the other. `writing-plans` keeps the writing mechanics; its naming/lifecycle paragraphs retarget to `portable-docs` as the standard's home. | The objective's own words: "not conventions scattered across a docs skill, an SDLC skill, and a plan skill." The document/process split matches the existing basic-docs/virtual-agent-sdlc relationship. Resolved by the idea's own words; presented in the grill opening, no veto. | Decided |
| D4 | Ownership boundary | An **applicability block** in both skills: the portable skills govern repos the user owns, which run this process end-to-end; unowned repos are read-only inputs, and changes wanted in them are asked through standalone CRs (`cr###x`); incremental adoption of individual practices in unowned repos happens in those repos' own conventions — the CR is the recorded channel for anything more, and no separate adoption ledger is kept. Placement: a short block after each skill's intro, plus a scope phrase in each frontmatter description ("for repos you own"). | Objective 2: the boundary becomes explicit instead of implicit in scattered sections; the CR path is already the recorded cross-boundary channel (virtual-agent-sdlc, Work spanning repos). | Open — recommendation: adopt as stated (open question 3) |
| D5 | Old-skill retirement | After the recreated pair is deployed and verified (gate GREEN, hash-verified deployments), delete `~\.agents\skills\basic-docs\`, `~\.agents\skills\virtual-agent-sdlc\`, and the canonical `Tools\user\skills\virtual-agent-sdlc\` folder. **The replacement is total** — the portable pair is the only methodology-of-record in all environments; in this framework the canonical→home deployment *is* the propagation, so the replacement lands at cs005's merge with no staged rollout ("once stabilized here"). Preservation: `virtual-agent-sdlc` via git history (canonical, versioned); `basic-docs`' final text **archived to `ashleycode-resource-archive` before deletion** — it is home-only and unversioned, so the archive is the nothing-lost-silently record (the cs004 eliminated-corpus posture), not a live alternative. **Amended in execution (user, 2026-11-19):** no preservation copies — neither skill came from the opencode profile corpus, so the eliminated-corpus archive posture does not apply; both are deleted outright (`virtual-agent-sdlc` remains via git history). | Resolved in grill Q4 (user: the portable pair "will replace basic-sdlc and basic-docs in all environments once stabilized here"); the original recovery claim was corrected during the grill — git history does not cover the unversioned basic-docs. | Decided |
| D6 | Normalization | Both recreated skills meet the cs004 contract: frontmatter description opens "Use when…", `metadata.triggers` present, MIT license, no origin-host residue, every reference resolves; gate GREEN. Keep the existing `Docs\` (capitalized) accommodation for this repo's doc folder, as the current canonical does. | The migration checklist (writing-skills) applied at creation, not after; clears the recorded description-shape leftover. | Decided |
| D7 | Versions | Both new skills start at `1.0.0`. | Fresh artifacts. | Decided |
| D8 | Stage cross-reference map | `portable-sdlc` carries the complete stage map (below): every stage lists its owning skill(s) **and** its serving skills with one-line role notes — extending today's table, which names only 8 of the 16 skills that serve obvious SDLC activities. The linkage is **bidirectional**: each mapped skill gains a one-line framework-role note pointing back at `portable-sdlc` (today only 4 of 33 skills reference the methodology: `basic-docs`, `writing-plans`, `jira-updates`, and the SDLC skill itself). The generic mentions (`writing-plans`' "its SDLC table", `jira-updates`' "the SDLC external path") are swept to name the map too. | A reader of any stage skill can find the methodology and its stage without a search; a reader of the methodology finds every skill the stage uses. Cross-references are the framework's cohesion mechanism (pointer-style, stated once). User-directed (the cross-referencing request) and confirmed in grill Q2 ("adopt"). | Decided |
| D9 | The SDLC describes current practice | The methodology is a faithful description of the user's practices as they are today — mostly POC-type apps and small codebases — and grows as the user's scope and experience grow. Thin coverage is scope, not gap. **Migrated skills never drive the creation of processes the user does not perform**: alignment runs skills → methodology, never the reverse; where a skill teaches more than the practice, the recreation marks it available-but-optional (or trims it) — it is never promoted into the flow. `portable-sdlc` states this principle itself. | User doctrine, 2026-11-19: "treat the sdlc as my current practices which are limited because i mosly make poc type apps or otherwise work on small code bases. as my scope and experience expands, so will the sdlc. what i don't want is for migrated skills to drive creation of processes i don't even perform." | Decided |
| D10 | Alignment repairs absorbed | The audit's findings are repaired in this CS, in the D9 direction (skills → methodology). Methodology-side: the hosting-model clause in the stage-3/4 rows (describes the practiced minion loop), CR bracket style unified, two clarifying sentences (commits: only when the user asks, except execution under an approved plan commits at the plan's stated boundaries; ideas-doc Done marking is the close procedure's procedural act — the Jira board's Done assignment remains the user's), one-line delegation pointers for stages 3/5 — **no new stage bodies**. Skill-side: dispatch-model currency for `subagent-driven-development`, `executing-plans`, `requesting-code-review`; the `writing-plans` plan-header fix; the false worktree attributions removed (no owner assigned); `brainstorming`'s CS-Final-gate handoff; the multi-agent ordering as an optional review wrap on user opt-in; `finishing-a-development-branch`'s step reference; the template conformity fixes (implementer TDD; spec reviewer receives the CS). Explicitly not absorbed: new stage bodies, a mandatory worktree step, a mandatory multi-agent flow, elevated rituals. | Resolved in grill Q1 (user: "absorb"); repairing during the recreation avoids editing `portable-sdlc` the day after creating it, and the skill-side edits ride the same batches as D8's reverse lines. | Decided |

### The stage cross-reference map (D8)

| Stage | Owning skill(s) | Serving skills (role) |
|---|---|---|
| 1 — Capture | the ideas doc (format: `portable-docs`) | `jira-updates` (Discovery Idea issuance and the external CR's Jira channel); `jira-kanban-manager` (board intake and task lifecycle); `jira-cli-adapter` (the CLI mechanics beneath both) |
| 2 — Design | `brainstorming` (facilitate); `grill-me` (iterate the CS to Final) | `multi-agent-brainstorming` (optional formal review for high-stakes/cross-repo designs, user opt-in — D10); the CS structure itself is `portable-docs` |
| 3 — Plan | `writing-plans` (the writing discipline) | the plan document standard lives in `portable-docs` (D3) |
| 4 — Execute | `test-driven-development`; `subagent-driven-development` or `executing-plans` (the two dispatch shapes); `verification-before-completion` (throughout) | `requesting-code-review` / `receiving-code-review` (the two-stage review's code-quality leg); `systematic-debugging` (the bug discipline inside execution); `using-git-worktrees` (optional isolation mechanics, invoked only when isolation is actually needed) |
| 5 — Finish | `finishing-a-development-branch` | — |
| 6 — Close | `portable-sdlc`'s own merge procedure | `jira-kanban-manager` (the board disposition of the work) |

Out of the map by design: the capture stack (`engineering-knowledge-capture`, `opencode-session-export`) and `virtual-session-collector` serve session variants, not SDLC stages; domain skills (`dotnet-backend-patterns`, `k8s-manifest-generator`, `github-actions-templates`, `mermaid-expert`, `powershell-windows`, `python-testing-patterns`, `enterprise-architect`, `writing-skills`) are used *within* stages but own no stage activity; the bootstraps connect through the agent roster, not the map.

**Reverse lines (the one-line note each mapped skill gains):** `brainstorming`, `multi-agent-brainstorming`, `grill-me`, `writing-plans`, `test-driven-development`, `subagent-driven-development`, `executing-plans`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `finishing-a-development-branch`, `using-git-worktrees`, `systematic-debugging`, `jira-updates`, `jira-kanban-manager`, `jira-cli-adapter` — one line stating the skill's stage role and pointing at `portable-sdlc`.

## Implementation

### 1. Author the canonicals

- [x] Create `Tools\user\skills\portable-docs\SKILL.md` from `~\.agents\skills\basic-docs\SKILL.md`: same document standard, restructured per D3 (the change-file story as one integrated narrative: ideas doc → CS → plan → CR sections in sequence, the location/lifecycle rules shared and stated once), the D4 applicability block, D6-normalized frontmatter, internal references retargeted (`virtual-agent-sdlc` → `portable-sdlc`).
- [x] Create `Tools\user\skills\portable-sdlc\SKILL.md` from `Tools\user\skills\virtual-agent-sdlc\SKILL.md`: same methodology, self-references retargeted, the D4 applicability block, the D8 stage cross-reference map replacing the stage table's owning-skill column, D6-normalized frontmatter (the description-shape leftover cleared), the pass-two line replaced (absorbed by this CS), the pass-three lines replaced (moot, disposition recorded), "What lives where" self-location updated to the new canonical path; plus the D10 methodology-side repairs (the hosting-model clause in the stage-3/4 rows, the CR bracket style unified, the two clarifying sentences, the one-line stage-3/5 delegation pointers).

### 2. Retarget `writing-plans`

- [x] `Tools\user\skills\writing-plans\SKILL.md`: the plan-naming and lifecycle paragraphs point at `portable-docs` as the standard's home (D3); writing mechanics unchanged; redeploy hash-verified.

### 3. Deploy and gate

- [x] Deploy both canonicals to `~\.agents\skills\` (full folders, hash-verified).
- [x] Run `Tools\scripts\verify-skills.ps1` — GREEN, exit 0.

### 4. Sweep live references

- [x] `README.md` — description line (the skills list), the `basic-docs standard` mention, the user-level-deployments line, the ideas line (I-007 marker).
- [x] `Tools\user\agents\generic-developer.md` — the stage-routing line ("Load the SDLC methodology skill (`virtual-agent-sdlc` today)") → `portable-sdlc`; redeploy hash-verified.
- [x] `Docs\virtual-agent-design.md` — the six-stage section heading, the D9 decision row (methodology home → the portable pair), the D13 row's user-personal examples (basic-docs leaves; grill-me remains).
- [x] `Docs\ashleycode-integration.md` — Part 5's basic-family bullet rewritten for the new state (and the stale "carrying 11 dangling references" sentence corrected — the retarget fix landed 2026-11-16, same day); Part 6 item 2's `virtual-sdlc` name → `portable-sdlc`; Part 6 item 5's rename backlog resolved (`virtual-agent-sdlc` → `portable-sdlc` under I-007, not `virtual-sdlc`).
- [x] `Docs\virtual-agent-ideas.md` — the header process pointer and the process note's stage-2 reference retargeted; I-007 marker moves to Done at close. *(retargets executed 2026-11-19; the Done move is stage-6)*
- [x] Sweep check: grep for `basic-docs` and `virtual-agent-sdlc` across the repo, `Tools\`, and `~\.agents\skills\` — remaining mentions only in history (`Docs\history\`), the ledger's append-only rows, the activity log, and processed inbox reports (left as spoken).

### 5. Skill-side edits — D8 reverse lines + D10 repairs

- [x] The 16 mapped skills each gain a one-line framework-role note pointing at `portable-sdlc` (canonical edits for the 15 canonicals; `grill-me` edited at the home — user-personal, no canonical); every touched canonical redeployed hash-verified.
- [x] D10 repair edits, per skill: `subagent-driven-development` (the retired parallel-session alternative removed in its three places; frontmatter made minion-aware); `executing-plans` (frontmatter "separate session" → minion-neutral); `requesting-code-review` (hosting context for the reviewer dispatch); `writing-plans` (the plan header's hard-coded `executing-plans` → the minion's routing choice); `brainstorming` (the implementation handoff points at the CS-Final gate and `writing-plans`; the multi-agent ordering resolved as an optional review wrap on user opt-in); `finishing-a-development-branch` (the stale "(Step 7)" reference); the two template conformity fixes (the implementer template's conditional TDD; the spec reviewer receives the CS).
- [x] The false worktree attributions removed from `writing-plans` ("created by brainstorming skill") and `using-git-worktrees` ("Called by: brainstorming (Phase 4)") — no owner assigned, no process created; `using-git-worktrees` remains optional mechanics.
- [x] `writing-plans`' "its SDLC table" mention and `jira-updates`' "the SDLC external path" mention name the map (generic SDLC mentions swept, not just the skill name).

### 6. Retire the old skills (gated on 3 and 4)

- [x] ~~Archive the final `~\.agents\skills\basic-docs\` folder to `ashleycode-resource-archive` before deletion (unversioned home; the cs004 eliminated-corpus posture).~~ Amended in execution (user, 2026-11-19): no preservation copies — neither skill came from the opencode profile corpus, so the eliminated-corpus archive posture does not apply; both deleted outright.
- [x] Delete `~\.agents\skills\basic-docs\` and `~\.agents\skills\virtual-agent-sdlc\`.
- [x] Delete the canonical `Tools\user\skills\virtual-agent-sdlc\` folder.
- [x] Verify: home skill folders 29 → 29 (two replacements, net zero); canonicals 27 → 28. *(measured in execution: home 31 → 29 across the CS's deployments and deletions, canonicals 29 → 28 — the plan's figures are the net-of-cs005 accounting)*

### Docs (at merge)

- [ ] `README.md` — description (skill posture), user-level-deployments line, documentation list, ideas line (I-007 done in cs005, cs005 in the history list).
- [ ] `Docs\virtual-agent-design.md` — six-stage heading, D9 row, D13 examples; add the cs005 decision row (D14).
- [ ] `Docs\ashleycode-integration.md` — Part 5 basic-family bullet, Part 6 items 2 and 5.
- [ ] `Docs\virtual-agent-ideas.md` — I-007 → Done with the callout linking the archived CS; pointers retargeted.
- [ ] `Docs\profile-change-log.md` — no profile deltas (the profile carries zero skills and none of this touches it); the ledger's Last-verified lines unaffected.

### Migration scripts

- None — file authoring, moves, and deletions done directly under git.

## Manual procedures

- [ ] **Re-skill-load** (after execution): quit and restart opencode; confirm in the fresh session that `portable-docs` and `portable-sdlc` are advertised, `basic-docs` and `virtual-agent-sdlc` are absent, and the advertised count stays 34 (29 home + 4 repo-local + 1 built-in; two in, two out).

## Validation

- [x] Gate GREEN, exit 0, after every canonical-touching batch.
- [x] Hash-verified deployments for every redeploy.
- [x] Reference sweep: zero live-tree mentions of the old names outside historical records.
- [ ] Fresh-session check (manual procedure above) recorded as the CS's close receipt.
- [x] Home folder count 29; canonical folder count 28.

## Open questions

1. ~~**Branch name.**~~ Resolved: `portable-docs-and-sdlc` (grill Q5, user: "proposed is fine"). The CS filename already carries it.
2. ~~**Plan integration (D3).**~~ Resolved: adopted — decided by I-007's own words ("not conventions scattered across a docs skill, an SDLC skill, and a plan skill"); presented in the grill opening, no veto.
3. ~~**Boundary expression (D4).**~~ Resolved: the applicability block + the description scope phrase, and no adoption ledger (grill Q3, user: "a").
4. ~~**Old-skill copies.**~~ Resolved: the portable pair replaces the old skills in all environments once stabilized here (grill Q4) — no retention posture; `basic-docs`' final text archived to `ashleycode-resource-archive` before deletion (unversioned home), `virtual-agent-sdlc` via git history; the replacement lands at cs005's merge, the home deployment being the propagation.
5. ~~**The stage cross-reference map (D8).**~~ Resolved: adopted as recorded (grill Q2, user: "adopt") — the six-stage map, the 16-skill bidirectional reverse lines, the optionals marked, the out-of-map exclusions stand as recorded in the design section.
6. ~~**Absorb the alignment repairs — in the D9 direction.**~~ Resolved: absorbed (grill Q1, user: "absorb"). The repair list and the NOT-absorbed boundary are recorded as **D10**; the implementation checklists gained the repair batches (group 1 methodology-side, group 5 skill-side).
