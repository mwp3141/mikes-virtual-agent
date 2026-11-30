# cs001 — Unify the SDLC on a best-practice methodology (first pass: repository resources only)

> **Status:** Closed 2026-11-16 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Implementing — branch agents-framework-2

## Addresses

- I-001 (`Docs\virtual-agent-ideas.md`) — adopt the managed profile's rules and
  skills where they overlap with basic-docs and basic-sdlc; the basic skills are
  proven in the home lab, and the work environment is the alignment target
  where the design is sound.
- Dependency: I-002 (patching and dependency management for the opencode
  configuration). Its key initial capability — a complete inventory of the
  opencode configuration resources — gates every pass that would touch
  resources outside this repository. This first pass deliberately does not
  touch them.

## Overview

**What's changing (first pass, repository resources only).** One unified SDLC
methodology for every owned repo, built as best practice with one owning skill
per stage, recorded in this repository and referenced by the virtual skills
that execute it:

- A new process skill, `Tools\skills\virtual-agent-sdlc\SKILL.md` (deployed to
  `~\.agents\skills\virtual-agent-sdlc\`), stating the six-stage methodology
  and, per stage, the owning skill and its disposition — plus the artifact
  model (the CS is the design/coordination/closure record; a `writing-plans`
  plan doc, spawned once the CS is Final, is the executable record), the
  conversion policy (owned repos convert process-forward; existing CSs are
  grandfathered history), and the read-only policy for unowned repos. A skill,
  not a doc: it triggers in every owned repo without a machine-specific path.
- `Tools\skills\virtual-developer-bootstrap\SKILL.md` §4 and its scope table
  rewritten to route per the six stages with named owners. Canonical edit,
  then user-level redeploy per that skill's own §5.
- The ideas doc marks I-001 In progress against this CS and records the
  inventory as I-002's key initial capability.

**Explicitly deferred to later passes** (all outside this repository, blocked
on the I-002 inventory): rewriting basic-sdlc and basic-docs to the unified
methodology; consolidating the profile's duplicate stage owners (the tiered
stubs beside the substantive rules); scoping edits to managed-profile rules
(review-checklist always-apply, changelog conventions, delegation rule).
Nothing under `~/.config/opencode/` or `~/.agents/skills/basic-*` is modified
by this CS.

**Rationale for the staging.** The layering analysis (2026-11-13) put control
of workflow in the virtual layer and capability/disciplines in the profile
layer. The unversioned layers are exactly the ones I-002 must inventory and
protect first; a first pass confined to versioned repository state is
reversible by git and creates no new unprotected delta.

**Dependencies.**
- I-002 inventory — ✗ not started (its own first CS will produce it). Gates
  pass two; does not gate this pass.

**In scope.**
- `Tools\skills\virtual-agent-sdlc\SKILL.md` (new; canonical)
- `C:\Users\mpennell\.agents\skills\virtual-agent-sdlc\SKILL.md` (deployment
  copy — hash-verified redeploy)
- `Tools\skills\virtual-developer-bootstrap\SKILL.md` (§4, scope table)
- `C:\Users\mpennell\.agents\skills\virtual-developer-bootstrap\SKILL.md`
  (deployment copy — hash-verified redeploy of the repo-owned skill, per its
  §5; the mirror is part of the skill's lifecycle, not profile surgery)
- `Docs\virtual-agent-ideas.md` (I-001 In-progress marker; I-002 approach note)
- `logs\activity-log.md` (entries as edits are made)

**Out of scope.**
- basic-docs, basic-sdlc, and every file under `~/.config/opencode/`
- The delegation-rule / variant-model harmonization (agent-control merge;
  separate effort — it does not overlap basic-docs/basic-sdlc)
- Adopting the basic-docs document standard for this repo's own docs
  (no README exists; separate idea if wanted — open question 3)

## Design changes

| Decision | Choice | Why | Status |
|---|---|---|---|
| D1 — Unified methodology | One process for every owned repo, six stages, one owning skill per stage: **1 Capture** (ideas doc — basic-skills-owned; no profile analog) → **2 Design** (the CS Draft→Final as the design/coordination/closure record; `brainstorming` and grill-me facilitate; `multi-agent-brainstorming` for high-stakes designs including external-path CRs) → **3 Plan** (a `writing-plans` doc spawned once the CS is Final, referenced from the CS; the executable record) → **4 Execute** (TDD red-green; `subagent-driven-development` dispatch-per-task with two-stage review, or `executing-plans` batched with checkpoints; CS checkboxes track the summary) → **5 Finish** (`finishing-a-development-branch` verification and merge/PR options, under `verification-before-completion` discipline) → **6 Close** (basic-sdlc merge: fold decisions into current-state docs, mark the idea Done, archive CS + plan). | Best practice per stage with a named owner; each side supplies what the other lacks — capture and closure are basic-skills-only, design-to-finish is profile-facilitated. No per-repo precedence: owned repos are converted to this methodology process-forward (grandfathered CSs stay readable as history); unowned repos are read-only inputs for CR verification. | Decided |
| D2 — Isolation | The CS branch is the isolation and correlation unit; the plan and execution inherit it. Worktrees are optional mechanics within the execution stage, never a parallel doctrine. | One isolation doctrine; preserves the branch-name correlation key. | Decided |
| D3 — Finish and close are two steps | `finishing-a-development-branch` runs the verification and presents the merge/PR/cleanup options (stage 5); basic-sdlc's merge performs the closure — doc folding, idea completion, archive (stage 6). | Both rituals are real and ordered; neither replaces the other. | Decided |
| D4 — Implementation review | Two-stage review adopted: spec compliance against the CS requirements (and the plan task) first, then code quality. requesting/receiving-code-review and the review-checklist rule supply etiquette. | The strongest quality mechanism in the profile set; with CS + plan it has an exact spec to check against. | Decided |
| D5 — Decision records | Decisions live in CS design sections (with rationale) and design/architecture decision tables at merge; the ADR skill is not used in converted repos. | One decision-record home per repo class; the ADR skill remains for repos outside the methodology. | Decided |
| D6 — Documentation tooling | Current-state docs are maintained incrementally through CS merges; wholesale generation (docs-architect) is out of process in converted repos. | Preserves sweep-don't-patch and doc-accuracy doctrine. | Decided |
| D7 — Changelog | CSs and their plans are the history; changelog files are not maintained in converted repos. Scoping the profile's changelog rules is a later, profile-side pass. | Resolves the direct conflict with the history doctrine without touching the profile. | Decided |
| D8 — First-pass boundary | This pass changes repository resources only. User-level basic skills and managed-profile resources are untouched until the I-002 inventory exists. | Unversioned resources must be inventoried before they are edited; repo changes are git-reversible. | Decided |
| D9 — Methodology home, first pass | The methodology is a **skill**: canonical `Tools\skills\virtual-agent-sdlc\SKILL.md`, deployed to `~\.agents\skills\virtual-agent-sdlc\`, loaded by name from the developer skill and (pass two) from basic-docs. Writing the methodology into basic-docs is pass two; the interim `Docs\virtual-agent-sdlc.md` is retired in favor of the skill. | A skill triggers in every owned repo without a machine-specific path; in-repo and versioned, so the first-pass boundary holds. (Amended during implementation from the doc form.) | Decided |
| D10 — Formal design review | multi-agent-brainstorming is the review path for high-stakes or cross-repo designs (e.g., external-path CRs); grill-me remains normal CS iteration. | Stage 2's formal-review option; keeps normal iteration light. | Decided |
| D11 — What lives where | The methodology skill states artifact placement and the ideas-doc scope rule: ideas are improvements to the product that owns the repo (the virtual agent, here); action is seeded with Jira tickets on the EA Kanban that reference the idea or CS; the folder classification is recorded — product docs in `Docs\`, derived operational state (`kanban-summary.md`) regenerated from the board and marked derived, transport/audit/runtime in `inbox\`, `logs\`, `.state\`. The ideas doc carries the same scope rule at its top. | Stops the lowest-friction write location (the ideas doc) from absorbing work items; keeps design with the product and execution on the board. | Decided |

## Implementation

- [x] Create the `virtual-agent-sdlc` skill at
      `Tools\skills\virtual-agent-sdlc\SKILL.md`: the six-stage methodology as
      the centerpiece — a stage table with one named owner skill per stage and
      its disposition (D1, D4-D7, D10), the CS+plan artifact model, the
      conversion policy (owned repos process-forward; grandfathered CSs
      readable as history), the read-only policy for unowned repos, and the
      **What lives where** section (D11): the ideas-doc scope rule, the
      Jira-seeding rule, and the per-folder artifact classification. Deployed
      to `~\.agents\skills\virtual-agent-sdlc\` (copy + SHA256);
      `Docs\virtual-agent-sdlc.md` retired.
- [x] Rewrite `Tools\skills\virtual-developer-bootstrap\SKILL.md` §4
      (interim-owner table) and the scope-boundary table to the six stages:
      capture → ideas doc; design → CS (`brainstorming`/grill-me facilitate,
      `multi-agent-brainstorming` for high stakes); plan → `writing-plans`;
      execute → TDD + `subagent-driven-development` or `executing-plans` with
      two-stage review; finish → `finishing-a-development-branch` +
      `verification-before-completion`; close → CS merge per
      `Docs\virtual-agent-sdlc.md`.
- [x] Redeploy the developer skill to
      `C:\Users\mpennell\.agents\skills\virtual-developer-bootstrap\` (copy +
      SHA256 verify), per its §5.
- [x] `Docs\virtual-agent-ideas.md`: mark I-001 In progress with this CS's
      link; add I-002's approach note — inventory is the key initial
      capability.
- [x] Log each edit in `logs\activity-log.md` as it is made.

**Docs (at merge):**
- [ ] This repo has no current-state docs (no README). At merge, record the gap
      in the archived CS and carry open question 3 (adopt basic-docs here as
      its own idea) rather than creating docs ad hoc.

## Migration scripts

None.

## Manual procedures

None — all edits are session file edits; the redeploy is a copy plus hash
check.

## Validation

- [x] Re-read the `virtual-agent-sdlc` skill and the developer skill together:
      the six stages, their named owners, and the §4 routing agree; the
      CS+plan artifact model and the conversion/read-only policies are stated
      once each.
- [x] Redeploy hash-verified identical (canonical == deployment copy).
- [x] `git status` shows only the in-scope files changed (plus the activity
      log).
- [x] The ideas doc shows I-001 In progress → this CS, and I-002 carries the
      inventory note.
- [x] Scenario read-through: a virtual developer asked to "implement this"
      routes per the six stages — CS for design, plan before code, execution
      with two-stage review, finish then close — with no ambiguity from §4.

## Open questions

1. ~~**Branch name.**~~ Resolved: branch renamed `master` → `main` at user
   direction 2026-11-13 (no remote exists; one will be added after the ideas
   complete); cs001 is then assigned its own branch `agents-framework-2`,
   created from `main` the same day — the CS rides on
   `cs001-agents-framework-2.md`.
2. ~~**D10.**~~ Resolved: multi-agent-brainstorming is adopted as stage two's
   formal-review option for high-stakes and cross-repo designs (D10, Decided).
3. ~~**This repo's own docs.**~~ Resolved: this repo converts to the
   methodology too — it has no current-state docs yet, so at merge the minimal
   set (README plus a design doc) is created as part of the conversion, not
   as a separate idea. (README-2.md already drafts the README.)
4. ~~**Second-pass shape.**~~ Resolved: pass two rewrites basic-sdlc and
   basic-docs to the unified methodology; pass three consolidates the
   profile's duplicate stage owners (tiered stubs beside substantive rules)
   and scopes the conflicting rules (review-checklist, changelog, delegation).
   Both remain gated on the I-002 inventory.
