# test-sync-workstation.ps1 - cs019 sandbox test for Tools\scripts\sync-workstation.ps1.
# Builds a bare remote and two clones under $env:TEMP, fakes two hosts with COMPUTERNAME,
# and drives the real script. A stub setup-workstation.ps1 keeps the real setup from running.
# One-time script (portable-sdlc: build\migrations\cs###\), deleted at the cs019 close.
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$script = Join-Path $repo 'Tools\scripts\sync-workstation.ps1'
$root = Join-Path $env:TEMP "cs019-sync-test-$([guid]::NewGuid().ToString('N').Substring(0,8))"
$remote = Join-Path $root 'remote.git'
$A = Join-Path $root 'A'
$B = Join-Path $root 'B'
$failures = 0

function Invoke-TestGit([string]$Path) { $out = & git -C $Path @args 2>&1; if ($LASTEXITCODE -ne 0) { throw "git $args failed: $out" }; $out }
function Run([string]$HostName, [string]$Path, [string[]]$ScriptArgs) {
    $saved = $env:COMPUTERNAME
    $env:COMPUTERNAME = $HostName
    try {
        $out = & pwsh -NoProfile -File $script @ScriptArgs -RepoPath $Path *>&1 | Out-String
        [pscustomobject]@{ Code = $LASTEXITCODE; Out = $out }
    } finally { $env:COMPUTERNAME = $saved }
}
function Check([string]$Name, [bool]$Ok, [string]$Detail = '') {
    if ($Ok) { Write-Host "PASS  $Name" -ForegroundColor Green }
    else { Write-Host "FAIL  $Name`n$Detail" -ForegroundColor Red; $script:failures++ }
}
function Write-Lock([string]$Path, [string]$HostName) {
    New-Item -ItemType Directory -Force (Join-Path $Path '.state') | Out-Null
    @{ session_id = "test-$HostName"; started = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'); host = $HostName } |
        ConvertTo-Json | Set-Content (Join-Path $Path '.state\session-lock.json')
}
function Lock-Path([string]$Path) { Join-Path $Path '.state\session-lock.json' }

try {
    # --- sandbox: bare remote, seeded from A, cloned to B ---
    New-Item -ItemType Directory -Force $root | Out-Null
    & git init --bare -b main $remote 2>&1 | Out-Null
    & git clone $remote $A 2>&1 | Out-Null
    foreach ($c in @($A)) { Invoke-TestGit $c config user.name test | Out-Null; Invoke-TestGit $c config user.email test@example.invalid | Out-Null }
    Copy-Item (Join-Path $repo '.gitignore') (Join-Path $A '.gitignore')
    New-Item -ItemType Directory -Force (Join-Path $A 'Tools\scripts'), (Join-Path $A 'inbox\internal') | Out-Null
    Set-Content (Join-Path $A 'Tools\scripts\setup-workstation.ps1') 'exit 0'
    Set-Content (Join-Path $A 'inbox\internal\.gitkeep') ''
    Invoke-TestGit $A add -A | Out-Null; Invoke-TestGit $A commit -m seed | Out-Null; Invoke-TestGit $A push -u origin main | Out-Null
    & git clone $remote $B 2>&1 | Out-Null
    Invoke-TestGit $B config user.name test | Out-Null; Invoke-TestGit $B config user.email test@example.invalid | Out-Null

    # 1. In -Session on a clean tree
    $r = Run 'HOST-A' $A @('-Direction', 'In', '-Session')
    Check '1 In -Session clean pulls' ($r.Code -eq 0 -and $r.Out -match 'In done') $r.Out

    # 2. Claim commits only the lock and pushes
    Write-Lock $A 'HOST-A'
    Set-Content (Join-Path $A 'unrelated.txt') 'dirty'
    $r = Run 'HOST-A' $A @('-Direction', 'Claim')
    $files = (Invoke-TestGit $A show --name-only --format= HEAD) -join ','
    $subject = Invoke-TestGit $A log -1 --format=%s
    $remoteHead = (& git -C $remote rev-parse main); $aHead = Invoke-TestGit $A rev-parse HEAD
    Check '2 Claim commits only the lock, pushed' ($r.Code -eq 0 -and $files -eq '.state/session-lock.json' -and
        $subject -like 'sync: claim HOST-A *' -and $remoteHead -eq $aHead) "$($r.Out)`nfiles=$files subject=$subject"
    & git -C $A check-ignore -q .state/session-lock.json; $lockIgnored = ($LASTEXITCODE -eq 0)
    & git -C $A check-ignore -q .state/recent-workspaces.json; $rwIgnored = ($LASTEXITCODE -eq 0)
    Check '2b lock tracked, recent-workspaces ignored' (-not $lockIgnored -and $rwIgnored)

    # 3. Manual In on another host refuses after pulling the lock
    $r = Run 'HOST-B' $B @('-Direction', 'In')
    Check '3 manual In on B refuses, names HOST-A' ($r.Code -eq 1 -and $r.Out -match 'held by HOST-A') $r.Out

    # 4. In -Session on B reports the foreign lock and continues
    $r = Run 'HOST-B' $B @('-Direction', 'In', '-Session')
    Check '4 In -Session on B reports HOST-A, exit 0' ($r.Code -eq 0 -and $r.Out -match 'HOST-A') $r.Out

    # 5. Out -Session on A after the lock clear
    Remove-Item (Lock-Path $A)
    $r = Run 'HOST-A' $A @('-Direction', 'Out', '-Session')
    $subject = Invoke-TestGit $A log -1 --format=%s
    $inTree = Invoke-TestGit $A ls-tree HEAD .state/session-lock.json
    $remoteHead = (& git -C $remote rev-parse main); $aHead = Invoke-TestGit $A rev-parse HEAD
    Check '5 Out -Session depart pushed, lock deleted' ($r.Code -eq 0 -and $subject -like 'sync: depart HOST-A *' -and
        -not $inTree -and $remoteHead -eq $aHead) "$($r.Out)`nsubject=$subject tree=$inTree"

    # 6. Manual In on B with a foreign lock locally pulls the deletion
    $r = Run 'HOST-B' $B @('-Direction', 'In')
    Check '6 manual In on B pulls past foreign lock' ($r.Code -eq 0 -and -not (Test-Path (Lock-Path $B))) $r.Out

    # 7. In -Session on a dirty tree skips the pull
    $before = Invoke-TestGit $B rev-parse HEAD
    Set-Content (Join-Path $B 'stranded.txt') 'work'
    $r = Run 'HOST-B' $B @('-Direction', 'In', '-Session')
    $after = Invoke-TestGit $B rev-parse HEAD
    Check '7 In -Session dirty skips pull' ($r.Code -eq 0 -and $r.Out -match 'skipping the pull' -and $before -eq $after) $r.Out
    Remove-Item (Join-Path $B 'stranded.txt')

    # 8. Unreachable remote: Claim and In -Session warn and continue
    Invoke-TestGit $A remote set-url origin (Join-Path $root 'missing.git') | Out-Null
    $r = Run 'HOST-A' $A @('-Direction', 'In', '-Session')
    Check '8a In -Session unreachable continues' ($r.Code -eq 0 -and $r.Out -match 'continuing on the local copy') $r.Out
    Write-Lock $A 'HOST-A'
    $r = Run 'HOST-A' $A @('-Direction', 'Claim')
    Check '8b Claim unreachable commits locally' ($r.Code -eq 0 -and $r.Out -match 'not pushed' -and
        (Invoke-TestGit $A log -1 --format=%s) -like 'sync: claim HOST-A *') $r.Out

    # 9. Out -Session with an unreachable remote fails loudly
    Remove-Item (Lock-Path $A)
    $r = Run 'HOST-A' $A @('-Direction', 'Out', '-Session')
    Check '9 Out -Session unreachable exits 1 loudly' ($r.Code -eq 1 -and $r.Out -match 'PUSH FAILED') $r.Out

    # 10. Manual Out still refuses on a held lock and names the host
    Write-Lock $A 'HOST-A'
    $r = Run 'HOST-A' $A @('-Direction', 'Out')
    Check '10 Out refuses on held lock, names host' ($r.Code -eq 1 -and $r.Out -match 'held by HOST-A') $r.Out
}
finally {
    Remove-Item -Recurse -Force $root -ErrorAction SilentlyContinue
}
if ($failures) { Write-Host "$failures failure(s)" -ForegroundColor Red; exit 1 }
Write-Host 'All cs019 sync cases passed' -ForegroundColor Green
