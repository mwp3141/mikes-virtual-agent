# cs012 — The dot-name fix — Implementation Plan

> **For the executing session:** this plan is executed by the spawned minion per
> cs003 D12. In this iteration the executing minion is the cs012 session itself
> (the `generic-developer` persona, bound to `mpennell-virtual-agent`); it loads
> this plan and routes internally — `executing-plans` batching with checkpoints,
> `verification-before-completion` discipline throughout, explicit-path staging
> per CS D6 at every commit point.

**Goal:** the converter normalizes dot-prefixed workspace/project names by one rule
(strip the leading dot at the parse boundary), a re-runnable `-MigrateDotNames`
migration mode reconciles the live vault's split `.platform` family, and the store
contract plus collector pointer carry the doctrine.

**Architecture:** normalization lives at the converter's parse boundary (explicit
`project:` values and filename-derived slugs), so every derived surface — note names,
`workspace:` wikilinks, `project:` properties, path probes — carries the dot-stripped
form while disk paths, remote URLs, and body text keep their true dotted forms. The
path probe falls back to the dot-restored folder (exact match first). The migration
mode scans the vault for the dot-family (dot-named workspace notes, `repo-.<name>.md`
repo notes, dot-valued `workspace:` links), relinks mechanism-authored frontmatter
property lines, renames-or-merges the repo note, retires the dot-named workspace note,
then falls through to the normal pipeline, which recomputes counts, history, and
recent sessions from the relinked records. Parse-time normalization is the
no-regeneration guarantee; the mode is idempotent.

**Tech stack:** PowerShell 7 (`convert-to-brain.ps1` + the fixture harness
`test-convert-to-brain.ps1`, TDD), Markdown skill docs (canonical + byte-copy home
deploys hash-verified via `Tools\scripts\verify-skills.ps1`), git direct-to-main.

**CS:** [cs012-dot-name-fix.md](cs012-dot-name-fix.md) — Final; all seven open
questions resolved. Staging is **explicit paths only** at every commit (the worktree
carries unrelated runtime collateral that must never ride a cs012 commit).

---

### Task 1: The normalization rule (TDD)

**Files:**
- Modify: `Tools\scripts\test-convert-to-brain.ps1` (new fixtures + assertions; three existing counts update)
- Modify: `Tools\scripts\convert-to-brain.ps1` (normalization helper, parse-boundary application, probe fallback)

**Step 1: Write the failing harness assertions**

In `test-convert-to-brain.ps1`, after fixture 6's `$repoDir` block and before
`$relSource`, add the dot-name fixtures:

```powershell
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
git -C $dotDir2 remote add origin https://example.com/fixture-coll-remote.git 2>$null
```

Update the three existing counts the new session fixtures shift (4 → 6 session
records): run A's `'session records: 4 written, 0 skipped'` → `'session records: 6
written, 0 skipped'` (assertion name text updated to "six"); run C's `'session
records: 0 written, 4 skipped'` → `'session records: 0 written, 6 skipped'`; the
index repo count `'- `ea-entity/repo`: 1'` → `2` (remoteproj + dotproj).

After the existing `$rn` repo-note assertions and before the Index block, add:

```powershell
# Dot-name normalization (cs012)
$dp = Read-Note "dotproj.md"
Assert-Match $dp '(?m)^kind: repo\s*$' "dotproj note kind is repo (dotted folder found via the fallback probe)"
Assert-Match $dp 'path: .+\\\.dotproj\s*$' "dotproj path is the true dotted folder"
Assert-Match $dp 'repo: "\[\[repo-dotproj\]\]"' "dotproj note links its repo note"
Assert-Match $dp '(?m)^sessions: 2\s*$' "dotproj count unifies explicit and slug-derived records"
$rdp = Read-Note "repo-dotproj.md"
Assert-Match $rdp '(?m)^remote: https://example\.com/fixture-dot-remote\.git\s*$' "dotproj repo note anchors the true dotted remote"
$n7 = Read-Note "internal-20261121T150000Z-.dotproj.md"
Assert-Match $n7 'workspace: "\[\[dotproj\]\]"' "note 7 binds the normalized workspace"
Assert-Match $n7 '(?m)^project: dotproj\s*$' "note 7 carries the normalized project"
$n8 = Read-Note "internal-20261121T160000Z-.dotproj-derived.md"
Assert-Match $n8 'workspace: "\[\[dotproj\]\]"' "note 8 (slug-derived) binds the normalized workspace"
Assert-Match $n8 '(?m)^project: dotproj\s*$' "note 8 carries the normalized project"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir ".dotproj.md"))) "no dot-named workspace note is created"
$cp = Read-Note "collproj.md"
Assert-Match $cp 'path: .+\\collproj\s*$' "collision probe: the exact-match folder wins"
Assert-NotMatch $cp 'path: .+\\\.collproj' "collision probe: the dotted folder does not win"
Assert-NotMatch $cp '(?m)^repo:' "collision exact-match folder carries no remote, so no repo link"
```

Also extend the Index block with:

```powershell
Assert-Match $idx '\[\[dotproj\]\] - repo, last-used' "index workspace directory lists dotproj as repo"
```

**Step 2: Run the harness — verify the new assertions fail**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: FAIL on the dot-name set (`dotproj note kind is repo`, `note 7 binds the
normalized workspace`, …) while the updated-count assertions and all pre-existing
assertions pass or fail only where the new fixtures shift them (run A now reports 6 —
that one passes only after the count text update; verify no other unexpected red).

**Step 3: Implement the normalization in the converter**

In `convert-to-brain.ps1`:

(a) Add the switch to the param block:

```powershell
param(
    [switch]$DryRun,
    [string]$Source = "inbox\internal\processed",
    [string]$Vault = "brain",
    [string[]]$WorkspaceRoots = @()
)
```
becomes
```powershell
param(
    [switch]$DryRun,
    [switch]$MigrateDotNames,
    [string]$Source = "inbox\internal\processed",
    [string]$Vault = "brain",
    [string[]]$WorkspaceRoots = @()
)
```

(b) After the `$roots` assignment, add the helper:

```powershell
# Dot-name normalization (cs012): a workspace/project name with a leading dot
# strips it at the mechanism boundary - note names, links, and properties carry
# the dot-stripped form; disk paths and remote URLs keep their true dotted form.
function Get-NormalizedName {
    param([string]$Name)
    if ($Name -match "\A\.(.+)\z") { return $Matches[1] }
    return $Name
}
```

(c) In the parse loop, normalize the explicit project and mutate the parsed props so
every consumer (workspace grouping, `New-SessionNote`'s property copy) sees the
normalized value:

```powershell
    $explicit = ""
    if ($split.Props.ContainsKey("project") -and $split.Props["project"]) { $explicit = $split.Props["project"] }
```
becomes
```powershell
    $explicit = ""
    if ($split.Props.ContainsKey("project") -and $split.Props["project"]) {
        $explicit = Get-NormalizedName $split.Props["project"]
        $split.Props["project"] = $explicit
    }
```

(d) In both routing loops (session and artifact), normalize the derived slug — after
the `-replace "\.md\z", ""` line, add:

```powershell
        $slug = Get-NormalizedName $slug
```

(e) In the workspace-derivation loop, add the dot-restored fallback probe:

```powershell
    foreach ($root in $roots) {
        $candidate = Join-Path $root $name
        if (Test-Path -LiteralPath $candidate) { $wsPath = $candidate; break }
    }
```
becomes
```powershell
    foreach ($root in $roots) {
        $candidate = Join-Path $root $name
        if (Test-Path -LiteralPath $candidate) { $wsPath = $candidate; break }
        $dotted = Join-Path $root ".$name"
        if (Test-Path -LiteralPath $dotted) { $wsPath = $dotted; break }
    }
```

**Step 4: Run the harness — verify green**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: `RESULT: ALL PASSED`.

**Step 5: Commit (explicit paths)**

```bash
git add Tools/scripts/convert-to-brain.ps1 Tools/scripts/test-convert-to-brain.ps1
git commit -m "cs012: dot-name normalization at the parse boundary + harness coverage"
```

---

### Task 2: The migration mode (TDD)

**Files:**
- Modify: `Tools\scripts\test-convert-to-brain.ps1` (second fixture pair, seeded split-state vault, DryRun/real/idempotent runs)
- Modify: `Tools\scripts\convert-to-brain.ps1` (the `-MigrateDotNames` block + the relink helper)

**Step 1: Write the failing harness assertions**

After the Index assertions (`$idx` block) and before the final `Write-Host ""`, add
the migration fixture set — a second scratch pair whose vault is seeded with the
split state by hand (the converter's own LF output shape):

```powershell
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

# The hidden dot-named workspace note (kind folder, no path - the pre-fix derivation)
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

# Session record bound to the dot-side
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

# A source post so the pipeline derives the normalized workspace after the migration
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
```

with a second post writer beside `Write-Post`:

```powershell
function Write-Post2([string]$Name, [string]$Front, [string]$Body) {
    Set-Content -LiteralPath (Join-Path $sourceDir2 $Name) `
        -Value ("---`r`n$Front`r`n---`r`n`r`n$Body") -Encoding utf8
}
```

and the relative paths + invoker reuse:

```powershell
$relSource2 = [IO.Path]::GetRelativePath($repoRoot, $sourceDir2)
$relVault2 = [IO.Path]::GetRelativePath($repoRoot, $vaultDir2)

function Read-Note2([string]$Name) {
    $p = Join-Path $vaultDir2 $Name
    if (Test-Path -LiteralPath $p) { return (Get-Content -LiteralPath $p -Raw) }
    return ""
}
```

The three migration runs and their assertions:

```powershell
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
Assert-Match $mw 'path: .+\\\.dotws\s*$' "migrated workspace path is the true dotted folder"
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
$mig2 = Invoke-Converter @("-Source", $relSource2, "-Vault", $relVault2, "-WorkspaceRoots", $wsRoot2, "-MigrateDotNames")
Assert-True ($mig2.Exit -eq 0) "migration re-run exits 0"
Assert-True (-not (Test-Path -LiteralPath (Join-Path $vaultDir2 ".dotws.md"))) "migration re-run regenerates no dot-named note"
Assert-Match (Read-Note2 "dotws.md") '(?m)^sessions: 3\s*$' "migration re-run leaves the unified count intact"
```

(The `sessions: 3` expectation: the two seeded records plus the source post's
record, all binding `[[dotws]]` after relink + conversion.)

**Step 2: Run the harness — verify the migration assertions fail**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: the migration set FAILS (the converter has no `-MigrateDotNames` — the
unknown switch errors, exit non-zero); Task 1's assertions stay green.

**Step 3: Implement the migration mode**

In `convert-to-brain.ps1`, after the source-dir validation and before
`$reports = @(Get-ChildItem ...)`, add:

```powershell
# The dot-name migration mode (cs012): scan the vault for the dot-family, relink
# mechanism-authored frontmatter properties, rename-or-merge the repo note, retire
# the dot-named workspace note, then fall through to the normal pipeline. Generic
# over any dot-name family; re-runnable; idempotent.
function Repair-FrontmatterProperty {
    param([string]$Text, [string]$PropertyName, [string]$OldValue, [string]$NewValue)
    $m = [regex]::Match($Text, "(?s)\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z")
    if (-not $m.Success) { return $Text }
    $lines = $m.Groups[1].Value -split "\r?\n"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match "\A$([regex]::Escape($PropertyName)): ") {
            $val = $lines[$i].Substring($PropertyName.Length + 2).Trim()
            if ($val -eq $OldValue) { $lines[$i] = "$PropertyName`: $NewValue" }
        }
    }
    return "---`n" + ($lines -join "`n") + "`n---`n" + $m.Groups[2].Value
}

if ($MigrateDotNames) {
    $dotNames = [System.Collections.Generic.HashSet[string]]::new()
    if (Test-Path -LiteralPath $vaultDir) {
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
            if ($f.Name -match "\A\..+\.md\z") { [void]$dotNames.Add($f.BaseName) }
            if ($f.BaseName -match "\Arepo-\.(.+)\z") { [void]$dotNames.Add($Matches[1]) }
            $text = Get-Content -LiteralPath $f.FullName -Raw
            foreach ($m in [regex]::Matches($text, '(?m)^workspace: "\[\[\.([^\]]+)\]\]"')) {
                [void]$dotNames.Add($m.Groups[1].Value)
            }
        }
    }
    if ($dotNames.Count -eq 0) { Write-Output "dot-name migration: nothing to migrate" }
    foreach ($dot in ($dotNames | Sort-Object)) {
        $norm = Get-NormalizedName $dot
        if ($norm -eq $dot) { continue }
        $dotWsPath = Join-Path $vaultDir "$dot.md"
        $dotRepoPath = Join-Path $vaultDir "repo-$dot.md"
        $normRepoPath = Join-Path $vaultDir "repo-$norm.md"
        if ($DryRun) {
            $relinkCount = 0
            if (Test-Path -LiteralPath $vaultDir) {
                foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
                    $t = Get-Content -LiteralPath $f.FullName -Raw
                    if ($t -match "(?m)^workspace: `"\[\[$([regex]::Escape($dot))\]\]`"") { $relinkCount++ }
                }
            }
            $repoAct = "absent"
            if ((Test-Path -LiteralPath $dotRepoPath) -and (Test-Path -LiteralPath $normRepoPath)) { $repoAct = "merge into repo-$norm.md" }
            elseif (Test-Path -LiteralPath $dotRepoPath) { $repoAct = "rename to repo-$norm.md" }
            Write-Output "  would migrate: $dot -> $norm (relink $relinkCount record(s); repo note: $repoAct; retire $dot.md)"
            continue
        }
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
            $text = Get-Content -LiteralPath $f.FullName -Raw
            $new = Repair-FrontmatterProperty $text "workspace" "[[$dot]]" "[[$norm]]"
            $new = Repair-FrontmatterProperty $new "project" $dot $norm
            if ($new -ne $text) { Set-Content -LiteralPath $f.FullName -Value $new -NoNewline -Encoding utf8 }
        }
        if (Test-Path -LiteralPath $dotRepoPath) {
            if (Test-Path -LiteralPath $normRepoPath) {
                $srcText = Get-Content -LiteralPath $dotRepoPath -Raw
                $dstText = Get-Content -LiteralPath $normRepoPath -Raw
                $curated = @()
                if ($srcText -match "(?m)^- Key docs: (.+)$") {
                    if ($Matches[1].Trim() -ne "none recorded.") { $curated += "- Key docs: $($Matches[1].Trim())" }
                }
                if ($srcText -match "(?s)## Relationships\r?\n(.*)\z") {
                    foreach ($line in ($Matches[1] -split "\r?\n")) {
                        $t = $line.Trim()
                        if (-not $t) { continue }
                        if ($t -match "^- (Realizes|Serves|Built on)[^:]*: none recorded\.?$") { continue }
                        if ($t.StartsWith("- ")) { $curated += $t } else { $curated += "- $t" }
                    }
                }
                if ($curated.Count) {
                    $dstLines = $dstText -split "\r?\n"
                    foreach ($c in $curated) {
                        $slot = [regex]::Escape(($c -replace "\A- ([^:]+):.*\z", '$1'))
                        $idx2 = 0
                        for ($i = 0; $i -lt $dstLines.Count; $i++) {
                            if ($dstLines[$i] -match "\A- $slot: ") { $idx2 = $i; break }
                        }
                        if ($idx2 -gt 0) { $dstLines[$idx2] = $c }
                        else { $dstLines += $c }
                    }
                    Set-Content -LiteralPath $normRepoPath -Value (($dstLines -join "`n") + "`n") -NoNewline -Encoding utf8
                }
                Remove-Item -LiteralPath $dotRepoPath
            } else {
                Move-Item -LiteralPath $dotRepoPath -Destination $normRepoPath
            }
        }
        if (Test-Path -LiteralPath $dotWsPath) { Remove-Item -LiteralPath $dotWsPath }
        Write-Output "  migrated: $dot -> $norm"
    }
    if (-not $DryRun) { Write-Output "dot-name migration: complete" }
}
```

Notes for the implementer:
- The DryRun path reports and `continue`s per name; the real path acts and falls
  through — the block sits **before** `$reports`, so the normal pipeline (session
  writes → artifact pass → `Get-VaultSessionCounts` → workspace/repo notes → index)
  runs after the relink, which is what unifies the counts.
- The relink loop rewrites **frontmatter property lines only**; `Repair-FrontmatterProperty`
  returns the body untouched by construction. The Q6 ruling (frontmatter-only edits
  on analysis reports) is honored because the same property-line rewrite applies
  uniformly and never touches a body.
- `-Filter "*.md"` matches dot-prefixed names on NTFS (the live conversion of
  `internal-...-.platform-generic-analyst.md` already proves the pattern).

**Step 4: Run the harness — verify green**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: `RESULT: ALL PASSED`.

**Step 5: Commit (explicit paths)**

```bash
git add Tools/scripts/convert-to-brain.ps1 Tools/scripts/test-convert-to-brain.ps1
git commit -m "cs012: -MigrateDotNames migration mode + harness coverage"
```

---

### Task 3: The store contract and the collector pointer

**Files:**
- Modify: `Tools\user\skills\second-brain\SKILL.md` (canonical)
- Modify: `Tools\user\skills\virtual-session-collector\SKILL.md` (canonical)
- Deploy: `~\.agents\skills\second-brain\SKILL.md`, `~\.agents\skills\virtual-session-collector\SKILL.md` (byte-copy, SHA256-verified)
- Verify first: whether a repo-local copy (`.agents\skills\...`) also exists for either skill — if so, byte-copy there too.

**Step 1: The store contract edits** (`second-brain/SKILL.md`):

- In **The record classes**, the workspace-note bullet's naming parenthetical
  `(<name>.md, named for the workspace's folder)` gains: `— a dot-prefixed folder
  name normalizes: the leading dot strips from the note name (cs012), while the
  path: property and the body Path line keep the true dotted path`.
- The repo-note bullet `(repo-<name>.md)` gains: `— <name> is the normalized
  workspace name; the remote: property keeps the true URL (a dot-prefixed remote
  path in the URL is untouched)`.
- In **Property mapping**, the session-records line gains: `project values
  normalize at the mechanism boundary — a dot-prefixed project binds to the
  dot-stripped workspace`.
- In **Extraction workflows → Workspace create/update**, the create line notes the
  same normalization in one clause.
- In **The execution contract**, add one bullet: the converter carries a
  `-MigrateDotNames` migration mode — generic over any dot-name family,
  re-runnable, idempotent, DryRun-supported — that relinks mechanism-authored
  frontmatter properties (bodies untouched, the authored-once rule intact),
  renames-or-merges repo notes, and retires dot-named workspace notes; parse-time
  normalization prevents regeneration.

**Step 2: The collector pointer** (`virtual-session-collector/SKILL.md`), one line
after the session-summary filename spec's bullet list:

> A dot-prefixed working folder (e.g. `.platform`) may keep its dot in the slug —
> the extraction mechanism normalizes dot-prefixed project slugs to the
> dot-stripped workspace note (cs012); do not pre-drop the dot.

**Step 3: Deploy and verify**

```bash
Copy-Item Tools\user\skills\second-brain\SKILL.md ~\.agents\skills\second-brain\SKILL.md -Force
Copy-Item Tools\user\skills\virtual-session-collector\SKILL.md ~\.agents\skills\virtual-session-collector\SKILL.md -Force
```
Then SHA256-verify each pair (canonical vs deployed) and run the gate:
`pwsh -NoProfile -File Tools\scripts\verify-skills.ps1` — expected GREEN.

**Step 4: Commit (explicit paths)**

```bash
git add Tools/user/skills/second-brain/SKILL.md Tools/user/skills/virtual-session-collector/SKILL.md
git commit -m "cs012: store contract + collector pointer; home deploys hash-verified"
```

---

### Task 4: The live vault migration

**Files (vault, all staged explicitly in Step 4):** `brain\platform.md`,
`brain\repo-platform.md` (new), `brain\.platform.md` (deleted),
`brain\repo-.platform.md` (deleted), `brain\index.md`,
`brain\internal-20261123T172302Z-.platform-generic-analyst.md` (relinked).

**Step 1: DryRun the migration against the live vault**

Run: `pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -MigrateDotNames -DryRun`
Expected: `would migrate: .platform -> platform (relink 1 record(s); repo note:
rename to repo-platform.md; retire .platform.md)` and nothing written.

**Step 2: Run the migration for real**

Run: `pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -MigrateDotNames`
Expected: `migrated: .platform -> platform`, `dot-name migration: complete`, then
the normal pipeline report (workspace `platform` updated, repo note updated, index
regenerated).

**Step 3: Regression run**

Run: `pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1`
Expected: all counts stable (session records: 0 written / all skipped), `platform`
workspace updated with the unified count, no dot-named note recreated.

**Step 4: Verify the CS's validation end-state, then commit (explicit paths)**

Verify: `brain\platform.md` — kind `repo`, path `C:\Users\mpennell\source\repos\.platform`,
`repo: "[[repo-platform]]"`, `sessions: 2`, launch history first `…17:23:02.899Z`
last `…17:34:56.604Z`, Recent sessions lists both records (baseline first, then the
closed-before-work session); `brain\repo-platform.md` — remote
`https://github.com/a1p-apps/.platform`, H1 `# platform`; `.platform.md` and
`repo-.platform.md` absent; the `.platform` session record carries
`workspace: "[[platform]]"` and `project: platform` with its body untouched; the
analysis artifact untouched; `index.md` lists `platform` (repo kind) and
`repo-platform` with the remote, and no dot-family entries.

```bash
git add brain/platform.md brain/repo-platform.md brain/.platform.md brain/repo-.platform.md brain/index.md "brain/internal-20261123T172302Z-.platform-generic-analyst.md"
git commit -m "cs012: live vault migration - the .platform family reconciled"
```

(`git add` of the two deleted paths stages the deletions.)

---

### Task 5: Docs at merge

**Files:**
- Modify: `Docs\virtual-agent-design.md` (decisions table — read the current highest D-number first; append two rows)
- Modify: `README.md` (history line)

Rows to append (numbering continues the table's sequence):

```
| The dot-name normalization (cs012, I-016) | One rule at the converter's parse boundary: a dot-prefixed workspace/project name strips its leading dot for every derived surface (note names, links, properties, probes); disk paths, remote URLs, and body text keep their true dotted forms; the path probe falls back to the dot-restored folder, exact match first; a distinct-folders collision merges under the normalized name (accepted limitation) | Dot-files are invisible in Obsidian, so the note name must be visible while the facts stay true; the one rule avoids a second classification surface |
| The dot-name migration mode (cs012, I-016) | `-MigrateDotNames` on the converter — generic, re-runnable, idempotent, DryRun-supported; relinks mechanism-authored frontmatter property lines only, renames-or-merges repo notes, retires dot-named workspace notes, then the normal pipeline recomputes state | The converter is the vault's sole mechanism-writer; a re-runnable mode is harness-testable and protects against any future dot-name family; parse-time normalization is the no-regeneration guarantee |
```

README history line: one line in the existing history list — `cs012 (2026-11-23):
the dot-name fix — converter normalization for dot-prefixed workspaces, the
`-MigrateDotNames` vault migration, store-contract + collector-pointer doctrine (I-016)`
(matching the file's existing line style).

**Commit (explicit paths)**

```bash
git add Docs/virtual-agent-design.md README.md
git commit -m "cs012: docs at merge - design decisions + README history"
```

---

### Task 6: Close (stage 6)

**Files:**
- Modify: `Docs\virtual-agent-ideas.md` (I-016 → Done)
- Delete: `Docs\cs012-dot-name-fix.md`, `Docs\cs012-dot-name-fix-plan.md`
- Modify: `logs\activity-log.md` (the traceability line — written but **never staged**; it rides uncommitted with the master's admin collateral, the cs006/cs011 precedent)

**Step 1:** Mark I-016 Done in the ideas doc — move to the Done section with the
`✅ Done 2026-11-23` callout naming cs012, the merge date, and the delivery summary
(the normalization rule, the migration mode, the live reconciliation, the doctrine
edits; the Obsidian receipt is the user's).

**Step 2:** Delete the CS and plan (git history retains the text; cs006 D11):

```bash
git rm Docs/cs012-dot-name-fix.md Docs/cs012-dot-name-fix-plan.md
```

**Step 3:** Write the traceability line in `logs\activity-log.md` (do NOT stage it):
source `cs012-dot-name-fix` + plan, timing (merge/close date 2026-11-23),
disposition "removed; text in git history".

**Step 4: Commit (explicit paths)**

```bash
git add Docs/virtual-agent-ideas.md
git commit -m "cs012: merged and closed (stage 6) - I-016 Done; CS and plan deleted per D11 (text in git history); the traceability line rides uncommitted with the master's admin collateral"
```

---

### Task 7: The close-out report (for ingestion)

**Files:**
- Create: `inbox\internal\internal-<YYYYMMDDTHHMMSSZ>-mpennell-virtual-agent-cs012-dot-name-fix.md` (left untracked — transport state the master's ingestion pass owns)

Per `virtual-session-collector` §2–3 (this session runs inside the host repo — no
permission setup needed): sections Request / Work performed / Decisions / Jira items
(none — framework-internal idea-stage work) / Follow-ups / Open questions (none
open; the user's Obsidian receipt is the standing validation receipt). Frontmatter
`kind: session-summary`, `project: mpennell-virtual-agent`, `status: new`. The
summary reports: the CS grilled to Final (all seven questions), the TDD delivery,
the live migration's end state, the doctrine edits and deploys, the commits made
(their hashes), and that the traceability line rides uncommitted for the master.
