# cs021 Worktrees and Owning Skills Implementation Plan

> **For the executing session:** this plan is executed by a spawned minion
> (cs003 D12). The minion loads the plan and routes internally per its SDLC table:
> `subagent-driven-development` (dispatch-per-task with two-stage review) or
> `executing-plans` (batched with checkpoints), inside its own session.
> For cs021 the authoring minion executes it with `executing-plans`.

**CS:** [cs021-worktrees-and-owning-skills.md](cs021-worktrees-and-owning-skills.md)

**Goal:** make per-CS git worktrees and the owning-skill rule standing framework behavior.
Change the sync script so the main checkout always follows `main` and reports stale
worktrees.

**Architecture:** One script change, test-first: `sync-workstation.ps1 -Direction In`
plus a new fixture harness. Then eight skill-text edits, each anchored on existing text.
Last, deploy the user-level skills and run the verification gate. Everything is
committed on `cs021-worktrees-and-owning-skills` in the worktree. Nothing is written to
the main checkout before the close.

**Tech Stack:** PowerShell 7 (`pwsh`), git worktrees, Markdown skills.

**Paths:** every path is relative to the worktree root
`C:\Users\mwp31\source\repos\mikes-virtual-agent\.worktrees\cs021-worktrees-and-owning-skills`.

---

### Task 1: Fixture harness for the sync script's In direction (fails first)

**Files:**
- Create: `Tools\scripts\test-sync-workstation.ps1`

The harness builds a bare remote and clones in the machine temp. Each clone carries a
stub `Tools\scripts\setup-workstation.ps1` that exits 0, so the real setup script, which
writes the user's profile, never runs. It runs `sync-workstation.ps1 -Direction In
-Session -RepoPath <clone>` and asserts on the outcomes.

**Step 1: Write the harness**

```powershell
# test-sync-workstation.ps1 - fixture harness for sync-workstation.ps1 -Direction In (cs021).
# Builds a bare remote and clones in the machine temp, each with a stub setup-workstation.ps1
# (the real one writes the user's profile), runs In -Session against them, asserts that the
# main checkout follows main (D5) and the stale-worktree report (D5, OQ3).
param([switch]$Keep)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:failures = [System.Collections.Generic.List[string]]::new()
function Assert-True([bool]$Condition, [string]$Name) {
    if ($Condition) { Write-Host "PASS  $Name" }
    else { Write-Host "FAIL  $Name"; $script:failures.Add($Name) }
}

$sync = Join-Path $PSScriptRoot "sync-workstation.ps1"
$scratch = Join-Path ([IO.Path]::GetTempPath()) "test-sync-workstation"
if (Test-Path -LiteralPath $scratch) { Remove-Item -LiteralPath $scratch -Recurse -Force }
New-Item -ItemType Directory -Force -Path $scratch | Out-Null

function Invoke-Git([string]$Dir, [Parameter(ValueFromRemainingArguments)]$Rest) {
    & git -C $Dir -c user.name=fixture -c user.email=fixture@example.invalid @Rest 2>&1 | Out-Null
    if ($LASTEXITCODE) { throw "git $Rest failed in $Dir" }
}
function Write-File([string]$Path, [string]$Text) {
    New-Item -ItemType Directory -Force -Path (Split-Path $Path) | Out-Null
    Set-Content -LiteralPath $Path -Value $Text -Encoding utf8
}
function Get-Branch([string]$Dir) { (& git -C $Dir branch --show-current) }
function Get-Head([string]$Dir, [string]$Ref = 'HEAD') { (& git -C $Dir rev-parse $Ref) }
# Run In -Session against a clone; return all output text (warnings included).
function Invoke-SyncIn([string]$Clone) {
    $out = & pwsh -NoProfile -File $sync -Direction In -Session -RepoPath $Clone *>&1
    [pscustomobject]@{ Exit = $LASTEXITCODE; Text = ($out | Out-String) }
}
# A bare remote, a seeding clone (pushes main, with the stub setup and .worktrees/ ignored),
# and a second clone (the "workstation") on main.
function New-Fixture([string]$Name) {
    $bare = Join-Path $scratch "$Name.git"
    $seed = Join-Path $scratch "$Name-seed"
    $ws = Join-Path $scratch "$Name-ws"
    & git init -q --bare -b main $bare 2>&1 | Out-Null
    & git clone -q $bare $seed 2>&1 | Out-Null
    Invoke-Git $seed symbolic-ref HEAD refs/heads/main
    Write-File "$seed\Tools\scripts\setup-workstation.ps1" "exit 0"
    Write-File "$seed\.gitignore" ".worktrees/"
    Invoke-Git $seed add -A
    Invoke-Git $seed commit -q -m init
    Invoke-Git $seed push -q -u origin main
    & git clone -q $bare $ws 2>&1 | Out-Null
    [pscustomobject]@{ Bare = $bare; Seed = $seed; Ws = $ws }
}
function Add-Commit([string]$Dir, [string]$File) {
    Write-File (Join-Path $Dir $File) $File
    Invoke-Git $Dir add -A
    Invoke-Git $Dir commit -q -m "add $File"
}

# --- 1. A newer remote CS branch: the main checkout stays on main and fast-forwards ---
$f = New-Fixture "follow"
Add-Commit $f.Seed "main-change.txt"
Invoke-Git $f.Seed push -q origin main
Invoke-Git $f.Seed switch -q -c cs900-newer
Add-Commit $f.Seed "cs-change.txt"
Invoke-Git $f.Seed push -q -u origin cs900-newer      # the most recently pushed branch
$r = Invoke-SyncIn $f.Ws
Assert-True ($r.Exit -eq 0) "follow: exit 0"
Assert-True ((Get-Branch $f.Ws) -eq 'main') "follow: stays on main despite a newer CS branch"
Assert-True ((Get-Head $f.Ws) -eq (Get-Head $f.Seed 'main')) "follow: main fast-forwarded to origin/main"
Assert-True ($r.Text -match 'Stale worktrees: none') "follow: stale report says none"

# --- 2. The main checkout found on another branch (clean): warn and switch to main ---
$f = New-Fixture "offmain"
Invoke-Git $f.Ws switch -q -c cs901-local
$r = Invoke-SyncIn $f.Ws
Assert-True ($r.Exit -eq 0) "offmain: exit 0"
Assert-True ($r.Text -match 'Main checkout was on cs901-local - switching to main') "offmain: warns"
Assert-True ((Get-Branch $f.Ws) -eq 'main') "offmain: ends on main"

# --- 3. Stale-worktree report: merged (--no-ff), active (fresh and with commits), gone upstream ---
$f = New-Fixture "stale"
$wt = Join-Path $f.Ws ".worktrees"
# merged: committed, merged --no-ff into main, pushed
Invoke-Git $f.Ws worktree add -q -b cs902-merged "$wt\cs902-merged" main
Add-Commit "$wt\cs902-merged" "merged.txt"
Invoke-Git $f.Ws merge -q --no-ff cs902-merged -m "Merge cs902-merged"
Invoke-Git $f.Ws push -q origin main
# active, fresh: no commits yet (its tip is on main's first-parent chain - not stale)
Invoke-Git $f.Ws worktree add -q -b cs903-fresh "$wt\cs903-fresh" main
# active, with commits, unmerged
Invoke-Git $f.Ws worktree add -q -b cs904-active "$wt\cs904-active" main
Add-Commit "$wt\cs904-active" "active.txt"
# gone: pushed with upstream, then the remote branch deleted (closed on another workstation)
Invoke-Git $f.Ws worktree add -q -b cs905-gone "$wt\cs905-gone" main
Add-Commit "$wt\cs905-gone" "gone.txt"
Invoke-Git "$wt\cs905-gone" push -q -u origin cs905-gone
Invoke-Git $f.Seed push -q origin --delete cs905-gone
$r = Invoke-SyncIn $f.Ws
Assert-True ($r.Exit -eq 0) "stale: exit 0"
Assert-True ($r.Text -match 'Stale worktree: .*cs902-merged \(cs902-merged, merged\)') "stale: merged listed"
Assert-True ($r.Text -match 'Stale worktree: .*cs905-gone \(cs905-gone, upstream gone\)') "stale: upstream gone listed"
Assert-True ($r.Text -notmatch 'Stale worktree: .*cs903-fresh') "stale: fresh worktree not listed"
Assert-True ($r.Text -notmatch 'Stale worktree: .*cs904-active') "stale: active worktree not listed"
Assert-True ((Test-Path "$wt\cs902-merged")) "stale: report only - nothing removed"

if (-not $Keep) { Remove-Item -LiteralPath $scratch -Recurse -Force }
if ($script:failures.Count) { Write-Host "$($script:failures.Count) FAILED"; exit 1 }
Write-Host "ALL PASS"; exit 0
```

**Step 2: Run it and confirm it fails**

Run: `pwsh -NoProfile -File Tools\scripts\test-sync-workstation.ps1`
Expected: FAIL on `follow: stays on main despite a newer CS branch`, on
`offmain: warns`, and on every `Stale worktree` and `stale report says none`
assertion. Exit 1.

### Task 2: sync-workstation.ps1 follows main and reports stale worktrees

**Files:**
- Modify: `Tools\scripts\sync-workstation.ps1` (header lines 2-3, In block lines 73-104)

**Step 1: Header comment.** Replace lines 2-3 with:

```powershell
#   -Direction In     fetch, keep the main checkout on main (switching back with a warning if
#                     found elsewhere - cs021 D5), fast-forward pull, report stale worktrees,
#                     then setup-workstation.ps1 to apply what was pulled. CS branches live
#                     in worktrees (.worktrees\<branch>) and travel through the remote.
```

**Step 2: Add the stale-worktree function.** Add it after `Get-Lock`, before the
`if (-not (Test-Path (Join-Path $RepoPath '.git')))` line:

```powershell
# Linked worktrees whose branch is merged into main (off main's first-parent chain - the
# --no-ff merge, cs021 D3), whose upstream is gone, or whose directory is missing. Report only;
# cleanup is the user's word (cs021 D5).
function Get-StaleWorktrees {
    $firstParent = @(& git -C $RepoPath rev-list --first-parent main)
    $entries = (& git -C $RepoPath worktree list --porcelain) -join "`n" -split "`n`n"
    foreach ($e in ($entries | Select-Object -Skip 1)) {          # the first entry is the main checkout
        $lines = $e -split "`n"
        $path = ($lines | Where-Object { $_ -like 'worktree *' }) -replace '^worktree ', ''
        $ref = ($lines | Where-Object { $_ -like 'branch *' }) -replace '^branch ', ''
        $name = $ref -replace '^refs/heads/', ''
        $reason = $null
        if ($lines -contains 'prunable' -or ($lines | Where-Object { $_ -like 'prunable *' })) { $reason = 'directory missing' }
        elseif ($ref) {
            $tip = & git -C $RepoPath rev-parse $ref
            $track = & git -C $RepoPath for-each-ref --format='%(upstream:track)' $ref
            & git -C $RepoPath merge-base --is-ancestor $tip main 2>$null
            if ($LASTEXITCODE -eq 0 -and $firstParent -notcontains $tip) { $reason = 'merged' }
            elseif ($track -eq '[gone]') { $reason = 'upstream gone' }
        }
        if ($reason) { [pscustomobject]@{ Path = $path; Branch = $name; Reason = $reason } }
    }
}
```

**Step 3: Replace the branch-following block.** Replace lines 75-81 (from
`$latest = ...` through the closing `}` of the `if ($latest ...)` block) with:

```powershell
        if ($branch -ne 'main') {
            Write-Warning "Main checkout was on $(if ($branch) { $branch } else { 'a detached HEAD' }) - switching to main"
            Invoke-Git switch main
        }
```

The `Invoke-Git pull --ff-only` line stays. A failed switch falls into the existing
`catch`: with `-Session` it warns and continues on the local copy, and in manual mode it
throws.

**Step 4: Print the report.** Add these lines after the post-pull lock block (after
line 96, before `# Apply what was pulled`):

```powershell
    $stale = @(Get-StaleWorktrees)
    if ($stale.Count) {
        $stale | ForEach-Object { Write-Warning "Stale worktree: $($_.Path) ($($_.Branch), $($_.Reason)) - remove only on the user's word" }
    }
    else { Write-Host 'Stale worktrees: none' }
```

**Step 5: Parse-check and run the harness**

Run: `pwsh -NoProfile -Command "$null = [System.Management.Automation.Language.Parser]::ParseFile('Tools\scripts\sync-workstation.ps1', [ref]$null, [ref]($e = $null)); $e"`
Expected: no output (no parse errors).

Run: `pwsh -NoProfile -File Tools\scripts\test-sync-workstation.ps1`
Expected: every line `PASS`, then `ALL PASS`, exit 0.

**Step 6: Commit**

```powershell
git add Tools/scripts/sync-workstation.ps1 Tools/scripts/test-sync-workstation.ps1
git commit -m "cs021: sync In keeps the main checkout on main, reports stale worktrees (D5) + harness"
```

### Task 3: portable-sdlc - the worktree method, the minion close, owning skills always

**Files:**
- Modify: `Tools\user\skills\portable-sdlc\SKILL.md`

**Step 1.** After the paragraph that ends `stage 5's is the
\`finishing-a-development-branch\` skill plus the acceptance hold below (2026-11-24).`,
insert:

```markdown
**Owning skills are always loaded (cs021 D6).** Every stage of a CS loads its
owning skill — `writing-plans`, `executing-plans` or
`subagent-driven-development`, `finishing-a-development-branch`,
`verification-before-completion` — even for a small CS. Slack lives in the
skills themselves (a short plan for small, fully known edits), never in a
skip. A CS minion's close-out names the skill loaded at each stage it ran
(the **Stages** line, `virtual-session-collector`).

**Each CS runs in its own worktree (cs021 D1, D4).** CS work runs on its own
branch in its own git worktree (`<repo>\.worktrees\<branch>`, git-ignored);
the repo's main checkout stays on `main`. The close merges the branch into
`main` with `--no-ff` from the main checkout, then removes the worktree and
deletes the branch locally and on the remote. The framework skills hold the
mechanics (`virtual-agent-bootstrap` §5 creates the worktree at spawn,
`virtual-minion-bootstrap` verifies it, `finishing-a-development-branch`
merges and cleans up).
```

**Step 2.** In the stage cross-reference map, row `4 — Execute`, replace
`` `using-git-worktrees` (optional isolation mechanics, invoked only when isolation is actually needed) ``
with `` `using-git-worktrees` (the per-CS worktree mechanics, cs021 D1) ``.

**Step 3.** In the map, row `5 — Finish`, replace `| 5 — Finish | \`finishing-a-development-branch\` | — |`
with `| 5 — Finish | \`finishing-a-development-branch\` (also runs the close's last step: the \`--no-ff\` merge and the worktree and branch cleanup, cs021 D3) | — |`.

**Step 4.** In `## Stage 6 — Close: the merge procedure`, replace the sentence
`When stage 5 ended
in the acceptance hold, the originating minion's window is typically gone —
the **master's admin pass executes this procedure on the receipt** (the
close is decision-driven admin work, not implementation).`
with:

```markdown
The close runs on the CS branch in its worktree, done by the CS minion —
or, when stage 5 ended in the acceptance hold and the originating window
is gone, by a **completion minion** the master launches into the same
worktree on the receipt (cs021 D3). The master ingests the close-out and
moves the board task; it commits its own pending writes before it gives
the go-ahead to close.
```

**Step 5.** After step 5 of the merge procedure (the paragraph ending `keeps naming the
CS and merge date as the durable human-readable pointer.`), insert:

```markdown
6. **Merge and clean up (cs021 D3)** — the last step, per
   `finishing-a-development-branch` Option 1's worktree form: from the main
   checkout, `git merge --no-ff <branch>` and push `main`; remove the
   worktree; delete the branch locally and on the remote. Report the merge
   commit in the close-out.
```

**Step 6.** Commit: `git commit -am "cs021: portable-sdlc worktree method, minion close, owning skills always (D1 D3 D4 D6)"`

### Task 4: writing-plans - the worktree is standing, not optional

**Files:**
- Modify: `Tools\user\skills\writing-plans\SKILL.md:20-21`

**Step 1.** Replace
`**Context:** work runs on the CS's branch; a worktree is optional mechanics
(\`using-git-worktrees\`), invoked only when isolation is actually needed.`
with
`**Context:** work runs on the CS's branch in its own worktree
(\`<repo>\.worktrees\<branch>\`, created by the master at spawn — cs021 D1, D2).`

**Step 2.** Commit: `git commit -am "cs021: writing-plans context - the CS worktree is standing (D4)"`

### Task 5: finishing-a-development-branch - the Option 1 worktree form

**Files:**
- Modify: `Tools\user\skills\finishing-a-development-branch\SKILL.md` (Option 1)

**Step 1.** After the Option 1 block's `Then: Cleanup worktree (Step 5)` line, insert:

```markdown
**Framework CS worktree form (cs021 D3, D6).** When the branch is a CS
branch in `<repo>\.worktrees\<branch>`, `git checkout <base-branch>` fails
(`main` is checked out in the main checkout). Merge from the main checkout
instead, at the CS close's last step (`portable-sdlc` stage 6), and only
after the master has committed its pending writes:

```powershell
$main = "<repo>"                                  # the main checkout, on main
git -C $main pull --ff-only
git -C $main merge --no-ff <branch> -m "Merge <branch>: <CS title>"
<test command, run in $main>
git -C $main push origin main
git -C $main worktree remove "$main\.worktrees\<branch>"
git -C $main branch -d <branch>
git -C $main push origin --delete <branch>
git -C $main log -1 --format='%h %s'              # the merge commit, for the close-out
```

Run these from a shell whose working directory is not the worktree being removed.
```

**Step 2.** Commit: `git commit -am "cs021: finishing-a-development-branch Option 1 worktree form (D3 D6)"`

### Task 6: virtual-minion-bootstrap - records rule and worktree check

**Files:**
- Modify: `Tools\user\skills\virtual-minion-bootstrap\SKILL.md` (§1, §4)

**Step 1 (§1).** After the bullet that starts `- Work done here is delivered back to the
invoking session through`, insert:

```markdown
- **Records live in the main checkout (cs021 D8).** The main checkout of
  `mikes-virtual-agent` is the home of every framework record. A minion in
  a worktree posts its close-out to
  `C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal\` by full
  path, reads its brief from the main checkout's `.state\` (the launch
  prompt gives the full path), and never writes `inbox\`, `logs\`,
  `.state\` or `brain\` inside its worktree.
```

**Step 2 (§4).** Replace the bullet
`- **Branch and worktree state:** report them in the launch report so work
  starts with eyes open.`
with:

```markdown
- **Branch and worktree state:** report them in the launch report so work
  starts with eyes open.
- **The CS worktree check (cs021 D2).** A launch prompt carrying the
  branch-pin clause (`Stay on branch <branch>. Never switch.`) is CS work:
  the repo root must be a linked worktree (`git rev-parse --git-dir` differs
  from `git rev-parse --git-common-dir`) and the current branch must equal
  the pinned branch. If either fails — the main checkout, or another branch —
  report it and stop before any work. A short admin minion (no branch pin)
  expects the main checkout on `main`.
```

**Step 3.** Commit: `git commit -am "cs021: minion bootstrap records rule and CS worktree check (D2 D8)"`

### Task 7: virtual-session-collector - Stages line, full path, repository slug

**Files:**
- Modify: `Tools\user\skills\virtual-session-collector\SKILL.md` (§2, §3)

**Step 1 (§2).** After the **Tracked work** bullet (it ends `an item pulled
  out of the bucket gets one as the \`I-###\` it becomes.`), insert:

```markdown
- **Stages** (cs021 D7) — a CS minion's close-out names the owning skill
  loaded at each `portable-sdlc` stage the session ran, one line:
  `Stages: 2 grill-me · 3 writing-plans · 4 executing-plans+verification-before-completion · 5 finishing-a-development-branch · 6 finishing-a-development-branch`
  (stage number, then the skills joined with `+`; stages separated by ` · `;
  only the stages run). The master checks it at ingestion.
```

**Step 2 (§3).** After the fenced inbox path block (the one holding
`C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal\`), insert:

```markdown
Always post by this full path — from a worktree too, and from inside
`mikes-virtual-agent` itself — never a relative `inbox\` path (cs021 D8).
```

**Step 3 (§3).** Replace the bullet
`- \`<project-slug>\` is the current working folder name, lowercased, with spaces and
  underscores replaced by hyphens.`
with:

```markdown
- `<project-slug>` is the repository's folder name, lowercased, with spaces and
  underscores replaced by hyphens. In a worktree that is the main checkout's
  folder — the parent of `git rev-parse --git-common-dir` — never the worktree
  folder, which carries the branch name (cs021 D8).
```

**Step 4.** Commit: `git commit -am "cs021: collector Stages line, full-path posting, repository slug (D7 D8)"`

### Task 8: virtual-agent-bootstrap - startup and the worktree spawn

**Files:**
- Modify: `.claude\skills\virtual-agent-bootstrap\SKILL.md` (§3 step 0, §3 step 5, §5)

**Step 1 (§3 step 0).** Replace `It
   fetches, follows the most recently pushed branch, fast-forward pulls, and applies what
   was pulled (\`setup-workstation.ps1\`).` with `It
   fetches, keeps the main checkout on \`main\` (switching back with a warning when found
   elsewhere), fast-forward pulls, reports stale worktrees, and applies what was pulled
   (\`setup-workstation.ps1\`) - cs021 D5.`

**Step 2 (§3 step 5).** Before `After
   the table, the drift check's skipped and differing rows from the pass (step 4).`,
insert: `It also carries the **stale-worktree line** (cs021 D5): step 0's
   \`Stale worktree:\` warnings, or \`Stale worktrees: none\`; a stale worktree is removed
   only on the user's word.`

**Step 3 (§5 standing routing).** After the paragraph that ends `this routing applies to the
virtual agent only.`, insert:

```markdown
**CS worktrees (cs021 D1-D5).** CS work runs in its own worktree; the main
checkout stays on `main` for the master and admin minions. The master
commits its pending writes before launching a short admin minion on
`main`, and before giving a close its go-ahead. At the CS-creation spawn the
master:

1. Names the branch `cs###-<name>` (the next CS number, a short name from
   the idea). In a repo other than this one it first runs
   `git -C <repo> worktree list` and reports stale worktrees there.
2. The first time it creates a worktree in a repo, adds `.worktrees/` to
   that repo's `.gitignore` and commits it on `main`.
3. Creates the worktree: `git -C <repo> worktree add <repo>\.worktrees\<branch> -b <branch> main`.
   For an existing branch (a later spawn on the same CS) it is
   `git -C <repo> worktree add <repo>\.worktrees\<branch> <branch>`, after
   `git -C <repo> fetch` when the branch exists only on the remote (another
   workstation's CS travels through the remote).
4. Writes the brief to the main checkout's `.state\` and launches with the
   worktree launch line below: `-d` is the worktree, and the prompt carries
   the brief's full path, the branch-pin clause, and the label.

The close runs in the same worktree: by the CS minion on the user's
acceptance, or by a **completion minion** the master launches into the
existing worktree (same launch line, the task the CS close) when the
original window is gone. The master only ingests the close-out and moves
the board task.
```

**Step 4 (§5 launch block).** After the `# Minion on mikes-virtual-agent` line pair in the
fenced launch block, insert:

```powershell
# CS minion (or completion minion) in a CS worktree - its own window
wt -w new nt -d "C:\Users\mwp31\source\repos\<repo>\.worktrees\<branch>" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe 'Load the virtual-minion-bootstrap skill and assume the generic-developer persona. Your task is in the brief C:\Users\mwp31\source\repos\mikes-virtual-agent\.state\<brief>.md. Read it first and follow it. Stay on branch <branch>. Never switch. Your session label is <label>.'"
```

**Step 5 (§5 extraction note).** Replace `append the branch-pin clause when the worktree is on a CS
branch (\`Stay on
branch <name>. Never switch.\`), and` with `the extraction run is a short admin minion on
\`main\` (the master commits its pending writes first - cs021 D1), and`.

**Step 6.** Commit: `git commit -am "cs021: master bootstrap - stale-worktree line, worktree spawn and completion minion (D1-D5)"`

### Task 9: virtual-administrator - Stages check, close by minion

**Files:**
- Modify: `.claude\skills\virtual-administrator\SKILL.md` (§2, §6)

**Step 1 (§2).** After item 5 (Tracked work) and before item `6. **Drift check`,
renumber nothing. Insert as a new paragraph at the end of item 5, after
`the registry changes only on the user's word.`:

```markdown
   **Stages check (cs021 D7):** for a CS minion's close-out, compare its
   **Stages** line against the stages its Tracked work lines and summary say
   it covered. A stage run without its owning skill (`portable-sdlc`), or a
   missing Stages line, gets an activity-log line and a dated note on the
   CS's board task — never an attention-list item (agent hygiene, not the
   user's to clear).
```

**Step 2 (§6).** Replace the first paragraph of §6 (from `Stage 6 of \`portable-sdlc\` assigns
the close's execution` through `The close is decision-driven admin work, not implementation.`)
with:

```markdown
The CS close runs in the CS's worktree, executed by a minion, not by this
pass (cs021 D3). When a CS's acceptance receipt arrives — given in-session
or ingested through this pass (§2) — the master commits its pending writes,
then gives the CS minion the go-ahead if its window is open, or launches a
**completion minion** into the existing worktree (`virtual-agent-bootstrap`
§5) to run the close: fold the design into the current-state docs, mark
the addressed ideas Done, move the CS and plan to `Docs\history\` with the
archive index regenerated, merge `--no-ff` from the main checkout, remove
the worktree, and delete the branch locally and on the remote. This pass
ingests the close-out (the merge commit, the Tracked work lines), writes
the traceability line (§3), and moves the board task.
```

**Step 3.** Commit: `git commit -am "cs021: administrator Stages check, close executed by minion (D3 D7)"`

### Task 10: Verify, deploy, deliver

**Files:**
- Modify: `Docs\cs021-worktrees-and-owning-skills.md` (checkboxes, status)

Load `verification-before-completion` first.

**Step 1.** Run `pwsh -NoProfile -File Tools\scripts\test-sync-workstation.ps1`. Expected: `ALL PASS`.

**Step 2.** Run `pwsh -NoProfile -File Tools\scripts\deploy-user.ps1 -DryRun`.
Expected: `would deploy` lines for the canonical skills. Then run it live.

**Step 3.** Run `pwsh -NoProfile -File Tools\scripts\verify-skills.ps1`.
Expected: no failures. `-RepoSkillsRoot` defaults to this worktree's `.claude\skills`,
which covers the repo-local edits' reference integrity.

**Step 4.** Grep for leftovers. Run `git grep -n -i "most recently pushed\|optional isolation mechanics\|worktree is optional" -- Tools .claude`.
Expected: no hits.

**Step 5.** Check off the CS Implementation and Validation boxes for what is evidenced.
Leave the Docs (at merge), the post-merge redeploy, and the close's live test unchecked.
Set the status to `> **Status:** Delivered — awaiting user acceptance — branch ...`.

**Step 6.** Commit: `git commit -am "cs021: stage 5 - verified, user-level skills deployed, delivered awaiting acceptance"`.
Then push the branch: `git push -u origin cs021-worktrees-and-owning-skills` (D5: CS
branches travel through the remote).

## Execution handoff

The authoring minion (`minion-generic-developer-2026-12-03-3`) executes this plan with
`executing-plans`: Task 1-2, then a checkpoint, then Tasks 3-9, then a checkpoint, then
Task 10. Stage 6 (Docs at merge, the `--no-ff` merge, cleanup) waits for the user's
acceptance receipt and for the master's pending-writes commit.
