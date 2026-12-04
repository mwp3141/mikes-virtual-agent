# survey-launches.ps1 - cs022 D7: the check of minion launches against close-outs.
# Reads the activity log's launch tokens (launch: <label> <uuid> <utc>) and the
# launch-closed: lines, and matches each launch to a post in inbox\internal\ or
# inbox\internal\processed\ whose frontmatter carries session-id: <uuid>.
# READ-ONLY: never writes the log, the inbox, or anything else. Emits one object per
# launch token; run it in-process so the rows stay objects:
#   & .\Tools\scripts\survey-launches.ps1 | Where-Object Overdue | Format-Table -AutoSize
param(
    [string]$LogPath = (Join-Path $PSScriptRoot "..\..\logs\activity-log.md"),
    [string]$InboxPath = (Join-Path $PSScriptRoot "..\..\inbox\internal"),
    [double]$ThresholdHours = 24,
    [datetime]$Now = [datetime]::UtcNow
)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

if (-not (Test-Path -LiteralPath $LogPath)) { return }

$uuid = '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'
$tokenAt = '(?<![-\w])launch:'
$token = "$tokenAt\s+(?<label>\S+)\s+(?<id>$uuid)\s+(?<utc>\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ)"
$closedToken = "(?<![-\w])launch-closed:\s+(?<id>$uuid)"

# Session ids posted: the frontmatter of every post in the inbox and processed\.
$posted = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($dir in @($InboxPath, (Join-Path $InboxPath "processed"))) {
    if (-not (Test-Path -LiteralPath $dir)) { continue }
    foreach ($file in @(Get-ChildItem -LiteralPath $dir -Filter *.md -File)) {
        $lines = @(Get-Content -LiteralPath $file.FullName -TotalCount 40)
        if ($lines.Count -eq 0 -or $lines[0].Trim() -ne '---') { continue }
        for ($i = 1; $i -lt $lines.Count; $i++) {
            if ($lines[$i].Trim() -eq '---') { break }
            if ($lines[$i] -match "^session-id:\s*($uuid)\s*$") { [void]$posted.Add($Matches[1]) }
        }
    }
}

$logLines = @(Get-Content -LiteralPath $LogPath | ForEach-Object { $_.Replace('`', '') })

$closed = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($line in $logLines) { if ($line -match $closedToken) { [void]$closed.Add($Matches['id']) } }

foreach ($line in $logLines) {
    if ($line -notmatch $tokenAt) { continue }
    $at = [regex]::Match($line, $tokenAt).Index
    $purpose = $line.Substring(0, $at).Trim().TrimStart('-').Trim()
    if ($purpose.Length -gt 80) { $purpose = $purpose.Substring(0, 77) + "..." }
    if ($line -match $token) {
        $id = $Matches['id']
        $launched = [datetime]::Parse($Matches['utc'], [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::AdjustToUniversal -bor [Globalization.DateTimeStyles]::AssumeUniversal)
        $age = [math]::Round(($Now.ToUniversalTime() - $launched).TotalHours, 1)
        $state = if ($posted.Contains($id)) { "matched" } elseif ($closed.Contains($id)) { "closed" } else { "open" }
        [pscustomobject]@{ Label = $Matches['label']; SessionId = $id; Launched = $Matches['utc']
                           AgeHours = $age; State = $state
                           Overdue = ($state -eq "open" -and $age -gt $ThresholdHours); Purpose = $purpose }
    } else {
        [pscustomobject]@{ Label = (($line.Substring($at) -split '\s+') + @('', ''))[1]; SessionId = ""
                           Launched = ""; AgeHours = $null; State = "malformed"; Overdue = $false
                           Purpose = $purpose }
    }
}
