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
