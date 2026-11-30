# survey-open-work.ps1 - cs020 D7: the guarded drift check for tracked open work.
# Reads the owned-repos registry and the board. For each registry repo whose clone is
# current (path exists, fetch ok, clean, on the default branch, equal to upstream) it
# derives each open item's stage from the repo's own files (cs020 D5) and compares it
# with the recorded stage (board Stage: lines; the registry's Open work table, cs020 D9).
# cs020 D11: it also compares each current clone's bucket lines, Candidates, and Last swept
# with the Open work table's Bucket/Candidate rows and the repo table's Last swept column.
# It also checks the record itself, with no clone: malformed Open work rows, and each CS's
# Open work row against its board task (rows whose Note starts "registry/board").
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

# The registry's two tables, told apart by their header rows (cs020 D9):
#   repos:     | Repo | Prefix | Path | Remote | Default branch | Last swept | Last confirmed |
#              (the six-column form without Last swept is still read; LastSwept is then $null)
#   open work: | Repo | Number | Short description | Status |
function Read-Registry([string]$Path) {
    $repos = [System.Collections.Generic.List[object]]::new()
    $work = [System.Collections.Generic.List[object]]::new()
    $table = $null
    foreach ($line in @(Get-Content -LiteralPath $Path)) {
        if ($line -notmatch '^\|') { $table = $null; continue }
        $cells = @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim().Trim('`') })
        if ($cells[0] -eq 'Repo') {
            $table = if ($cells.Count -ge 2 -and $cells[1] -eq 'Number') { 'work' } elseif ($cells.Count -ge 6) { 'repos' } else { $null }
            continue
        }
        if ($cells[0] -match '^:?-+:?$') { continue }
        if ($table -eq 'repos' -and $cells.Count -ge 6) {
            $swept = if ($cells.Count -ge 7) { $cells[5] } else { $null }
            $repos.Add([pscustomobject]@{ Repo = $cells[0]; Prefix = $cells[1]; Path = $cells[2]; Remote = $cells[3]
                                          Branch = $cells[4]; LastSwept = $swept; Confirmed = $cells[-1] })
        } elseif ($table -eq 'work' -and $cells.Count -ge 4) {
            $work.Add([pscustomobject]@{ Repo = $cells[0]; Number = $cells[1]; Title = $cells[2]; Status = $cells[3] })
        }
    }
    [pscustomobject]@{ Repos = $repos; Work = $work }
}

# Strict Open work row checks (cs020 D9): the Number cell is exactly I-### or cs###, an
# idea's Status is "Open, stage 1" or "In progress, cs###", a CS's is "Stage <n>, ...".
# Returns $null when well formed, else the reason.
function Get-WorkRowProblem($Row) {
    if ($Row.Number -cmatch '^I-\d{3}$') {
        if ($Row.Status -ceq 'Open, stage 1' -or $Row.Status -cmatch '^In progress, cs\d{3}$') { return $null }
        return "idea status '$($Row.Status)' is not 'Open, stage 1' or 'In progress, cs###'"
    }
    if ($Row.Number -cmatch '^cs\d{3}$') {
        if ($Row.Status -cmatch '^Stage [1-6], \S') { return $null }
        return "CS status '$($Row.Status)' is not 'Stage <n>, <status>'"
    }
    if ($Row.Number -ceq 'Candidate') {
        if ($Row.Status -ceq 'Candidate, stage 1') { return $null }
        return "Candidate status '$($Row.Status)' is not 'Candidate, stage 1'"
    }
    if ($Row.Number -ceq 'Bucket') {
        if ($Row.Status -cmatch '^Bucket, captured \d{4}-\d{2}-\d{2}$' -or $Row.Status -ceq 'Bucket, applied, awaiting sweep') { return $null }
        return "Bucket status '$($Row.Status)' is not 'Bucket, captured <date>' or 'Bucket, applied, awaiting sweep'"
    }
    "Number '$($Row.Number)' is not I-###, cs###, Candidate, or Bucket"
}
function Get-WorkRowStage($Row) { if ($Row.Status -cmatch '^Stage ([1-6]),') { [int]$Matches[1] } else { $null } }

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

# cs020 D11: the ideas doc's bucket lines (every sub-bucket under ## Buckets), Candidate
# headings (### under ## Candidates), and the Last swept value.
function Get-IdeasBacklog([string]$IdeasPath) {
    $buckets = [System.Collections.Generic.List[string]]::new()
    $cands = [System.Collections.Generic.List[string]]::new()
    $swept = $null; $section = ""
    foreach ($line in @(Get-Content -LiteralPath $IdeasPath)) {
        if ($line -match '^## (.+)$') { $section = $Matches[1].Trim(); continue }
        if ($section -eq 'Buckets') {
            if ($null -eq $swept -and $line -match '^Last swept:\s*(.+)$') {
                $v = $Matches[1].Trim()
                $swept = if ($v -match '^(\d{4}-\d{2}-\d{2})') { $Matches[1] } elseif ($v -match '^never') { 'never' } else { $v }
            }
            if ($line -match '^- \d{4}-\d{2}-\d{2} \S+ \*\*(.+?)\*\*') { $buckets.Add($Matches[1].Trim().Replace('`', '')) }
        } elseif ($section -eq 'Candidates' -and $line -match '^### (.+)$') {
            $cands.Add($Matches[1].Trim().Replace('`', ''))
        }
    }
    [pscustomobject]@{ Buckets = @($buckets | Sort-Object); Candidates = @($cands | Sort-Object); Swept = $(if ($swept) { $swept } else { 'never' }) }
}

function Compare-Titles([string]$Repo, [string]$Item, [string[]]$Recorded, [string[]]$Observed) {
    $fmt = { param($xs) if ($xs.Count) { $xs -join ", " } else { "none" } }
    $onlyObs = @($Observed | Where-Object { $Recorded -cnotcontains $_ })
    $onlyRec = @($Recorded | Where-Object { $Observed -cnotcontains $_ })
    $note = (@(if ($onlyObs.Count) { "not recorded: " + ($onlyObs -join ", ") }
               if ($onlyRec.Count) { "not open in clone: " + ($onlyRec -join ", ") }) -join "; ")
    New-Row $Repo $Item "" (& $fmt $Recorded) (& $fmt $Observed) ([bool]($onlyObs.Count + $onlyRec.Count)) $note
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

$reg = Read-Registry $RegistryPath
$registry = @($reg.Repos)
$board = @(if (Test-Path -LiteralPath $BoardPath) { Read-BoardSources $BoardPath })

# Well-formed Open work rows only; malformed ones are reported and never counted.
$work = [System.Collections.Generic.List[object]]::new()
foreach ($w in $reg.Work) {
    $problem = Get-WorkRowProblem $w
    if ($problem) { New-Row $w.Repo "malformed" $w.Title "" "" $true "malformed Open work row $dash $problem" }
    else { $work.Add($w) }
}

foreach ($repo in $registry) {
    # Registry/board consistency (D9): no clone needed, so it runs before the guard.
    $rowsCs = @($work | Where-Object { $_.Repo -eq $repo.Repo -and $_.Number -cmatch '^cs\d{3}$' })
    $tasks = @($board | Where-Object { $_.Repo -eq $repo.Repo })
    foreach ($w in $rowsCs) {
        $t = @($tasks | Where-Object { $_.Cs -eq $w.Number } | Select-Object -First 1)
        $rs = Get-WorkRowStage $w
        if (-not $t.Count) { New-Row $repo.Repo $w.Number $w.Title (Format-Stage $rs) "" $true "registry/board: no board task"; continue }
        if ($t[0].Stage -ne $rs) {
            New-Row $repo.Repo $w.Number $w.Title (Format-Stage $rs) (Format-Stage $t[0].Stage) $true "registry/board: Open work row says stage $rs, board $($t[0].Key) says $($t[0].Stage)"
        }
    }
    $csNumbers = @($rowsCs | ForEach-Object { $_.Number })
    foreach ($t in @($tasks | Where-Object { $csNumbers -notcontains $_.Cs })) {
        New-Row $repo.Repo $t.Cs "" "" (Format-Stage $t.Stage) $true "registry/board: $($t.Key) has no Open work row"
    }

    $reason = Get-SkipReason $repo
    if ($reason) { New-Row $repo.Repo "-" "" "" "" $false "skipped $dash $reason"; continue }
    $docs = Join-Path $repo.Path "docs"
    if (-not (Test-Path -LiteralPath $docs)) { New-Row $repo.Repo "-" "" "" "" $false "no docs folder"; continue }

    # Stage 1: observed ids vs the strict "Open, stage 1" rows of the Open work table.
    $ideasFile = @(Get-ChildItem -LiteralPath $docs -Filter "*-ideas.md" -File | Select-Object -First 1)
    $observed = @(if ($ideasFile.Count) { Get-Stage1Ideas $ideasFile[0].FullName })
    $recorded = @($work | Where-Object { $_.Repo -eq $repo.Repo -and $_.Number -cmatch '^I-\d{3}$' -and $_.Status -ceq 'Open, stage 1' } |
        ForEach-Object { $_.Number } | Sort-Object)
    $differs = (($observed -join ",") -ne ($recorded -join ","))
    $note = ""
    if ($differs) {
        $onlyObs = @($observed | Where-Object { $recorded -notcontains $_ })
        $onlyRec = @($recorded | Where-Object { $observed -notcontains $_ })
        $note = (@(if ($onlyObs.Count) { "not recorded: " + ($onlyObs -join ", ") }
                   if ($onlyRec.Count) { "not open in clone: " + ($onlyRec -join ", ") }) -join "; ")
    }
    $fmt = { param($ids) if ($ids.Count) { $ids -join ", " } else { "none" } }
    New-Row $repo.Repo "stage-1" "" (& $fmt $recorded) (& $fmt $observed) $differs $note

    # D11: bucket lines, Candidates, Last swept.
    if ($ideasFile.Count) {
        $bl = Get-IdeasBacklog $ideasFile[0].FullName
        $recB = @($work | Where-Object { $_.Repo -eq $repo.Repo -and $_.Number -ceq 'Bucket' } | ForEach-Object { $_.Title.Replace('`', '') } | Sort-Object)
        $recC = @($work | Where-Object { $_.Repo -eq $repo.Repo -and $_.Number -ceq 'Candidate' } | ForEach-Object { $_.Title.Replace('`', '') } | Sort-Object)
        Compare-Titles $repo.Repo "bucket" $recB $bl.Buckets
        Compare-Titles $repo.Repo "candidates" $recC $bl.Candidates
        $recS = if ($repo.LastSwept) { $repo.LastSwept } else { "" }
        New-Row $repo.Repo "swept" "" $recS $bl.Swept ($recS -ne $bl.Swept) $(if ($recS) { "" } else { "repo table has no Last swept column" })
    }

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
