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

## Buckets

Last swept: never.

### Open bucket

- 2026-11-20 $d **Bucket one**: first line $d somewhere
- 2026-11-25 $d **Bucket two** ✅ *Applied ad hoc*: second line $d somewhere

### Standing

- 2026-11-26 $d **Bucket three**: third line $d somewhere

### Empty

*(empty)*

## I-001 $d Open idea

**Open** $d captured.

## I-002 $d Addressed idea

> **In progress:** [cs001](cs001-a.md)

**Open** $d captured.

## I-004 $d Another open idea

**Open** $d captured.

## Candidates

### Candidate alpha

Text.

### Candidate beta

Text.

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
    "| fixture-good | fixture | $($good.Clone) | $($good.Bare) | main | never | 2026-11-30 test |"
    "| fixture-dirty | fixture | $($dirty.Clone) | $($dirty.Bare) | main | never | 2026-11-30 test |"
    "| fixture-branch | fixture | $($branch.Clone) | $($branch.Bare) | main | never | 2026-11-30 test |"
    "| fixture-behind | fixture | $($behind.Clone) | $($behind.Bare) | main | never | 2026-11-30 test |"
    "| fixture-ahead | fixture | $($ahead.Clone) | $($ahead.Bare) | main | never | 2026-11-30 test |"
    "| fixture-nofetch | fixture | $($nofetch.Clone) | n/a | main | never | 2026-11-30 test |"
    "| fixture-missing | fixture | $missing | n/a | main | never | 2026-11-30 test |"
)
# The Open work table (cs020 D9). fixture-good's rows agree with its board tasks; the
# malformed row is the demotion-note regression (it must never count as stage 1).
# fixture-missing's clone is skipped, but its rows still get the registry/board check.
$work = @(
    "| fixture-good | I-001 | Open idea | Open, stage 1 |"
    "| fixture-good | I-004 | Another open idea | Open, stage 1 |"
    "| fixture-good | I-002 | Addressed idea | In progress, cs001 |"
    "| fixture-good | (I-005${d}I-019 demoted) | demotion note | Open, stage 1 |"
    "| fixture-good | Bucket | Bucket one | Bucket, captured 2026-11-20 |"
    "| fixture-good | Bucket | Bucket two | Bucket, applied, awaiting sweep |"
    "| fixture-good | Bucket | Stale bucket | Bucket, captured 2026-11-01 |"
    "| fixture-good | Candidate | Candidate alpha | Candidate, stage 1 |"
    "| fixture-good | Candidate | Candidate beta | Candidate, stage 1 |"
    "| fixture-good | Bucket | Bad status | Open, stage 1 |"
    "| fixture-good | cs001 | Draft one | Stage 2, Draft |"
    "| fixture-good | cs007 | Delivered | Stage 4, Implementing |"
    "| fixture-good | cs008 | Closed one | Stage 5, Delivered, awaiting acceptance |"
    "| fixture-good | cs009 | Gone | Stage 3, Final, accepted to proceed |"
    "| fixture-missing | cs010 | Stage mismatch | Stage 3, Final, accepted to proceed |"
    "| fixture-missing | cs011 | Row without task | Stage 2, Draft |"
)
Write-File $registry ((@(
    "# Owned repos", "",
    "| Repo | Prefix | Path | Remote | Default branch | Last swept | Last confirmed |",
    "|---|---|---|---|---|---|---|") + $rows + @(
    "", "## Open work", "",
    "| Repo | Number | Short description | Status |",
    "|---|---|---|---|") + $work) -join "`n")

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

### T-005 Fixture cs010
- Created: 2026-11-30 · Last activity: 2026-11-30
- Source: fixture-missing cs010
- Stage: 4 Execute

### T-006 Fixture cs012
- Created: 2026-11-30 · Last activity: 2026-11-30
- Source: fixture-missing cs012
- Stage: 2 Design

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
function Get-Row([string]$Repo, [string]$Item) { $out | Where-Object { $_.Repo -eq $Repo -and $_.Item -eq $Item -and $_.Note -notmatch '^registry/board' } | Select-Object -First 1 }
function Get-RecordRow([string]$Repo, [string]$Item) { $out | Where-Object { $_.Repo -eq $Repo -and $_.Item -eq $Item -and $_.Note -match '^registry/board' } | Select-Object -First 1 }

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
$r = Get-Row fixture-good stage-1; Assert-True ($r -and $r.Observed -eq "I-001, I-004" -and $r.Recorded -eq "I-001, I-004" -and -not $r.Differs) "stage-1 ids I-001, I-004 match the Open work table (demotion note not counted)"
$r = Get-Row fixture-good malformed; Assert-True ($r -and $r.Differs -and $r.Note -match "I-005") "malformed Number cell reported, never counted"

# D11: bucket lines, Candidates, Last swept
$r = Get-Row fixture-good bucket; Assert-True ($r -and $r.Differs -and $r.Note -match "not recorded: Bucket three" -and $r.Note -match "not open in clone: Stale bucket") "bucket titles compared, both directions"
$r = Get-Row fixture-good candidates; Assert-True ($r -and -not $r.Differs -and $r.Observed -eq "Candidate alpha, Candidate beta") "candidate titles match the Open work table"
$r = Get-Row fixture-good swept; Assert-True ($r -and -not $r.Differs -and $r.Observed -eq "never" -and $r.Recorded -eq "never") "Last swept matches the repo table"
$r = $out | Where-Object { $_.Item -eq "malformed" -and $_.Title -eq "Bad status" }; Assert-True ([bool]$r) "Bucket row with a non-bucket status is malformed"
$r = Get-Row fixture-good stage-1; Assert-True ($r -and $r.Observed -notmatch "Candidate") "candidates never count as stage-1 ideas"

# Registry/board consistency (D9) - runs without a clone (fixture-missing is skipped)
Assert-True (-not (Get-RecordRow fixture-good cs001)) "row and task agree -> no consistency row"
$r = Get-RecordRow fixture-missing cs010; Assert-True ($r -and $r.Differs -and $r.Recorded -eq "3 Plan" -and $r.Observed -eq "4 Execute") "row stage 3 vs board stage 4 -> mismatch"
$r = Get-RecordRow fixture-missing cs011; Assert-True ($r -and $r.Differs -and $r.Note -match "no board task") "CS row without a board task"
$r = Get-RecordRow fixture-missing cs012; Assert-True ($r -and $r.Differs -and $r.Note -match "no Open work row") "board task without a CS row"

# Guard skips
$r = Get-Row fixture-dirty "-";   Assert-True ($r -and $r.Note -match "dirty tree") "skip: dirty tree"
$r = Get-Row fixture-branch "-";  Assert-True ($r -and $r.Note -match "on branch 'feature'") "skip: wrong branch"
$r = Get-Row fixture-behind "-";  Assert-True ($r -and $r.Note -match "1 behind") "skip: behind upstream"
$r = Get-Row fixture-ahead "-";   Assert-True ($r -and $r.Note -match "1 ahead") "skip: ahead of upstream"
$r = Get-Row fixture-nofetch "-"; Assert-True ($r -and $r.Note -match "fetch failed") "skip: fetch failed"
$r = Get-Row fixture-missing "-"; Assert-True ($r -and $r.Note -match "path missing") "skip: path missing"
Assert-True (@($out | Where-Object { $_.Repo -ne "fixture-good" -and $_.Item -ne "-" -and $_.Note -notmatch '^registry/board' }).Count -eq 0) "skipped repos emit no clone-derived item rows"

# Read-only
Assert-True ($before.registry -eq $after.registry) "registry unchanged"
Assert-True ($before.board -eq $after.board) "board unchanged"
Assert-True ($before.good -eq $after.good) "clone status unchanged"

if (-not $Keep) { Remove-Item -LiteralPath $scratch -Recurse -Force }
if ($script:failures.Count) { Write-Host "`n$($script:failures.Count) failure(s)"; exit 1 }
Write-Host "`nAll assertions passed"; exit 0
