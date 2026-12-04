# test-survey-launches.ps1 - fixture harness for survey-launches.ps1 (cs022 D7).
# Builds a fixture activity log and inbox in the machine temp, runs the survey against
# them with a fixed clock (never the real log or inbox), asserts the rows.
param([switch]$Keep)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:failures = [System.Collections.Generic.List[string]]::new()
function Assert-True([bool]$Condition, [string]$Name) {
    if ($Condition) { Write-Host "PASS  $Name" }
    else { Write-Host "FAIL  $Name"; $script:failures.Add($Name) }
}

$survey = Join-Path $PSScriptRoot "survey-launches.ps1"
$scratch = Join-Path ([IO.Path]::GetTempPath()) "test-survey-launches"
if (Test-Path -LiteralPath $scratch) { Remove-Item -LiteralPath $scratch -Recurse -Force }
$inbox = Join-Path $scratch "inbox\internal"
New-Item -ItemType Directory -Force -Path (Join-Path $inbox "processed") | Out-Null

function Write-File([string]$Path, [string]$Text) {
    New-Item -ItemType Directory -Force -Path (Split-Path $Path) | Out-Null
    Set-Content -LiteralPath $Path -Value $Text -Encoding utf8
}
function Write-Post([string]$Path, [string]$SessionId) {
    Write-File $Path @"
---
category: internal
kind: session-summary
session: minion-fixture
session-id: $SessionId
status: new
---

# fixture
"@
}

$idInbox     = "11111111-1111-1111-1111-111111111111"
$idProcessed = "22222222-2222-2222-2222-222222222222"
$idYoung     = "33333333-3333-3333-3333-333333333333"
$idOld       = "44444444-4444-4444-4444-444444444444"
$idClosed    = "55555555-5555-5555-5555-555555555555"
$idBody      = "66666666-6666-6666-6666-666666666666"

Write-Post (Join-Path $inbox "internal-a.md") $idInbox
Write-Post (Join-Path $inbox "processed\internal-b.md") $idProcessed
# A post that names an id only in its body does not match.
Write-File (Join-Path $inbox "internal-c.md") "---`nsession: x`n---`n`nsession-id: $idBody"

$log = Join-Path $scratch "activity-log.md"
Write-File $log @"
# Activity log

## 2026-12-04

- Fired the extraction run in its own window. launch: minion-a $idInbox 2026-12-04T10:00:00Z
- Spawned the analyst. ``launch: minion-b $idProcessed 2026-12-04T11:00:00Z``
- Spawned a developer. launch: minion-c $idYoung 2026-12-04T20:00:00Z
- Spawned a developer long ago. launch: minion-d $idOld 2026-12-03T08:00:00Z
- Spawned a window the user abandoned. launch: minion-e $idClosed 2026-12-03T08:00:00Z
- Cleared on the user's word. launch-closed: $idClosed window closed by hand
- Spawned with a body-only match. launch: minion-f $idBody 2026-12-03T08:00:00Z
- Spawned with a broken token. launch: minion-g not-a-uuid
- A line without a token mentions the launch line in passing
"@

$now = [datetime]::Parse("2026-12-04T22:00:00Z").ToUniversalTime()
$rows = @(& $survey -LogPath $log -InboxPath $inbox -Now $now)
function Get-Row([string]$Label) { @($rows | Where-Object { $_.Label -eq $Label }) }

Assert-True ($rows.Count -eq 7) "seven token rows (no row for a line without a token)"
Assert-True ((Get-Row "minion-a")[0].State -eq "matched") "matched by a post in internal\"
Assert-True ((Get-Row "minion-b")[0].State -eq "matched") "matched by a post in processed\, backticks stripped"
$c = (Get-Row "minion-c")[0]
Assert-True ($c.State -eq "open" -and -not $c.Overdue -and $c.AgeHours -eq 2) "open, 2 h, not overdue"
$d = (Get-Row "minion-d")[0]
Assert-True ($d.State -eq "open" -and $d.Overdue -and $d.AgeHours -eq 38) "open, 38 h, overdue"
Assert-True ((Get-Row "minion-e")[0].State -eq "closed") "closed by launch-closed"
Assert-True ((Get-Row "minion-e")[0].Purpose -like "*abandoned*") "purpose is the line's text before the token"
Assert-True ((Get-Row "minion-f")[0].State -eq "open") "an id in a post body does not match"
Assert-True ((Get-Row "minion-g")[0].State -eq "malformed") "a broken token is malformed"
Assert-True ((Get-Row "minion-a")[0].SessionId -eq $idInbox) "the session id is carried"

$short = @(& $survey -LogPath $log -InboxPath $inbox -Now $now -ThresholdHours 1)
Assert-True ((@($short | Where-Object { $_.Label -eq "minion-c" }))[0].Overdue) "the threshold parameter applies"

$missing = @(& $survey -LogPath (Join-Path $scratch "none.md") -InboxPath $inbox -Now $now)
Assert-True ($missing.Count -eq 0) "a missing log gives no rows"

if (-not $Keep) { Remove-Item -LiteralPath $scratch -Recurse -Force }
if ($script:failures.Count) { Write-Host "`n$($script:failures.Count) FAILED"; exit 1 }
Write-Host "`nALL PASS"
