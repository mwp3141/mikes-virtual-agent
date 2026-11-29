# sync-workstation.ps1 - move the virtual agent between workstations through the remote.
#   -Direction In     fetch, follow the most recently pushed branch, fast-forward pull, then
#                     setup-workstation.ps1 to apply what was pulled.
#   -Direction Claim  commit the session lock alone as "sync: claim <host> <utc>" and push it,
#                     so every workstation sees who holds the agent.
#   -Direction Out    commit everything as "sync: depart <host> <utc>" and push.
# Two modes (cs019):
#   -Session  run by the virtual agent itself (virtual-agent-bootstrap: In before the lock
#             step, Claim after writing the lock, Out after clearing it). Never prompts and
#             never refuses where the bootstrap decides: In reports a lock instead of refusing,
#             and skips the pull on a dirty tree or an unreachable remote, continuing on the
#             local copy. Claim warns if its push fails. Out warns about other claude processes
#             and exits 1 loudly if the push fails.
#   manual    pullagent / pushagent, the fallback: interactive and refusing as before - In
#             refuses on this host's lock, a dirty tree, or a lock pulled from another host; Out
#             refuses on a held lock and asks when claude processes are running.
# The session lock (.state\session-lock.json: session_id, started, host) is the one tracked
# file in .state\ - it travels through the remote and names the host that holds it.
# Runs from any location (git -C against -RepoPath). First use on a new workstation: clone
# once by hand, then run -Direction In:
#   git clone https://github.com/mwp3141/mikes-virtual-agent "$HOME\source\repos\mikes-virtual-agent"
param(
    [Parameter(Mandatory)][ValidateSet('In', 'Out', 'Claim')][string]$Direction,
    [switch]$Session,
    [string]$RepoPath = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
)
$ErrorActionPreference = 'Stop'
$hostName = $env:COMPUTERNAME          # never $host - a PowerShell automatic variable
$lockRel = '.state/session-lock.json'
$lockPath = Join-Path $RepoPath '.state\session-lock.json'

function Invoke-Git {
    & git -C $RepoPath @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed (exit $LASTEXITCODE)" }
}

function Get-Stamp { (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') }

# $null, or { Host; Summary } for the lock present in the working tree.
function Get-Lock {
    if (-not (Test-Path $lockPath)) { return $null }
    try { $l = Get-Content $lockPath -Raw | ConvertFrom-Json }
    catch { return [pscustomobject]@{ Host = $null; Summary = "unreadable lock at $lockPath" } }
    $h = if ($l.host) { $l.host } else { $null }
    $shown = if ($h) { $h } else { 'unknown host (pre-cs019 lock)' }
    [pscustomobject]@{ Host = $h; Summary = "held by $shown since $($l.started) (session $($l.session_id))" }
}

if (-not (Test-Path (Join-Path $RepoPath '.git'))) { throw "No git repository at $RepoPath" }
$branch = & git -C $RepoPath branch --show-current

if ($Direction -eq 'In') {
    $lock = Get-Lock
    if ($lock) {
        $ours = (-not $lock.Host) -or ($lock.Host -eq $hostName)
        if (-not $Session -and $ours) {
            Write-Warning "Session lock present - $($lock.Summary). A virtual agent session is live here (or was not shut down); shut it down (goodbye) first."
            exit 1
        }
        Write-Warning "Session lock present before the pull - $($lock.Summary)."
    }
    $dirty = & git -C $RepoPath status --porcelain
    if ($dirty) {
        if (-not $Session) {
            Write-Warning 'Local uncommitted changes - Out was not run here last time. Resolve before pulling:'
            $dirty | Write-Host
            exit 1
        }
        Write-Warning 'Local uncommitted changes - skipping the pull, continuing on the local copy (the stranded work is left in place):'
        $dirty | Write-Host
        exit 0
    }
    try {
        Invoke-Git fetch --prune origin
        $latest = & git -C $RepoPath for-each-ref --sort=-committerdate `
                     --format='%(refname:lstrip=3)' refs/remotes/origin |
                  Where-Object { $_ -ne 'HEAD' } | Select-Object -First 1
        if ($latest -and $latest -ne $branch) {
            Write-Host "Switching $branch -> $latest (most recently pushed branch)"
            Invoke-Git switch $latest
        }
        Invoke-Git pull --ff-only
    }
    catch {
        if (-not $Session) { throw }
        Write-Warning "Pull failed - continuing on the local copy: $($_.Exception.Message)"
        exit 0
    }
    $lock = Get-Lock
    if ($lock) {
        if (-not $Session) {
            Write-Warning "Pulled a session lock - $($lock.Summary). That session is live (or was not shut down) on its host; refusing."
            exit 1
        }
        Write-Warning "Session lock after the pull - $($lock.Summary)."
    }
    # Apply what was pulled: profile, CLAUDE.md, and framework changes made on another workstation.
    & (Join-Path $RepoPath 'Tools\scripts\setup-workstation.ps1') -FromSync
    if ($LASTEXITCODE -ne 0) {
        Write-Warning 'setup-workstation reported problems - see above.'
        if (-not $Session) { exit 1 }
    }
    $newItems = @(Get-ChildItem (Join-Path $RepoPath 'inbox\internal') -File -Filter *.md -ErrorAction SilentlyContinue).Count
    Write-Host "In done on $hostName - $(& git -C $RepoPath log -1 --format='%h %s') - inbox: $newItems new" -ForegroundColor Green
    exit 0
}
elseif ($Direction -eq 'Claim') {
    if (-not (Test-Path $lockPath)) { throw "No session lock at $lockPath - write the lock before claiming." }
    Invoke-Git add -- $lockRel
    if (& git -C $RepoPath diff --cached --name-only -- $lockRel) {
        # Pathspec commit: only the lock, whatever else is dirty or staged.
        Invoke-Git commit -m "sync: claim $hostName $(Get-Stamp)" -- $lockRel
    }
    else { Write-Host 'Lock unchanged since the last commit - no claim commit.' }
    try { Invoke-Git push -u origin $branch }
    catch {
        Write-Warning "Claim committed locally but not pushed - other workstations cannot see it; the shutdown push carries it. $($_.Exception.Message)"
        exit 0
    }
    Write-Host "Claim pushed from $hostName - $branch at $(& git -C $RepoPath log -1 --format='%h')" -ForegroundColor Green
    exit 0
}
else {
    $lock = Get-Lock
    if ($lock) { Write-Warning "Session lock present - $($lock.Summary). Shut the agent down (goodbye) first."; exit 1 }
    $claude = @(Get-Process claude -ErrorAction SilentlyContinue)
    if ($Session) {
        $others = $claude.Count - 1     # the calling virtual agent session is one of them
        if ($others -gt 0) { Write-Warning "$others other claude process(es) running - a minion may still be writing; its files ride the next push." }
    }
    elseif ($claude.Count -gt 0) {
        Write-Warning "$($claude.Count) claude process(es) still running (a minion may still be writing)."
        if ((Read-Host 'Commit and push anyway? (y/N)') -ne 'y') { exit 1 }
    }
    if (& git -C $RepoPath status --porcelain) {
        Invoke-Git add -A
        Invoke-Git commit -m "sync: depart $hostName $(Get-Stamp)"
    }
    try { Invoke-Git push -u origin $branch }
    catch {
        if (-not $Session) { throw }
        Write-Warning "PUSH FAILED - committed locally on $hostName but not pushed; run pushagent once the remote is reachable. $($_.Exception.Message)"
        exit 1
    }
    Write-Host "Out done on $hostName - $branch pushed at $(& git -C $RepoPath log -1 --format='%h')" -ForegroundColor Green
    exit 0
}
