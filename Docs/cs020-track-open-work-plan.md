# cs020 Track Open Work Implementation Plan

> **For the executing session:** a spawned minion executes this plan
(cs003 D12). The minion loads the plan and routes internally per its SDLC
table: `subagent-driven-development` (dispatch per task, with two-stage
review) or `executing-plans` (batched, with checkpoints), inside its own
session.

**CS:** [cs020-track-open-work.md](cs020-track-open-work.md)

**Goal:** track every open CS and stage-1 idea in the owned repos, with its
`portable-sdlc` stage, in a record that lives in `mikes-virtual-agent`. The
record is a static owned-repos registry plus board tasks. Close-outs update
it, and a guarded, read-only drift check compares it against the clones.

**Architecture:**
- `Tools\scripts\survey-open-work.ps1` reads the registry and the board. It
  checks each clone with a guard, derives stages from the repo files (cs020
  D5) and emits drift rows. It never writes anything.
- Skill text changes carry the rest:
  - the collector contract gains **Tracked work**;
  - `board-manager` gains `Source:`/`Stage:` and the auto-create exception;
  - `virtual-administrator` applies Tracked work and runs the drift check;
  - the bootstrap's startup report shows the tracking lines;
  - `portable-docs` and `portable-sdlc` gain the Delivered status.

**Tech Stack:** PowerShell 7 (`pwsh`), git, markdown skills. The test
harness follows the `Tools\scripts\test-convert-to-brain.ps1` pattern:
plain asserts and a temp-dir fixture, no Pester.

**Posture:**
- Direct to `main` (cs009 D8).
- The worktree holds the master's uncommitted admin changes (board, brain,
  logs, inbox). **Never** run `git add -A` or `git commit -a`. Stage and
  commit only the paths each task names, using
  `git commit -m "<msg>" -- <paths>`.
- Commit messages end with the session's attribution lines.
- Write records only with Edit/Write or PowerShell, never bash (cs017 D3).

**Skill homes:**
- Canonical user skills live in `Tools\user\skills\<skill>\SKILL.md`. After
  editing them, run `Tools\scripts\deploy-user.ps1` and then
  `Tools\scripts\verify-skills.ps1`.
- Repo-local skills (`board-manager`, `virtual-administrator`,
  `virtual-agent-bootstrap`) are edited in place under `.claude\skills\`.
  They aren't deployed.
- Skill edits take effect at the next session start.

---

### Task 0: Mark the CS Implementing

**Files:** Modify `Docs\cs020-track-open-work.md` (the status callout, line 3).

**Step 1:** Replace `> **Status:** Final — accepted to proceed 2026-11-30 — branch`
with `> **Status:** Implementing (accepted to proceed 2026-11-30) — branch`.

**Step 2: Commit**

```powershell
git add Docs/cs020-track-open-work.md Docs/cs020-track-open-work-plan.md Docs/virtual-agent-ideas.md
git commit -m "cs020: CS and plan; implementing" -- Docs/cs020-track-open-work.md Docs/cs020-track-open-work-plan.md Docs/virtual-agent-ideas.md
```

Expected: one commit containing exactly those three paths
(`git show --stat HEAD`).

### Task 1: The fixture harness (red)

**Files:** Create `Tools\scripts\test-survey-open-work.ps1`

**Step 1: Write the harness**

```powershell
# test-survey-open-work.ps1 - fixture harness for survey-open-work.ps1 (cs020).
# Builds bare remotes and clones in the machine temp, a fixture registry and board, runs
# the survey against them (never the real registry, board, or repos), asserts the rows.
param([switch]$Keep)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:failures = [System.Collections.Generic.List[string]]::new()
function Assert-True([bool]$Condition, [string]$Name) {
    if ($Condition) { Write-Host "PASS  $Name" }
    else { Write-Host "FAIL  $Name"; $script:failures.Add($Name) }
}

$survey = Join-Path $PSScriptRoot "survey-open-work.ps1"
$d = [char]0x2014   # em dash, kept out of the source bytes

$scratch = Join-Path ([IO.Path]::GetTempPath()) "test-survey-open-work"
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
# A bare remote plus a clone on main, one commit pushed with upstream set.
function New-Fixture([string]$Name, [scriptblock]$Populate) {
    $bare = Join-Path $scratch "$Name.git"
    $clone = Join-Path $scratch $Name
    & git init -q --bare -b main $bare 2>&1 | Out-Null
    & git clone -q $bare $clone 2>&1 | Out-Null
    Invoke-Git $clone symbolic-ref HEAD refs/heads/main   # unborn clone: point HEAD at main
    if ($Populate) { & $Populate $clone } else { Write-File (Join-Path $clone "README.md") "# $Name" }
    Invoke-Git $clone add -A
    Invoke-Git $clone commit -q -m init
    Invoke-Git $clone push -q -u origin main
    [pscustomobject]@{ Bare = $bare; Clone = $clone }
}

# --- the current clone: every D5 row ---
$good = New-Fixture "fixture-good" {
    param($c)
    Write-File "$c\docs\fixture-ideas.md" @"
# Fixture - Ideas

## I-001 $d Open idea

**Open** $d captured.

## I-002 $d Addressed idea

> **In progress:** [cs001](cs001-a.md)

**Open** $d captured.

## I-004 $d Another open idea

**Open** $d captured.

## Candidates

## Done

## I-003 $d Done idea

**Open** $d stale marker below Done, must not count.
"@
    Write-File "$c\docs\cs001-a.md" "# cs001 $d Draft one`n`n> **Status:** Draft $d branch ``main``"
    Write-File "$c\docs\cs002-b.md" "# cs002 $d Final gate`n`n> **Status:** Final $d awaiting your acceptance to proceed $d branch ``main``"
    Write-File "$c\docs\cs003-c.md" "# cs003 $d Accepted`n`n> **Status:** Final $d accepted to proceed 2026-11-30 $d branch ``main``"
    Write-File "$c\docs\cs004-d.md" "# cs004 $d Plan unchecked`n`n> **Status:** Final $d branch ``main``"
    Write-File "$c\docs\cs004-d-plan.md" "# plan`n`n- [ ] step one"
    Write-File "$c\docs\cs005-e.md" "# cs005 $d Plan checked`n`n> **Status:** Final $d accepted to proceed 2026-11-30"
    Write-File "$c\docs\cs005-e-plan.md" "# plan`n`n- [x] step one`n- [ ] step two"
    Write-File "$c\docs\cs006-f.md" "# cs006 $d Implementing`n`n> **Status:** Implementing $d branch ``main``"
    Write-File "$c\docs\cs007-g.md" "# cs007 $d Delivered`n`n> **Status:** Delivered $d awaiting user acceptance $d branch ``main``"
    Write-File "$c\docs\history\cs008-h.md" "# cs008 $d Closed one`n`n> **Status:** Closed 2026-11-30"
}

# --- guard-skip clones ---
$dirty = New-Fixture "fixture-dirty" $null
Write-File (Join-Path $dirty.Clone "untracked.txt") "x"

$branch = New-Fixture "fixture-branch" $null
Invoke-Git $branch.Clone checkout -q -b feature

$behind = New-Fixture "fixture-behind" $null
$helper = Join-Path $scratch "fixture-behind-helper"
& git clone -q $behind.Bare $helper 2>&1 | Out-Null
Write-File (Join-Path $helper "more.txt") "more"
Invoke-Git $helper add -A
Invoke-Git $helper commit -q -m more
Invoke-Git $helper push -q origin main

$ahead = New-Fixture "fixture-ahead" $null
Write-File (Join-Path $ahead.Clone "local.txt") "local"
Invoke-Git $ahead.Clone add -A
Invoke-Git $ahead.Clone commit -q -m local

$nofetch = New-Fixture "fixture-nofetch" $null
Invoke-Git $nofetch.Clone remote set-url origin (Join-Path $scratch "does-not-exist.git")

$missing = Join-Path $scratch "fixture-missing"

# --- registry and board ---
$registry = Join-Path $scratch "owned-repos.md"
$rows = @(
    "| fixture-good | fixture | $($good.Clone) | $($good.Bare) | main | 2 open $d I-001, I-004 | 2026-11-30 test |"
    "| fixture-dirty | fixture | $($dirty.Clone) | $($dirty.Bare) | main | none | 2026-11-30 test |"
    "| fixture-branch | fixture | $($branch.Clone) | $($branch.Bare) | main | none | 2026-11-30 test |"
    "| fixture-behind | fixture | $($behind.Clone) | $($behind.Bare) | main | none | 2026-11-30 test |"
    "| fixture-ahead | fixture | $($ahead.Clone) | $($ahead.Bare) | main | none | 2026-11-30 test |"
    "| fixture-nofetch | fixture | $($nofetch.Clone) | n/a | main | none | 2026-11-30 test |"
    "| fixture-missing | fixture | $missing | n/a | main | none | 2026-11-30 test |"
)
Write-File $registry ((@(
    "# Owned repos", "",
    "| Repo | Prefix | Path | Remote | Default branch | Stage 1 | Last confirmed |",
    "|---|---|---|---|---|---|---|") + $rows) -join "`n")

$board = Join-Path $scratch "board.md"
Write-File $board @"
# Board

Last updated: 2026-11-30T00:00:00Z (UTC) · next key: T-010

## In Progress

### T-001 Fixture cs001
- Created: 2026-11-30 · Last activity: 2026-11-30
- Source: fixture-good cs001
- Stage: 2 Design

### T-002 Fixture cs007
- Created: 2026-11-30 · Last activity: 2026-11-30
- Source: fixture-good cs007
- Stage: 4 Execute

### T-003 Fixture cs009
- Created: 2026-11-30 · Last activity: 2026-11-30
- Source: fixture-good cs009
- Stage: 3 Plan

## In Review

### T-004 Fixture cs008
- Created: 2026-11-30 · Last activity: 2026-11-30
- Source: fixture-good cs008
- Stage: 5 Finish

## Done
"@

# --- run (read-only check: hashes and git status before/after) ---
$before = @{
    registry = (Get-FileHash $registry).Hash; board = (Get-FileHash $board).Hash
    good = (& git -C $good.Clone status --porcelain) -join "|"
}
$out = @(& $survey -RegistryPath $registry -BoardPath $board)
$after = @{
    registry = (Get-FileHash $registry).Hash; board = (Get-FileHash $board).Hash
    good = (& git -C $good.Clone status --porcelain) -join "|"
}
function Get-Row([string]$Repo, [string]$Item) { $out | Where-Object { $_.Repo -eq $Repo -and $_.Item -eq $Item } | Select-Object -First 1 }

# D5 rows
$r = Get-Row fixture-good cs001; Assert-True ($r -and $r.Observed -eq "2 Design" -and -not $r.Differs) "Draft -> 2 Design, matches the board"
$r = Get-Row fixture-good cs002; Assert-True ($r -and $r.Observed -eq "2 Design" -and $r.Note -match "acceptance to proceed") "Final unaccepted -> 2 Design + gate note"
$r = Get-Row fixture-good cs003; Assert-True ($r -and $r.Observed -eq "3 Plan") "Final accepted -> 3 Plan"
$r = Get-Row fixture-good cs004; Assert-True ($r -and $r.Observed -eq "3 Plan") "plan, none checked -> 3 Plan"
$r = Get-Row fixture-good cs005; Assert-True ($r -and $r.Observed -eq "4 Execute") "plan, a box checked -> 4 Execute"
$r = Get-Row fixture-good cs006; Assert-True ($r -and $r.Observed -eq "4 Execute") "Implementing -> 4 Execute"
$r = Get-Row fixture-good cs007; Assert-True ($r -and $r.Observed -eq "5 Finish" -and $r.Recorded -eq "4 Execute" -and $r.Differs -and $r.Note -match "awaiting acceptance") "Delivered -> 5 Finish, differs from recorded 4"
$r = Get-Row fixture-good cs008; Assert-True ($r -and $r.Observed -eq "6 Close" -and $r.Differs -and $r.Note -match "history") "history -> 6 Close, differs from recorded 5"
$r = Get-Row fixture-good cs009; Assert-True ($r -and $r.Differs -and $r.Note -match "source missing") "board CS with no file -> contradiction"
$r = Get-Row fixture-good cs003; Assert-True ($r -and $r.Differs -and $r.Note -match "untracked") "CS with no board task -> untracked, differs"
$r = Get-Row fixture-good stage-1; Assert-True ($r -and $r.Observed -eq "2 open" -and -not $r.Differs) "stage-1 ids I-001, I-004 match the registry"

# Guard skips
$r = Get-Row fixture-dirty "-";   Assert-True ($r -and $r.Note -match "dirty tree") "skip: dirty tree"
$r = Get-Row fixture-branch "-";  Assert-True ($r -and $r.Note -match "on branch 'feature'") "skip: wrong branch"
$r = Get-Row fixture-behind "-";  Assert-True ($r -and $r.Note -match "1 behind") "skip: behind upstream"
$r = Get-Row fixture-ahead "-";   Assert-True ($r -and $r.Note -match "1 ahead") "skip: ahead of upstream"
$r = Get-Row fixture-nofetch "-"; Assert-True ($r -and $r.Note -match "fetch failed") "skip: fetch failed"
$r = Get-Row fixture-missing "-"; Assert-True ($r -and $r.Note -match "path missing") "skip: path missing"
Assert-True (@($out | Where-Object { $_.Repo -ne "fixture-good" -and $_.Item -ne "-" }).Count -eq 0) "skipped repos emit no item rows"

# Read-only
Assert-True ($before.registry -eq $after.registry) "registry unchanged"
Assert-True ($before.board -eq $after.board) "board unchanged"
Assert-True ($before.good -eq $after.good) "clone status unchanged"

if (-not $Keep) { Remove-Item -LiteralPath $scratch -Recurse -Force }
if ($script:failures.Count) { Write-Host "`n$($script:failures.Count) failure(s)"; exit 1 }
Write-Host "`nAll assertions passed"; exit 0
```

**Step 2: Run it and confirm it fails**

Run: `pwsh -NoProfile -File Tools\scripts\test-survey-open-work.ps1`
Expected: an error, because `survey-open-work.ps1` doesn't exist yet
("is not recognized" or "cannot find path"). That's the red state.

**Step 3: Commit**

```powershell
git add Tools/scripts/test-survey-open-work.ps1
git commit -m "cs020: survey fixture harness (red)" -- Tools/scripts/test-survey-open-work.ps1
```

### Task 2: The survey script (green)

**Files:** Create `Tools\scripts\survey-open-work.ps1`

**Step 1: Write the script**

```powershell
# survey-open-work.ps1 - cs020 D7: the guarded drift check for tracked open work.
# Reads the owned-repos registry and the board. For each registry repo whose clone is
# current (path exists, fetch ok, clean, on the default branch, equal to upstream) it
# derives each open item's stage from the repo's own files (cs020 D5) and compares it
# with the recorded stage (board Stage: lines; the registry's Stage 1 cell).
# READ-ONLY: never writes to any repo, the board, or the registry. Emits one object per
# row; the master formats it: pwsh -File Tools\scripts\survey-open-work.ps1 | Format-Table -AutoSize
param(
    [string]$RegistryPath = (Join-Path $PSScriptRoot "..\..\Docs\virtual-agent-owned-repos.md"),
    [string]$BoardPath = (Join-Path $PSScriptRoot "..\..\Docs\board.md"),
    [switch]$NoFetch
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$dash = [char]0x2014
$stageNames = @{ 1 = "Capture"; 2 = "Design"; 3 = "Plan"; 4 = "Execute"; 5 = "Finish"; 6 = "Close" }
function Format-Stage($n) { if ($null -eq $n) { "" } else { "$n $($stageNames[[int]$n])" } }

function New-Row([string]$Repo, [string]$Item, [string]$Title, [string]$Recorded, [string]$Observed, [bool]$Differs, [string]$Note) {
    [pscustomobject]@{ Repo = $Repo; Item = $Item; Title = $Title; Recorded = $Recorded
                       Observed = $Observed; Differs = $Differs; Note = $Note }
}

function Read-Registry([string]$Path) {
    foreach ($line in @(Get-Content -LiteralPath $Path)) {
        if ($line -notmatch '^\|') { continue }
        $cells = @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim().Trim('`') })
        if ($cells.Count -lt 7 -or $cells[0] -eq 'Repo' -or $cells[0] -match '^-+$') { continue }
        [pscustomobject]@{ Repo = $cells[0]; Prefix = $cells[1]; Path = $cells[2]; Remote = $cells[3]
                           Branch = $cells[4]; Stage1 = $cells[5]; Confirmed = $cells[6] }
    }
}

# Board tasks with a Source: line, outside the Done section.
function Read-BoardSources([string]$Path) {
    $section = ""; $cur = $null
    $all = [System.Collections.Generic.List[object]]::new()
    foreach ($line in @(Get-Content -LiteralPath $Path)) {
        if ($line -match '^## (.+)$') { if ($cur) { $all.Add($cur) }; $cur = $null; $section = $Matches[1].Trim(); continue }
        if ($line -match '^### (T-\d{3})\b') {
            if ($cur) { $all.Add($cur) }
            $cur = [pscustomobject]@{ Key = $Matches[1]; Section = $section; Repo = $null; Cs = $null; Stage = $null }
            continue
        }
        if ($cur -and $line -match '^- Source: (\S+) (cs\d{3})\b') { $cur.Repo = $Matches[1]; $cur.Cs = $Matches[2] }
        if ($cur -and $line -match '^- Stage: (\d)\b') { $cur.Stage = [int]$Matches[1] }
    }
    if ($cur) { $all.Add($cur) }
    $all | Where-Object { $_.Cs -and $_.Section -ne 'Done' }
}

# The D7 guard: $null when the clone is current, else the skip reason.
function Get-SkipReason($Repo) {
    $p = $Repo.Path
    if (-not (Test-Path -LiteralPath $p)) { return "path missing" }
    & git -C $p rev-parse --git-dir 2>$null | Out-Null
    if ($LASTEXITCODE) { return "not a repository" }
    if (-not $NoFetch) {
        & git -C $p fetch --quiet 2>$null | Out-Null
        if ($LASTEXITCODE) { return "fetch failed" }
    }
    if (@(& git -C $p status --porcelain).Count) { return "dirty tree" }
    $branch = (& git -C $p branch --show-current)
    if ($branch -ne $Repo.Branch) { return "on branch '$branch', not '$($Repo.Branch)'" }
    & git -C $p rev-parse --verify --quiet '@{u}' 2>$null | Out-Null
    if ($LASTEXITCODE) { return "no upstream" }
    $counts = ((& git -C $p rev-list --left-right --count 'HEAD...@{u}') -split '\s+')
    $ahead = [int]$counts[0]; $behind = [int]$counts[1]
    if ($ahead -or $behind) { return "$ahead ahead, $behind behind upstream" }
    $null
}

# Open numbered ideas with no In-progress pointer, above the Done/Dropped sections.
function Get-Stage1Ideas([string]$IdeasPath) {
    $ids = [System.Collections.Generic.List[string]]::new()
    $id = $null; $open = $false; $prog = $false
    foreach ($line in (@(Get-Content -LiteralPath $IdeasPath) + '## END')) {
        if ($line -match '^## ') {
            if ($id -and $open -and -not $prog) { $ids.Add($id) }
            $id = $null; $open = $false; $prog = $false
            if ($line -match '^## (Done|Dropped|END)\b') { break }
            if ($line -match '^## (I-\d{3})\b') { $id = $Matches[1] }
            continue
        }
        if ($id -and $line -match '^\*\*Open\*\*') { $open = $true }
        if ($id -and $line -match '^> \*\*In progress:\*\*') { $prog = $true }
    }
    $ids | Sort-Object
}

function Get-CsTitle([string]$Path) {
    $h = @(Get-Content -LiteralPath $Path | Where-Object { $_ -match '^# ' } | Select-Object -First 1)
    if ($h.Count) { $h[0] -replace '^# cs\d{3}\s*\S\s*', '' } else { "" }
}

# The D5 evidence table for a CS in docs\.
function Get-CsStage([string]$CsPath) {
    $status = @(Get-Content -LiteralPath $CsPath | Where-Object { $_ -match '^> \*\*Status:\*\*' } | Select-Object -First 1)
    $plan = $CsPath -replace '\.md$', '-plan.md'
    $hasPlan = Test-Path -LiteralPath $plan
    $planChecked = $hasPlan -and [bool](Select-String -LiteralPath $plan -Pattern '^\s*- \[[xX]\]' -Quiet)
    if (-not $status.Count) { return @{ Stage = $null; Note = "no status line" } }
    $s = $status[0]
    if ($s -match "Delivered $dash awaiting user acceptance") { return @{ Stage = 5; Note = "attention: awaiting acceptance" } }
    if ($s -match '\bImplementing\b' -or $planChecked) { return @{ Stage = 4; Note = "" } }
    if ($s -match 'accepted to proceed' -or $hasPlan) { return @{ Stage = 3; Note = "" } }
    if ($s -match '\bFinal\b') { return @{ Stage = 2; Note = "attention: awaiting acceptance to proceed" } }
    if ($s -match '\bDraft\b') { return @{ Stage = 2; Note = "" } }
    @{ Stage = $null; Note = "unrecognized status" }
}

$registry = @(Read-Registry $RegistryPath)
$board = @(if (Test-Path -LiteralPath $BoardPath) { Read-BoardSources $BoardPath })

foreach ($repo in $registry) {
    $reason = Get-SkipReason $repo
    if ($reason) { New-Row $repo.Repo "-" "" "" "" $false "skipped $dash $reason"; continue }
    $docs = Join-Path $repo.Path "docs"
    if (-not (Test-Path -LiteralPath $docs)) { New-Row $repo.Repo "-" "" "" "" $false "no docs folder"; continue }

    # Stage 1: observed ids vs the registry's Stage 1 cell.
    $ideasFile = @(Get-ChildItem -LiteralPath $docs -Filter "*-ideas.md" -File | Select-Object -First 1)
    $observed = @(if ($ideasFile.Count) { Get-Stage1Ideas $ideasFile[0].FullName })
    $recorded = @([regex]::Matches($repo.Stage1, 'I-\d{3}') | ForEach-Object { $_.Value } | Sort-Object)
    $differs = (($observed -join ",") -ne ($recorded -join ","))
    $note = if ($differs) { "observed: " + ($observed -join ", ") } else { "" }
    New-Row $repo.Repo "stage-1" "" "$($recorded.Count) open" "$($observed.Count) open" $differs $note

    # CSs in docs\.
    $tracked = @($board | Where-Object { $_.Repo -eq $repo.Repo })
    $seen = @{}
    $csFiles = @(Get-ChildItem -LiteralPath $docs -Filter "cs*.md" -File |
        Where-Object { $_.Name -match '^cs\d{3}-.+\.md$' -and $_.Name -notmatch '-plan\.md$' } | Sort-Object Name)
    foreach ($f in $csFiles) {
        $id = $f.Name.Substring(0, 5)
        $seen[$id] = $true
        $obs = Get-CsStage $f.FullName
        $task = @($tracked | Where-Object { $_.Cs -eq $id } | Select-Object -First 1)
        if ($task.Count) {
            $rec = $task[0].Stage
            New-Row $repo.Repo $id (Get-CsTitle $f.FullName) (Format-Stage $rec) (Format-Stage $obs.Stage) ($rec -ne $obs.Stage) $obs.Note
        } else {
            $n = ("untracked: no board task; " + $obs.Note).TrimEnd(' ', ';')
            New-Row $repo.Repo $id (Get-CsTitle $f.FullName) "" (Format-Stage $obs.Stage) $true $n
        }
    }

    # Board-tracked CSs not in docs\: archived (stage 6) or missing (contradiction).
    foreach ($task in @($tracked | Where-Object { -not $seen.ContainsKey($_.Cs) })) {
        $histDir = Join-Path $docs "history"
        $hist = @(if (Test-Path -LiteralPath $histDir) {
            Get-ChildItem -LiteralPath $histDir -Filter "$($task.Cs)-*.md" -File |
                Where-Object { $_.Name -notmatch '-plan\.md$' } | Select-Object -First 1 })
        if ($hist.Count) {
            New-Row $repo.Repo $task.Cs (Get-CsTitle $hist[0].FullName) (Format-Stage $task.Stage) (Format-Stage 6) ($task.Stage -ne 6) "closed: in docs\history"
        } else {
            New-Row $repo.Repo $task.Cs "" (Format-Stage $task.Stage) "" $true "source missing $dash contradiction ($($task.Key), board-manager §4)"
        }
    }
}
```

**Step 2: Run the harness and confirm it passes**

Run: `pwsh -NoProfile -File Tools\scripts\test-survey-open-work.ps1`
Expected: every line `PASS`, then `All assertions passed`, exit 0. On a
`FAIL`, fix the script, not the assertion, unless the assertion contradicts
cs020 D5 or D7. Use `systematic-debugging`.

**Step 3: Parse-check**

```powershell
$e = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path Tools\scripts\survey-open-work.ps1).Path, [ref]$null, [ref]$e)
$e.Count
```

Expected: `0`

**Step 4: Commit**

```powershell
git add Tools/scripts/survey-open-work.ps1
git commit -m "cs020: survey-open-work drift check (green)" -- Tools/scripts/survey-open-work.ps1
```

### Task 3: The owned-repos registry and its seed (D1, D2, D8)

**Files:** Create `Docs\virtual-agent-owned-repos.md`

**Step 1: Read each repo's remote and default branch**

```powershell
foreach ($r in 'mikes-virtual-agent','home-lab-kreature','home-lab-operations') {
  $p = "C:\Users\mwp31\source\repos\$r"
  "$r | $(git -C $p remote get-url origin) | $(git -C $p symbolic-ref --short refs/remotes/origin/HEAD)"
}
```

Expected: one line per repo. The default branch is the part after
`origin/`. If `symbolic-ref` fails, run
`git -C <path> remote set-head origin --auto` and run it again.
`set-head` only writes the clone's local ref; it changes nothing on the
remote.

**Step 2: Write the registry with unseeded Stage 1 cells**

````markdown
# Virtual Agent — Owned repos

The registry of repos the user owns and tracks (cs020 D1): the single
source of truth for which repos' open ideas and change specs are tracked,
and each repo's stage-1 ideas. Open CSs are tracked on the board
(`Docs\board.md`, tasks with `Source:` and `Stage:` lines); this registry
carries the repo list and the stage-1 line.

- **Who writes it:** the master's admin pass (`virtual-administrator` §2),
  from close-outs' **Tracked work** lines and the user's word. A repo is
  added or removed only on the user's word.
- **Stage 1** lists the repo's open numbered ideas that no CS addresses
  (`portable-sdlc` stage 1). An idea leaves the line when a CS addresses it,
  or when it is Done or Dropped.
- **Last confirmed** is the date and source of the row's latest update: a
  close-out file name, `drift check`, or `user`.
- **Drift check:** `Tools\scripts\survey-open-work.ps1` compares this
  registry and the board against each clone that is current. It reads only;
  it never writes here.

| Repo | Prefix | Path | Remote | Default branch | Stage 1 | Last confirmed |
|---|---|---|---|---|---|---|
| mikes-virtual-agent | virtual-agent | C:\Users\mwp31\source\repos\mikes-virtual-agent | <remote> | <branch> | unseeded | 2026-11-30 seed |
| home-lab-kreature | kreature | C:\Users\mwp31\source\repos\home-lab-kreature | <remote> | <branch> | unseeded | 2026-11-30 seed |
| home-lab-operations | hogwarts | C:\Users\mwp31\source\repos\home-lab-operations | <remote> | <branch> | unseeded | 2026-11-30 seed |
````

Fill in `<remote>` and `<branch>` from Step 1.

**Step 3: Run the survey against the real registry**

Run: `pwsh -NoProfile -File Tools\scripts\survey-open-work.ps1 | Format-Table -AutoSize -Wrap`

Expected: every repo gives either a `skipped — <reason>` row or a
`stage-1` row with `Differs` True and `observed: I-…`.
`mikes-virtual-agent` is dirty during this work (the master's changes plus
this CS), so expect it to be skipped as `dirty tree`. The survey writes
nothing: `git status --short` in all three repos is unchanged.

**Step 4: Seed the Stage 1 cells**

- **A repo that passed the guard:** set its cell to
  `<n> open — <ids, comma-separated>` from the observed note, and set Last
  confirmed to `2026-11-30 drift check`.
- **A skipped repo:** don't read its clone directly. Ask the user how to
  seed it, either by making the clone current or by stating the ids. Record
  `user` as the source.

For reference, these were the stage-1 sets on 2026-11-30. Use them only to
sanity-check; the guarded run is authoritative:
- kreature: I-001, I-004, I-005, I-006, I-008, I-013, I-015, I-017, I-018, I-019
- hogwarts: I-002, I-003, I-004, I-007, I-009, I-010, I-011, I-012, I-013, I-014
- virtual-agent: I-019 (I-026 is addressed by cs020)

**Step 5: Re-run and confirm**

Run Step 3 again. Expected: the `stage-1` rows of seeded repos show
`Differs` False.

**Step 6: Commit**

```powershell
git add Docs/virtual-agent-owned-repos.md
git commit -m "cs020: owned-repos registry, seeded" -- Docs/virtual-agent-owned-repos.md
```

### Task 4: `virtual-session-collector`, the Tracked work section (D4)

**Files:** Modify `Tools\user\skills\virtual-session-collector\SKILL.md`
(§2, after the **Board items** bullet, around line 55).

**Step 1:** Insert after the line
`  happened to it. This matches the activity log format; never omit keys.`:

````markdown
- **Tracked work** (cs020) — when the session created, advanced, or closed a CS, or
  opened, numbered, or closed a numbered idea, in an owned repo (the registry
  `Docs\virtual-agent-owned-repos.md` in `mikes-virtual-agent`): one line per item,
  `<repo> <cs###|I-###> — <stage n Name|Done|Dropped> (<what changed>)`, e.g.
  `home-lab-kreature cs003 — stage 2 Design (Draft created; addresses I-010)`. The
  stage is where the item stands when the session ends (the `portable-sdlc` stages).
  The master applies these lines at ingestion; never omit an item.
````

**Step 2: Commit** (deploy runs once, in Task 8)

```powershell
git add Tools/user/skills/virtual-session-collector/SKILL.md
git commit -m "cs020: collector Tracked work section" -- Tools/user/skills/virtual-session-collector/SKILL.md
```

### Task 5: `board-manager`, the Source and Stage lines and the auto-create exception (D3)

**Files:** Modify `.claude\skills\board-manager\SKILL.md` (§1 lines 50-59 and 70-71, §5 lines 140-143).

**Step 1:** In the §1 entry template, after `- Long-running: yes - omit when not`, insert:

````markdown
- Source: home-lab-kreature cs003 - omit when none (cs020: the owned-repo CS this task tracks)
- Stage: 2 Design - present only with Source (cs020: the CS's portable-sdlc stage)
````

**Step 2:** After the bullet that begins `- **Status is the section.**` (it
ends `adding a dated note saying so.`), insert:

````markdown
- **Tracked CS tasks (cs020).** A task with a `Source:` line tracks one open CS in an
  owned repo (`Docs\virtual-agent-owned-repos.md`). Its `Stage:` changes only from a
  close-out's **Tracked work** line or the user's word - applied by
  `virtual-administrator` §2 - each change with a dated note naming its source.
  Placement follows the stage: 2-4 In Progress, 5-6 In Review; Done stays the user's
  (§4). A stage never moves backward without the user's word.
````

**Step 3:** In §5, after the paragraph ending `Report the receipt: key,
status, parent.`, insert:

````markdown

**Exception - tracked CS tasks (cs020 D3):** when a **Tracked work** line first names a
CS that has no task, create the task without drafting: summary = the CS title, the
`Source:` and `Stage:` lines, a first note citing the close-out, placement by stage
(§1). An open CS is already the user's decision; confirming its task adds nothing.
````

**Step 4: Commit**

```powershell
git add .claude/skills/board-manager/SKILL.md
git commit -m "cs020: board-manager Source/Stage lines and CS-task exception" -- .claude/skills/board-manager/SKILL.md
```

### Task 6: `virtual-administrator`, apply Tracked work, run the drift check, stage on attention lines (D3, D4, D7)

**Files:** Modify `.claude\skills\virtual-administrator\SKILL.md` (§2 after step 4, around line 55; §5 Format bullet, around line 165).

**Step 1:** After §2 step 4 (it ends `not a pass duty.`), append:

````markdown
5. **Tracked work (cs020 D4):** for each ingested item's **Tracked work** lines - and
   any the user states in session ("kreature cs003 is closed"; source `user`):
   - a `cs###` line: have `board-manager` create or update the task (`Source:`,
     `Stage:`, a dated note citing the item, placement by stage - that skill's §1, §5);
   - an `I-###` line: update the repo's row in `Docs\virtual-agent-owned-repos.md` -
     the Stage 1 cell gains an opened idea and loses one that is Done, Dropped, or
     now addressed by a CS;
   - stamp the row's `Last confirmed` with the date and the item's file name (or
     `user`).

   **Stages only advance:** a line that would move a recorded stage backward is not
   applied - it goes on the attention list (Decide) with both stages and the source.
   Several lines for one item resolve by the highest stage, not by arrival order. A
   repo not in the registry is reported, never added - the registry changes only on
   the user's word.
6. **Drift check (cs020 D7):** after ingestion, run
   `& .\Tools\scripts\survey-open-work.ps1 | Format-Table -AutoSize` in-process (a
   `pwsh -File` child returns text, not row objects) and read only its table. Carry skipped rows (repo and reason) and rows with
   `Differs` True into the pass's output; apply a difference only on the user's word,
   never backward. The script never writes, and neither does this step.
````

**Step 2:** In §5, after the bullet beginning `- **Format:** grouped by the
kind of action`, insert:

````markdown
- **Tracked CSs carry their stage (cs020 D3):** a CS at the acceptance-to-proceed gate
  or the stage-5 hold names repo, CS, and stage, e.g. `home-lab-kreature cs003 -
  stage 2 → 3: Final, awaiting your acceptance to proceed` or `... - stage 5:
  Delivered, awaiting your acceptance`.
````

**Step 3: Commit**

```powershell
git add .claude/skills/virtual-administrator/SKILL.md
git commit -m "cs020: administrator applies Tracked work and runs the drift check" -- .claude/skills/virtual-administrator/SKILL.md
```

### Task 7: `virtual-agent-bootstrap`, the tracking lines in the startup report (D2)

**Files:** Modify `.claude\skills\virtual-agent-bootstrap\SKILL.md` (§3 step 5, line 137).

**Step 1:** Step 5 ends with the sentence `when any exist, offer the extraction run.`. Append the following to the same step:

````markdown
   It also carries the **tracked-work lines** (cs020 D2, D7): one line per owned repo
   from `Docs\virtual-agent-owned-repos.md` - its stage-1 count and ids - plus the
   drift check's skipped and differing rows from the pass (step 4).
````

**Step 2: Commit**

```powershell
git add .claude/skills/virtual-agent-bootstrap/SKILL.md
git commit -m "cs020: startup report carries the tracked-work lines" -- .claude/skills/virtual-agent-bootstrap/SKILL.md
```

### Task 8: `portable-docs` and `portable-sdlc`, the Delivered status and the tracking entry (D5, D6), then deploy

**Files:**
- Modify `Tools\user\skills\portable-docs\SKILL.md:378`
- Modify `Tools\user\skills\portable-sdlc\SKILL.md:72-82` and `:377-379`

**Step 1:** In `portable-docs`, replace this line:

````markdown
  - **Status callout:** `> **Status:** Draft | Final | Implementing`, plus
````

with:

````markdown
  - **Status callout:** `> **Status:** Draft | Final | Implementing | Delivered — awaiting user acceptance | Closed`, plus
````

**Step 2:** In `portable-sdlc` § Stage 5, replace
`  ends at **delivered — awaiting user acceptance**, not at close:` with:

````markdown
  ends at **delivered — awaiting user acceptance**, not at close, recorded in
  the CS status callout as `> **Status:** Delivered — awaiting user
  acceptance` (the fixed spelling the tracking drift check reads, cs020 D6):
````

**Step 3:** In `portable-sdlc`, after the cross-reference map table (after
the `| 6 — Close |` row, before `Out of the map by design:`), insert:

````markdown

**Stage tracking (cs020)** serves every stage in the framework's owned
repos: the master tracks each open CS as a `board-manager` task with
`Source:` and `Stage:` lines and each repo's stage-1 ideas in the
owned-repos registry (`Docs\virtual-agent-owned-repos.md` in
`mikes-virtual-agent`); a close-out's **Tracked work** lines
(`virtual-session-collector`) carry each stage change to it.
````

**Step 4: Deploy and verify**

```powershell
pwsh -NoProfile -File Tools\scripts\deploy-user.ps1
pwsh -NoProfile -File Tools\scripts\verify-skills.ps1
```

Expected: deploy prints `deployed …` per skill, and verify ends
`Result: GREEN` with exit 0. Treat a `DANGLING` finding as a bad
forward-slash backtick path in the new text: fix the text, not the
allowlist.

**Step 5: Commit**

```powershell
git add Tools/user/skills/portable-docs/SKILL.md Tools/user/skills/portable-sdlc/SKILL.md
git commit -m "cs020: Delivered status value and the stage-tracking entry" -- Tools/user/skills/portable-docs/SKILL.md Tools/user/skills/portable-sdlc/SKILL.md
```

### Task 9: Validation, then delivery

**Step 1:** Run the CS's Validation checklist and check each item off in
`Docs\cs020-track-open-work.md` only with evidence (`verification-before-completion`):
- the registry has exactly three rows, with the stage-1 cells seeded
  (Task 3);
- the harness is green: re-run
  `pwsh -NoProfile -File Tools\scripts\test-survey-open-work.ps1`;
- the synthetic Tracked work case: on a scratch copy of `Docs\board.md`,
  walk through `virtual-administrator` §2 step 5 by hand for the line
  `fixture cs001 — stage 5 Finish`. The task moves to In Review with a
  dated note. Then walk through `fixture cs001 — stage 3 Plan`, which is
  flagged and not applied. Record the result in the CS and don't touch
  the real board;
- the live survey: run it once more and record every repo as checked or
  skipped with its reason. `git status --short` in the two other repos is
  unchanged;
- `verify-skills.ps1` is GREEN.

**Step 2:** Check off the Implementation items in the CS.

**Step 3:** Set the CS status line to the new value:

````markdown
> **Status:** Delivered — awaiting user acceptance — branch `main` (direct-to-main, the cs009 D8 precedent)
````

**Step 4: Commit**

```powershell
git add Docs/cs020-track-open-work.md
git commit -m "cs020: delivered, awaiting user acceptance" -- Docs/cs020-track-open-work.md
```

**Step 5: Close-out** (`virtual-session-collector`). The post's **Tracked
work** section is the first live use of the path (D8):

```
- mikes-virtual-agent cs020 — stage 5 Finish (delivered, awaiting user acceptance)
```

When the master ingests it, it creates the cs020 board task (T-002 by the
current key) in In Review, plus the attention line. That's the user's
acceptance test. Stage 6 (fold the docs, I-026 Done, archive) is the
master's on the user's receipt (`virtual-administrator` §6). This plan
doesn't do it.

## Execution handoff

Execute this plan in a spawned `generic-developer` minion on
`mikes-virtual-agent` (`virtual-agent-bootstrap` §5 launch line), routing
per its SDLC table. Tasks 1 and 2 are TDD. Tasks 4 to 8 are text edits
with the exact anchors above. Task 9 holds at the stage-5 acceptance hold.

## Rework 2 (D10, D11) — 2026-11-30

Scope narrowed by the user (cs020 Q15) to tracking every owned repo's open
work. Steps, each done and recorded in the CS's Implementation section:

- [x] Red: harness fixtures for bucket lines, Candidates, Last swept, and a malformed Bucket row.
- [x] Green: survey reads Last swept and Candidate/Bucket rows, emits bucket/candidates/swept rows.
- [x] Seed the registry's Open work table from all three ideas docs; add the Last swept column.
- [x] Skills: bootstrap step 5, administrator §2, collector Tracked work, portable-sdlc tracking.
- [x] Deploy, verify-skills, live drift check.
