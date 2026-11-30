# survey-open-work.ps1 - cs020 D7: the guarded drift check for tracked open work.
# Reads the owned-repos registry and the board. For each registry repo whose clone is
# current (path exists, fetch ok, clean, on the default branch, equal to upstream) it
# derives each open item's stage from the repo's own files (cs020 D5) and compares it
# with the recorded stage (board Stage: lines; the registry's Stage 1 cell).
# READ-ONLY: never writes to any repo, the board, or the registry. Emits one object per
# row; run it in-process so the rows stay objects (a pwsh -File child returns text):
#   & .\Tools\scripts\survey-open-work.ps1 | Format-Table -AutoSize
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
