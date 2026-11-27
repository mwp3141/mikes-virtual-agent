# cs015 Implementation Plan — The portable-pair bundle

> **For the executing session:** this plan is executed by a spawned minion
> (cs003 D12): the minion loads the plan and routes internally per its SDLC
> table — `subagent-driven-development` (dispatch-per-task with two-stage
> review) or `executing-plans` (batched with checkpoints) — inside its own
> session.

**Goal:** Land I-021's portable-pair bundle — the five-value status
vocabulary, the bucket-as-scratch-pad promotion boundary, minting at
assignment with CS-side Sources sections, the acceptance-to-proceed gate
between Final and plan, the three rides-alongs, and the live ideas doc's
normalization — in the canonical skills, their deployed copies, the
repo-local admin skill, and this repo's ideas doc.

**Architecture:** Text-only change to two canonical skills
(`Tools\user\skills\portable-sdlc\SKILL.md`,
`Tools\user\skills\portable-docs\SKILL.md`), one repo-local skill
(`.agents\skills\virtual-administrator\SKILL.md`), and the live ideas doc
(`Docs\virtual-agent-ideas.md`). No code, no scripts, no runtime behavior.
Canonical edits deploy byte-copy to `~\.agents\skills\` and pass the
`Tools\scripts\verify-skills.ps1` gate. Branch: `portable-pair-bundle`.

**Tech Stack:** Markdown documents; PowerShell 7 for verification; git.

**Design authority:** `Docs\cs015-portable-pair-bundle.md` (Final — accepted
to proceed 2026-11-25). Its design sections (D1–D8) are the spec; this plan
carries the exact edits.

**Out of scope (do not touch):** the `portable-docs` plan-section
Location-and-lifecycle line ("archived beside it in `docs\history\`" — the
L406 defect rides its own open bucket line); the `.state\` scratchpad; the
rules layer (`~\.agents\rules\`); the roadmap/themes question; the
open-bucket lines dated 2026-11-24 other than as noted in Task 6.

**Worktree precondition (read first):** the worktree carries the master's
uncommitted admin collateral (`Docs\attention-list.md`,
`Docs\kanban-summary.md`, `brain\*`, `inbox\internal\*`,
`logs\activity-log.md`, and the ideas doc's 2026-11-24/25 bucket lines).
This plan stages **only** the files its tasks name. The ideas doc is shared:
its commit in Task 1 legitimately carries the master's pending bucket lines
(notch it in the commit message); no other admin file is ever staged.

---

### Task 1: Branch and the design commit

**Files:**
- Commit as-is: `Docs\cs015-portable-pair-bundle.md` (exists — Final, accepted to proceed)
- Commit as-is: `Docs\cs015-portable-pair-bundle-plan.md` (this file)
- Commit as-is: `Docs\virtual-agent-ideas.md` (carries I-021's In-progress pointer, added at CS creation, plus the master's pending bucket lines)

**Step 1: Create the branch**

```powershell
git checkout -b portable-pair-bundle
```
Expected: `Switched to a new branch 'portable-pair-bundle'`. The dirty
worktree rides along unchanged.

**Step 2: Verify the pointer is present**

```powershell
Select-String -Path Docs\virtual-agent-ideas.md -Pattern 'In progress.*cs015'
```
Expected: one match — `> **In progress:** [cs015](cs015-portable-pair-bundle.md)` under the I-021 heading. If absent, add that line between the I-021 heading and its `**Open** —` body line.

**Step 3: Commit**

```powershell
git add Docs/cs015-portable-pair-bundle.md Docs/cs015-portable-pair-bundle-plan.md Docs/virtual-agent-ideas.md
git commit -m "cs015: the CS final and accepted-to-proceed (2026-11-25), the plan, and I-021's In-progress pointer (the ideas doc's master-pending bucket lines ride)"
```

---

### Task 2: `portable-sdlc` canonical edits

**Files:**
- Modify: `Tools\user\skills\portable-sdlc\SKILL.md`

All edits are in the canonical copy. Find each quoted current text; replace
with the quoted new text. Do not reformat anything else.

**Step 1: Stage 1 — the promotion boundary and the two-sided capture rule**

Find (stage 1, § Bucket items and the sweep, first bullet):

```markdown
- **Capture is one line.** An idea the user expresses in a session lands in
  the current open bucket of the owning repo's ideas doc — date, change,
  target. The capturing agent adds no rationale, classification, or
  discussion; the activity log carries the context.
```

Replace with:

```markdown
- **The bucket is the scratch pad.** The agent may capture freely INTO the
  open bucket — scratch-grade by design; mix, match, and removal is the
  bucket's nature. Everything past the bucket — the ideas doc proper, the
  attention list, board writes — is promotion, and promotion is the user's
  word. When capture-vs-talk is unclear, ask ONE question — never guess
  toward artifact-promotion.
- **Capture is two-sided.** What the user directs (a change, a fix, a
  command) lands as one line in the current open bucket of the owning
  repo's ideas doc — date, change, target. What the user says in passing
  (a musing, an observation, a verdict) produces nothing without an
  explicit handoff word. The capturing agent adds no rationale,
  classification, or discussion; the activity log carries the context.
```

**Step 2: Stage 1 — minting at assignment (candidates)**

Find (stage 1, § Capturing and refining, first bullet):

```markdown
- Give each idea the next stable ID: one higher than the highest ID anywhere
  in the doc, including **Done** and **Dropped**. IDs are never reused.
```

Replace with:

```markdown
- **Ideas are unnumbered candidates until assignment.** A new idea enters
  the `## Candidates` section of the ideas doc: named, unnumbered,
  scratch-grade (format in `portable-docs`). `I-###` numbers are minted
  only when the user assigns ideas to a CS — the assignment act mints each
  number (one higher than the highest ID anywhere in the doc, including
  **Done** and **Dropped**; IDs are never reused) as its receipt, and the
  idea graduates to `## I-###`. Grandfathered: I-001…I-020 in repos that
  used the old regime keep their numbers and their history.
```

**Step 3: Stage 1 — the sweep dispositions map to the five values**

Find (stage 1, § Status changes):

```markdown
- **CS started:** add the **In progress** marker.
- **CS merged:** move the idea to **Done**.
- **Abandoned:** move it to **Dropped**, saying what supersedes it.
```

Replace with:

```markdown
- **CS started:** add the **In progress** marker.
- **CS merged:** move the idea to **Done**.
- **Extension applied:** mark the idea **Implemented** (extension-class,
  no CS).
- **Abandoned:** move it to **Dropped**, saying what supersedes it.
```

And append to that same list, after the "A Done item turns out incomplete"
bullet:

```markdown
- The marker shapes and section placement are `portable-docs`' (five
  values — Open / In progress / Done / Implemented / Dropped); the
  transitions are these.
```

**Step 4: Stage 2 — the hot-fix lane**

Find (stage 2, § Formal or extension, the Formal bullet's end):

```markdown
  mid-flight. Examples: a second brain (changes capture and retrieval across
  every session variant), the profile-agnostic endgame (a management-model
  change), an autonomous task-pull flow (changes standing admin-pass
  behavior).
```

Insert immediately after it:

```markdown
- **User-directed hot fix** — behavior-changing, user-commanded, and
  self-validating the same day. The three conditions are conjunctive and
  complete: anything failing one goes back through the test above. The
  change executes ad hoc in the session on the user's word (the
  2026-11-24 acceptance-hold hot fix is the exhibit).
```

**Step 5: Stage 2 — CS creation gains initiation-order, minting, and Sources**

Find:

```markdown
- **Number:** the next number after the highest in `Docs\` (retired CSs
  survive only in git history; their numbers are spent - cs006 D11).
```

Replace with:

```markdown
- **Number:** the next number after the highest in `Docs\` (retired CSs
  survive only in git history; their numbers are spent - cs006 D11).
  Strictly sequential by initiation order: a CS's number is spent when the
  CS is initiated, not when it merges.
```

Find:

```markdown
- Pull in the addressed ideas with their refinement notes, and add the
  **In progress** pointer to each idea. A secondary CS starts from the
  primary CS instead, and has no local idea to pull in or mark.
```

Replace with:

```markdown
- Pull in the addressed candidates — **the assignment act mints each
  candidate's `I-###`** (one higher than the highest ID anywhere in the
  doc) as its receipt, graduates it from `## Candidates` to `## I-###` —
  with their refinement notes, and add the **In progress** pointer to each
  idea. A secondary CS starts from the primary CS instead, and has no
  local idea to pull in or mark.
- Add the **Sources:** section listing the CS's `I-###` and/or `EAT-####`
  entries — two intake streams (the ideas doc and Jira tasks), one CS
  sequence; the linkage is N:1 and 0:1, declared on the CS side.
```

**Step 6: Stage 2 — the grill-skip hardening**

Find (stage 2, § Iterating to final, second bullet):

```markdown
- Use grill-me sessions to drive open questions to decisions. A CS is
  **final** when it has no open questions that affect design or
  implementation. Change its status to Final before coding starts.
```

Replace with:

```markdown
- Use grill-me sessions to drive open questions to decisions. A CS is
  **final** when it has no open questions that affect design or
  implementation. Change its status to Final before coding starts.
- **The grill's last checkpoint is the Acceptance section.** A CS with no
  Acceptance section after the grill is a question to answer, not an
  omission to accept: confirm the section exists, or record why it is
  omitted (who verifies, what receipt), before calling the CS final.
```

**Step 7: Stage 3 — the acceptance gate**

Find (the stage table, row 3):

```markdown
| 3 | Plan | `writing-plans` — spawns the plan once the CS is Final, referenced from the CS; written for minion execution | `Docs\cs###-<branch>-plan.md`, beside the CS |
```

Replace with:

```markdown
| 3 | Plan | `writing-plans` — spawns the plan once the CS is Final and the user has accepted to proceed (the gate below), referenced from the CS; written for minion execution | `Docs\cs###-<branch>-plan.md`, beside the CS |
```

Find (the line after the table):

```markdown
Stages 3 and 5 carry their substance by delegation: stage 3's is the
```

Insert immediately BEFORE that paragraph:

```markdown
**The acceptance-to-proceed gate (between Final and plan).** At Final the
minion pauses: the CS is ready, and the user's **acceptance to proceed**
must be given in the session before any plan is generated. If the user
disengages, the stage-5 hold machinery applies by analogy — "awaiting your
acceptance to proceed" surfaces on the attention list until the word
arrives. The record is light: a dated accepted-to-proceed line in the CS's
status callout (`> **Status:** Final — accepted to proceed <date>`); no new
status value. The design statement: **no spend begins (plan) or ends
(close) without the user's word** — the stage-5/6 hold and this gate are
one pattern at two positions.

```

**Step 8: Verify and commit**

```powershell
Select-String -Path Tools\user\skills\portable-sdlc\SKILL.md -Pattern 'scratch pad|Sources:|accepted to proceed|User-directed hot fix|candidates until assignment'
```
Expected: matches for all five patterns. Then:

```powershell
git add Tools/user/skills/portable-sdlc/SKILL.md
git commit -m "cs015: portable-sdlc - the promotion boundary, minting at assignment, the hot-fix lane, the grill-skip hardening, and the acceptance gate"
```

---

### Task 3: `portable-docs` canonical edits

**Files:**
- Modify: `Tools\user\skills\portable-docs\SKILL.md`

**Step 1: Ideas-doc layout — the Candidates section**

Find (§ [project]-ideas.md, Layout bullet):

```markdown
- **Layout:** a **Buckets** section when the project runs the bucket
  mechanism (below), then a flat list of open ideas (no priority or phase
  hierarchy; ordering is expressed with **Depends on:** lines), then a
  **Done** section, then a **Dropped** section.
```

Replace with:

```markdown
- **Layout:** a **Buckets** section when the project runs the bucket
  mechanism (below), then a flat list of open ideas (no priority or phase
  hierarchy; ordering is expressed with **Depends on:** lines), then a
  **Candidates** section when the project runs minting-at-assignment
  (process in portable-sdlc) — named, unnumbered, scratch-grade entries
  awaiting the user's assignment; repos grandfathered under the old regime
  keep their numbered, CS-less ideas in the open list beside it (the two
  populations are shown side by side, not merged), then a **Done**
  section, then a **Dropped** section.
```

**Step 2: Ideas-doc state markers — the five values**

Find (§ [project]-ideas.md, State markers block):

```markdown
- **State markers:**
  - **In progress:** `> **In progress:** [csNNN](csNNN-branch.md)` under the
    heading.
  - **Done:** the entry moves to the Done section with
    `✅ Implemented in csNNN`.
  - **Dropped:** the entry moves to the Dropped section with a one-line
    reason.
```

Replace with:

```markdown
- **State markers (five values):**
  - **Open:** the entry's first body line reads `**Open** — <capture or
    promotion note>`.
  - **In progress:** `> **In progress:** [csNNN](csNNN-branch.md)` under the
    heading.
  - **Done (through a CS):** the entry moves to the Done section with
    `**✅ Done <date>** (csNNN, <one-line disposition>)`.
  - **Implemented (extension, no CS):** the entry moves to the Done section
    with `**✅ Implemented <date>** — extension-class, no CS (<one-line
    disposition>)`.
  - **Dropped:** the entry moves to the Dropped section with a one-line
    reason.
  - **Section placement:** open ideas above; the Done and Dropped sections
    below. The `✅ Implemented in csNNN` shape is retired (it conflated
    Done with Implemented).
```

**Step 3: CS structure — the Sources section**

Find (§ cs###-<branch>.md, Standard structure, the Addresses bullet):

```markdown
  - **Addresses:** links to the ideas this CS implements, by ID, and to any
    coordinated CSs in other repos. A secondary CS instead references the
    original idea and the primary CS, using the cross-project reference
    format.
```

Insert immediately after it:

```markdown
  - **Sources:** the CS's intake entries — its `I-###` ideas and/or
    `EAT-####` Jira tasks (two intake streams, one CS sequence). The
    linkage is N:1 and 0:1, declared here on the CS side.
```

**Step 4: Plan section — the spawn condition**

Find (§ cs###-<branch>-plan.md, first bullet):

```markdown
- **The plan**: the execution record for one CS — how, exactly: bite-sized
  tasks with exact file paths, complete content for new code and config,
  exact commands with expected outcomes, and a commit at each boundary.
  Spawned by the `writing-plans` skill once the CS is **Final**; one CS, one
  plan.
```

Replace with:

```markdown
- **The plan**: the execution record for one CS — how, exactly: bite-sized
  tasks with exact file paths, complete content for new code and config,
  exact commands with expected outcomes, and a commit at each boundary.
  Spawned by the `writing-plans` skill once the CS is **Final** and the
  user has **accepted to proceed** (the gate in portable-sdlc stage 3); one
  CS, one plan.
```

Do NOT touch the Location-and-lifecycle bullet below it (the L406 defect is
out of scope).

**Step 5: Acceptance section — the grill-skip note**

Find (§ cs###-<branch>.md, Standard structure, the Acceptance bullet):

```markdown
  - **Acceptance:** when acceptance is user-side (the portable-sdlc
    acceptance hold), who tests, what test, and the receipt that closes
    stage 6; omit when the minion's own verification closes the work.
```

Replace with:

```markdown
  - **Acceptance:** when acceptance is user-side (the portable-sdlc
    acceptance hold), who tests, what test, and the receipt that closes
    stage 6; omit only when the minion's own verification closes the work
    — and a CS with no Acceptance section after the grill is a question to
    answer, not an omission to accept (portable-sdlc stage 2).
```

**Step 6: Verify and commit**

```powershell
Select-String -Path Tools\user\skills\portable-docs\SKILL.md -Pattern 'Candidates|five values|Sources:|accepted to proceed|question to answer'
```
Expected: matches for all five patterns; and NO change to the
`docs\history\` line:

```powershell
Select-String -Path Tools\user\skills\portable-docs\SKILL.md -Pattern 'docs\\history\\'
```
Expected: exactly the pre-existing allowlisted mention (line 20 comment
area) — the plan-section Location-and-lifecycle line unchanged.

```powershell
git add Tools/user/skills/portable-docs/SKILL.md
git commit -m "cs015: portable-docs - the five-value markers, the Candidates section, the CS Sources entry, the gated plan spawn, and the grill-skip note"
```

---

### Task 4: Redeploy and gate

**Files:** none modified in-repo (deployment target is the home profile).

**Step 1: Byte-copy both canonical skills to the home**

```powershell
Copy-Item Tools\user\skills\portable-sdlc\SKILL.md "$env:USERPROFILE\.agents\skills\portable-sdlc\SKILL.md" -Force
Copy-Item Tools\user\skills\portable-docs\SKILL.md "$env:USERPROFILE\.agents\skills\portable-docs\SKILL.md" -Force
```

**Step 2: Run the gate**

```powershell
pwsh Tools\scripts\verify-skills.ps1
```
Expected: no `MISSING` / `MISMATCH` / `DANGLING` lines, exit 0 ("gate
GREEN"). If anything fails, fix the canonical side and redeploy — never
edit the home copy directly.

**Step 3: Record** — no commit (no repo change); the outcome rides Task 7's
validation record.

---

### Task 5: `virtual-administrator` mirror

**Files:**
- Modify: `.agents\skills\virtual-administrator\SKILL.md` (repo-local — runs from the repo; no deploy step)

**Step 1: §5 — the attention list gains the acceptance surfaces**

Find (§5, What belongs on it, first bullet's end):

```markdown
- **What belongs on it:** only items awaiting the user's action or decision - In Review
  issues awaiting their Done assignment, dispositions they owe (neglected or parked items),
  change requests and reviews awaiting their read, work outputs delivered to them
  (corrections, author questions, approvals), and dated follow-ups whose named actor is
  the user. The agent's own cadence chores (progress comments, neglect re-triggers) stay
  off it; those live in the board summary.
```

Replace with:

```markdown
- **What belongs on it:** only items awaiting the user's action or decision - In Review
  issues awaiting their Done assignment, dispositions they owe (neglected or parked items),
  change requests and reviews awaiting their read, work outputs delivered to them
  (corrections, author questions, approvals), a CS awaiting the user's
  acceptance to proceed (the Final→plan gate, portable-sdlc stage 3) or the
  user's acceptance of delivered work (the stage-5 hold), and dated follow-ups whose named actor is
  the user. The agent's own cadence chores (progress comments, neglect re-triggers) stay
  off it; those live in the board summary.
```

**Step 2: New §6 — the close-execution duty**

Append at the end of the file (after §5's last line, "- Every refresh is logged in the activity log (§3)."):

```markdown

## 6. Execute the CS close on the acceptance receipt

Stage 6 of `portable-sdlc` assigns the close's execution to the master's
admin pass: when a CS's acceptance receipt arrives — given in-session or
reported later and ingested through this pass (§2) — this pass executes the
CS's close procedure: fold the design into the current-state docs, mark the
addressed ideas Done, delete the CS and plan, and write the traceability
line (§3). The close is decision-driven admin work, not implementation.

The attention list (§5) carries both acceptance surfaces: a CS sitting at
**Final — awaiting your acceptance to proceed** (the stage-3 gate) and a
branch sitting at **delivered — awaiting user acceptance** (the stage-5
hold) surface until the user's word arrives.
```

**Step 3: Verify and commit**

```powershell
Select-String -Path .agents\skills\virtual-administrator\SKILL.md -Pattern 'acceptance to proceed|Execute the CS close'
```
Expected: matches for both patterns.

```powershell
git add .agents/skills/virtual-administrator/SKILL.md
git commit -m "cs015: virtual-administrator - the close-execution duty on the receipt and the acceptance surfaces on the attention list"
```

---

### Task 6: The ideas doc normalization

**Files:**
- Modify: `Docs\virtual-agent-ideas.md`

**Step 1: Move the five Done-marked entries below `## Done`**

Relocate — text unchanged unless noted — five entries from above the
`## Done` heading (line ~611) to the TOP of the Done section, in this
order (newest first): I-020, I-009, I-005, I-007, I-008.

- **I-020** (`## I-020 — Artifact-path session linkage: ...`): DELETE its
  stale pointer line
  `> **In progress:** [cs014](cs014-artifact-session-linkage.md)` (the
  cs014 file is deleted at close; the Done text's plain `cs014` reference
  remains). Its body already carries the Done marker in the standard shape
  (`**✅ Done 2026-11-24** (cs014, ...)`) — keep verbatim.
- **I-009**: body already in the Implemented shape
  (`**✅ Implemented 2026-11-20** — ad hoc (user direction; extension-class, no
  CS): ...`) — keep verbatim.
- **I-005, I-007, I-008**: bodies already in the Done shape
  (`**✅ Done <date>.** Executed and closed in csNNN ...`) — keep verbatim.

Expected after the move: the open list holds exactly I-021, I-019, I-011
(in that order, newest first), then `## Candidates`, then `## Done` opening
with I-020, I-009, I-005, I-007, I-008, then the existing Done entries
(I-017 … I-010) in their current order.

**Step 2: Insert the Candidates section**

Between the last open idea (I-011's end) and `## Done`, insert:

```markdown
## Candidates

*(Empty — candidates land here named and unnumbered, scratch-grade; a
candidate graduates to `## I-###` when the user assigns it to a CS.
Grandfathered numbered ideas without a CS (I-019, I-011) stay in the open
list above under the old regime — the two populations are side by side by
design, cs015.)*
```

**Step 3: Remove the absorbed bucket line**

Delete the entire open-bucket line beginning:

```markdown
- 2026-11-25 — the **talk/command boundary** design thread (the user's autonomy-guidelines question, dispositioned "rely on I-009"): the diagnosis - I-009's catch-everything rule converts talk into commitments
```

(I-021 absorbs it; its substance is D2 in the CS and stage 1's amended
text.) The 2026-11-24 staleness and milestone-verdict lines STAY.

**Step 4: Verify and commit**

```powershell
Select-String -Path Docs\virtual-agent-ideas.md -Pattern '^## ' 
```
Expected section order: `## Buckets` → `## I-021 …` → `## I-19 …` →
`## I-011 …` → `## Candidates` → `## Done` → `## Dropped`.

```powershell
Select-String -Path Docs\virtual-agent-ideas.md -Pattern 'In progress'
```
Expected: exactly ONE match (I-021's cs015 pointer).

```powershell
git add Docs/virtual-agent-ideas.md
git commit -m "cs015: the ideas doc normalized - I-020/I-009/I-005/I-007/I-008 below Done in the standard shapes, the Candidates section, the absorbed bucket line removed"
```

---

### Task 7: Full validation and the delivered record

**Files:**
- Modify: `Docs\cs015-portable-pair-bundle.md` (checkbox sync only)

**Step 1: The gate**

```powershell
pwsh Tools\scripts\verify-skills.ps1
```
Expected: GREEN (no MISSING/MISMATCH/DANGLING, exit 0).

**Step 2: Deployed hashes match canonical**

```powershell
foreach ($s in 'portable-sdlc','portable-docs') { $c=(Get-FileHash "Tools\user\skills\$s\SKILL.md" -Algorithm SHA256).Hash; $d=(Get-FileHash "$env:USERPROFILE\.agents\skills\$s\SKILL.md" -Algorithm SHA256).Hash; "$s match=$($c -eq $d)" }
```
Expected: both `match=True`.

**Step 3: Ideas doc structure** — re-run Task 6 Step 4's checks; all pass.

**Step 4: CS checkbox sync** — check off every Implementation and
Validation checkbox in `Docs\cs015-portable-pair-bundle.md` that this plan
actually completed (the Docs (at merge) items stay unchecked — they are
stage-6 work).

**Step 5: Commit and declare the hold**

```powershell
git add Docs/cs015-portable-pair-bundle.md
git commit -m "cs015: implementation complete - gate GREEN, deployed hashes verified, the ideas doc normalized; delivered - awaiting user acceptance"
```

The CS's Acceptance section governs what happens next: stage 5 ends at
**delivered — awaiting user acceptance** (feature-branch posture — the
branch stays open, no merge). The receipt is the user's read of the
reorganized ideas doc in the editor. Stage 6 does not execute until the
receipt lands — and on the receipt, the close is the **master's admin
pass's** duty (the CS's D6; `virtual-administrator` §6), not this minion's.

---

## Execution handoff

The executing minion loads this plan, routes per its SDLC table
(`executing-plans` batched with checkpoints fits this seven-task,
docs-only shape), and works on the `portable-pair-bundle` branch. Design
questions route back to the CS; anything the CS does not answer goes back
to the user — no guesses.
