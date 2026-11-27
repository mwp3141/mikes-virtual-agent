# cs016 Implementation Plan — the 2026-11-26 sweep bundle

> **For the executing session:** this plan is executed **in-session by the
> cs016 minion itself** — the user's launch order ("on acceptance, generate
> the implementation plan and implement it") is the explicit routing, the
> cs015 "please execute now" precedent applied forward; no spawned executor.
> Route internally per `executing-plans` (batched with checkpoints); the
> commit boundaries below govern committing (portable-sdlc stage 4's
> exception). **Never push.**

**Goal:** land the eight items of the 2026-11-26 sweep bundle (I-022) as
amendments to the framework's skills and current-state docs, plus the
`Docs\history\` archive and its materializer.

**Architecture:** text amendments across the portable pair, two repo-local
skills, the analyst persona, and the repo's current-state docs; one new
PowerShell tool (`materialize-history.ps1`) and one new archive folder
(`Docs\history\`). No application code, no vault writes (D4 and D7 land
outside the vault).

**Tech Stack:** Markdown skills/docs; PowerShell 7; git (the materializer's
recovery source); `Tools\scripts\verify-skills.ps1` (the gate).

---

### Task 1: The initiation commit — CS, plan, pointer

**Files:**
- Commit: `Docs/cs016-sweep-bundle-2.md` (the CS, Final + accepted-to-proceed)
- Commit: `Docs/cs016-sweep-bundle-2-plan.md` (this plan)
- Already edited: `Docs/virtual-agent-ideas.md` (the `> **In progress:** [cs016]` pointer under I-022)

**Step 1: Stage and commit exactly these three paths** (the worktree carries
uncommitted admin collateral — attention-list, kanban-summary, design doc,
portable-docs canonical, activity log, inbox files; none of it is ours to
commit — stage by explicit path only):

```powershell
git add "Docs/cs016-sweep-bundle-2.md" "Docs/cs016-sweep-bundle-2-plan.md" "Docs/virtual-agent-ideas.md"
git diff --cached --stat
git commit -m "cs016: the CS (Final, accepted to proceed), the plan, and the I-022 In-progress pointer"
```

Expected: one commit on `sweep-bundle-2`; the ideas doc contributes ONLY the
pointer hunk. **Before committing, inspect `git diff --cached -- 
Docs/virtual-agent-ideas.md`**: if it shows hunks beyond the single
`+> **In progress:**` insertion (admin collateral), unstage that path,
commit the CS + plan alone, and report — never commit admin collateral.

### Task 2: `portable-docs` — the D1 format spec + the D5 Location lines

**Files:**
- Modify: `Tools/user/skills/portable-docs/SKILL.md` (canonical; the worktree
  already carries the discharged plan-line fix as an uncommitted change —
  edit around it; both changes commit together, the discharged fix riding
  this CS's commit as received)

**Step 1: The bucket format spec (L332-339).** Before:

```
- **Buckets** (when the project runs the bucket mechanism; process in
  portable-sdlc): a section after the doc's header callouts holding the
  standing buckets and the current **open bucket** — the capture target for
  small in-session changes. A bucket is a heading and a list of one-line
  items, one per line: `- <date>: <change> — <target>`. Buckets are working
  state, not idea records: no IDs, no rationale, no state markers; applied
  items simply leave the list. A `Last swept:` line under the section's
  intro records the most recent sweep.
```

After:

```
- **Buckets** (when the project runs the bucket mechanism; process in
  portable-sdlc): a section after the doc's header callouts holding the
  standing buckets and the current **open bucket** — the capture target for
  small in-session changes. A bucket is a heading and a list of one-line
  items, one per line: `- <date> — **Title**: <change> — <target>` — the
  title is the bold lead immediately after the date and does not exceed
  five words (cs016). Buckets are working state, not idea records: no IDs,
  no rationale, no state markers; applied items simply leave the list. A
  `Last swept:` line under the section's intro records the most recent
  sweep.
```

**Step 2: The layout table (L127-129).** Before (three rows):

```
| `cs###-<branch>.md` | `docs/`, then deleted at close | `docs/`, then deleted at close |
| `cr###x-<branch>.md` | `docs/`, then deleted at close | `docs/`, then deleted at close |
| `cs###-<branch>-plan.md` | `docs/`, then deleted at close | `docs/`, then deleted at close |
```

After:

```
| `cs###-<branch>.md` | `docs/`, then moved to `docs/history/` at close | `docs/`, then moved to `docs/history/` at close |
| `cr###x-<branch>.md` | `docs/`, then moved to `docs/history/` at close | `docs/`, then moved to `docs/history/` at close |
| `cs###-<branch>-plan.md` | `docs/`, then moved to `docs/history/` at close | `docs/`, then moved to `docs/history/` at close |
```

**Step 3: The CS Location line (L357-360).** Before:

```
- **Location:** the top-level `docs/` while the CS is in progress. After it
  closes, delete it — git history retains the text, and the close records a
  traceability line in the activity log (portable-sdlc stage 6; cs006 D11).
  There is one sequence per project, even in large projects.
```

After:

```
- **Location:** the top-level `docs/` while the CS is in progress. After it
  closes, move it to `docs/history/` (the archive's index README updated —
  cs016 D5 amends the cs006 D11 delete-at-close disposition) — git history
  retains every version, and the close records a traceability line in the
  activity log (portable-sdlc stage 6). There is one sequence per project,
  even in large projects.
```

**Step 4: The Plan paragraph tail (L363-366).** Before:

```
   ways. It lives beside the CS in `docs/` while active and is deleted beside
   the CS at close — the CS, CR, and plan share the same
   folder locations at every status: active in `docs/`, deleted at close.
```

After:

```
   ways. It lives beside the CS in `docs/` while active and is moved to
   `docs/history/` beside the CS at close — the CS, CR, and plan share the
   same folder locations at every status: active in `docs/`, archived in
   `docs/history/` at close.
```

**Step 5: The Purpose line (L367-370).** Before:

```
- **Purpose:** describe everything a coding agent needs to carry out the
  change. Closed CSs — their text in git history — are the project's
  permanent record of what changed and why. How a CS is created, iterated,
  finalized, merged, and disposed of is in portable-sdlc.
```

After:

```
- **Purpose:** describe everything a coding agent needs to carry out the
  change. Closed CSs — archived in `docs/history/` and in git history — are
  the project's permanent record of what changed and why. How a CS is
  created, iterated, finalized, merged, and disposed of is in
  portable-sdlc.
```

**Step 6: The plan-doc Location (L427-429).** Before:

```
- **Location and lifecycle:** shared with the CS and CR at every status —
  active in `docs\` beside its CS, deleted beside the CS at close (git
  history retains the text). Referenced from the CS both ways.
```

After:

```
- **Location and lifecycle:** shared with the CS and CR at every status —
  active in `docs\` beside its CS, moved to `docs\history\` beside the CS
  at close (git history retains every version). Referenced from the CS both
  ways.
```

**Step 7: The CR Location (L454-456).** Before:

```
- **Location:** the top-level `docs/` while open. Once resolved, delete it
  like a closed CS — git history retains the text and the traceability line
  records the disposition.
```

After:

```
- **Location:** the top-level `docs/` while open. Once resolved, move it to
  `docs/history/` like a closed CS — git history retains every version and
  the traceability line records the disposition.
```

**Step 8: Commit**

```powershell
git add "Tools/user/skills/portable-docs/SKILL.md"
git commit -m "cs016: portable-docs - the bucket-line format spec (D1) and the move-and-index location lines (D5)"
```

### Task 3: `portable-sdlc` — the D2 capture rules + the D1 phrase sync + the D5 close procedure

**Files:**
- Modify: `Tools/user/skills/portable-sdlc/SKILL.md`

**Step 1: The capture bullets (L169-180).** Before:

```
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

After (ask-first replaces the two-sided capture; the ONE-question capture
move dissolves; the promotion boundary keeps its own bullet):

```
- **The bucket is the scratch pad.** The open bucket is scratch-grade by
  design; mix, match, and removal is its nature. Everything past the bucket
  — the ideas doc proper, the attention list, board writes — is promotion,
  and promotion is the user's word.
- **Capture is user-initiated (the idea-authority rule, cs016).** The agent
  adds an idea only when the user explicitly asks — no agent-side judgment
  about whether an utterance was an idea request; coding requests,
  discussion, and exploration are not captured. When the user asks for an
  idea, it lands as one line in the current open bucket of the owning
  repo's ideas doc — date, bold title, change, target (format in
  portable-docs) — and that is the default destination. A user-asked
  numbered idea (I-###) or CS-ready idea bypasses the bucket and generally
  correlates to high priority. The capturing agent adds no rationale,
  classification, or discussion; the activity log carries the context.
```

**Step 2: The six-stage table row 6 (L54).** Before:

```
| 6 | Close | gated on the acceptance receipt (Stage 5) — the CS merge — fold decisions into current-state docs, mark the idea Done, delete the CS and plan (git history retains the text; cs006 D11) and record the traceability line in the activity log | the traceability line |
```

After:

```
| 6 | Close | gated on the acceptance receipt (Stage 5) — the CS merge — fold decisions into current-state docs, mark the idea Done, move the CS and plan to `Docs\history\` with the archive index updated (cs016 D5; git history retains every version) and record the traceability line in the activity log | the traceability line |
```

**Step 3: The stage-6 close procedure step 5 (L403-408).** Before:

```
5. Delete the CS and plan from the working tree - git history retains the
   text (cs006 D11; the no-preservation-copies posture). Write the
   **traceability line** in the activity log: source (CS/plan id and
   branch), timing (merge/close date), disposition ("removed; text in git
   history"). The ideas doc's Done callout keeps naming the CS and merge
   date as the durable human-readable pointer.
```

After:

```
5. Move the CS and plan to `Docs\history\` and regenerate the archive's
   index README (`Tools\scripts\materialize-history.ps1 -IndexOnly`; cs016
   D5 amends the cs006 D11 delete-at-close posture - the archive is the
   browsing surface, not a backup; git history retains every version).
   Write the **traceability line** in the activity log: source (CS/plan id
   and branch), timing (merge/close date), disposition ("moved to
   Docs\history\; text also in git history"). The ideas doc's Done callout
   keeps naming the CS and merge date as the durable human-readable pointer.
```

**Step 4: The resolved-CR disposal (L552-553).** Before:

```
   6. **Dispose of the resolved CR** like a merged CS: delete it and record
      the traceability line (its text survives in git history).
```

After:

```
   6. **Dispose of the resolved CR** like a closed CS: move it to
      `Docs\history\` and record the traceability line (its text survives
      in the archive and in git history).
```

**Step 5: Commit**

```powershell
git add "Tools/user/skills/portable-sdlc/SKILL.md"
git commit -m "cs016: portable-sdlc - the idea-authority capture rules (D2), the D1 phrase sync, and the move-and-index close (D5)"
```

### Task 4: `second-brain` — the D7 curation clause and the four-element doctrine

**Files:**
- Modify: `.agents/skills/second-brain/SKILL.md` (repo-local; no deploy)

**Step 1: The new subsection, immediately after the "### Ad-hoc ingestion
(cs013)" section (after L456, before "### Index regeneration" at L458):**

```
### Curation (cs016)

- **The four-element doctrine.** A workspace's record set stays minimal —
  exactly the four elements an initial repo-analysis run yields: the
  workspace note, the repo note, the session records, and the analysis
  report. Growth past the four elements needs the user's word.
- **The same-question collision check.** When a run's set lands for a
  question already answered in the vault (match on `question:`), the
  converting session surfaces the collision to the user **before
  converting**: keep both, supersede (prune the prior set — the note and
  its transport posts), or skip. The choice is the user's word; the
  mechanism never deletes. The D20 note "no supersession machinery" stands
  — the machinery stays absent; this policy governs the recurrence.
```

**Step 2: Commit**

```powershell
git add ".agents/skills/second-brain/SKILL.md"
git commit -m "cs016: second-brain - the curation clause and the four-element doctrine (D7)"
```

### Task 5: `repo-analysis` — the D7 re-run note

**Files:**
- Modify: `Tools/user/skills/repo-analysis/SKILL.md` (canonical + home deploy)

**Step 1: The re-run doctrine's last bullet (L133-134).** Before:

```
- No supersession machinery: the first same-question re-run is the trigger
  to design supersession as its own idea.
```

After:

```
- **The curation policy (cs016):** the trigger fired — same-question
  re-runs recurred and the hand-prune (2026-11-23) is doctrine. When a
  run's set lands for a question already answered, the collision surfaces
  to the user before converting: keep both, supersede (prune the prior
  set), or skip — `skill://second-brain`'s "Curation" section carries the
  clause and the four-element doctrine. There is still no supersession
  machinery; the policy governs.
```

**Step 2: Commit** (deploys ride Task 10's pass)

```powershell
git add "Tools/user/skills/repo-analysis/SKILL.md"
git commit -m "cs016: repo-analysis - the re-run doctrine carries the curation policy (D7)"
```

### Task 6: The analyst persona — the D3 editorial-layer line

**Files:**
- Modify: `Tools/user/agents/generic-analyst.md` (canonical + home deploy)

**Step 1: Insert after step 4 of "The artifact at close" (after L66, before
the "Binding is independent..." paragraph at L68):**

```
**The audience posture (cs016):** the analysis report is the shared output;
the artifact set is the internal evidence layer, handed over on challenge —
internal ≠ lesser: the preserved class is the evidence-grade tier, and its
referential detail compounds across the progressive-report series as the
citation bank.
```

**Step 2: Commit** (deploys ride Task 10's pass)

```powershell
git add "Tools/user/agents/generic-analyst.md"
git commit -m "cs016: the analyst persona carries the editorial-layer posture (D3)"
```

### Task 7: The guide — D2 buckets text, D3 §6 sentence, D5 surfaces

**Files:**
- Modify: `Docs/virtual-agent-guide.md`

**Step 1: §4 "Buckets and sweeps" (L201-211).** Before:

```
Small framework changes shouldn't cost a CS each. Direct a small change and
it lands as one line in the **open bucket** — the bucket is the **scratch
pad**: the agent captures freely into it, and everything past it (the ideas
doc proper, the attention list, board writes) is promotion, and promotion is
your word; when capture-vs-talk is unclear the agent asks one question rather
than guessing toward promotion. What you say in passing produces nothing
without an explicit handoff word. At each sweep (weekly default)
you and the agent read the bucket together: items are sorted to standing
buckets ("framework skills & profile", "this repo"), promoted to ideas or
CSs, dropped, or applied in one batched pass. Urgent or broken work skips
the bucket and is handled ad hoc on your word.
```

After:

```
Small framework changes shouldn't cost a CS each. **Ask, and it lands:** say
you want an idea captured and it becomes one line in the **open bucket** —
the agent adds nothing on its own reading of the conversation (coding
requests, discussion, and exploration are not captured); the bucket is the
**scratch pad** (mix, match, remove), and everything past it (the ideas doc
proper, the attention list, board writes) is promotion, and promotion is
your word. A numbered (I-###) or CS-ready idea you ask for generally means
high priority. At each sweep (weekly default) you and the agent read the
bucket together: items are sorted to standing buckets ("framework skills &
profile", "this repo"), promoted to ideas or CSs, dropped, or applied in one
batched pass. Urgent or broken work skips the bucket and is handled ad hoc
on your word.
```

**Step 2: §4 the change-files table (L180-182).** Before:

```
| `cs###-<branch>.md` | The design + implementation plan for one iteration | `Docs\` while active; deleted at close |
| `cs###-<branch>-plan.md` | The execution record for one CS | Same |
| `cr###x-<branch>.md` | A standalone request to a team/repo you don't own (e.g. GTM) | Same — the issued CR is the record of what was asked |
```

After:

```
| `cs###-<branch>.md` | The design + implementation plan for one iteration | `Docs\` while active; moved to `Docs\history\` at close (the archive README indexes it) |
| `cs###-<branch>-plan.md` | The execution record for one CS | Same |
| `cr###x-<branch>.md` | A standalone request to a team/repo you don't own (e.g. GTM) | Same — the issued CR is the record of what was asked |
```

**Step 3: §6 "Analysis reports" bullet (after L264, the sentence ending
"...the `question:` property groups the series.") — append one sentence to
the bullet:**

```
The report is the shared output; the artifact set shipped alongside it is
the internal evidence layer, handed over on challenge — internal ≠ lesser:
the preserved class is the evidence-grade tier, and its referential detail
compounds across the progressive-report series as the citation bank (cs016).
```

**Step 4: §7 "Where everything lives" — insert a row after the
`Docs\virtual-agent-ideas.md` row (L316):**

```
| `Docs\history\` | The closed-change archive: CSs, plans, and CRs move here at close; `README.md` indexes them; `Tools\scripts\materialize-history.ps1` materializes older history from git on demand. |
```

**Step 5: Commit**

```powershell
git add "Docs/virtual-agent-guide.md"
git commit -m "cs016: the guide - ask-first buckets (D2), the editorial-layer sentence (D3), the history archive surfaces (D5)"
```

### Task 8: The design doc — the D26 row, the D4 sentence, the D15 note, the Docs bullet

**Files:**
- Modify: `Docs/virtual-agent-design.md` (this file also carries uncommitted
  admin-collateral changes — stage by explicit path at commit time and
  inspect the staged diff; only cs016's hunks may commit)

**Step 1: The D26 row — insert immediately after the D25 row (L143), before
"## Implementation structure" (L145):**

```
| D26 — The 2026-11-26 sweep bundle (cs016) | D1 the bucket-line format — `- <date> — **Title (≤5 words)**: <change> — <target>`, the full spec in `portable-docs`, `portable-sdlc`'s phrase synced, the cap author discipline; D2 the idea-authority rule — capture is user-initiated only (ask-first), the asked default the open bucket, a user-asked numbered/CS-ready idea bypasses the bucket and correlates to high priority, ask-first replaces the two-sided capture and dissolves the ONE-question capture move (the formal-or-extension test's clause survives), full text in `portable-sdlc` stage 1 + the ideas-doc bucket header + the guide §4; D3 the editorial-layer rule — the report is the shared output, the artifact set the internal evidence layer handed over on challenge, internal ≠ lesser, the preserved class the evidence-grade tier compounding as the citation bank — in the analyst persona (after ship-the-set) + the guide §6; D4 the milestone verdict — one sentence in this doc's brain line: the record classes and link configurations proven end-to-end live 2026-11-24 (the attachments test), the phase ahead knowledge-capture; D5 the document history — the close amends from delete-at-close (cs006 D11) to **move-and-index**: the CS and plan move to `Docs\history\` with the index README regenerated, `Tools\scripts\materialize-history.ps1` materializes the past from git on demand (idempotent); D6 the I-019 disposition — I-019 stays standing awaiting its spawn word, recorded not designed; D7 the vault-curation posture — a standing curation policy: the same-question collision surfaces to the user before converting (keep both / supersede / skip), the four-element per-workspace set (workspace, repo, session record, analysis report) written doctrine in the store contract, no converter change (D20's no-supersession-machinery note stands — the policy governs); D8 informal-item linking — discharged by cs013's routing + D23/D24's link configuration, verified by direct reads, disposition recorded. | The second bucket sweep's eight items, grilled to Final 2026-11-26 with all nine open questions resolved in-window; the acceptance-to-proceed gate passed in-window the same day. **[Amends D15's history clause and the D11 posture: delete-at-close becomes move-and-index; D20's re-run note gains the curation policy.]** |
```

**Step 2: The D15 bracketed note — append to the end of D15's row (L129,
after its existing bracketed taxonomy note):**

```
**[The history clause is amended by D26 (cs016): the close disposition is now move-and-index — `Docs\history\` reinstated as the browsing archive.]**
```

**Step 3: The D4 sentence — append to the `brain\` bullet in "Implementation
structure" (after L195, ending "...(`Tools\scripts\test-convert-to-brain.ps1`)."):**

```
The record classes and link configurations are proven end-to-end live
(2026-11-24, the attachments test) — structure-building is done and the
phase ahead is knowledge-capture (the user's milestone verdict, cs016 D4).
```

**Step 4: The `Docs\` bullet (L196-199).** Before:

```
- `Docs\` — product documents: this design doc, the ideas doc, active CSs,
  the derived `kanban-summary.md`, and the profile-changes ledger; merged
  CSs are deleted at close — git history retains the text and the close
  records the traceability line in the activity log (cs006 D11).
```

After:

```
- `Docs\` — product documents: this design doc, the ideas doc, active CSs,
  the derived `kanban-summary.md`, and the profile-changes ledger; closed
  CSs and plans move to `Docs\history\` at close (the archive README
  indexes them; `materialize-history.ps1` materializes older history from
  git on demand — cs016 D5) and the close records the traceability line in
  the activity log; git history retains every version.
```

**Step 5: Commit** (inspect the staged diff first — admin collateral rides
this file)

```powershell
git diff -- "Docs/virtual-agent-design.md"
git add "Docs/virtual-agent-design.md"
git diff --cached -- "Docs/virtual-agent-design.md"
git commit -m "cs016: the design doc - decision row D26, the milestone sentence (D4), the D15 amendment note, the Docs bullet (D5)"
```

If the staged diff carries hunks beyond cs016's four (admin collateral),
unstage, apply the edits to a clean copy path, and report — never commit
admin collateral. *(Practical route: `git stash push -- "Docs/virtual-agent-design.md"` before editing, edit, commit, `git stash pop` — the collateral returns uncommitted.)*

### Task 9: The ideas doc — the bucket header reconciliation

**Files:**
- Modify: `Docs/virtual-agent-ideas.md` (also carries the In-progress pointer
  committed in Task 1 — new edits only)

**Step 1: The Buckets intro (L3-11).** Before:

```
One-line capture for small framework changes (I-009, implemented 2026-11-20):
everything the user expresses in a live session lands in the **open bucket**
below — the agent catches, never triages. At each sweep (default weekly) the
open bucket is read with the user: items are sorted to their buckets,
promoted (the formal-or-extension test), dropped, or applied in one batched
pass — one branch, one commit series, one gate run. Urgent or broken work
bypasses the bucket and is handled ad hoc. The startup dashboard reports the
open bucket's item count and oldest item's age, flagging the sweep overdue
past 7 days (the weekly default).
```

After:

```
One-line capture for small framework changes (I-009, implemented 2026-11-20;
the idea-authority rule, cs016): **ideas enter the open bucket only when you
explicitly ask** — the agent adds nothing on its own reading of the
conversation; when you ask, the open bucket is the default destination, and
a numbered (I-###) or CS-ready idea you ask for generally means high
priority. At each sweep (default weekly) the open bucket is read with the
user: items are sorted to their buckets, promoted (the formal-or-extension
test), dropped, or applied in one batched pass — one branch, one commit
series, one gate run. Urgent or broken work bypasses the bucket and is
handled ad hoc. The startup dashboard reports the open bucket's item count
and oldest item's age, flagging the sweep overdue past 7 days (the weekly
default). Bucket lines carry a bold title (five words or fewer) after the
date — the format in `portable-docs`.
```

**Step 2: Verify the existing open-bucket lines match the D1 format** (they
should — the bold-lead format is already live). Expected: every line under
`### Open bucket`-adjacent buckets matches `- <date> — **Title**: ... —
<target>`; the open bucket itself is empty post-sweep, so the standing
verification is the I-022 block's lines (all bold-led).

**Step 3: Commit**

```powershell
git add "Docs/virtual-agent-ideas.md"
git diff --cached -- "Docs/virtual-agent-ideas.md"
git commit -m "cs016: the ideas doc - the bucket header reconciled to the idea-authority rule (D2), the D1 format line"
```

### Task 10: The history archive — `Docs\history\`, its README, and the materializer

**Files:**
- Create: `Docs/history/README.md`
- Create: `Tools/scripts/materialize-history.ps1`

**Step 1: Create `Docs\history\README.md`:**

```markdown
# Docs\history\ — the closed-change archive

Change specs, plans, and change requests move here at close (cs016 D5 — the
move-and-index disposition amending cs006 D11's delete-at-close). This index
regenerates wholesale via `Tools\scripts\materialize-history.ps1` (full mode
also materializes older history from git on demand).

| File | Title | Departed |
|---|---|---|

*(empty — rows accrue at each close and on materialization)*
```

**Step 2: Create `Tools\scripts\materialize-history.ps1`** (complete
content):

```powershell
#Requires -Version 7
<#
.SYNOPSIS
  Materializes the closed-change archive (cs016 D5).
.DESCRIPTION
  Recovers retired change files (Docs/cs*.md, Docs/cr*x*.md — CSs, plans,
  CRs) from git history into Docs\history\ and regenerates the archive's
  index README from the folder's contents. Idempotent: the same repo state
  yields the same archive bytes and the same README.

  -IndexOnly skips recovery (the close-time mode: the closing session moves
  the files, then runs this to regenerate the index).
.PARAMETER IndexOnly
  Regenerate the index README only; skip git-history recovery.
#>
[CmdletBinding()]
param(
    [switch]$IndexOnly,
    [string]$RepoRoot = (git rev-parse --show-toplevel)
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$historyDir = Join-Path $RepoRoot 'Docs/history'
New-Item -ItemType Directory -Force -Path $historyDir | Out-Null
$pathSpecs = @('Docs/cs*.md', 'Docs/cr*x*.md')

if (-not $IndexOnly) {
    $delCommits = & git -C $RepoRoot log --all --diff-filter=D --format=%H -- @pathSpecs
    foreach ($commit in $delCommits) {
        $deleted = & git -C $RepoRoot show --diff-filter=D --name-only --format= $commit -- @pathSpecs |
            Where-Object { $_ -match '\S' }
        foreach ($deletedPath in $deleted) {
            $outPath = Join-Path $historyDir (Split-Path $deletedPath -Leaf)
            $spec = "$commit~1:$deletedPath"
            # Byte-faithful recovery: redirect at the cmd level - PowerShell's
            # pipeline re-encodes native output, cmd's > does not.
            $null = cmd /c "git -C ""$RepoRoot"" show ""$spec"" > ""$outPath"""
            if ($LASTEXITCODE -ne 0) { throw "recovery failed: $spec" }
        }
    }
}

# The index README: regenerated wholesale from the folder's contents.
$readme = Join-Path $historyDir 'README.md'
$files = Get-ChildItem -LiteralPath $historyDir -File -Filter '*.md' |
    Where-Object Name -ne 'README.md' |
    Sort-Object Name
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('# Docs\history\ - the closed-change archive')
$lines.Add('')
$lines.Add('Change specs, plans, and change requests move here at close (cs016 D5 -')
$lines.Add('the move-and-index disposition amending cs006 D11''s delete-at-close).')
$lines.Add('This index regenerates wholesale via')
$lines.Add('`Tools\scripts\materialize-history.ps1` (full mode also materializes')
$lines.Add('older history from git on demand).')
$lines.Add('')
$lines.Add('| File | Title | Departed |')
$lines.Add('|---|---|---|')
foreach ($f in $files) {
    $title = (Select-String -LiteralPath $f.FullName -Pattern '^# ' |
        Select-Object -First 1).Line -replace '^#\s*', ''
    # The departure date: the last commit that touched the file's Docs\ path
    # (the close-time move or the historical deletion). Fallback: LastWriteTime.
    $departed = & git -C $RepoRoot log --all --format=%ad --date=short -1 -- "Docs/$($f.Name)"
    if (-not $departed) { $departed = $f.LastWriteTime.ToString('yyyy-MM-dd') }
    $lines.Add("| [$($f.Name)]($($f.Name)) | $title | $departed |")
}
if ($files.Count -eq 0) {
    $lines.Add('')
    $lines.Add('*(empty - rows accrue at each close and on materialization)*')
}
Set-Content -LiteralPath $readme -Value $lines -Encoding utf8NoBOM
Write-Host "archive: $($files.Count) file(s); index regenerated"
```

**Step 3: Verify — idempotency and byte-fidelity:**

```powershell
pwsh -NoProfile -File "Tools/scripts/materialize-history.ps1"
pwsh -NoProfile -File "Tools/scripts/materialize-history.ps1"   # second run
git status --short -- "Docs/history"
```

Expected: the two runs report identical counts; the second run leaves
`Docs/history/` unchanged (no diff after the first run's commit). Byte
check: recover one known-retired file (e.g. cs015's) and diff against its
git-history blob — `git show <close-commit>~1:Docs/cs015-<branch>.md`
compared to the archive copy must be byte-identical.

**Step 4: Commit**

```powershell
git add "Docs/history/README.md" "Tools/scripts/materialize-history.ps1"
git commit -m "cs016: the history archive and the materializer (D5)"
```

### Task 11: The deploy pass — hash-verified redeploys + the gate

**Files (deploy targets, byte-copies):**
- `Tools/user/skills/portable-docs/SKILL.md` → `~\.agents\skills\portable-docs\SKILL.md`
- `Tools/user/skills/portable-sdlc/SKILL.md` → `~\.agents\skills\portable-sdlc\SKILL.md`
- `Tools/user/skills/repo-analysis/SKILL.md` → `~\.agents\skills\repo-analysis\SKILL.md`
- `Tools/user/agents/generic-analyst.md` → `~\.agents\agents\generic-analyst.md`

**Step 1: The gate before deploys**

```powershell
pwsh -NoProfile -File "Tools/scripts/verify-skills.ps1"
```
Expected: GREEN.

**Step 2: Deploy the four touched canonicals (byte-copy, then verify)**

```powershell
Copy-Item "Tools/user/skills/portable-docs/SKILL.md" "$env:USERPROFILE\.agents\skills\portable-docs\SKILL.md" -Force
Copy-Item "Tools/user/skills/portable-sdlc/SKILL.md" "$env:USERPROFILE\.agents\skills\portable-sdlc\SKILL.md" -Force
Copy-Item "Tools/user/skills/repo-analysis/SKILL.md" "$env:USERPROFILE\.agents\skills\repo-analysis\SKILL.md" -Force
Copy-Item "Tools/user/agents/generic-analyst.md" "$env:USERPROFILE\.agents\agents\generic-analyst.md" -Force
pwsh -NoProfile -File "Tools/scripts/verify-skills.ps1"
```
Expected: GREEN (verify-skills carries the normalized canonical↔home hash
check — its GREEN is the SHA256 receipt). No repo commit (the home is
outside the repo; the gate output is the record).

### Task 12: Final validation + the CS checkboxes

**Step 1: Run every Validation checklist item in the CS** (L110-119):
verify-skills GREEN; deployed hashes match (the Task 11 gate); the ideas
doc's lines match D1; the three D2 surfaces consistent (read them back);
D26 present and consistent; D7 consistent across second-brain +
repo-analysis; D5 surfaces consistent; the materializer idempotent and
byte-faithful (Task 10's evidence).

**Step 2: Check off the CS's Implementation, Docs (at merge), Manual
procedures, and Validation checkboxes in place** (`- [ ]` → `- [x]`), and
add the plan reference line to the CS (below the Addresses section):

```
**Plan:** [cs016-sweep-bundle-2-plan.md](cs016-sweep-bundle-2-plan.md) (spawned at Final on the accepted-to-proceed 2026-11-26).
```

**Step 3: Commit**

```powershell
git add "Docs/cs016-sweep-bundle-2.md"
git commit -m "cs016: validation complete - the CS checkboxes checked, the plan referenced"
```

**Step 4: STOP — stage 5's hold.** Report delivered — awaiting user
acceptance. The branch stays open; no merge, no close. The close (the first
live run of D5's move-and-index: the CS and plan move to `Docs\history\`,
the index regenerates, I-022 marks Done, the traceability line, the merge)
executes on the user's receipt — in this window if it is still open, else
by the master's pass.

## Notes for the executing session

- **Admin collateral:** the worktree carries uncommitted changes the master
  left (attention-list, kanban-summary, design doc, portable-docs canonical,
  activity log, inbox files). Stage by explicit path only; inspect staged
  diffs before every commit; never commit collateral. The design doc and
  portable-docs canonical NEED the stash dance in Tasks 2/8 (their
  collateral hunks would otherwise ride).
- **No vault writes:** D4 and D7 land outside the vault; the "Vault"
  implementation bullet in the CS resolves to *nothing* — check it off with
  a "(nothing — D4/D7 land outside the vault)" note.
- **The CS's "No migration scripts expected" line:** the materializer is a
  standing tool, not a migration script — the line stands.
- **Line endings:** the repo's text files are CRLF; the edit tool preserves
  the file's existing convention — verify no mixed endings land (the
  verify-skills gate is line-ending-sensitive by design).

