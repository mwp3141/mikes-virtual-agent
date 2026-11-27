# test-convert-to-brain.ps1 — fixture harness for convert-to-brain.ps1 (cs010).
# Builds a scratch source dir + vault in the machine temp, runs the converter
# against them (never the real inbox or vault), asserts outcomes. TDD red means:
# the converter does not yet carry the harness contract (-WorkspaceRoots).
param([switch]$Keep)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$script:failures = [System.Collections.Generic.List[string]]::new()
function Assert-True([bool]$Condition, [string]$Name) {
    if ($Condition) { Write-Host "PASS  $Name" }
    else { Write-Host "FAIL  $Name"; $script:failures.Add($Name) }
}
function Assert-Match([string]$Text, [string]$Pattern, [string]$Name) {
    Assert-True ($null -ne $Text -and $Text -match $Pattern) $Name
}
function Assert-NotMatch([string]$Text, [string]$Pattern, [string]$Name) {
    Assert-True ($null -ne $Text -and $Text -notmatch $Pattern) $Name
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$converter = Join-Path $PSScriptRoot "convert-to-brain.ps1"

$scratch = Join-Path ([IO.Path]::GetTempPath()) "test-convert-to-brain"
if (Test-Path -LiteralPath $scratch) { Remove-Item -LiteralPath $scratch -Recurse -Force }
$sourceDir = Join-Path $scratch "source"
$vaultDir = Join-Path $scratch "vault"
$wsRoot = Join-Path $scratch "workspaces"
New-Item -ItemType Directory -Force -Path $sourceDir, $vaultDir, $wsRoot | Out-Null

function Write-Post([string]$Name, [string]$Front, [string]$Body) {
    Set-Content -LiteralPath (Join-Path $sourceDir $Name) `
        -Value ("---`r`n$Front`r`n---`r`n`r`n$Body") -Encoding utf8
}

function Write-Post2([string]$Name, [string]$Front, [string]$Body) {
    Set-Content -LiteralPath (Join-Path $scratch "source2\$Name") `
        -Value ("---`r`n$Front`r`n---`r`n`r`n$Body") -Encoding utf8
}

# 1. kind-less session summary (the grandfathered shape)
Write-Post "internal-20261120T100000Z-fixtureproj.md" @"
category: internal
project: fixtureproj
session: sess-aaa
captured: 2026-11-20T10:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Fixture session one

Worked on EAT-1234 fixture things.
"@

# 2. kind'd session summary
Write-Post "internal-20261121T100000Z-fixtureproj.md" @"
category: internal
kind: session-summary
project: fixtureproj
session: sess-bbb
captured: 2026-11-21T10:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Fixture session two

More EAT-1234 fixture work.
"@

# 3. locationless session summary
Write-Post "internal-20261121T110000Z-locationless.md" @"
category: internal
kind: session-summary
project: locationless
session: sess-ccc
captured: 2026-11-21T11:00:00.000Z
agent: generic-analyst
status: ingested
"@ @"
# Locationless analysis test

A question-only session bound to no workspace.
"@

# 4. the artifact post (list-form, session resolves to note 1)
Write-Post "analysis-20261121T120000Z-fixtureproj-fixture-analysis.md" @"
category: internal
kind: analysis-report
project: fixtureproj
question: What does the fixture prove?
session: sess-aaa
captured: 2026-11-21T12:00:00.000Z
agent: generic-analyst
list: true
status: new
"@ @"
# Fixture analysis

## Question

What does the fixture prove?

## Method / scope

The harness fixtures only.

## Findings

EAT-1234 is referenced. The harness proves the artifact path.

## Options

- Keep the harness.
- Delete the harness.

## Recommendation

Keep it.

## Limitations

Fixture-only evidence.
"@

# 5. artifact with an unresolvable session id and no list flag
Write-Post "analysis-20261121T130000Z-locationless-unlinked.md" @"
category: internal
kind: analysis-report
project: locationless
question: Does the unresolvable session omit?
session: sess-zzz
captured: 2026-11-21T13:00:00.000Z
agent: generic-analyst
status: new
"@ @"
# Unlinked artifact test

The session property must be omitted, never invented.
"@

# 6. a workspace-bound session whose project folder is a real git repo with a remote
Write-Post "internal-20261121T140000Z-remoteproj.md" @"
category: internal
kind: session-summary
project: remoteproj
session: sess-ddd
captured: 2026-11-21T14:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Remote fixture session

Session in the remoteproj fixture repo.
"@

$repoDir = Join-Path $wsRoot "remoteproj"
New-Item -ItemType Directory -Force -Path $repoDir | Out-Null
git init -q $repoDir 2>$null
git -C $repoDir remote add origin https://example.com/fixture-remote.git 2>$null

# 7. dot-prefixed project via the explicit project value (cs012)
Write-Post "internal-20261121T150000Z-.dotproj.md" @"
category: internal
kind: session-summary
project: .dotproj
session: sess-eee
captured: 2026-11-21T15:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Dot-name fixture session

Session bound to the dot-prefixed workspace.
"@

# 8. dot-prefixed slug, kind-less (project derived from the filename)
Write-Post "internal-20261121T160000Z-.dotproj-derived.md" @"
category: internal
session: sess-fff
captured: 2026-11-21T16:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Dot-slug fixture session

No explicit project; the slug derives it.
"@

# 9. collision probe order: both collproj and .collproj exist; exact wins
Write-Post "internal-20261121T170000Z-collproj.md" @"
category: internal
kind: session-summary
project: .collproj
session: sess-ggg
captured: 2026-11-21T17:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Collision fixture session

The normalized name collides with a real undotted folder; exact wins.
"@

$dotDir = Join-Path $wsRoot ".dotproj"
New-Item -ItemType Directory -Force -Path $dotDir | Out-Null
git init -q $dotDir 2>$null
git -C $dotDir remote add origin https://example.com/fixture-dot-remote.git 2>$null

$exactDir = Join-Path $wsRoot "collproj"
New-Item -ItemType Directory -Force -Path $exactDir | Out-Null
git init -q $exactDir 2>$null

$dotDir2 = Join-Path $wsRoot ".collproj"
New-Item -ItemType Directory -Force -Path $dotDir2 | Out-Null
git init -q $dotDir2 2>$null

# 10. the artifact post (cs013): a preserved raw roster, the set-member case (cs014)
Write-Post "artifact-20261122T100000Z-locationless-fixture-roster.md" @"
category: internal
kind: artifact
project: locationless
title: Fixture Roster
summary: A preserved fixture roster proving the artifact transport path.
session: sess-ccc
captured: 2026-11-22T10:00:00.000Z
agent: opencode
status: new
"@ @"
FIXTURE ROSTER - RAW CONTENT

1. alpha
2. beta
3. gamma
"@

# 11. a second artifact post whose slug collides with fixture 10's
Write-Post "artifact-20261122T110000Z-locationless-fixture-roster.md" @"
category: internal
kind: artifact
project: locationless
title: Fixture Roster Impostor
summary: A second artifact whose slug collides; the note must not overwrite.
captured: 2026-11-22T11:00:00.000Z
agent: opencode
status: new
"@ @"
IMPOSTOR ROSTER - RAW CONTENT

1. delta
"@

# 12. the analysis post of the set (cs013): links the reference note via artifacts:
Write-Post "analysis-20261122T120000Z-locationless-fixture-set.md" @"
category: internal
kind: analysis-report
project: locationless
question: Does the set link resolve in-run?
session: sess-ccc
captured: 2026-11-22T12:00:00.000Z
agent: generic-analyst
artifacts:
  - "[[fixture-roster]]"
status: new
"@ @"
# Fixture set analysis

The analysis note links its artifact set.
"@

# 13. standalone artifact (cs014): unclaimed by any artifacts: list, session resolves
Write-Post "artifact-20261122T130000Z-fixtureproj-fixture-spec.md" @"
category: internal
kind: artifact
project: fixtureproj
session: sess-aaa
title: Fixture Spec
summary: A standalone fixture artifact carrying the analysis-report link shape.
captured: 2026-11-22T13:00:00.000Z
agent: opencode
status: new
"@ @"
FIXTURE SPEC - RAW CONTENT

1. one
2. two
"@

# 14. standalone artifact with no session id: the session property is omitted
Write-Post "artifact-20261122T140000Z-locationless-fixture-note.md" @"
category: internal
kind: artifact
project: locationless
title: Fixture Note
summary: A standalone artifact whose post carries no session id; the property is omitted, never invented.
captured: 2026-11-22T14:00:00.000Z
agent: opencode
status: new
"@ @"
FIXTURE NOTE - RAW CONTENT

Nothing to link home.
"@

$relSource = [IO.Path]::GetRelativePath($repoRoot, $sourceDir)
$relVault = [IO.Path]::GetRelativePath($repoRoot, $vaultDir)

function Invoke-Converter([string[]]$Arguments) {
    Push-Location $repoRoot
    try {
        $out = & pwsh -NoProfile -File $converter @Arguments 2>&1
        [pscustomobject]@{ Exit = $LASTEXITCODE; Out = ($out -join "`n") }
    }
    finally { Pop-Location }
}

# Run A - the backward-compatible invocation (no -WorkspaceRoots)
$runA = Invoke-Converter @("-Source", $relSource, "-Vault", $relVault)
Assert-True ($runA.Exit -eq 0) "run A (no WorkspaceRoots) exits 0"
Assert-Match $runA.Out 'session records: 7 written, 0 skipped' "run A converts the seven session fixtures"
Assert-Match $runA.Out 'analysis notes: 3 written, 0 skipped' "run A converts the three analysis fixtures"
Assert-Match $runA.Out 'artifact notes: 4 written, 0 skipped, 1 collision' "run A converts the artifact transport fixtures"

# Run B - the full harness contract (scratch workspace roots)
$runB = Invoke-Converter @("-Source", $relSource, "-Vault", $relVault, "-WorkspaceRoots", $wsRoot)
if ($runB.Exit -ne 0 -and $runB.Out -match "WorkspaceRoots") {
    Write-Host "RED (pre-implementation): the converter does not yet carry the harness contract (-WorkspaceRoots)."
}

# Run C - repeat of B: idempotency
$runC = Invoke-Converter @("-Source", $relSource, "-Vault", $relVault, "-WorkspaceRoots", $wsRoot)
Assert-True ($runC.Exit -eq 0) "run C (idempotency) exits 0"
Assert-Match $runC.Out 'session records: 0 written, 7 skipped' "run C skips existing session records"
Assert-Match $runC.Out 'analysis notes: 0 written, 3 skipped' "run C skips existing analysis notes (authored-once)"
Assert-Match $runC.Out 'artifact notes: 0 written, 4 skipped, 0 collisions' "run C skips existing seam files (identity binding)"

function Read-Note([string]$Name) {
    $p = Join-Path $vaultDir $Name
    if (Test-Path -LiteralPath $p) { return (Get-Content -LiteralPath $p -Raw) }
    return ""
}

# Session records
$n1 = Read-Note "internal-20261120T100000Z-fixtureproj.md"
Assert-Match $n1 '(?m)^  - session-record\s*$' "note 1 carries the session-record tag"
Assert-Match $n1 'workspace: "\[\[fixtureproj\]\]"' "note 1 binds workspace fixtureproj"
Assert-Match $n1 '(?m)^board-keys:\r?\n  - EAT-1234\s*$' "note 1 mines board key EAT-1234"
$n2 = Read-Note "internal-20261121T100000Z-fixtureproj.md"
Assert-Match $n2 '(?m)^  - session-record\s*$' "note 2 carries the session-record tag"
$n6 = Read-Note "internal-20261121T140000Z-remoteproj.md"
Assert-Match $n6 'workspace: "\[\[remoteproj\]\]"' "note 6 binds workspace remoteproj"

# Artifact notes
$a4 = Read-Note "analysis-20261121T120000Z-fixtureproj-fixture-analysis.md"
Assert-Match $a4 '(?m)^  - analysis-report\s*$' "artifact 4 carries the standalone analysis-report tag"
Assert-NotMatch $a4 '(?m)^  - list\s*$' "the list flag line retires (fixture 4)"
Assert-Match $a4 '(?m)^question: What does the fixture prove\?\s*$' "artifact 4 copies the question"
Assert-Match $a4 'workspace: "\[\[fixtureproj\]\]"' "artifact 4 derives workspace from project"
Assert-Match $a4 'session: "\[\[internal-20261120T100000Z-fixtureproj\]\]"' "artifact 4 resolves session id to the session-record note"
Assert-Match $a4 '(?m)^source: .+/analysis-20261121T120000Z-fixtureproj-fixture-analysis\.md\s*$' "artifact 4 carries source provenance"
Assert-Match $a4 '(?m)^agent: generic-analyst\s*$' "artifact 4 records the authoring agent"
Assert-Match $a4 '(?m)^board-keys:\r?\n  - EAT-1234\s*$' "artifact 4 mines board keys from its body"
Assert-Match $a4 '(?m)^# Fixture analysis\s*$' "artifact 4 body verbatim (H1 intact)"
Assert-Match $a4 '(?m)^## Findings\s*$' "artifact 4 body verbatim (Findings intact)"
Assert-NotMatch $a4 '(?m)^status:' "artifact 4 never carries inbox lifecycle state"

$a5 = Read-Note "analysis-20261121T130000Z-locationless-unlinked.md"
Assert-Match $a5 '(?m)^  - analysis-report\s*$' "artifact 5 carries the standalone analysis-report tag"
Assert-NotMatch $a5 '(?m)^  - list\s*$' "artifact 5 has no list tag"
Assert-NotMatch $a5 '(?m)^session:' "artifact 5 omits the unresolvable session property"
Assert-Match $a5 'workspace: "\[\[locationless\]\]"' "artifact 5 binds the locationless workspace"

# cs013: the artifact transport path
$seamPath = Join-Path $vaultDir "artifacts\artifact-20261122T100000Z-locationless-fixture-roster.md"
$seamRaw = if (Test-Path -LiteralPath $seamPath) { Get-Content -LiteralPath $seamPath -Raw } else { "" }
$postRaw = Get-Content -LiteralPath (Join-Path $sourceDir "artifact-20261122T100000Z-locationless-fixture-roster.md") -Raw
$expectedBody = [regex]::Match($postRaw, "(?s)\A---\r?\n.*?\r?\n---\r?\n(.*)\z").Groups[1].Value
Assert-True ($seamRaw -eq $expectedBody) "seam file preserves the artifact body byte-identical"
Assert-Match $runA.Out 'COLLISION: reference note fixture-roster\.md already exists' "collision reports loudly"
$rn = Read-Note "fixture-roster.md"
Assert-Match $rn '(?m)^  - artifact-summary\s*$' "reference note carries the artifact-summary tag"
Assert-Match $rn 'artifact: "\[\[artifact-20261122T100000Z-locationless-fixture-roster\]\]"' "reference note links its seam file"
Assert-Match $rn '(?m)^source: .+/artifact-20261122T100000Z-locationless-fixture-roster\.md\s*$' "reference note carries the transport lineage as source"
Assert-Match $rn '(?m)^# Fixture Roster\s*$' "reference note H1 is the authored title"
Assert-Match $rn '(?m)^A preserved fixture roster proving the artifact transport path\.\s*$' "reference note body is the authored summary"
Assert-NotMatch $rn 'Impostor' "collision never overwrites the existing reference note"
Assert-NotMatch $rn '(?m)^workspace:' "set-member reference note carries no workspace (anchored via the analysis report)"
Assert-Match $rn 'session: "\[\[internal-20261121T110000Z-locationless\]\]"' "set-member reference note resolves its creating session"
$a12 = Read-Note "analysis-20261122T120000Z-locationless-fixture-set.md"
Assert-Match $a12 '(?m)^artifacts:\r?\n  - "\[\[fixture-roster\]\]"\s*$' "analysis note carries the artifacts list property (Q5)"
Assert-Match $a12 'session: "\[\[internal-20261121T110000Z-locationless\]\]"' "analysis note of the set still resolves its session"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir "fixture-roster-impostor.md"))) "the colliding artifact writes no second reference note"

# cs014: the standalone reference note matches the analysis-report shape
$rs = Read-Note "fixture-spec.md"
Assert-Match $rs 'workspace: "\[\[fixtureproj\]\]"' "standalone reference note binds the workspace (analysis-report shape)"
Assert-Match $rs 'session: "\[\[internal-20261120T100000Z-fixtureproj\]\]"' "standalone reference note resolves its creating session"
Assert-Match $rs 'artifact: "\[\[artifact-20261122T130000Z-fixtureproj-fixture-spec\]\]"' "standalone reference note links its seam file"
$ru = Read-Note "fixture-note.md"
Assert-Match $ru 'workspace: "\[\[locationless\]\]"' "id-less standalone reference note still binds its workspace"
Assert-NotMatch $ru '(?m)^session:' "id-less artifact omits the session property (never invented)"

# Locationless workspace note
$ll = Read-Note "locationless.md"
Assert-Match $ll '(?m)^  - workspace\s*$' "locationless note carries the workspace tag"
Assert-Match $ll '(?m)^kind: locationless\s*$' "locationless note kind is locationless (set by the binding)"
Assert-NotMatch $ll '(?m)^path:' "locationless note has no path property"
Assert-NotMatch $ll '(?m)^repo:' "locationless note has no repo link"
Assert-Match $ll '(?m)^- Binding: by question . no location\.?\s*$' "locationless body states the binding in place of the Path line"
Assert-NotMatch $ll '(?m)^- Path:' "locationless body carries no Path line"
Assert-Match $ll '(?m)^sessions: 1\s*$' "locationless note counts its own session records"
Assert-Match $ll '\[\[internal-20261121T110000Z-locationless\|Locationless analysis test\]\]' "locationless recent-sessions lists its session"
Assert-NotMatch $ll 'analysis-20261121T130000Z-locationless-unlinked' "locationless recent-sessions excludes artifact posts"

# fixtureproj workspace note
$fp = Read-Note "fixtureproj.md"
Assert-Match $fp '(?m)^kind: folder\s*$' "fixtureproj note kind is folder (probe found no folder)"
Assert-Match $fp '(?m)^sessions: 2\s*$' "fixtureproj count is not inflated by the locationless record"
Assert-Match $fp '(?m)^last-used: 2026-11-21T10:00:00\.000Z\s*$' "fixtureproj last-used excludes artifact captureds"
Assert-Match $ll '(?m)^last-used: 2026-11-21T11:00:00\.000Z\s*$' "locationless last-used is its own session's"

# Repo note (the rename)
$rn = Read-Note "repo-remoteproj.md"
Assert-Match $rn '(?m)^  - ea-entity/repo\s*$' "repo note carries the renamed ea-entity/repo tag"
Assert-NotMatch $rn '(?m)^  - ea/repo\s*$' "repo note no longer carries the old ea/repo tag"
Assert-Match $rn '(?m)^remote: https://example\.com/fixture-remote\.git\s*$' "repo note anchors the remote"

# Dot-name normalization (cs012)
$dp = Read-Note "dotproj.md"
Assert-Match $dp '(?m)^kind: repo\s*$' "dotproj note kind is repo (dotted folder found via the fallback probe)"
Assert-Match $dp '(?m)^path: .+\\\.dotproj\s*$' "dotproj path is the true dotted folder"
Assert-Match $dp 'repo: "\[\[repo-dotproj\]\]"' "dotproj note links its repo note"
Assert-Match $dp '(?m)^sessions: 2\s*$' "dotproj count unifies explicit and slug-derived records"
$rdp = Read-Note "repo-dotproj.md"
Assert-Match $rdp '(?m)^remote: https://example\.com/fixture-dot-remote\.git\s*$' "dotproj repo note anchors the true dotted remote"
$n7 = Read-Note "internal-20261121T150000Z-.dotproj.md"
Assert-Match $n7 'workspace: "\[\[dotproj\]\]"' "note 7 binds the normalized workspace"
Assert-Match $n7 '(?m)^project: dotproj\s*$' "note 7 carries the normalized project"
$n8 = Read-Note "internal-20261121T160000Z-.dotproj-derived.md"
Assert-Match $n8 'workspace: "\[\[dotproj\]\]"' "note 8 (slug-derived) binds the normalized workspace"
Assert-NotMatch $n8 '(?m)^project:' "note 8 omits the absent project property (never invented)"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir ".dotproj.md"))) "no dot-named workspace note is created"
$cp = Read-Note "collproj.md"
Assert-Match $cp '(?m)^path: .+\\collproj\s*$' "collision probe: the exact-match folder wins"
Assert-NotMatch $cp 'path: .+\\\.collproj' "collision probe: the dotted folder does not win"
Assert-NotMatch $cp '(?m)^repo:' "collision exact-match folder carries no remote, so no repo link"

# Index
$idx = Read-Note "index.md"
Assert-Match $idx '(?m)^- `ea-entity/repo`: 2\s*$' "index counts the renamed repo family"
Assert-Match $idx '(?m)^- `analysis-report`: 3\s*$' "index counts the standalone analysis-report row"
Assert-Match $idx '(?m)^- `artifact-summary`: 3\s*$' "index counts the reference notes"
Assert-Match $idx '(?m)^- Artifacts: 4\s*$' "index counts the seam files"
Assert-NotMatch $idx '(?m)^- `reference/analysis-report`:' "the reference-prefixed count row retires"
Assert-NotMatch $idx '(?m)^- `reference/unfiled`:' "the unfiled count row retires"
Assert-NotMatch $idx '(?m)^- `list`:' "the list count row retires"
Assert-NotMatch $idx '(?m)^- `research-report`: ' "index no longer counts the retired research-report"
Assert-NotMatch $idx '(?m)^- `reference`: ' "index has no bare reference key"
Assert-Match $idx '\[\[locationless\]\] - locationless, last-used' "index workspace directory lists locationless"
Assert-Match $idx '\[\[dotproj\]\] - repo, last-used' "index workspace directory lists dotproj as repo"

# --- cs012: the dot-name migration mode ---

$sourceDir2 = Join-Path $scratch "source2"
$vaultDir2 = Join-Path $scratch "vault2"
$wsRoot2 = Join-Path $scratch "workspaces2"
New-Item -ItemType Directory -Force -Path $sourceDir2, $vaultDir2, $wsRoot2 | Out-Null

$dotWs2 = Join-Path $wsRoot2 ".dotws"
New-Item -ItemType Directory -Force -Path $dotWs2 | Out-Null
git init -q $dotWs2 2>$null
git -C $dotWs2 remote add origin https://example.com/fixture-dotws.git 2>$null

function Write-VaultNote([string]$Name, [string]$Content) {
    Set-Content -LiteralPath (Join-Path $vaultDir2 $Name) -Value $Content -NoNewline -Encoding utf8
}

function Read-Note2([string]$Name) {
    $p = Join-Path $vaultDir2 $Name
    if (Test-Path -LiteralPath $p) { return (Get-Content -LiteralPath $p -Raw) }
    return ""
}

# The hidden dot-named workspace note (the pre-fix derivation: kind folder, no path)
Write-VaultNote ".dotws.md" ((@(
    "---", "tags:", "  - workspace", "first-captured: 2026-11-21T18:00:00.000Z",
    "kind: folder", "last-used: 2026-11-21T18:00:00.000Z", "sessions: 1", "---", "",
    "# .dotws", "",
    "## Operational", "",
    "- Path: not present on this machine",
    "- Launch history: first captured 2026-11-21T18:00:00.000Z, last used 2026-11-21T18:00:00.000Z, 1 session record(s).",
    "", "## Recent sessions", "",
    "- [[internal-20261121T180000Z-dotws-a|Dot-side session A]]"
) -join "`n") + "`n")

# The phantom dot-stripped note (derived from a dot-dropped artifact slug)
Write-VaultNote "dotws.md" ((@(
    "---", "tags:", "  - workspace", "first-captured: 2026-11-21T19:00:00.000Z",
    "kind: folder", "last-used: 2026-11-21T19:00:00.000Z", "sessions: 1", "---", "",
    "# dotws", "",
    "## Operational", "",
    "- Path: not present on this machine",
    "- Launch history: first captured 2026-11-21T19:00:00.000Z, last used 2026-11-21T19:00:00.000Z, 1 session record(s).",
    "", "## Recent sessions", "",
    "- [[internal-20261121T190000Z-dotws-b|Dot-side session B]]"
) -join "`n") + "`n")

# The dot-named repo note, carrying one curated Relationships line
Write-VaultNote "repo-.dotws.md" ((@(
    "---", "tags:", "  - ea-entity/repo", "remote: https://example.com/fixture-dotws.git", "---", "",
    "# .dotws", "",
    "## Characteristics", "",
    "- Remote: https://example.com/fixture-dotws.git",
    "- Board keys: none recorded",
    "- Key docs: none recorded.",
    "", "## Relationships", "",
    "- Realizes (Application/Component): none recorded.",
    "- Serves (Domain): fixture domain.",
    "- Built on (Software): none recorded."
) -join "`n") + "`n")

# Session record bound to the dot-side (converted; its source post still exists below)
Write-VaultNote "internal-20261121T180000Z-dotws-a.md" ((@(
    "---", "tags:", "  - session-record", "project: .dotws", "session: sess-hhh",
    "captured: 2026-11-21T18:00:00.000Z", "agent: opencode",
    "workspace: `"[[.dotws]]`"", "---", "",
    "# Dot-side session A", "",
    "Bound to the hidden dot-named workspace."
) -join "`n") + "`n")

# Session record bound to the phantom side
Write-VaultNote "internal-20261121T190000Z-dotws-b.md" ((@(
    "---", "tags:", "  - session-record", "project: dotws", "session: sess-iii",
    "captured: 2026-11-21T19:00:00.000Z", "agent: opencode",
    "workspace: `"[[dotws]]`"", "---", "",
    "# Dot-side session B", "",
    "Bound to the phantom dot-stripped workspace."
) -join "`n") + "`n")

# Analysis artifact pointing at the dot-side (exercises the Q6 frontmatter-only ruling)
Write-VaultNote "analysis-20261121T200000Z-dotws.md" ((@(
    "---", "tags:", "  - reference/analysis-report", "question: fixture migration question",
    "workspace: `"[[.dotws]]`"", "captured: 2026-11-21T20:00:00.000Z", "agent: generic-analyst",
    "---", "",
    "# Fixture migration analysis", "",
    "## Findings", "",
    "The authored body must survive the relink untouched."
) -join "`n") + "`n")

# The source corpus mirrors the live inbox: every converted record's post still exists
Write-Post2 "internal-20261121T180000Z-dotws-a.md" @"
category: internal
kind: session-summary
project: .dotws
session: sess-hhh
captured: 2026-11-21T18:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Dot-side session A

Bound to the hidden dot-named workspace.
"@

Write-Post2 "internal-20261121T190000Z-dotws-b.md" @"
category: internal
kind: session-summary
project: dotws
session: sess-iii
captured: 2026-11-21T19:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Dot-side session B

Bound to the phantom dot-stripped workspace.
"@

Write-Post2 "internal-20261121T210000Z-dotws.md" @"
category: internal
kind: session-summary
project: .dotws
session: sess-jjj
captured: 2026-11-21T21:00:00.000Z
agent: opencode
status: ingested
"@ @"
# Post-migration fixture session

The pipeline derives dotws from this after the migration.
"@

$relSource2 = [IO.Path]::GetRelativePath($repoRoot, $sourceDir2)
$relVault2 = [IO.Path]::GetRelativePath($repoRoot, $vaultDir2)

# Migration DryRun - reports the acts, writes nothing
$migDry = Invoke-Converter @("-Source", $relSource2, "-Vault", $relVault2, "-WorkspaceRoots", $wsRoot2, "-MigrateDotNames", "-DryRun")
Assert-True ($migDry.Exit -eq 0) "migration DryRun exits 0"
Assert-Match $migDry.Out 'dotws' "migration DryRun reports the dot-name family"
Assert-True (Test-Path -LiteralPath (Join-Path $vaultDir2 ".dotws.md")) "migration DryRun leaves the dot-named note in place"
Assert-True (Test-Path -LiteralPath (Join-Path $vaultDir2 "repo-.dotws.md")) "migration DryRun leaves the dot-named repo note in place"

# The real migration run (falls through to the normal pipeline)
$mig = Invoke-Converter @("-Source", $relSource2, "-Vault", $relVault2, "-WorkspaceRoots", $wsRoot2, "-MigrateDotNames")
Assert-True ($mig.Exit -eq 0) "migration run exits 0"
Assert-Match $mig.Out 'dot-name migration' "migration run reports completion"

$mw = Read-Note2 "dotws.md"
Assert-Match $mw '(?m)^kind: repo\s*$' "migrated workspace note kind is repo (dotted folder found)"
Assert-Match $mw '(?m)^path: .+\\\.dotws\s*$' "migrated workspace path is the true dotted folder"
Assert-Match $mw 'repo: "\[\[repo-dotws\]\]"' "migrated workspace links the renamed repo note"
Assert-Match $mw '(?m)^sessions: 3\s*$' "migrated workspace count unifies both sides plus the post"
Assert-Match $mw '\[\[internal-20261121T190000Z-dotws-b\|Dot-side session B\]\]' "migrated recent sessions include the phantom-side record"
Assert-Match $mw '\[\[internal-20261121T180000Z-dotws-a\|Dot-side session A\]\]' "migrated recent sessions include the relinked dot-side record"

$mr = Read-Note2 "repo-dotws.md"
Assert-Match $mr '(?m)^remote: https://example\.com/fixture-dotws\.git\s*$' "renamed repo note anchors the true remote"
Assert-Match $mr '(?m)^# dotws\s*$' "renamed repo note H1 is the normalized name"
Assert-Match $mr '(?m)^- Serves \(Domain\): fixture domain\.\s*$' "renamed repo note preserves the curated Relationships line"

Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir2 ".dotws.md"))) "the dot-named workspace note is retired"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir2 "repo-.dotws.md"))) "the dot-named repo note is retired"

$ma = Read-Note2 "internal-20261121T180000Z-dotws-a.md"
Assert-Match $ma 'workspace: "\[\[dotws\]\]"' "dot-side session record relinked to the normalized workspace"
Assert-Match $ma '(?m)^project: dotws\s*$' "dot-side session record project normalized"
Assert-Match $ma '(?m)^# Dot-side session A\s*$' "relinked record body untouched"

$mart = Read-Note2 "analysis-20261121T200000Z-dotws.md"
Assert-Match $mart 'workspace: "\[\[dotws\]\]"' "artifact frontmatter relinked (Q6 ruling)"
Assert-Match $mart '(?m)^The authored body must survive the relink untouched\.\s*$' "artifact authored body untouched"

# Idempotency - a second migration run is a no-op
$mig2 = Invoke-Converter @("-Source", $relSource2, "-Vault", $relVault2, "-MigrateDotNames")
Assert-True ($mig2.Exit -eq 0) "migration re-run exits 0"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir2 ".dotws.md"))) "migration re-run regenerates no dot-named note"
Assert-Match (Read-Note2 "dotws.md") '(?m)^sessions: 3\s*$' "migration re-run leaves the unified count intact"

# --- cs013: the taxonomy migration mode ---

$sourceDir3 = Join-Path $scratch "source3"
$vaultDir3 = Join-Path $scratch "vault3"
New-Item -ItemType Directory -Force -Path $sourceDir3, $vaultDir3, (Join-Path $vaultDir3 ".obsidian") | Out-Null

function Write-VaultNote3([string]$Name, [string]$Content) {
    Set-Content -LiteralPath (Join-Path $vaultDir3 $Name) -Value $Content -NoNewline -Encoding utf8
}
function Read-Note3([string]$Name) {
    $p = Join-Path $vaultDir3 $Name
    if (Test-Path -LiteralPath $p) { return (Get-Content -LiteralPath $p -Raw) }
    return ""
}

Write-VaultNote3 "analysis-20261122T130000Z-ws3-first.md" ((@(
    "---", "tags:", "  - reference/analysis-report", "question: q one",
    "workspace: `"[[ws3]]`"", "captured: 2026-11-22T13:00:00.000Z", "agent: generic-analyst",
    "---", "", "# First", "", "Body one."
) -join "`n") + "`n")

Write-VaultNote3 "analysis-20261122T140000Z-ws3-second.md" ((@(
    "---", "tags:", "  - reference/analysis-report", "  - list", "question: q two",
    "workspace: `"[[ws3]]`"", "captured: 2026-11-22T14:00:00.000Z", "agent: generic-analyst",
    "---", "", "# Second", "", "The body mentions #list and has a list:",
    "", "- list", "- item two"
) -join "`n") + "`n")

Set-Content -LiteralPath (Join-Path $vaultDir3 ".obsidian\graph.json") -Value (@{
    "collapse-filter" = $false; "search" = "-file:index"; "showTags" = $false;
    "colorGroups" = @(
        @{ query = "tag:#ea-entity/repo "; color = @{ a = 1; rgb = 14701138 } }
        @{ query = "tag:#reference"; color = @{ a = 1; rgb = 5431378 } }
    )
} | ConvertTo-Json -Depth 10) -NoNewline -Encoding utf8

$relSource3 = [IO.Path]::GetRelativePath($repoRoot, $sourceDir3)
$relVault3 = [IO.Path]::GetRelativePath($repoRoot, $vaultDir3)

# DryRun - reports the acts, writes nothing
$migDry3 = Invoke-Converter @("-Source", $relSource3, "-Vault", $relVault3, "-MigrateTaxonomy", "-DryRun")
Assert-True ($migDry3.Exit -eq 0) "taxonomy migration DryRun exits 0"
Assert-Match $migDry3.Out 'would retag: analysis-20261122T130000Z-ws3-first\.md' "migration DryRun reports the retag act"
Assert-Match $migDry3.Out 'would retag: analysis-20261122T140000Z-ws3-second\.md' "migration DryRun reports the second retag"
Assert-Match $migDry3.Out 'would update: \.obsidian\\graph\.json' "migration DryRun reports the graph edit"
Assert-Match (Read-Note3 "analysis-20261122T130000Z-ws3-first.md") 'reference/analysis-report' "migration DryRun leaves the first note in place"
Assert-Match (Get-Content -LiteralPath (Join-Path $vaultDir3 ".obsidian\graph.json") -Raw) '"search":\s*"-file:index"' "migration DryRun leaves the graph filter in place"

# The real migration run (empty source - the migration must not depend on the feed)
$mig3 = Invoke-Converter @("-Source", $relSource3, "-Vault", $relVault3, "-MigrateTaxonomy")
Assert-True ($mig3.Exit -eq 0) "taxonomy migration run exits 0"
Assert-Match $mig3.Out 'taxonomy migration: complete' "migration run reports completion"

$n31 = Read-Note3 "analysis-20261122T130000Z-ws3-first.md"
Assert-Match $n31 '(?m)^  - analysis-report\s*$' "migrated note 1 carries the standalone analysis-report tag"
Assert-NotMatch $n31 'reference/analysis-report' "migrated note 1 no longer carries the prefixed tag"
Assert-Match $n31 '(?m)^Body one\.\s*$' "migrated note 1 body untouched"
$n32 = Read-Note3 "analysis-20261122T140000Z-ws3-second.md"
Assert-Match $n32 '(?m)^  - analysis-report\s*$' "migrated note 2 carries the standalone analysis-report tag"
Assert-NotMatch $n32 '(?m)^  - list\s*$' "migrated note 2 list tag dropped"
Assert-Match $n32 'The body mentions #list' "migrated note 2 body #list mention untouched"
Assert-Match $n32 '(?m)^- list\s*$' "migrated note 2 body list bullet untouched"

$g31 = Get-Content -LiteralPath (Join-Path $vaultDir3 ".obsidian\graph.json") -Raw
Assert-Match $g31 '"search":\s*"-file:index -path:artifacts"' "graph filter gains the seam exclusion"
Assert-NotMatch $g31 'tag:#reference"' "the reference color group retargets away"
Assert-Match $g31 'tag:#analysis-report' "the analysis-report color group lands"
Assert-Match $g31 'tag:#artifact-summary' "the artifact-summary color group lands"

$idx3 = Read-Note3 "index.md"
Assert-Match $idx3 '(?m)^- `analysis-report`: 2\s*$' "regenerated index counts the retagged notes"
Assert-Match $idx3 '(?m)^- `artifact-summary`: 0\s*$' "regenerated index counts the new tag row"
Assert-Match $idx3 '(?m)^- Artifacts: 0\s*$' "regenerated index counts the seam (absent folder = 0)"
Assert-NotMatch $idx3 '(?m)^- `list`:' "regenerated index has no list row"
Assert-NotMatch $idx3 '(?m)^- `reference/unfiled`:' "regenerated index has no unfiled row"

# Idempotency - a second migration run is a no-op
$mig3b = Invoke-Converter @("-Source", $relSource3, "-Vault", $relVault3, "-MigrateTaxonomy")
Assert-True ($mig3b.Exit -eq 0) "taxonomy migration re-run exits 0"
Assert-NotMatch $mig3b.Out 'retagged:' "migration re-run retags nothing"
Assert-Match (Read-Note3 "analysis-20261122T130000Z-ws3-first.md") '(?m)^  - analysis-report\s*$' "migration re-run leaves the retag intact"

Write-Host ""
if ($script:failures.Count -gt 0) {
    Write-Host "RESULT: $($script:failures.Count) failure(s)"
    $script:failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "RESULT: ALL PASSED"
if (-not $Keep) { Remove-Item -LiteralPath $scratch -Recurse -Force }
exit 0
