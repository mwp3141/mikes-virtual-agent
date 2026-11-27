# cs013 Implementation Plan — Preserve-first artifact ingestion

> **For the executing session:** this plan is executed by the spawned
> generic-developer minion carrying the cs013 mission (cs003 D12) — this
> session. It routes internally per the SDLC table: TDD
> (`test-driven-development`, red→green per task), `verification-before-
> completion` before any completion claim, then `finishing-a-development-
> branch` and the stage-6 close. Work runs direct-to-main (the cs009 D8
> precedent); the commit series carries the change. **Vault (`brain\`) and
> inbox writes never enter the commit series** (cs007 D14; the master
> commits vault changes).

**Goal:** land the preserve-first artifact ingestion design (cs013): the
`artifacts\` source seam, `#artifact-summary` reference notes, the
`kind: artifact` transport path, the taxonomy resolution (`#list` and
`#reference/unfiled` retire, `#analysis-report` stands alone), the
`-MigrateTaxonomy` migration mode, and the live receipts on the real vault
(the `-MigrateTaxonomy` run; the AshleyDirect inventory imported as the
standalone test, its superseded analysis note then removed).

**Architecture:** all mechanism changes live in `Tools\scripts\convert-
to-brain.ps1` (the vault's sole mechanism-writer) behind its existing
idempotency model (filename-existence skip, authored-once, DryRun-first).
The harness (`test-convert-to-brain.ps1`) grows red-first for every
mechanism change. Skill/persona contracts change in canonical copies and
re-deploy hash-verified. Current-state docs fold at close (stage 6).

**Tech stack:** PowerShell 7 (pwsh), the 91-assertion fixture harness,
Obsidian vault conventions, git direct-to-main.

---

### Task 1: Harness red — the artifact transport and the new index spec

**Files:**
- Modify: `Tools\scripts\test-convert-to-brain.ps1` (fixtures after post 9; assertions in the Run A/C block, the artifact-notes block, the index block)

**Step 1: Add three fixture posts** (after post 9, before the `$relSource` computation):

```powershell
# 10. the artifact post (cs013): a preserved raw roster, the standalone lift
Write-Post "artifact-20261122T100000Z-locationless-fixture-roster.md" @"
category: internal
kind: artifact
project: locationless
title: Fixture Roster
summary: A preserved fixture roster proving the artifact transport path.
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
```

**Step 2: Update the existing assertions to the new spec:**

- Line ~234 stays (`session records: 7 written, 0 skipped` — unchanged; the
  new posts are kind'd, not session items).
- Add after the run A assertion:
  ```powershell
  Assert-Match $runA.Out 'analysis notes: 3 written, 0 skipped' "run A converts the three analysis fixtures"
  Assert-Match $runA.Out 'artifact notes: 2 written, 0 skipped, 1 collision' "run A converts the artifact transport fixtures"
  ```
- Run C (line ~245-246): replace the `artifact records:` assertion with:
  ```powershell
  Assert-Match $runC.Out 'analysis notes: 0 written, 3 skipped' "run C skips existing analysis notes (authored-once)"
  Assert-Match $runC.Out 'artifact notes: 0 written, 2 skipped, 0 collisions' "run C skips existing seam files (identity binding)"
  ```
- Artifact 4 (lines ~266-267): the tag assertion becomes
  `^  - analysis-report\s*$` ("artifact 4 carries the standalone
  analysis-report tag"); the list-tag assertion inverts to
  `Assert-NotMatch $a4 '(?m)^  - list\s*$'` ("the list flag line retires").
- Artifact 5 (line ~279): tag assertion becomes `^  - analysis-report\s*$`.

**Step 3: Add the transport assertions** (after the artifact 5 block):

```powershell
# cs013: the artifact transport path
$seamRaw = Get-Content -LiteralPath (Join-Path $vaultDir "artifacts\artifact-20261122T100000Z-locationless-fixture-roster.md") -Raw
$postRaw = Get-Content -LiteralPath (Join-Path $sourceDir "artifact-20261122T100000Z-locationless-fixture-roster.md") -Raw
$expectedBody = [regex]::Match($postRaw, "(?s)\A---\r?\n.*?\r?\n---\r?\n(.*)\z").Groups[1].Value
Assert-True ($seamRaw -eq $expectedBody) "seam file preserves the artifact body byte-identical"
Assert-Match $runA.Out 'COLLISION: reference note fixture-roster\.md already exists' "collision reports loudly"
$rn = Read-Note "fixture-roster.md"
Assert-Match $rn '(?m)^  - artifact-summary\s*$' "reference note carries the artifact-summary tag"
Assert-Match $rn 'workspace: "\[\[locationless\]\]"' "reference note binds the derived workspace"
Assert-Match $rn 'artifact: "\[\[artifact-20261122T100000Z-locationless-fixture-roster\]\]"' "reference note links its seam file"
Assert-Match $rn '(?m)^source: .+/artifact-20261122T100000Z-locationless-fixture-roster\.md\s*$' "reference note carries the transport lineage as source"
Assert-Match $rn '(?m)^# Fixture Roster\s*$' "reference note H1 is the authored title"
Assert-Match $rn '(?m)^A preserved fixture roster proving the artifact transport path\.\s*$' "reference note body is the authored summary"
Assert-NotMatch $rn 'Impostor' "collision never overwrites the existing reference note"
Assert-NotMatch $rn '(?m)^session:' "reference note carries no session link (backlinks cover)"
$a12 = Read-Note "analysis-20261122T120000Z-locationless-fixture-set.md"
Assert-Match $a12 '(?m)^artifacts:\r?\n  - "\[\[fixture-roster\]\]"\s*$' "analysis note carries the artifacts list property (Q5)"
Assert-Match $a12 'session: "\[\[internal-20261121T110000Z-locationless\]\]"' "analysis note of the set still resolves its session"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir "fixture-roster-impostor.md"))) "the colliding artifact writes no second reference note"
```

(The same-run ordering — artifacts written before the analysis note — is
enforced structurally by the pass sequence in Task 2; the harness proves
the set's end state: both notes exist and the links resolve.)

**Step 4: Update the index assertions** (block at ~330-337):

```powershell
Assert-Match $idx '(?m)^- `analysis-report`: 3\s*$' "index counts the standalone analysis-report row"
Assert-Match $idx '(?m)^- `artifact-summary`: 1\s*$' "index counts the reference notes"
Assert-Match $idx '(?m)^- Artifacts: 2\s*$' "index counts the seam files"
Assert-NotMatch $idx '(?m)^- `reference/analysis-report`:' "the reference-prefixed count row retires"
Assert-NotMatch $idx '(?m)^- `reference/unfiled`:' "the unfiled count row retires"
Assert-NotMatch $idx '(?m)^- `list`:' "the list count row retires"
```

(Replace the two `reference/analysis-report`/`reference/unfiled` match
assertions; keep the `ea-entity/repo`, `research-report`, bare-`reference`,
workspace-directory assertions.)

**Step 5: Run the harness — verify RED**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: FAILures on every new assertion (the converter has no artifact
transport path, still emits `reference/analysis-report`, still carries the
`list` flag, the index still has the old rows; the count lines mismatch).

**Step 6: Commit** the harness change alone (`git add Tools\scripts\test-convert-to-brain.ps1; git commit`) — message: `cs013: harness red — artifact transport, taxonomy spec, migration contract to follow`.

---

### Task 2: Converter green — the artifact transport path, the analysis-note changes, the index spec

**Files:**
- Modify: `Tools\scripts\convert-to-brain.ps1`

**Step 1: Routing and parse.** In the parse `[pscustomobject]` (line ~176)
add `Raw = $text`. Change the routing (lines ~187-191) to:

```powershell
# Routing (cs010/cs013): the post's kind: frontmatter is the router of
# record. analysis-report takes the artifact-note path; artifact takes the
# transport path (seam + reference note); everything else - including
# kind-less posts, the grandfathered default - converts as a session record.
$sessionItems = @($parsed | Where-Object { $_.Kind -ne "analysis-report" -and $_.Kind -ne "artifact" })
$artifactItems = @($parsed | Where-Object { $_.Kind -eq "analysis-report" })
$seamItems = @($parsed | Where-Object { $_.Kind -eq "artifact" })
```

**Step 2: Project derivation for seam items** — add a third loop beside the
artifact loop (lines ~204-213), identical but stripping the `artifact-`
prefix:

```powershell
foreach ($item in $seamItems) {
    if ($item.ExplicitProject) { $item.Project = $item.ExplicitProject }
    else {
        $slug = $item.File -replace "\Aartifact-\d{8}T\d{6}Z-", ""
        $slug = $slug -replace "\.md\z", ""
        $slug = Get-NormalizedName $slug
        $match = $knownProjects | Where-Object { $slug -eq $_ -or $slug.StartsWith("$_-") } | Select-Object -First 1
        $item.Project = if ($match) { $match } else { "unknown" }
    }
}
```

**Step 3: The frontmatter list-block helper** (after `Get-NoteTitle`):

```powershell
function Get-FrontmatterListBlock {
    param([string]$Text, [string]$PropertyName)
    $m = [regex]::Match($Text, "(?s)\A---\r?\n(.*?)\r?\n---\r?\n")
    if (-not $m.Success) { return @() }
    $items = @(); $inBlock = $false
    foreach ($line in ($m.Groups[1].Value -split "\r?\n")) {
        if ($line -match "^$([regex]::Escape($PropertyName)):\s*$") { $inBlock = $true; continue }
        if ($inBlock) {
            if ($line -match "^\s+-\s*(.+?)\s*$") { $items += $Matches[1] }
            else { $inBlock = $false }
        }
    }
    return $items
}
```

**Step 4: New-ArtifactNote (the analysis note)** — tag `analysis-report`;
the `list:` flag line removed; the `artifacts:` block copied after the
`session:` line:

```powershell
    $lines.Add("tags:")
    $lines.Add("  - analysis-report")
    if ($p.ContainsKey("question") -and $p["question"]) { $lines.Add("question: $($p["question"])") }
    $lines.Add('workspace: "[[' + $Item.Project + ']]"')
    if ($SessionLink) { $lines.Add('session: "[[' + $SessionLink + ']]"') }
    $arts = @(Get-FrontmatterListBlock $Item.Raw "artifacts")
    if ($arts.Count) {
        $lines.Add("artifacts:")
        foreach ($a in $arts) { $lines.Add("  - $a") }
    }
```

**Step 5: The reference-note generator** (after `New-ArtifactNote`):

```powershell
function Get-ReferenceNoteName {
    param($Item)
    $name = $Item.File -replace "\Aartifact-\d{8}T\d{6}Z-", ""
    $name = $name -replace "\.md\z", ""
    $proj = if ($Item.ExplicitProject) { $Item.ExplicitProject } else { $Item.Project }
    if ($proj -and $proj -ne "unknown" -and $name -match "\A$([regex]::Escape($proj))-(.+)\z") { $name = $Matches[1] }
    return $name
}

function New-ReferenceNote {
    param($Item)
    # The reference note (cs013): the knowledge record for one preserved
    # artifact. Authored-once — written once, never rewritten by the
    # mechanism. A missing value is omitted, never invented.
    $p = $Item.Props
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - artifact-summary")
    $lines.Add('workspace: "[[' + $Item.Project + ']]"')
    $seamBase = $Item.File -replace "\.md\z", ""
    $lines.Add('artifact: "[[' + $seamBase + ']]"')
    $src = if ($p.ContainsKey("source") -and $p["source"]) { $p["source"] } else { "$sourceRel/$($Item.File)" }
    $lines.Add("source: $src")
    if ($p.ContainsKey("captured") -and $p["captured"]) { $lines.Add("captured: $($p["captured"])") }
    $lines.Add("---")
    $lines.Add("")
    if ($p.ContainsKey("title") -and $p["title"]) { $lines.Add("# $($p["title"])"); $lines.Add("") }
    if ($p.ContainsKey("summary") -and $p["summary"]) { $lines.Add($p["summary"]) }
    return (($lines -join "`n") + "`n")
}
```

**Step 6: The seam pass** — between the session-record loop and the
artifact pass:

```powershell
# Artifact transport pass (cs013): kind:artifact posts preserve the raw
# content byte-identical in the seam and write one reference note each —
# before the analysis notes so same-run links resolve. The seam filename is
# the identity binding and the idempotency check; a reference-note name
# collision reports loudly and never overwrites.
$seamWritten = 0; $seamSkipped = 0; $seamCollisions = 0
if ($seamItems.Count) {
    $seamDir = Join-Path $vaultDir "artifacts"
    New-Item -ItemType Directory -Force -Path $seamDir | Out-Null
    foreach ($item in $seamItems) {
        $seamTarget = Join-Path $seamDir $item.File
        if (Test-Path -LiteralPath $seamTarget) { $seamSkipped++; continue }
        Set-Content -LiteralPath $seamTarget -Value $item.Body -NoNewline -Encoding utf8
        $seamWritten++
        $refName = "$(Get-ReferenceNoteName $item).md"
        $refTarget = Join-Path $vaultDir $refName
        if (Test-Path -LiteralPath $refTarget) {
            Write-Output "COLLISION: reference note $refName already exists - the artifact's slug is not unique; the note was not overwritten (seam file written)"
            $seamCollisions++
        } else {
            Set-Content -LiteralPath $refTarget -Value (New-ReferenceNote $item) -NoNewline -Encoding utf8
        }
    }
}
```

**Step 7: New-Index counts** (line ~499) and the seam-count line:

```powershell
$counts = @{ "session-record" = 0; "workspace" = 0; "ea-entity/repo" = 0; "analysis-report" = 0; "artifact-summary" = 0 }
```
and after the counts loop in the Counts section:
```powershell
$seamCount = 0
$seamDir = Join-Path $vaultDir "artifacts"
if (Test-Path -LiteralPath $seamDir) { $seamCount = @(Get-ChildItem -LiteralPath $seamDir -File).Count }
$idx.Add("- Artifacts: $seamCount")
```

**Step 8: DryRun and summary lines.** In the DryRun block add a section
after "Artifacts:":

```powershell
Write-Output ""
Write-Output "Artifact transport (seam):"
foreach ($item in $seamItems) {
    $seamTarget = Join-Path (Join-Path $vaultDir "artifacts") $item.File
    $state = if (Test-Path -LiteralPath $seamTarget) { "SKIP (exists)" } else { "NEW" }
    Write-Output "  $state -> $Vault/artifacts/$($item.File) + reference note $(Get-ReferenceNoteName $item).md (project: $($item.Project))"
}
```
Relabel the existing "Artifacts:" section to "Analysis reports:"; final
summary lines become:

```powershell
Write-Output "analysis notes: $artifactWritten written, $artifactSkipped skipped (already present)"
Write-Output "artifact notes: $seamWritten written, $seamSkipped skipped, $seamCollisions collisions (already present)"
```

**Step 9: Run the harness — verify GREEN** on every Task 1 assertion (the
migration section does not exist yet; count failures should be zero).

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: `RESULT: 0 failure(s)`.

**Step 10: Commit** both scripts — message: `cs013: the artifact transport path (seam + reference notes), the taxonomy spec in the index`.

---

### Task 3: Harness red — the `-MigrateTaxonomy` migration contract

**Files:**
- Modify: `Tools\scripts\test-convert-to-brain.ps1` (a new section after the cs012 idempotency block, before the result summary)

**Step 1: Build the fixture vault3** (with an `.obsidian\graph.json`):

```powershell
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
```

**Step 2: The migration assertions:**

```powershell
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
```

**Step 3: Run the harness — verify RED** (the converter has no
`-MigrateTaxonomy`; the DryRun/run assertions fail).

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: FAILures only in the new migration section.

**Step 4: Commit** the harness — message: `cs013: harness red — the -MigrateTaxonomy contract`.

---

### Task 4: Converter green — the `-MigrateTaxonomy` mode

**Files:**
- Modify: `Tools\scripts\convert-to-brain.ps1`

**Step 1: Param block** — add `[switch]$MigrateTaxonomy`.

**Step 2: The early-exit condition** (line ~164) — a migration must not
depend on the feed:

```powershell
if ($reports.Count -eq 0 -and -not $MigrateDotNames -and -not $MigrateTaxonomy) { Write-Output "no reports to convert"; exit 0 }
```

**Step 3: The mode** — inserted after `New-Index`'s definition (before the
DryRun block):

```powershell
if ($MigrateTaxonomy) {
    Write-Output "taxonomy migration (cs013):"
    $changedGraph = $false
    if (-not (Test-Path -LiteralPath $vaultDir)) {
        Write-Output "  vault not found - nothing to migrate"
    } else {
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
            if ($f.Name -eq "index.md") { continue }
            $text = Get-Content -LiteralPath $f.FullName -Raw
            $m = [regex]::Match($text, "(?s)\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z")
            if (-not $m.Success) { continue }
            $front = $m.Groups[1].Value
            $body = $m.Groups[2].Value
            $newFront = $front -replace "(?m)^(\s*- )reference/analysis-report\s*$", '${1}analysis-report'
            $newFront = (($newFront -split "\r?\n" | Where-Object { $_ -notmatch "^\s*- list\s*$" }) -join "`n")
            if ($newFront -eq $front) { continue }
            if ($DryRun) { Write-Output "  would retag: $($f.Name) (reference/analysis-report -> analysis-report; list tag dropped where present)" }
            else {
                Set-Content -LiteralPath $f.FullName -Value ("---`n" + $newFront + "`n---`n" + $body) -NoNewline -Encoding utf8
                Write-Output "  retagged: $($f.Name)"
            }
        }
        $graphPath = Join-Path $vaultDir ".obsidian\graph.json"
        if (Test-Path -LiteralPath $graphPath) {
            $graph = Get-Content -LiteralPath $graphPath -Raw | ConvertFrom-Json
            if ($graph.search -eq "-file:index") { $graph.search = "-file:index -path:artifacts"; $changedGraph = $true }
            foreach ($g in @($graph.colorGroups)) {
                if ($g.query -eq "tag:#reference") { $g.query = "tag:#analysis-report"; $changedGraph = $true }
            }
            if (@($graph.colorGroups | Where-Object { $_.query -eq "tag:#artifact-summary" }).Count -eq 0) {
                $graph.colorGroups = @($graph.colorGroups) + [pscustomobject]@{ query = "tag:#artifact-summary"; color = [pscustomobject]@{ a = 1; rgb = 10607936 } }
                $changedGraph = $true
            }
            if ($changedGraph) {
                if ($DryRun) { Write-Output "  would update: .obsidian\graph.json (seam exclusion, color-group retarget, artifact-summary group)" }
                else { Set-Content -LiteralPath $graphPath -Value ($graph | ConvertTo-Json -Depth 10) -NoNewline -Encoding utf8; Write-Output "  updated: .obsidian\graph.json" }
            }
        }
        if ($DryRun) { Write-Output "  index: would regenerate" }
        else { Set-Content -LiteralPath (Join-Path $vaultDir "index.md") -Value (New-Index) -NoNewline -Encoding utf8; Write-Output "  index regenerated" }
    }
    if (-not $DryRun) { Write-Output "taxonomy migration: complete" }
}
```

The frontmatter-only scoping (the cs012 relink pattern): the retag and the
tag-drop act on the frontmatter block only — bodies untouched, the
authored-once rule intact; a re-run is a no-op.

**Step 4: Run the harness — verify fully GREEN.**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: `RESULT: 0 failure(s)` (assertion count grown from 91).

**Step 5: Commit** — message: `cs013: the -MigrateTaxonomy migration mode (DryRun-first, idempotent, re-runnable)`.

---

### Task 5: The store contract (repo-local canonical `second-brain`)

**Files:**
- Modify: `.agents\skills\second-brain\SKILL.md`

Edits (exact sections):

1. **Flat layout** — after the `attachments\` bullet add:
   `- An \`artifacts\\\` folder exists for text artifacts: the **source-material
   seam** — raw text preserved **byte-identical**, taxonomy-free by
   construction (no frontmatter, no tags, no properties), full-text
   searchable, graph-excluded via the committed filter (\`-path:artifacts\`).
   Created lazily by the first artifact. The Q7 escape: for secrets/credentials
   that must never land in the vault, and genuinely enormous material, the
   session ships a reference note alone with a \`source:\` pointer to where the
   material lives — never a mechanical rejection (no size gate, no threshold;
   the ship decision is the judgment).`

2. **The tag taxonomy table** — the `#reference/analysis-report` row becomes
   `#analysis-report` (standalone document kind, the `#reference` family
   dissolved); the `#reference/unfiled` and `#list` rows are deleted; a new
   row: `#artifact-summary` — document kind — the knowledge record for one
   preserved artifact (one per artifact, flat at the vault root). The
   "bare family prefix" bullet: the family language now covers
   `#ea-entity/*` only; add the naming rule's final landing: form-words
   (`list`, `report` as packaging) and function-words (`reference` as
   purpose) are evicted — kinds remain.

3. **The record classes** — after the analysis-report bullet add the
   **reference note** class: `artifact-` posts convert to
   `artifacts\<post-filename>` (the seam file, byte-identical) plus a
   reference note `<slug>.md` at the vault root (the
   `artifact-<ts>-<project>-` prefix stripped); authored-once; the chain
   analysis → reference → seam; the standalone lift (the grab flow,
   any-session transport) is the same post without an analysis report; a
   name collision reports loudly, never silently skipped.

4. **Property mapping** — the analysis-report entry: tag renamed, the
   `list` tag mention retired, plus the `artifacts:` list property
   (wikilinks to the reference notes, copied from the post when present).
   New entry — **reference notes** (`#artifact-summary`): `workspace:`
   (derived from the post's `project:`, non-null, `[[locationless]]`
   included), `artifact:` (wikilink to the seam file), `source:` (the
   artifact's original lineage path — the post's declared lineage when it
   carries one, else the artifact post), `captured:`; the body carries the
   authored `title:` as the H1 and the `summary:` as the body; missing
   values omitted, never invented.

5. **The cross-reference convention** — the pattern list gains the
   `artifacts:` (analysis → reference) and `artifact:` (reference → seam
   file) links; backlinks cover the reverse.

6. **Extraction workflows — Artifact conversion (cs010)** — the tag
   becomes `[analysis-report]`; the `list` flag sentence retires. New
   subsection **Artifact transport (cs013)** after it: input (a
   `kind: artifact` post), output (the seam file byte-identical + the
   reference note), ordering (the seam pass runs before the analysis-note
   pass), idempotency (the seam filename), collision loudness, excluded
   from workspace derivation like artifact posts.

7. **Ad-hoc ingestion** — rewritten: the drop zone routes arrivals to the
   artifact path or an analysis session — never pooled; the preserve-first
   default authors an artifact post (the curating session becomes the
   producer); when refinement is wanted the session becomes an analysis
   session that ships the set. The `#reference/unfiled` class is gone.

8. **The index** — the counts spec: the retired rows gone, the new rows
   (`analysis-report`, `artifact-summary`), the seam-count `Artifacts`
   line.

9. **Retrieve side — Scope** — `tag:#analysis-report` (standalone),
   `tag:#artifact-summary`, the seam note (full-text search reaches the
   `artifacts\` files; the graph excludes them by design); the
   `#reference`/`#list`/`#reference/unfiled` scopes deleted.

10. **Execution contract** — beside the dot-name mode bullet add:
    `- **The taxonomy migration mode (cs013):** the converter carries
    \`-MigrateTaxonomy\` — DryRun-first, idempotent, re-runnable, harness-
    covered — that retags the five-class taxonomy to the resolved one
    (mechanism-authored frontmatter only; bodies untouched), updates the
    committed \`.obsidian\\graph.json\` (the seam exclusion, the color-group
    retarget, the new color group), and regenerates the index.`

**Step: Commit** — message: `cs013: the store contract — the seam, reference notes, the taxonomy resolution`.

---

### Task 6: The collector contract and the analyst persona; re-deploys; gate

**Files:**
- Modify: `Tools\user\skills\virtual-session-collector\SKILL.md`
- Modify: `Tools\user\agents\generic-analyst.md`
- Deploy: `~\.agents\skills\virtual-session-collector\SKILL.md`, `~\.agents\agents\generic-analyst.md`

**Step 1: Collector** — in the artifact-post section add the artifact-post
contract (kind `artifact`; filename
`artifact-YYYYMMDDTHHMMSSZ-<project-slug>-<slug>.md`; frontmatter
`project`, `title`, `summary`, `captured`, `agent`, optional declared
`source:` lineage; the slug composed as the artifact's unique name); the
set-shipment duty (an analysis close posts the report plus each artifact
as its own post, the analysis post's `artifacts:` list linking the
reference-note names); the `list:` flag line removed from the
analysis-report frontmatter example.

**Step 2: Analyst persona** — the artifact-at-close section gains the
set-shipment duty (the report plus the artifacts, each artifact its own
post per the collector contract), the temp scratch named the
staging-and-polishing space, and the grab-flow note (the artifact post is
any-session transport; the analyst's set-shipment is the
analysis-flavored use).

**Step 3: Re-deploy hash-verified byte-copy:**

```powershell
Copy-Item Tools\user\skills\virtual-session-collector\SKILL.md $env:USERPROFILE\.agents\skills\virtual-session-collector\SKILL.md -Force
Copy-Item Tools\user\agents\generic-analyst.md $env:USERPROFILE\.agents\agents\generic-analyst.md -Force
# verify: normalized SHA256 canonical vs home
```

**Step 4: Gate.**

Run: `pwsh -NoProfile -File Tools\scripts\verify-skills.ps1`
Expected: GREEN.

**Step 5: Commit** the canonical edits — message: `cs013: the collector artifact-post contract and the analyst set-shipment duty`.

---

### Task 7: The real-vault migration receipt

**Not committed (vault work; the master commits per cs007 D14).**

```powershell
pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -MigrateTaxonomy -DryRun
pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -MigrateTaxonomy
```

Expected (DryRun): five `would retag:` lines (the five `analysis-*` notes;
the AshleyDirect note among them), the graph update line, the index line.
Expected (real): the same acts applied; `taxonomy migration: complete`.

Verify: no `list` tags remain anywhere in `brain\*.md` frontmatter; the
five notes carry `analysis-report`; `graph.json` carries
`-file:index -path:artifacts` and the retargeted/new color groups; the
index counts read `analysis-report: 5` (or 4 if the removal in Task 8
precedes — it does not; this task precedes Task 8), `artifact-summary: 0`,
`Artifacts: 0`, and no `list`/`reference/unfiled` rows.

---

### Task 8: The AshleyDirect standalone import — the live artifact receipt

**Files:**
- Create: `inbox\internal\artifact-<now>-locationless-ashleydirect-repo-inventory.md` (status `new`; never committed by this series)
- Modify: `brain\` (seam file + reference note — uncommitted)
- Delete: `brain\analysis-20261123T193733Z-locationless-ashleydirect-repo-inventory.md` (after the receipt validates; user-directed, D5)

**Step 1:** Verify the `inbox\internal\` lane root holds no other
un-ingested posts (the processed subfolder is not read by a lane-root
run). Author the artifact post — body is the inventory content extracted
byte-identical from the vault note's body (the 348-entry list), frontmatter:

```yaml
---
category: internal
kind: artifact
project: locationless
title: AshleyDirect Repository Inventory
summary: The clean sequential inventory of the repos associated with AshleyDirect (2026-11-23, 348 entries: 342 sales-* repos, 4 others, 2 GitHub teams), preserved raw as the artifact path's first live use.
captured: <now, ISO 8601 UTC ms>
agent: opencode
source: inbox/internal/processed/analysis-20261123T193733Z-locationless-ashleydirect-repo-inventory.md
status: new
---
```

**Step 2: The receipt run** (the post stays `status: new` for the master's
ingestion pass; the filename-existence skip keeps the later processed-run a
no-op):

```powershell
pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -Source inbox\internal
```

Expected: `artifact notes: 1 written, 0 skipped, 0 collisions`; the seam
file `brain\artifacts\artifact-...-ashleydirect-repo-inventory.md`
byte-identical to the post body; the reference note
`brain\ashleydirect-repo-inventory.md` (tag `artifact-summary`, workspace
`[[locationless]]`, `artifact:` link, `source:` the analyst's processed
post, H1 + summary); the index `artifact-summary: 1`, `Artifacts: 1`.

**Step 3: Remove the superseded record** (user-directed, sanitary — one
record of the material):

```powershell
Remove-Item -LiteralPath brain\analysis-20261123T193733Z-locationless-ashleydirect-repo-inventory.md
pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -Source inbox\internal
```

Expected final index: `analysis-report: 4`, `artifact-summary: 1`,
`Artifacts: 1`; no `list` row; no dangling `#list` tags.

**Step 4: Run the harness once more** (the real-vault work must not have
touched the scripts): `RESULT: 0 failure(s)`.

---

### Task 9: Verification and finish (stage 5)

Work the CS's Validation checklist to done: the harness passes (red→green
shown in the commit series); the live migration receipt; the live artifact
receipt; the gate GREEN. Then run `finishing-a-development-branch` — the
work is direct-to-main, so the finish is the verification report and the
user's call on anything remaining (push timing is the master's). Report
what changed, where, and why; list anything left unresolved.

### Task 10: Close (stage 6)

1. Fold the design changes into the current-state docs (the CS's
   Docs-at-merge checklist): the guide §6/§7 edits (the seam + reference
   notes in "What's in it"; the `#list` sentence and the unfiled bullet
   retired; the drop-zone row updated); the design doc's new decision row
   for cs013 with the D15 taxonomy claim and D19's `#list`/unfiled claims
   marked superseded (pointing at the new row — amended in place, history
   preserved in git).
2. Mark **I-017 Done** in `Docs\virtual-agent-ideas.md` (linking the CS
   and merge date); sweep the other open ideas whose substance the outcome
   touched (the EAD-catalog note on the attention list: the artifact
   path's first live use turned out to be the AshleyDirect inventory —
   the catalog remains the showcase case; refresh its wording).
3. Delete the CS and the plan (git history retains the text; cs006 D11).
4. Write the traceability line in `logs\activity-log.md` (source: cs013 +
   plan, branch `artifact-ingestion`; timing: close date; disposition:
   "removed; text in git history").
5. Commit the docs fold (vault and inbox stay out; the master commits
   vault changes).

**Standards consulted:** the `ashley-standards` server was consulted at
mission start (code-quality, testing) — the responses carried no
`standard_id`, `version`, or `source_url`, so nothing citable was recorded
(EAT-1581 posture); where those standards' JS/C#-shaped rules do not map to
this PowerShell + skill-markdown repo, the repo's own conventions govern.
Re-consult before declaring the mission complete.
