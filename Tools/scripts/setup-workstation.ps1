#Requires -Version 7
# setup-workstation.ps1 - make this workstation able to run the virtual agent, identically
# on every machine. Idempotent: re-run any time; unchanged items are skipped.
#   1. Prerequisites - git, claude.exe (checked, never installed; the fix is printed).
#   2. Shell         - Tools\user\shell\profile.ps1 -> $PROFILE (the single pwsh 7
#                      profile; an all-hosts profile.ps1 is removed); Windows PowerShell 5.1 profiles
#                      removed; Windows Terminal default profile -> PowerShell 7.
#   3. Claude Code   - Tools\user\claude\CLAUDE.md -> ~\.claude\CLAUDE.md.
#   4. Framework     - deploy-user.ps1 (skills, agents, rules), then verify-skills.ps1.
# Precedence (user policy, 2026-11-28): every workstation is Windows 11 under the same
# Microsoft account, and this configuration takes precedence - live files are overwritten
# from the canonicals with no backups (git history is the backup; the profile lives in
# OneDrive Documents, so backups would sync to every machine).
# Not handled: ~\.claude\settings.json (user-owned - see Docs\profile-change-log.md).
#
# New workstation, from Windows PowerShell or cmd:
#   winget install Microsoft.PowerShell Git.Git
#   (install Claude Code - https://claude.com/claude-code)
#   git clone https://github.com/mwp3141/mikes-virtual-agent "$HOME\source\repos\mikes-virtual-agent"
#   pwsh -File "$HOME\source\repos\mikes-virtual-agent\Tools\scripts\setup-workstation.ps1"
# then open a new pwsh tab and run pullagent (sync-workstation -Direction In), then runagent.
param([switch]$DryRun, [switch]$FromSync)   # -FromSync: called by sync-workstation -Direction In
$ErrorActionPreference = 'Stop'
$repo  = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$problems = @()

function Write-Step([string]$Text) { Write-Host "== $Text" -ForegroundColor Cyan }

function Install-File([string]$From, [string]$To) {
    if ((Test-Path $To) -and ((Get-FileHash $From).Hash -eq (Get-FileHash $To).Hash)) {
        Write-Host "   unchanged  $To"; return
    }
    if ($DryRun) { Write-Host "   would copy $From -> $To"; return }
    New-Item -ItemType Directory -Force -Path (Split-Path $To) | Out-Null
    Copy-Item $From $To -Force
    Write-Host "   deployed   $To"
}

# 1. Prerequisites
Write-Step 'Prerequisites'
foreach ($tool in @(
        @{ Name = 'git';        Fix = 'winget install Git.Git' },
        @{ Name = 'claude.exe'; Fix = 'install Claude Code - https://claude.com/claude-code' })) {
    $cmd = Get-Command $tool.Name -ErrorAction SilentlyContinue
    if ($cmd) { Write-Host "   found      $($tool.Name) ($($cmd.Source))" }
    else { $problems += "$($tool.Name) missing - $($tool.Fix)"; Write-Warning "$($tool.Name) missing" }
}

# 2. Shell
Write-Step 'Shell profile (PowerShell 7, $PROFILE)'
# $PROFILE (current user, current host) - the file `notepad $profile` opens.
Install-File (Join-Path $repo 'Tools\user\shell\profile.ps1') $PROFILE.CurrentUserCurrentHost
# An all-hosts profile.ps1 would load on top of it - none is kept (user, 2026-11-28).
if (Test-Path $PROFILE.CurrentUserAllHosts) {
    if ($DryRun) { Write-Host "   would remove $($PROFILE.CurrentUserAllHosts)" }
    else { Remove-Item $PROFILE.CurrentUserAllHosts -Force; Write-Host "   removed    $($PROFILE.CurrentUserAllHosts)" }
}

$winPsDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WindowsPowerShell'
Get-ChildItem $winPsDir -File -Filter '*profile.ps1*' -ErrorAction SilentlyContinue | ForEach-Object {
    if ($DryRun) { Write-Host "   would remove $($_.FullName)" }
    else { Remove-Item $_.FullName -Force; Write-Host "   removed    $($_.FullName)" }
}

Write-Step 'Windows Terminal default profile'
$pwshGuid = '{574e775e-4f2a-5b96-ac1e-a2962a402336}'   # WT's generated PowerShell 7 profile - stable across machines
$wt = Get-ChildItem "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal*\LocalState\settings.json" -ErrorAction SilentlyContinue |
      Select-Object -First 1
if (-not $wt) {
    $problems += 'Windows Terminal settings not found - open Windows Terminal once, then re-run'
    Write-Warning 'Windows Terminal settings.json not found'
}
else {
    $raw = Get-Content $wt.FullName -Raw
    if ($raw -match ('"defaultProfile"\s*:\s*"' + [regex]::Escape($pwshGuid) + '"')) { Write-Host '   unchanged  default is PowerShell 7' }
    elseif ($raw -notmatch '"defaultProfile"\s*:') {
        $problems += 'Windows Terminal has no defaultProfile key - set PowerShell as default in its Settings'
        Write-Warning 'no defaultProfile key in Windows Terminal settings'
    }
    elseif ($DryRun) { Write-Host '   would set  default -> PowerShell 7' }
    else {
        $raw -replace '("defaultProfile"\s*:\s*")[^"]*"', "`${1}$pwshGuid`"" | Set-Content $wt.FullName -NoNewline
        Write-Host '   set        default -> PowerShell 7'
    }
}

# 3. Claude Code
Write-Step 'Claude Code user instructions'
Install-File (Join-Path $repo 'Tools\user\claude\CLAUDE.md') (Join-Path $HOME '.claude\CLAUDE.md')

# 4. Framework
Write-Step 'Framework deployment'
if ($DryRun) { & (Join-Path $PSScriptRoot 'deploy-user.ps1') -DryRun }
else {
    & (Join-Path $PSScriptRoot 'deploy-user.ps1')
    & (Join-Path $PSScriptRoot 'verify-skills.ps1')
}

Write-Step 'Result'
if ($problems) { $problems | ForEach-Object { Write-Warning $_ }; Write-Host 'Fix the items above and re-run.' -ForegroundColor Yellow; exit 1 }
Write-Host "Workstation $env:COMPUTERNAME ready$(if ($DryRun) { ' (dry run - nothing changed)' })." -ForegroundColor Green
if (-not $FromSync) { Write-Host 'Next: pullagent, then runagent.' }
