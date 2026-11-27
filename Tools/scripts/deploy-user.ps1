# deploy-user.ps1 - byte-copy the framework's canonical user-level tree to its homes.
#   Tools\user\skills\<skill>\  -> ~\.agents\skills\<skill>\   (deployed skills, cs018)
#     ~\.claude\skills\<skill> is a directory junction to it, so Claude Code discovers it.
#     A legacy real folder there is replaced; an existing junction is deleted as a link only.
#     User-personal skills in ~\.claude\skills\ (no canonical) are never touched.
#   Tools\user\agents\*.md      -> ~\.agents\agents\           (personas; not Claude Code subagents)
#   Tools\user\rules\*.md       -> ~\.agents\rules\            (imported by ~\.claude\CLAUDE.md)
# Byte copies only (Copy-Item) - never Set-Content, which re-drifts line endings (cs008).
# Skills not in the canonical tree are left alone; a canonical skill's home folder is
# replaced wholesale so deleted files do not linger. Run verify-skills.ps1 afterwards.
param(
    [string]$CanonicalRoot = (Join-Path $PSScriptRoot "..\user"),
    [string]$SkillsHome = (Join-Path $env:USERPROFILE ".agents\skills"),
    [string]$LinkHome = (Join-Path $env:USERPROFILE ".claude\skills"),
    [string]$AgentsHome = (Join-Path $env:USERPROFILE ".agents\agents"),
    [string]$RulesHome = (Join-Path $env:USERPROFILE ".agents\rules"),
    [switch]$DryRun
)
$ErrorActionPreference = "Stop"

function Copy-Tree([string]$From, [string]$To) {
    if ($DryRun) { Write-Host "would deploy $From -> $To"; return }
    if (Test-Path $To) { Remove-Item -LiteralPath $To -Recurse -Force }
    New-Item -ItemType Directory -Force -Path (Split-Path $To) | Out-Null
    Copy-Item -LiteralPath $From -Destination $To -Recurse
    Write-Host "deployed $To"
}

function Set-SkillLink([string]$Link, [string]$Target) {
    $item = Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue
    if ($DryRun) {
        $was = if (-not $item) { "absent" } elseif ($item.LinkType) { $item.LinkType } else { "real folder" }
        Write-Host "would link $Link -> $Target ($was)"; return
    }
    if ($item) {
        if ($item.LinkType) { [IO.Directory]::Delete($Link, $false) }   # the link only - never its target
        else { Remove-Item -LiteralPath $Link -Recurse -Force }        # legacy copy-deploy folder
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $Link) | Out-Null
    New-Item -ItemType Junction -Path $Link -Target $Target | Out-Null
    Write-Host "linked $Link -> $Target"
}

function Copy-Files([string]$From, [string]$To) {
    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $To | Out-Null }
    Get-ChildItem -LiteralPath $From -Filter *.md -File | ForEach-Object {
        if ($DryRun) { Write-Host "would deploy $($_.FullName) -> $To" }
        else { Copy-Item -LiteralPath $_.FullName -Destination $To -Force; Write-Host "deployed $(Join-Path $To $_.Name)" }
    }
}

Get-ChildItem -LiteralPath (Join-Path $CanonicalRoot "skills") -Directory | ForEach-Object {
    $target = Join-Path $SkillsHome $_.Name
    Copy-Tree $_.FullName $target
    Set-SkillLink (Join-Path $LinkHome $_.Name) $target
}
Copy-Files (Join-Path $CanonicalRoot "agents") $AgentsHome
Copy-Files (Join-Path $CanonicalRoot "rules") $RulesHome
