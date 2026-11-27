# verify-skills.ps1 — canonical<->home verification + reference-integrity gate.
# Content-normalized: line endings never cause failures (cs004 D12).
param(
    [string]$CanonicalRoot = (Join-Path $PSScriptRoot "..\user\skills"),
    [string]$HomeSkillsRoot = (Join-Path $env:USERPROFILE ".agents\skills"),   # deployed home (cs018)
    [string]$LinkSkillsRoot = (Join-Path $env:USERPROFILE ".claude\skills"),   # per-skill junctions Claude Code loads
    [string]$RepoSkillsRoot = (Join-Path $PSScriptRoot "..\..\.claude\skills"),
    [switch]$Quiet
)
$ErrorActionPreference = "Stop"
function Get-NormHash([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    $text = [Text.Encoding]::UTF8.GetString($bytes) -replace "`r`n", "`n"
    $sha = [Security.Cryptography.SHA256]::Create()
    ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($text))) -replace "-", "").ToLower()
}
# Known-allowlisted references (documented, not dangling):
$allowlist = @(
    "exact/path/to/file.py",        # writing-plans Task-Structure template placeholder
    "tests/exact/path/to/test.py",  # writing-plans Task-Structure template placeholder
    "docs/history/"                 # portable-docs (cs005): the generic-project lowercase docs/ convention, describing any owned repo's layout - not a path in this repo
)
$fail = 0
# 1. Canonical <-> home, content-normalized, per file.
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object {
    $skill = $_.Name
    $homeDir = Join-Path $HomeSkillsRoot $skill
    if (-not (Test-Path $homeDir)) { Write-Host "MISSING in home: $skill"; $fail++; return }
    Get-ChildItem $_.FullName -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($_.FullName.IndexOf($skill) + $skill.Length).TrimStart("\")
        $homeFile = Join-Path $homeDir $rel
        if (-not (Test-Path $homeFile)) { Write-Host "MISSING file: $skill\$rel"; $fail++; return }
        if ((Get-NormHash $_.FullName) -ne (Get-NormHash $homeFile)) {
            Write-Host "MISMATCH: $skill\$rel"; $fail++
        }
    }
}
# 1b. Each canonical skill's Claude Code entry is a junction to its deployed home (cs018 D3).
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object {
    $link = Join-Path $LinkSkillsRoot $_.Name
    $want = [IO.Path]::GetFullPath((Join-Path $HomeSkillsRoot $_.Name)).TrimEnd("\")
    $item = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
    if (-not $item) { Write-Host "LINK missing: $($_.Name)"; $fail++; return }
    if ($item.LinkType -ne "Junction") { Write-Host "LINK not a junction: $($_.Name)"; $fail++; return }
    $got = [IO.Path]::GetFullPath(@($item.Target)[0]).TrimEnd("\")
    if ($got -ne $want) { Write-Host "LINK wrong target: $($_.Name) -> $got"; $fail++ }
}
# 2. Reference-integrity gate over every canonical SKILL.md.
$knownSkills = @{}
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object { $knownSkills[$_.Name] = $true }
Get-ChildItem $HomeSkillsRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object { $knownSkills[$_.Name] = $true }
Get-ChildItem $LinkSkillsRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object { $knownSkills[$_.Name] = $true }
if (Test-Path $RepoSkillsRoot) { Get-ChildItem $RepoSkillsRoot -Directory | ForEach-Object { $knownSkills[$_.Name] = $true } }
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object {
    $skill = $_.Name; $md = Join-Path $_.FullName "SKILL.md"
    if (-not (Test-Path $md)) { return }
    $text = Get-Content $md -Raw
    $refs = @([regex]::Matches($text, "skill://([a-z0-9-]+)") | ForEach-Object { $_.Groups[1].Value })
    $refs += @([regex]::Matches($text, '`([a-z0-9-]+/[a-zA-Z0-9._/\-]+)`') | ForEach-Object { $_.Groups[1].Value })
    foreach ($r in ($refs | Select-Object -Unique)) {
        if ($allowlist -contains $r) { continue }
        $head = ($r -split "/")[0]
        $isSkill = $knownSkills.ContainsKey($head)
        $isLocal = Test-Path (Join-Path $_.FullName $r)
        if (-not $isSkill -and -not $isLocal) {
            Write-Host "DANGLING in ${skill}: $r"; $fail++
        }
    }
}
# 3. Agent roster: registry <-> agent files, pairwise (cs008).
$agentsRoot = Join-Path $PSScriptRoot "..\user\agents"
$registryFile = Join-Path $agentsRoot "registry.md"
$registryRows = @{}
if (Test-Path $registryFile) {
    foreach ($line in (Get-Content $registryFile)) {
        if ($line -match '^\|\s*([a-z0-9-]+)\s*\|') {
            $name = $Matches[1]
            if ($name -eq "Agent" -or $name -match '^-+$') { continue }
            $cells = ($line.Trim() -replace '^\|', '' -replace '\|$', '') -split '\|'
            $registryRows[$name] = @{ Category = $cells[1].Trim() }
        }
    }
} else { Write-Host "MISSING: agent registry (registry.md)"; $fail++ }
$agentFiles = @(Get-ChildItem $agentsRoot -Filter *.md -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne "README.md" -and $_.Name -ne "registry.md" })
foreach ($a in $agentFiles) {
    $name = $a.BaseName
    if (-not $registryRows.ContainsKey($name)) { Write-Host "AGENT without registry row: $name"; $fail++; continue }
    $text = Get-Content $a.FullName -Raw
    $fname = if ($text -match '(?m)^name:\s*(.+)$') { $Matches[1].Trim() } else { "" }
    $fcat = if ($text -match '(?m)^category:\s*(.+)$') { $Matches[1].Trim() } else { "" }
    if ($fname -ne $name) { Write-Host "AGENT name mismatch: file '$name' vs frontmatter '$fname'"; $fail++ }
    if ($fcat -ne $registryRows[$name].Category) { Write-Host "CATEGORY mismatch: $name (registry '$($registryRows[$name].Category)' vs frontmatter '$fcat')"; $fail++ }
}
foreach ($name in ($registryRows.Keys | Where-Object { $agentFiles.BaseName -notcontains $_ })) {
    Write-Host "REGISTRY row without agent file: $name"; $fail++
}
if (-not $Quiet) { Write-Host "`nResult: $(if ($fail -eq 0) { 'GREEN' } else { "$fail finding(s)" })" }
if ($fail -eq 0) { exit 0 } else { exit 1 }
