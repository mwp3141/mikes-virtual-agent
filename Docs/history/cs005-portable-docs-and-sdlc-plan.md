# cs005 Portable docs and SDLC — Implementation Plan

> **For the executing session:** this plan is executed by a spawned minion
(cs003 D12): the minion loads the plan and routes internally per its SDLC
table — `subagent-driven-development` (dispatch-per-task with two-stage
review) or `executing-plans` (batched with checkpoints) — inside its own
session. In-session subagent dispatch remains for bounded, receipt-sized
work only. (This header form is the cs005 D10 repair applied to itself; the
`writing-plans` fix that generalizes it is Task 4.)

**Goal:** Recreate `basic-docs` and `virtual-agent-sdlc` as the framework
canonicals `portable-docs` and `portable-sdlc` — integrated change-file
story, explicit ownership boundary, bidirectional stage cross-reference map,
alignment repairs — then sweep every live reference and retire the old
skills.

**Architecture:** Two new canonical SKILL.md files are authored in
`Tools\user\skills\` from the existing sources (transform, not rewrite-from-
scratch), deployed hash-verified to `~\.agents\skills\`, and gated by
`Tools\scripts\verify-skills.ps1`. The 16 stage-mapped skills gain one-line
reverse notes plus the D10 alignment repairs. Repo docs are swept. The old
skills are archived (basic-docs) and deleted. Work runs on branch
`portable-docs-and-sdlc` with a commit per task boundary.

**Tech stack:** Markdown skill files; PowerShell (the verify-skills gate);
git. The design of record is `Docs\cs005-portable-docs-and-sdlc.md` — read
it first; this plan implements its decisions D1–D10. Formats follow the
normalization contract in `writing-skills`.

**Standing rules for every task:**
- Canonical = `Tools\user\skills\<name>\`; deployment = `~\.agents\skills\<name>\`. Deploy by copying folder **contents** (never folder-onto-folder — the cs003 nesting defect); verify with SHA256 compares.
- Every canonical edit ends with: redeploy hash-verified → `pwsh Tools\scripts\verify-skills.ps1` (GREEN, exit 0) → commit.
- The gate scans all canonical folders: normalized frontmatter, no dangling references, no origin-host residue. A RED gate is fixed in-commit before moving on.
- D9 governs all judgment calls: the methodology describes current practice; skills conform to it; never invent process.
- Angle brackets are the unified convention: `cs###-<branch>.md`, `cr###x-<branch>.md`, `cs###-<branch>-plan.md` (D10 bracket unification; applied everywhere these files are edited).

---

### Task 0: Branch and base

**Step 1 (master, pre-spawn — already done when the minion starts):** the master committed all pending session writes to `main` before the spawn. The minion starts here at Step 2.

**Step 2: Create the branch**

```
git switch main
git switch -c portable-docs-and-sdlc
```

Expected: branch created from `main`.

**Step 3: Verify and report**

```
git status --short --branch   # clean tree on portable-docs-and-sdlc
git log --oneline -1          # the base commit
```

Commit: none (no changes yet).

---

### Task 1: Author `Tools\user\skills\portable-docs\SKILL.md`

**Files:**
- Create: `Tools\user\skills\portable-docs\SKILL.md`
- Source: `~\.agents\skills\basic-docs\SKILL.md` (read fully first; it is home-only — do not modify or delete it in this task)

**Step 1: Read the source and the CS**

Read `~\.agents\skills\basic-docs\SKILL.md` fully and `Docs\cs005-portable-docs-and-sdlc.md` (decisions D1–D10, the current-practice shape, the findings). The recreation carries the source's document standard forward with the transformations below.

**Step 2: Write the frontmatter (exact)**

```markdown
---
name: portable-docs
description: Use when creating or updating any document in a repo you own — the document standard of record: README, [project]-architecture, [project]-operations, [project]-design, and [project]-ideas docs, specialized [project]-[topic] docs, and the change-file family (cs###-<branch>.md change specs, cr###x-<branch>.md change requests, cs###-<branch>-plan.md plans) with their naming, locations, structures, and formats, in small and large project layouts. The process that changes these docs (ideas → CSs → merge) is the portable-sdlc skill, which depends on this one.
license: MIT
version: 1.0.0
metadata:
  triggers: document standard, README, architecture doc, operations doc, design doc, ideas doc, change spec, change request, CR, plan document, docs layout, project name, reorganize docs
---
```

**Step 3: Insert the applicability block (D4, exact) — immediately after the H1 and the relationship paragraph**

```markdown
> **Applicability — owned repos.** The portable skills govern repositories
> you own: owned repos run this process end to end — capture through close —
> under `portable-sdlc` with this document standard. Repos you do not control
> are **read-only inputs**: their docs, code, and interfaces are read and
> verified against, and nothing in them is written or reformatted. Changes
> wanted in an unowned repo are asked through a standalone change request
> (`cr###x-<branch>.md`, the external path in `portable-sdlc`). Incremental
> adoption of individual practices by unowned teams happens in their own
> conventions; the CR is the recorded channel for anything more, and no
> adoption ledger is kept.
```

**Step 4: Restructure per D3 — the change-file story as one integrated narrative**

Keep the source's sections (Terminology, layouts, general conventions, README, operations, architecture, design, specialized docs, ideas) with their content carried forward, then present the change-file family as consecutive sibling sections in pipeline order, each stating its naming/location/structure once:

1. `[project]-ideas.md` (already in the source — keep first)
2. `cs###-<branch>.md` (Change Spec — the source's CS section, carried)
3. `cs###-<branch>-plan.md` (NEW section — the plan document standard moved from `writing-plans`, exact text below)
4. `cr###x-<branch>.md` (Change Request — the source's CR section, carried; bracket style unified to `<branch>`)

New **plan section** (insert between the CS and CR sections, exact):

```markdown
## cs###-<branch>-plan.md

- **The plan**: the execution record for one CS — how, exactly: bite-sized
  tasks with exact file paths, complete content for new code and config,
  exact commands with expected outcomes, and a commit at each boundary.
  Spawned by the `writing-plans` skill once the CS is **Final**; one CS, one
  plan.
- **Naming:** the parent CS's number and branch: `cs###-<branch>-plan.md`
  (e.g. `cs007-add-auth-proxy-plan.md`).
- **Location and lifecycle:** shared with the CS and CR at every status —
  active in `docs\` beside its CS, archived beside it in `docs\history\` at
  close. Referenced from the CS both ways.
- **Structure:** a header stating the goal, architecture, and tech stack;
  numbered tasks with files, steps, and commit points; the execution handoff
  naming how the plan is executed (the minion dispatch model, `portable-sdlc`).
```

Also carry the source's CS-section Plan bullet and location-table plan rows (they already state the shared rule — conform their bracket style to `<branch>`).

**Step 5: Retarget internal references**

Every `virtual-agent-sdlc` mention → `portable-sdlc`. The relationship paragraph becomes: `portable-docs` defines the documents; `portable-sdlc` defines the process that changes them; `portable-sdlc` depends on this skill. Add the framework-role line (D8, exact) as the last paragraph of the opening section, before the first `##` heading:

```markdown
**Framework role:** the document standard of record in the `portable-sdlc`
methodology — every stage's artifact shape (ideas doc, CS, plan, CR) is
defined here.
```

**Step 6: D6 normalization pass**

No origin-host residue; every reference resolves (the gate will verify); `Docs\` capitalized where the framework repo's convention applies (keep the source's existing `docs/` lowercase for generic projects — only the framework-repo-specific mentions use `Docs\`).

**Step 7: Commit**

```
git add Tools/user/skills/portable-docs/
git commit -m "cs005: author portable-docs (canonical) - the document standard recreated from basic-docs per D1/D3/D4/D6 (change-file story integrated: ideas, CS, plan, CR in pipeline order; the plan-document standard moved in from writing-plans; the D4 applicability block; normalized frontmatter)"
```

---

### Task 2: Author `Tools\user\skills\portable-sdlc\SKILL.md`

**Files:**
- Create: `Tools\user\skills\portable-sdlc\SKILL.md`
- Source: `Tools\user\skills\virtual-agent-sdlc\SKILL.md` (read fully first)

**Step 1: Read the source and the CS** (as Task 1).

**Step 2: Write the frontmatter (exact)**

```markdown
---
name: portable-sdlc
description: Use when starting or running development work in any repo you own — the six-stage SDLC methodology of record (capture, design, plan, execute, finish, close) with the change-file lifecycle, the formal-or-extension test, exactly two cross-repo variations (a companion CS authored by the owned peer's own agent; a formal standalone CR when an external owner is involved), the stage cross-reference map, and the current-practice doctrine. The document standard for every artifact it produces is the portable-docs skill, which this one depends on.
license: MIT
version: 1.0.0
metadata:
  triggers: SDLC, six stages, methodology, change spec, CS, plan, implement, execute, finish, close, ideas, capture, design, cross-repo, secondary CS, companion CS, change request, CR, owned repo
---
```

**Step 3: Insert the applicability block (D4)** — the same block as Task 1 Step 3, with its first sentence ending `...under this methodology with the document standard in \`portable-docs\`.` instead of naming this skill.

**Step 4: Insert the current-practice doctrine (D9, exact) — as a blockquote right after the status note**

```markdown
> **Current practice, not aspiration.** This methodology describes the
> user's practices as they are today — mostly POC-type apps and small
> codebases — and grows as the user's scope and experience grow. Thin
> coverage is scope, not gap. Migrated skills never drive the creation of
> processes the user does not perform: alignment runs skills → methodology,
> never the reverse; a skill that teaches more than the practice is
> available-but-optional here, never promoted into the flow.
```

**Step 5: Insert the stage cross-reference map (D8)** — replace the "The six stages" table's owning-skill column context with the full map (exact, from the CS):

```markdown
## The stage cross-reference map

| Stage | Owning skill(s) | Serving skills (role) |
|---|---|---|
| 1 — Capture | the ideas doc (format: `portable-docs`) | `jira-updates` (Discovery Idea issuance and the external CR's Jira channel); `jira-kanban-manager` (board intake and task lifecycle); `jira-cli-adapter` (the CLI mechanics beneath both) |
| 2 — Design | `brainstorming` (facilitate); `grill-me` (iterate the CS to Final) | `multi-agent-brainstorming` (optional formal review for high-stakes/cross-repo designs, user opt-in); the CS structure itself is `portable-docs` |
| 3 — Plan | `writing-plans` (the writing discipline) | the plan document standard lives in `portable-docs` |
| 4 — Execute | `test-driven-development`; `subagent-driven-development` or `executing-plans` (the two dispatch shapes); `verification-before-completion` (throughout) | `requesting-code-review` / `receiving-code-review` (the two-stage review's code-quality leg); `systematic-debugging` (the bug discipline inside execution); `using-git-worktrees` (optional isolation mechanics, invoked only when isolation is actually needed) |
| 5 — Finish | `finishing-a-development-branch` | — |
| 6 — Close | this skill's merge procedure | `jira-kanban-manager` (the board disposition of the work) |

Out of the map by design: the capture stack (`engineering-knowledge-capture`,
`opencode-session-export`) and `virtual-session-collector` serve session
variants, not SDLC stages; domain skills (`dotnet-backend-patterns`,
`k8s-manifest-generator`, `github-actions-templates`, `mermaid-expert`,
`powershell-windows`, `python-testing-patterns`, `enterprise-architect`,
`writing-skills`) are used *within* stages but own no stage activity; the
bootstraps connect through the agent roster, not the map.
```

Keep the original six-stage table as well (it remains the summary); the map is a new section immediately after it.

**Step 6: Apply the D10 methodology-side repairs (exact edits)**

1. **Hosting clause** — stage-4 table row gains, after `verification-before-completion discipline throughout`: `; execution hosted in a spawned minion session (cs003 D12); in-session subagent dispatch reserved for bounded, receipt-sized work`. The Stage 4 body's opening sentence gains the same clause. The stage-3 table row gains: `; written for minion execution`.
2. **Commit sentence** — in Core principles, replace `Commit only when the user asks.` with: `Commit only when the user asks; execution under an approved plan is the exception — the plan's stated commit boundaries govern.`
3. **Done sentence** — in Stage 6 step 3, after `Mark the addressed ideas as Done, linking the CS.` append: `The ideas doc's Done marking is this procedure's procedural act; the Jira board's Done assignment remains the user's (board policy).`
4. **Stage-3/5 delegation pointers** — immediately after the six-stage table add one line: `Stages 3 and 5 carry no body sections by delegation: stage 3's substance is the \`writing-plans\` skill (its document standard lives in \`portable-docs\`); stage 5's substance is the \`finishing-a-development-branch\` skill.`
5. **CR bracket style** — unify every `cr###x-[branch]`-style mention to `cr###x-<branch>`.

**Step 7: Replace the pass-two/pass-three lines and the self-location**

- The Gated follow-ups section is **removed entirely**; in its place one line: `Pass two (the basic-docs conversion) was absorbed by cs005 — this recreation is that conversion; pass three (the profile's duplicate stage owners) is moot — its subject was deleted with cs003 and cs004.`
- "What lives where" self-location: canonical `Tools\user\skills\portable-sdlc\`, deployed to `~\.agents\skills\`.
- Add the framework-role line (D8, exact) at the end of the opening section:

```markdown
**Framework role:** the six-stage methodology of record — the process every
owned repo runs from capture to close; the stage map above names every skill
each stage uses.
```

**Step 8: Carry the rest forward** — all other sections (core principles, stage bodies, artifact model, cross-repo coordination, sweep rules, moving/dissolving docs, conversion policy, what-lives-where) carry forward with `basic-docs` → `portable-docs` and `virtual-agent-sdlc` → `portable-sdlc` retargets, and the current-practice shape statement added to the Work-spanning-repos section (exact): `Exactly two cross-repo variations exist: when both repos are owned, no standalone CR is created — the request is minimalized and embedded in the primary CS's owned-dependencies subsection, and the peer repo's own agent reads the primary CS and authors its companion CS from inside that repo; when an external owner is involved, the formal, thorough standalone CR establishes the contract.`

**Step 9: Commit**

```
git add Tools/user/skills/portable-sdlc/
git commit -m "cs005: author portable-sdlc (canonical) - the methodology recreated from virtual-agent-sdlc per D1/D4/D8/D9/D10 (the stage cross-reference map; the current-practice doctrine; the applicability block; the hosting clause and clarifying sentences; pass-two absorbed, pass-three moot; normalized frontmatter)"
```

---

### Task 3: Deploy the pair and run the batch-1 gate

**Step 1: Deploy both canonicals**

```powershell
Copy-Item -Path "Tools\user\skills\portable-docs\*" -Destination "$HOME\.agents\skills\portable-docs\" -Force
Copy-Item -Path "Tools\user\skills\portable-sdlc\*" -Destination "$HOME\.agents\skills\portable-sdlc\" -Force
```

**Step 2: Hash-verify** — SHA256 each canonical file against its deployed copy; all identical.

**Step 3: Run the gate**

```
pwsh Tools\scripts\verify-skills.ps1
```

Expected: GREEN, exit 0. (The gate now scans 28 canonical folders + grill-me + basic-docs at the home.) Fix in-commit if RED.

**Step 4: Commit** (only if the gate demanded fixes; otherwise no commit).

---

### Task 4: `writing-plans` — retarget and repair

**Files:**
- Modify: `Tools\user\skills\writing-plans\SKILL.md` (read fully first; the audit references: L20 worktree attribution, L40-45 plan header, L91-96 per-task commits, L108-124 handoff, L115 "its SDLC table")

**Step 1: Plan-header fix (D10)** — replace the header's `> **For the executing session:** REQUIRED SUB-SKILL: Use executing-plans to implement this plan task-by-task.` with:

```markdown
> **For the executing session:** this plan is executed by a spawned minion
(cs003 D12): the minion loads the plan and routes internally per its SDLC
table — `subagent-driven-development` (dispatch-per-task with two-stage
review) or `executing-plans` (batched with checkpoints) — inside its own
session.
```

**Step 2: Plan-standard retarget (D3)** — the naming/lifecycle paragraphs (the `cs###-<branch>-plan.md` naming and the save-location/managed-with-the-CS rules) gain one pointer line: `The plan document standard of record lives in \`portable-docs\` (the cs###-<branch>-plan.md section); this skill owns the writing discipline.` Content otherwise unchanged.

**Step 3: Worktree attribution removed (D10)** — delete the `**Context:** This should be run in a dedicated worktree (created by brainstorming skill).` line; replace with: `**Context:** work runs on the CS's branch; a worktree is optional mechanics (\`using-git-worktrees\`), invoked only when isolation is actually needed.` No owner is assigned; no process is created.

**Step 4: Map mention (D8)** — where the handoff says `routes internally per its SDLC table`, extend to `...per its SDLC table (the stage cross-reference map in \`portable-sdlc\`)`.

**Step 5: Reverse line (D8, exact)** — insert as the last paragraph of the opening section:

```markdown
**Framework role:** stage-3 owner in the `portable-sdlc` methodology; the
plan document standard lives in `portable-docs`.
```

**Step 6: Version** — set `version: 1.1.0` → `1.2.0` (the substantive rewrite + this CS's edits).

**Step 7: Redeploy, gate, commit**

```
# redeploy contents-form, hash-verify
pwsh Tools\scripts\verify-skills.ps1   # GREEN
git add Tools/user/skills/writing-plans/
git commit -m "cs005: writing-plans retargeted and repaired - the plan header names the minion routing (D10), the plan-document standard points at portable-docs (D3), the false brainstorming worktree attribution removed (D10), the stage map named (D8), reverse line added, version 1.2.0"
```

---

### Task 5: Single-line reverse notes (D8) — seven skills

**Files (modify each SKILL.md, insert the note as the last paragraph of the opening section):**

- `Tools\user\skills\test-driven-development\SKILL.md` → `**Framework role:** stage-4 discipline in the \`portable-sdlc\` methodology — the test-first law for every behavior change.`
- `Tools\user\skills\verification-before-completion\SKILL.md` → `**Framework role:** stage-4 discipline in the \`portable-sdlc\` methodology — evidence before assertions, throughout execution.`
- `Tools\user\skills\receiving-code-review\SKILL.md` → `**Framework role:** stage-4 review in the \`portable-sdlc\` methodology — receives review feedback with technical rigor, not performative agreement.`
- `Tools\user\skills\systematic-debugging\SKILL.md` → `**Framework role:** stage-4 discipline in the \`portable-sdlc\` methodology — the root-cause loop inside execution.`
- `~\.agents\skills\grill-me\SKILL.md` (**home edit — user-personal, no canonical; no redeploy**) → `**Framework role:** stage-2 iteration in the \`portable-sdlc\` methodology — drives a CS's open questions to decisions, one at a time.`
- `.agents\skills\jira-cli-adapter\SKILL.md` (**repo-local**) → `**Framework role:** serving skill to the board skills in the \`portable-sdlc\` methodology — the Jira CLI mechanics.`
- `.agents\skills\jira-kanban-manager\SKILL.md` (**repo-local**) → `**Framework role:** stage-1 and stage-6 serving skill in the \`portable-sdlc\` methodology — board intake, task lifecycle, and the close disposition.`

**Steps:** read each skill's opening → insert the exact line → (canonicals) redeploy contents-form + hash-verify.

**Commit:**

```
git add -A
git commit -m "cs005: reverse stage-association notes added to the single-edit mapped skills (D8) - TDD, verification-before-completion, receiving-code-review, systematic-debugging, grill-me (home), jira-cli-adapter and jira-kanban-manager (repo-local)"
```

---

### Task 6: `brainstorming` — reverse line + two repairs

**Files:** `Tools\user\skills\brainstorming\SKILL.md` (audit refs: L179-199 documentation/handoff, L230 multi-agent handoff)

1. **Reverse line (exact):** `**Framework role:** stage-2 facilitator in the \`portable-sdlc\` methodology — designs start here; the CS they become is the stage's artifact.`
2. **CS-gate handoff (D10)** — replace the `Ready to set up for implementation?` block's three bullets with: `- Write the design into a change spec (\`cs###-<branch>.md\`, structure in \`portable-docs\`) and drive it to **Final** (grill-me resolves open questions) - Spawn the implementation plan (\`writing-plans\`, stage 3) once the CS is Final - Execution is hosted by a spawned minion (stage 4)`
3. **Multi-agent ordering (D10)** — replace the L230 sentence with: `If the user opts into a formal review for a high-stakes or cross-repo design, \`multi-agent-brainstorming\` reviews the design this skill produced — an optional wrap on user opt-in, not a mandatory stage.`

Redeploy, gate, commit: `cs005: brainstorming conformed to the methodology (D8+D10) - reverse line, the CS-Final-gate handoff, the multi-agent ordering as optional review wrap`.

---

### Task 7: `multi-agent-brainstorming` — reverse line + ordering alignment

**Files:** `Tools\user\skills\multi-agent-brainstorming\SKILL.md` (audit ref: L154-161 Phase 1)

1. **Reverse line (exact):** `**Framework role:** optional stage-2 formal review in the \`portable-sdlc\` methodology — user opt-in for high-stakes or cross-repo designs; reviews a design produced by \`brainstorming\`.`
2. **Ordering alignment (D10)** — Phase 1's wording changes to state the consuming relationship: the primary designer's brainstorming run *produces* the design this skill then reviews; where Phase 1 currently instructs running brainstorming inside the phase, reword to `The design under review comes from a brainstorming run (stage 2); Phase 1 confirms understanding and locks the decision log before the panel reviews.` No new process (D9).

Redeploy, gate, commit: `cs005: multi-agent-brainstorming aligned - reverse line, the ordering stated as review-of-a-brainstorming-design (D10)`.

---

### Task 8: `subagent-driven-development` — dispatch-model currency + templates

**Files:** `Tools\user\skills\subagent-driven-development\SKILL.md` (audit refs: L3 frontmatter, L32, L36, L244 retired-option mentions), `implementer-prompt.md` (L33-35), `spec-reviewer-prompt.md` (L13-15) — all in the same folder.

1. **Frontmatter (D10)** — `description: Use when executing implementation plans with independent tasks in the current session` → `Use when executing implementation plans with independent tasks — dispatch-per-task with two-stage review, inside the executing minion's session (the other stage-4 shape is executing-plans, batched with checkpoints).`
2. **The three retired-option mentions (D10)** — the decision graph's `"no - parallel session"` branch, the `**vs. Executing Plans (parallel session):**` heading, and the L244 `Use for parallel session instead of same-session execution` line are rewritten around the actual choice: both shapes run **inside the minion's session**; SDD = dispatch-per-task with two-stage review, EP = batched with checkpoints; the choice is per-plan fit, not per-session location.
3. **Reverse line (exact):** `**Framework role:** stage-4 dispatch shape in the \`portable-sdlc\` methodology — dispatch-per-task with two-stage review, inside the minion's session.`
4. **implementer-prompt.md (D10)** — `2. Write tests (following TDD if task says to)` → `2. Write tests first (test-driven-development governs every behavior change)`. Do not change anything else in the template.
5. **spec-reviewer-prompt.md (D10)** — the `[FULL TEXT of task requirements]` input becomes `[FULL TEXT of the task requirements AND the parent CS's requirements and design section]` — spec review is CS-scoped per the methodology's two-stage definition.

Redeploy all four files, gate, commit: `cs005: subagent-driven-development made minion-current (D10) - the retired parallel-session framing removed, frontmatter and the two dispatch shapes aligned, reverse line; templates conformed (TDD unconditional, spec review CS-scoped)`.

---

### Task 9: `executing-plans` — frontmatter fix

**Files:** `Tools\user\skills\executing-plans\SKILL.md` (audit ref: L3)

1. **Frontmatter (D10)** — `Use when you have a written implementation plan to execute in a separate session with review checkpoints` → `Use when a written implementation plan is executed in batched cycles with review checkpoints — inside the executing minion's session (the other stage-4 shape is subagent-driven-development, dispatch-per-task).` Body unchanged (model-agnostic already).
2. **Reverse line (exact):** `**Framework role:** stage-4 dispatch shape in the \`portable-sdlc\` methodology — batched execution with checkpoints, inside the minion's session.`

Redeploy, gate, commit: `cs005: executing-plans frontmatter made minion-current, reverse line added (D10+D8)`.

---

### Task 10: `requesting-code-review` — hosting context

**Files:** `Tools\user\skills\requesting-code-review\SKILL.md` (audit refs: L12, L36, L88-90), `code-reviewer.md`

1. **Hosting context (D10)** — at the dispatch step (`Spawn the code-reviewer subagent (Task tool)`), add one sentence: `Dispatch is in-session and receipt-sized (the reviewer returns findings, not work) — valid under the minion model, which reserves in-session dispatch for exactly this class.` Do not change the dispatch mechanics.
2. **Phantom EP integration (D10)** — the `**Executing Plans:**` block (L88-90) claims review-after-each-batch that executing-plans doesn't teach; either delete the block or reword to `When executing-plans runs the plan, schedule the code review at the batch checkpoints the plan defines.` (Recommendation: reword — it states a real practice without inventing EP content.)
3. **Reverse line (exact):** `**Framework role:** stage-4 review in the \`portable-sdlc\` methodology — requests the code-quality leg of the two-stage review.`

Redeploy both files, gate, commit: `cs005: requesting-code-review hosting context and EP integration conformed, reverse line added (D10+D8)`.

---

### Task 11: `finishing-a-development-branch` — stale reference

**Files:** `Tools\user\skills\finishing-a-development-branch\SKILL.md` (audit ref: L199)

1. **Step-reference fix (D10)** — `**subagent-driven-development** (Step 7)` → `**subagent-driven-development** (after all tasks complete)`; verify the `executing-plans (Step 5)` half is accurate before editing (it is, per the audit).
2. **Reverse line (exact):** `**Framework role:** stage-5 owner in the \`portable-sdlc\` methodology — verification and the merge decision.`

Redeploy, gate, commit: `cs005: finishing-a-development-branch stale step reference fixed, reverse line added (D10+D8)`.

---

### Task 12: `using-git-worktrees` — false attribution removed

**Files:** `Tools\user\skills\using-git-worktrees\SKILL.md` (audit ref: L204-206)

1. **Attribution removed (D10)** — the `**Called by:** - **brainstorming** (Phase 4) - REQUIRED when design is approved...` block becomes: `**Called by:** any execution that needs isolation — optional mechanics, invoked only when isolation is actually needed; never a required step.` No new owner, no process (D9).
2. **Reverse line (exact):** `**Framework role:** optional stage-4 isolation mechanics in the \`portable-sdlc\` methodology — invoked only when isolation is actually needed.`

Redeploy, gate, commit: `cs005: using-git-worktrees false attribution removed, optional posture stated, reverse line added (D10+D8)`.

---

### Task 13: `jira-updates` — map mention

**Files:** `Tools\user\skills\jira-updates\SKILL.md` (audit ref: L338)

1. **Map mention (D8)** — `the SDLC external path governs the channel choice and records it` → `the SDLC external path in \`portable-sdlc\` (see its stage cross-reference map) governs the channel choice and records it`.
2. **Reverse line (exact):** `**Framework role:** stage-1 serving skill in the \`portable-sdlc\` methodology — Discovery Idea issuance and the external CR's Jira channel.`

Redeploy, gate, commit: `cs005: jira-updates map mention and reverse line (D8)`.

---

### Task 14: Batch-2/3 gate

Run `pwsh Tools\scripts\verify-skills.ps1` — GREEN, exit 0 across all canonicals (28 folders + the home-only pair). Fix in-commit if RED. No commit unless fixes were needed.

---

### Task 15: Repo-doc sweep — README

**Files:** `README.md` (lines ~15, ~18, ~44, and the ideas list)

- The skills-list line: `portable-docs` and `portable-sdlc` replace the old names.
- The `basic-docs standard` mention → `portable-docs standard`.
- The user-level-deployments line: the pair replaces `virtual-agent-sdlc`.
- The ideas line: `I-007 in progress in cs005` (updated again at close).

Commit: `cs005: README swept to the portable pair`.

---

### Task 16: Repo-doc sweep — design doc

**Files:** `Docs\virtual-agent-design.md`

- Section heading `### The six-stage SDLC methodology (virtual-agent-sdlc)` → `(portable-sdlc)`.
- The D9 decision row: the methodology home is now the portable pair (canonical paths, deployed home); the interim-doc retirement sentence stays historical.
- The D13 row's user-personal examples: `basic-docs` leaves the class — `grill-me` remains its only member.

Commit: `cs005: design doc swept - the portable pair is the methodology home, D13 examples updated`.

---

### Task 17: Repo-doc sweep — integration doc

**Files:** `Docs\ashleycode-integration.md`

- Part 5's basic-family bullet rewritten for the new state: the basic-family is dissolved — `portable-docs`/`portable-sdlc` are framework canonicals; `grill-me` remains user-personal; **also correct the stale sentence** claiming basic-docs "carries 11 dangling references" (the retarget fix landed 2026-11-16, same day).
- Part 6 item 2: the affinity bullet's `virtual-sdlc` name → `portable-sdlc`.
- Part 6 item 5: the rename backlog resolved — `virtual-agent-sdlc` → `portable-sdlc` under I-007/cs005 (not `virtual-sdlc`); mark the item resolved with the date.

Commit: `cs005: integration doc swept - the basic-family dissolved, the rename backlog resolved by cs005`.

---

### Task 18: Repo-doc sweep — ideas doc and generic-developer

**Files:** `Docs\virtual-agent-ideas.md`, `Tools\user\agents\generic-developer.md`

- Ideas doc: the header process pointer → `portable-docs` and `portable-sdlc`; the process note's stage-2 reference → `portable-sdlc`.
- generic-developer line 46: `Load the SDLC methodology skill (`virtual-agent-sdlc` today)` → `Load the SDLC methodology skill (`portable-sdlc`)`; line 56's `docs/history/` → `Docs\history\`.
- Redeploy generic-developer to `~\.agents\agents\` hash-verified.

Commit: `cs005: ideas doc and generic-developer swept to the portable pair`.

---

### Task 19: Reference-sweep verification

```
rg -i "basic-docs|virtual-agent-sdlc" --glob "!Docs/history/**" --glob "!logs/**" --glob "!inbox/**" --glob "!Docs/profile-change-log.md" -l
```

Expected: only `Docs\cs005-portable-docs-and-sdlc.md` (the CS itself, which legitimately names the old skills) and `Tools\scripts\` only if the gate's own text names them (inspect; leave gate internals as found). Any other live hit is fixed in-commit.

Commit: only if fixes were needed.

---

### Task 20: Retire the old skills

**Step 1: Archive basic-docs (D5)**

```powershell
New-Item -ItemType Directory -Force -Path "C:\Users\mpennell\source\projects\ashleycode-resource-archive\retired-user-skills\basic-docs" | Out-Null
Copy-Item -Path "$HOME\.agents\skills\basic-docs\*" -Destination "C:\Users\mpennell\source\projects\ashleycode-resource-archive\retired-user-skills\basic-docs\" -Force
```

(The archive is outside this repo — not committed here; note the archive write in the commit message.)

**Step 2: Delete**

```powershell
Remove-Item -Recurse -Force "$HOME\.agents\skills\basic-docs", "$HOME\.agents\skills\virtual-agent-sdlc"
Remove-Item -Recurse -Force "Tools\user\skills\virtual-agent-sdlc"
git add -A
```

**Step 3: Verify counts**

- Home skill folders: 29 → 29 (portable-docs + portable-sdlc in; basic-docs + virtual-agent-sdlc out).
- Canonical folders: 27 → 28 (virtual-agent-sdlc out, the pair in).

**Commit:** `cs005: old skills retired - basic-docs archived to the resource archive (unversioned home), virtual-agent-sdlc deleted (git history retains it), the portable pair is the sole methodology of record`.

---

### Task 21: Final validation

- [ ] `pwsh Tools\scripts\verify-skills.ps1` — GREEN, exit 0.
- [ ] Task 19's sweep re-run — clean.
- [ ] Home = 29 skill folders; canonicals = 28 (directory enumeration).
- [ ] All canonical↔home deployments hash-verified (the pair, writing-plans, and every skill touched in Tasks 5-13).
- [ ] `git status` clean; `git log --oneline` shows one commit per task boundary.
- [ ] Check off the CS's Implementation checkboxes in place (keep the CS in sync — stage-4 rule).

**Not in this plan (stage 6 / user):** the Docs (at merge) folds, I-007 → Done, and the archive of this CS + plan to `Docs\history\` happen at close; the re-skill-load (quit and restart opencode; confirm `portable-docs`/`portable-sdlc` advertised, `basic-docs`/`virtual-agent-sdlc` absent, count 34) is the CS's manual procedure, recorded as the close receipt.
