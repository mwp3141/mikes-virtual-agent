#Requires -Version 7
<#
.SYNOPSIS
  Materializes the closed-change archive (cs016 D5).
.DESCRIPTION
  Recovers retired change files (Docs/cs*.md, Docs/cr*x*.md - CSs, plans,
  CRs) from git history into Docs\history\ and regenerates the archive's
  index README from the folder's contents. Idempotent: the same repo state
  yields the same archive bytes and the same README.

  -IndexOnly skips recovery (the close-time mode: the closing session moves
  the files, then runs this to regenerate the index).
.PARAMETER IndexOnly
  Regenerate the index README only; skip git-history recovery.
#>
[CmdletBinding()]
param(
    [switch]$IndexOnly,
    [string]$RepoRoot = (git rev-parse --show-toplevel)
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# The docs folder as the repo spells it (Docs\ or docs\).
$docsName = @(Get-ChildItem -LiteralPath $RepoRoot -Directory |
    Where-Object { $_.Name -ieq 'docs' } | Select-Object -First 1 -ExpandProperty Name)
$docsName = if ($docsName) { $docsName[0] } else { 'Docs' }
$historyDir = Join-Path $RepoRoot "$docsName/history"
New-Item -ItemType Directory -Force -Path $historyDir | Out-Null
$pathSpecs = @(':(icase)docs/cs*.md', ':(icase)docs/cr*x*.md')

if (-not $IndexOnly) {
    $delCommits = & git -C $RepoRoot log --all --diff-filter=D --format=%H -- @pathSpecs
    foreach ($commit in $delCommits) {
        $deleted = & git -C $RepoRoot show --diff-filter=D --name-only --format= $commit -- @pathSpecs |
            Where-Object { $_ -match '\S' }
        foreach ($deletedPath in $deleted) {
            $outPath = Join-Path $historyDir (Split-Path $deletedPath -Leaf)
            $spec = "$commit~1:$deletedPath"
            # Byte-faithful recovery: redirect at the cmd level - PowerShell's
            # pipeline re-encodes native output, cmd's > does not.
            $null = cmd /c "git -C ""$RepoRoot"" show ""$spec"" > ""$outPath"""
            if ($LASTEXITCODE -ne 0) { throw "recovery failed: $spec" }
        }
    }
}

# The index README: regenerated from the folder's contents.
$readme = Join-Path $historyDir 'README.md'
$files = @(Get-ChildItem -LiteralPath $historyDir -File -Filter '*.md' |
    Where-Object Name -ne 'README.md' |
    Sort-Object Name)

# Rows already in the index are the record: their title and Departed date are
# kept as written. Recomputing them is not stable - history from before a
# repo migration is gone from git, and a file-time fallback moves with every
# checkout or clone.
$existing = @{}
if (Test-Path -LiteralPath $readme) {
    foreach ($row in Get-Content -LiteralPath $readme -Encoding utf8) {
        if ($row -match '^\| \[([^\]]+)\]\([^)]+\) \| (.*) \| (\d{4}-\d{2}-\d{2}) \|$') {
            $existing[$Matches[1]] = @{ Title = $Matches[2]; Departed = $Matches[3] }
        }
    }
}
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('# Docs\history\ - the closed-change archive')
$lines.Add('')
$lines.Add('Change specs, plans, and change requests move here at close (cs016 D5 -')
$lines.Add('the move-and-index disposition amending cs006 D11''s delete-at-close).')
$lines.Add('This index regenerates wholesale via')
$lines.Add('`Tools\scripts\materialize-history.ps1` (full mode also materializes')
$lines.Add('older history from git on demand).')
$lines.Add('')
$lines.Add('| File | Title | Departed |')
$lines.Add('|---|---|---|')
foreach ($f in $files) {
    if ($existing.ContainsKey($f.Name)) {
        $title = $existing[$f.Name].Title
        $departed = $existing[$f.Name].Departed
    } else {
        $heading = Select-String -LiteralPath $f.FullName -Pattern '^# ' | Select-Object -First 1
        $title = if ($heading) { $heading.Line -replace '^#\s*', '' } else { $f.BaseName }
        # The departure date, first found of: the last commit that touched the
        # file's docs path (case-insensitive - repos use Docs\ or docs\); the
        # commit that added it to the archive; today (a close-time move not yet
        # committed). Once written, the row above keeps it.
        $departed = & git -C $RepoRoot log --all --format=%ad --date=short -1 -- ":(icase)docs/$($f.Name)"
        if (-not $departed) {
            $departed = & git -C $RepoRoot log --all --format=%ad --date=short --diff-filter=A -1 -- ":(icase)docs/history/$($f.Name)"
        }
        if (-not $departed) { $departed = (Get-Date).ToString('yyyy-MM-dd') }
    }
    $lines.Add("| [$($f.Name)]($($f.Name)) | $title | $departed |")
}
if ($files.Count -eq 0) {
    $lines.Add('')
    $lines.Add('*(empty - rows accrue at each close and on materialization)*')
}
Set-Content -LiteralPath $readme -Value $lines -Encoding utf8NoBOM
Write-Host "archive: $($files.Count) file(s); index regenerated"
