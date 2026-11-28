# sync-workstation.ps1 - move the virtual agent between workstations through the remote.
#   -Direction In   before the first activation on a workstation: fetch, follow the most
#                   recently pushed branch, fast-forward pull, then setup-workstation.ps1
#                   to apply what was pulled. Refuses on a held session
#                   lock or uncommitted local changes (Out was not run here last time).
#   -Direction Out  after the last shutdown on a workstation: commit everything as
#                   "sync: depart <host> <utc>" and push. Refuses on a held session lock;
#                   asks first when claude processes are still running (a minion may
#                   still be writing).
# Runs from any location (git -C against -RepoPath). The workstations are used one at a
# time - .state\ is gitignored, so the session lock does not travel between them.
# First use on a new workstation: clone once by hand, then run -Direction In:
#   git clone https://github.com/mwp3141/mikes-virtual-agent "$HOME\source\repos\mikes-virtual-agent"
param(
    [Parameter(Mandatory)][ValidateSet('In', 'Out')][string]$Direction,
    [string]$RepoPath = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
)
$ErrorActionPreference = 'Stop'

function Invoke-Git {
    & git -C $RepoPath @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed (exit $LASTEXITCODE)" }
}

function Test-LockHeld {
    $lock = Join-Path $RepoPath '.state\session-lock.json'
    if (-not (Test-Path $lock)) { return $false }
    Write-Warning "Session lock present - a virtual agent session is live (or was not shut down) on ${env:COMPUTERNAME}:"
    Get-Content $lock | Write-Host
    return $true
}

if (-not (Test-Path (Join-Path $RepoPath '.git'))) { throw "No git repository at $RepoPath" }

if ($Direction -eq 'In') {
    if (Test-LockHeld) { exit 1 }
    $dirty = & git -C $RepoPath status --porcelain
    if ($dirty) {
        Write-Warning 'Local uncommitted changes - Out was not run here last time. Resolve before pulling:'
        $dirty | Write-Host
        exit 1
    }
    Invoke-Git fetch --prune origin
    $latest = & git -C $RepoPath for-each-ref --sort=-committerdate `
                 --format='%(refname:lstrip=3)' refs/remotes/origin |
              Where-Object { $_ -ne 'HEAD' } | Select-Object -First 1
    $current = & git -C $RepoPath branch --show-current
    if ($latest -and $latest -ne $current) {
        Write-Host "Switching $current -> $latest (most recently pushed branch)"
        Invoke-Git switch $latest
    }
    Invoke-Git pull --ff-only
    # Apply what was pulled: profile, CLAUDE.md, and framework changes made on another workstation.
    & (Join-Path $RepoPath 'Tools\scripts\setup-workstation.ps1') -FromSync
    if ($LASTEXITCODE -ne 0) { Write-Warning 'setup-workstation reported problems - see above.'; exit 1 }
    $newItems = @(Get-ChildItem (Join-Path $RepoPath 'inbox\internal') -File -Filter *.md -ErrorAction SilentlyContinue).Count
    Write-Host "In done on $env:COMPUTERNAME - $(& git -C $RepoPath log -1 --format='%h %s') - inbox: $newItems new" -ForegroundColor Green
}
else {
    if (Test-LockHeld) { Write-Warning 'Shut the agent down (goodbye) first.'; exit 1 }
    $claude = @(Get-Process claude -ErrorAction SilentlyContinue)
    if ($claude.Count -gt 0) {
        Write-Warning "$($claude.Count) claude process(es) still running (a minion may still be writing)."
        if ((Read-Host 'Commit and push anyway? (y/N)') -ne 'y') { exit 1 }
    }
    $branch = & git -C $RepoPath branch --show-current
    if (& git -C $RepoPath status --porcelain) {
        Invoke-Git add -A
        $stamp = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
        Invoke-Git commit -m "sync: depart $env:COMPUTERNAME $stamp"
    }
    Invoke-Git push -u origin $branch
    Write-Host "Out done on $env:COMPUTERNAME - $branch pushed at $(& git -C $RepoPath log -1 --format='%h')" -ForegroundColor Green
}
