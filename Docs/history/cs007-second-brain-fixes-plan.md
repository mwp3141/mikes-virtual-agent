# cs007 Second Brain Repairs — Implementation Plan

> **For the executing session:** this plan is executed by the spawned
> generic-developer minion session that authored it — the master's launch
> directive (I-010 arc) names this session for CS creation through
> implementation. The minion routes internally per its SDLC table
> (`executing-plans` batching with checkpoints).

**Goal:** Repair the second brain — split workspace and repo records
(identity view), install the cross-reference convention, fix the five
verified defects, and regenerate the existing vault under the corrected
contract.

**Architecture:** The converter (`Tools\scripts\convert-to-brain.ps1`) is
the sole mechanism that produces notes; the repo-local `second-brain` skill
is the contract it implements. Changes land in three layers — the
converter, the contracts (two skills), and the one-time vault repair — then
the live vault is wiped and regenerated (the cs006 backfill precedent) and
verified by integrity checks. No test harness exists for PowerShell in this
repo; cs006's validated pattern applies: **dry-run first, expected-output
verification, integrity checks, commit at each boundary**
(`verification-before-completion` discipline).

**Tech Stack:** PowerShell 7 (`pwsh`), Markdown/Obsidian vault, git.

**Branch:** `second-brain-fixes`, cut from `main` @ `da40a79`.

---

### Task 1: Branch and baseline

**Files:** none created.

**Step 1: Cut the branch**

```
git checkout main && git pull --ff-only 2>$null; git checkout -b second-brain-fixes
```

Expected: `Switched to a new branch 'second-brain-fixes'` at `da40a79`.

**Step 2: Baseline check**

Run: `git status --short -- brain`
Expected: exactly `?? brain/.obsidian/` and nothing else (no hand edits to
preserve — the repair's safety precondition, D17).

**Step 3: Record the baseline vault shape**

Run: `(Get-ChildItem brain -Filter *.md).Count`
Expected: `49` (44 session records + 4 workspace notes + index.md).

### Task 2: Converter — session records (status drop, board-keys mining)

**Files:**
- Modify: `Tools\scripts\convert-to-brain.ps1` (functions `New-SessionNote`;
  new helper `Get-BoardKeys`)

**Step 1: Add the mining helper** (after `Get-Tags`):

```powershell
function Get-BoardKeys {
    param([string]$Text)
    return @([regex]::Matches($Text, '\bEAT-\d+\b') | ForEach-Object { $_.Value } | Sort-Object -Unique)
}
```

**Step 2: Rewrite `New-SessionNote`** — `status` leaves the property loop
(D15); `board-keys:` joins as a YAML list mined from the body (D11):

```powershell
function New-SessionNote {
    param($Item)
    $p = $Item.Props
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - session-record")
    foreach ($key in @("project", "session", "captured", "agent")) {
        if ($p.ContainsKey($key) -and $p[$key]) { $lines.Add("${key}: $($p[$key])") }
    }
    $keys = Get-BoardKeys $Item.Body
    if ($keys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $keys) { $lines.Add("  - $k") }
    }
    $lines.Add("source: $sourceRel/$($Item.File)")
    $lines.Add('workspace: "[[' + $Item.Project + ']]"')
    $lines.Add("---")
    $lines.Add("")
    $lines.Add($Item.Body.TrimEnd())
    return (($lines -join "`n") + "`n")
}
```

**Step 3: Dry-run verify**

Run: `pwsh -File Tools\scripts\convert-to-brain.ps1 -DryRun`
Expected: all 44 session records `SKIP (exists)` — session notes are
write-once; the property changes take effect on regeneration (Task 7).

**Step 4: Commit**

```
git add Tools\scripts\convert-to-brain.ps1
git commit -m "cs007: session-record properties - status dropped (D15), board-keys mined per record (D11)"
```

### Task 3: Converter — the entity-model split

**Files:**
- Modify: `Tools\scripts\convert-to-brain.ps1` (`New-WorkspaceNote`,
  `Update-WorkspaceComputed`; new `New-RepoNote`, `Update-RepoComputed`;
  `New-Index`; main flow)

**Step 1: Replace `New-WorkspaceNote`** — slimmed to generic-folder schema
(D6, D16, D7); sorted property order to match the update path; derived
launch-history line (D13):

```powershell
function New-WorkspaceNote {
    param($Ws, $SessionCount)
    $kind = if ($Ws.IsRepo) { "repo" } else { "folder" }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - workspace")
    if ($Ws.First) { $lines.Add("first-captured: $($Ws.First)") }
    $lines.Add("kind: $kind")
    if ($Ws.Last) { $lines.Add("last-used: $($Ws.Last)") }
    if ($Ws.Path) { $lines.Add("path: $($Ws.Path)") }
    if ($Ws.Remote) { $lines.Add('repo: "[[repo-' + $Ws.Name + ']]"') }
    $lines.Add("sessions: $SessionCount")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $($Ws.Name)")
    $lines.Add("")
    $lines.Add("## Operational")
    $lines.Add("")
    if ($Ws.Path) { $lines.Add("- Path: $($Ws.Path)") } else { $lines.Add("- Path: not present on this machine") }
    $lines.Add("- Launch history: first captured $($Ws.First), last used $($Ws.Last), $SessionCount session record(s).")
    return (($lines -join "`n") + "`n")
}
```

**Step 2: Replace `Update-WorkspaceComputed`** — recomputes; drops the
retired properties defensively; refreshes the derived body line in place:

```powershell
function Update-WorkspaceComputed {
    param($Ws, $ExistingText, $SessionCount)
    $split = Split-Frontmatter $ExistingText
    $props = $split.Props
    foreach ($retired in @("tags", "remote", "board-keys", "key-docs")) {
        if ($props.ContainsKey($retired)) { $props.Remove($retired) }
    }
    if ($Ws.Last) { $props["last-used"] = $Ws.Last }
    $props["sessions"] = $SessionCount
    if ($Ws.Remote) { $props["repo"] = "[[repo-$($Ws.Name)]]" }
    elseif ($props.ContainsKey("repo")) { $props.Remove("repo") }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - workspace")
    foreach ($key in ($props.Keys | Sort-Object)) { $lines.Add("${key}: $($props[$key])") }
    $lines.Add("---")
    $lines.Add("")
    $newLine = "- Launch history: first captured $($Ws.First), last used $($Ws.Last), $SessionCount session record(s)."
    $body = $split.Body -replace "(?m)^- Launch history: .*$", $newLine
    $lines.Add($body.TrimEnd())
    return (($lines -join "`n") + "`n")
}
```

**Step 3: Add the repo-note functions** — generated EA snapshot (D4);
curated Relationships and Key-docs lines preserved across regeneration;
filename `repo-<name>.md` (D7); remoted workspaces only (D3):

```powershell
function New-RepoNote {
    param($Ws, $BoardKeys)
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - ea/repo")
    if ($BoardKeys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $BoardKeys) { $lines.Add("  - $k") }
    }
    $lines.Add("remote: $($Ws.Remote)")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $($Ws.Name)")
    $lines.Add("")
    $lines.Add("## Characteristics")
    $lines.Add("")
    $lines.Add("- Remote: $($Ws.Remote)")
    $keysLine = if ($BoardKeys.Count) { $BoardKeys -join ", " } else { "none recorded" }
    $lines.Add("- Board keys: $keysLine")
    $lines.Add("- Key docs: none recorded.")
    $lines.Add("")
    $lines.Add("## Relationships")
    $lines.Add("")
    $lines.Add("- Realizes (Application/Component): none recorded.")
    $lines.Add("- Serves (Domain): none recorded.")
    $lines.Add("- Built on (Software): none recorded.")
    return (($lines -join "`n") + "`n")
}

function Update-RepoComputed {
    param($Ws, $ExistingText, $BoardKeys)
    $split = Split-Frontmatter $ExistingText
    $preserved = @()
    if ($split.Body -match "(?s)## Relationships\r?\n(.*)\z") {
        foreach ($line in ($Matches[1] -split "\r?\n")) {
            $t = $line.Trim()
            if (-not $t) { continue }
            if ($t -match "^- (Realizes|Serves|Built on)[^:]*: none recorded\.?$") { continue }
            if ($t.StartsWith("- ")) { $preserved += $t } else { $preserved += "- $t" }
        }
    }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - ea/repo")
    if ($BoardKeys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $BoardKeys) { $lines.Add("  - $k") }
    }
    if ($Ws.Remote) { $lines.Add("remote: $($Ws.Remote)") }
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $($Ws.Name)")
    $lines.Add("")
    $lines.Add("## Characteristics")
    $lines.Add("")
    $lines.Add("- Remote: $($Ws.Remote)")
    $keysLine = if ($BoardKeys.Count) { $BoardKeys -join ", " } else { "none recorded" }
    $lines.Add("- Board keys: $keysLine")
    if ($split.Body -match "(?m)^- Key docs: (.*)$") { $lines.Add("- Key docs: $($Matches[1].Trim())") }
    else { $lines.Add("- Key docs: none recorded.") }
    $lines.Add("")
    $lines.Add("## Relationships")
    $lines.Add("")
    $lines.Add("- Realizes (Application/Component): none recorded.")
    $lines.Add("- Serves (Domain): none recorded.")
    $lines.Add("- Built on (Software): none recorded.")
    foreach ($line in $preserved) { $lines.Add($line) }
    return (($lines -join "`n") + "`n")
}
```

**Step 4: Extend `New-Index`** — collect repo notes and emit the Repos
section (D18). In the note loop add:

```powershell
        if ($f.BaseName -match "^repo-(.+)$") {
            $split = Split-Frontmatter $text
            $remote = if ($split.Props.ContainsKey("remote")) { $split.Props["remote"] } else { "" }
            $repoLines += [pscustomobject]@{ Base = $f.BaseName; Name = $Matches[1]; Remote = $remote }
        }
```

(initialize `$repoLines = @()` beside `$wsLines`; emit after the Workspaces
section:)

```powershell
    $idx.Add("")
    $idx.Add("## Repos")
    $idx.Add("")
    if ($repoLines.Count) { foreach ($r in ($repoLines | Sort-Object Name)) { $idx.Add("- [[$($r.Base)]] - $($r.Remote)") } } else { $idx.Add("- none yet") }
```

**Step 5: Main flow — repo-note create/update.** Compute the per-project
aggregate once (after `$workspaces` is built):

```powershell
$boardKeysByProject = @{}
foreach ($item in $parsed) {
    $k = Get-BoardKeys $item.Body
    if ($k.Count) {
        if (-not $boardKeysByProject.ContainsKey($item.Project)) { $boardKeysByProject[$item.Project] = [System.Collections.Generic.HashSet[string]]::new() }
        foreach ($x in $k) { $boardKeysByProject[$item.Project].Add($x) | Out-Null }
    }
}
```

In the workspace loop, after the workspace create/update, add:

```powershell
    if ($ws.Remote) {
        $repoTarget = Join-Path $vaultDir "repo-$name.md"
        $agg = if ($boardKeysByProject.ContainsKey($name)) { @($boardKeysByProject[$name] | Sort-Object) } else { @() }
        if (Test-Path -LiteralPath $repoTarget) {
            Set-Content -LiteralPath $repoTarget -Value (Update-RepoComputed $ws (Get-Content -LiteralPath $repoTarget -Raw) $agg) -NoNewline -Encoding utf8
        } else {
            Set-Content -LiteralPath $repoTarget -Value (New-RepoNote $ws $agg) -NoNewline -Encoding utf8
        }
    }
```

Also extend the dry-run's Workspaces block with a repo-note line:

```powershell
        if ($ws.Remote) { Write-Output "    repo note: $(if ($ws.NoteExists) { 'UPDATE' } else { 'CREATE' }) -> $Vault/repo-$name.md" }
```

**Step 6: Dry-run verify**

Run: `pwsh -File Tools\scripts\convert-to-brain.ps1 -DryRun`
Expected: workspaces `UPDATE`; three new lines `repo note: CREATE ->
brain/repo-gtm-customs-efiling.md`, `.../repo-gtm-customs-efiling-monitor-agent.md`,
`.../repo-enterprise-architecture-documentation.md`; **no** repo-note line
for `mpennell-virtual-agent` (local-only, identity view).

**Step 7: Commit**

```
git add Tools\scripts\convert-to-brain.ps1
git commit -m "cs007: the entity-model split - workspace slimmed to generic-folder schema, repo notes as generated EA snapshots (D2-D9, D16-D18)"
```

### Task 4: Skill — second-brain contract rewrite

**Files:**
- Modify: `.agents\skills\second-brain\SKILL.md` (repo-local; no canonical
  redeploy)

Edits, section by section (keep the file under the 500-line ceiling):

**Step 1: §1 tag taxonomy** — the `#ea/repo` row becomes: *"the EA repo
entity — a **remote-anchored** repository record (`repo-<name>.md`), schema
per the `enterprise-architect` skill's Repo-record definition. `#ea/app`,
`#ea/team`, … reserved. `#ea-entity` retired."* The dual-duty bullet's
multi-tag sentence changes to: *"Tags are attributes, not note kinds; after
cs007 the workspace and repo records are separate notes — a repo note
carries `#ea/repo` alone, its workspace carries `#workspace` alone."*

**Step 2: §1 new subsection "The two record classes"** (after the tag
taxonomy) — workspace: generic-folder information only (path, kind as a
folder mechanism fact, launch history derived, sessions, the `repo:` link
when a repo note exists); readable recent-activity line kept, derived in
the same update as `last-used`/`sessions`. Repo: an **EA entity record**
(`repo-<name>.md`), **identity-gated on the remote** (a repo record exists
only when a remote anchors it — the objectivity requirement), a **generated
snapshot** (characteristics regenerate; curated Relationships and Key-docs
lines are preserved across regeneration); no change history in the repo
note. Naming: `repo-<name>.md`, workspace notes keep plain names.

**Step 3: §1 property mapping** — session records gain `board-keys:` (mined
`\bEAT-\d+\b` from the report body, sorted, deduped; omitted when none) and
lose `status:`; workspace: `kind`, `path`, `first-captured`, `last-used`,
`sessions`, `repo:` (wikilink, present only when the repo note exists);
repo: `remote:` (the objective anchor, observed and updated), `board-keys:`
(aggregate).

**Step 4: §1 note formats** — add the **cross-reference convention**:
record-to-record links are frontmatter wikilink properties within this
vault; external references are plain values or URLs in properties (board
keys as plain keys, remotes as URLs); body text stays self-contained prose.
The `#ea/*` reservation implies future entity types reusing this
convention.

**Step 5: §1 `.obsidian\` contract** — no text change (the defect was
untracked state, fixed by the repair commit, not contract wording).

**Step 6: §1 index spec** — add the Repos section (repo name, remote) to
the contents list.

**Step 7: §2 workflows** — workspace create/update per the new schema; new
**repo create/update** workflow (first observation of a remote creates
`repo-<name>.md`; `remote:` refreshes when origin changes — the filename
never changes; a workspace gaining a remote gets its repo note at the next
run; multi-clone dedupe by remote-URL match); report conversion gains the
board-keys mining; index regeneration per the new spec.

**Step 8: §3 retrieval** — the Scope examples update: `tag:#ea/repo` selects
repo records; `board-keys:` property search is a first-class scope.

**Step 9: §5 execution contract** — replace the run's-record sentence: the
run **never commits**; **the master session commits the vault on main** —
at its startup pass the master commits uncommitted vault changes to its
current branch (normally main; during CS branch work vault changes ride
that branch). (User decision 2026-11-20.)

**Step 10: Verify** — line count `< 500`; pre-deploy checklist items
(name match, description, triggers) unaffected.

**Step 11: Commit**

```
git add .agents\skills\second-brain\SKILL.md
git commit -m "cs007: second-brain contract - the split, identity view, cross-reference convention, master-owned commits (D2-D18)"
```

### Task 5: Skill — enterprise-architect Repo-record schema + deploy

**Files:**
- Modify: `Tools\user\skills\enterprise-architect\SKILL.md` (canonical)
- Deploy: `~\.agents\skills\enterprise-architect\SKILL.md`

**Step 1: Add the schema section** (after the Working rules):

```markdown
## The Repo record schema

The second brain's repo records (`repo-<name>.md` in the framework
repository's vault) implement this entity's schema — the correlation
between this skill and the brain (cs007):

- **Characteristics** (generated snapshot, mechanically maintained):
  name, remote URL (the objective identity anchor — a repo record exists
  only when a remote anchors it), mined board keys, key docs (curated).
- **Relationships** (curated, preserved across regeneration):
  realizes (Application/Component), serves (Domain), built on (Software).
- No change history lives in the record — the work's history is the
  linked session records; the record itself is a snapshot.
```

**Step 2: Deploy hash-verified**

```
Copy-Item Tools\user\skills\enterprise-architect\SKILL.md ~\.agents\skills\enterprise-architect\SKILL.md -Force
pwsh -File Tools\scripts\verify-skills.ps1
```

Expected: no `MISMATCH`/`MISSING` lines — gate GREEN.

**Step 3: Commit**

```
git add Tools\user\skills\enterprise-architect\SKILL.md
git commit -m "cs007: enterprise-architect gains the Repo-record schema (D5); deployed hash-verified, gate GREEN"
```

### Task 6: Skill — virtual-administrator vault-commit step

**Files:**
- Modify: `.agents\skills\virtual-administrator\SKILL.md` (repo-local)

**Step 1: §2 (Ingest inbox items)** — add the vault-commit step at the
pass's start, before the pass processes the inbox:

```markdown
- **Vault commit (cs007 D14):** if `git status --porcelain -- brain` shows
  changes beyond the ignored desktop state, commit them —
  `git add brain` then `git commit -m "second-brain: vault updates from extraction run(s)"`
  — on the current branch (normally main; the run itself never commits).
```

**Step 2: Commit**

```
git add .agents\skills\virtual-administrator\SKILL.md
git commit -m "cs007: administrator pass commits the vault (D14 - master-owned, on main)"
```

### Task 7: Migration script — the vault repair

**Files:**
- Create: `build\migrations\cs007\repair-vault.ps1`

**Step 1: Write the script**

```powershell
# repair-vault.ps1 — cs007 one-time vault repair (D17 wipe-and-regenerate).
param([switch]$DryRun)
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { throw "run from within the repository" }
$brain = Join-Path $repoRoot "brain"
# Safety: only the untracked engine pair may be outstanding (D17 precondition).
$dirty = @(git status --porcelain -- brain | Where-Object { $_ -notmatch '^\?\? brain/\.obsidian/' })
if ($dirty.Count) { throw "unexpected brain changes - aborting: $($dirty -join '; ')" }
if ($DryRun) { Write-Output "DRY RUN - would delete $($brain)\*.md and regenerate"; exit 0 }
Get-ChildItem -LiteralPath $brain -Filter *.md | Remove-Item -Force
& (Join-Path $repoRoot "Tools\scripts\convert-to-brain.ps1")
git add (Join-Path $brain ".obsidian/app.json") (Join-Path $brain ".obsidian/core-plugins.json")
Write-Output "repair complete - notes regenerated, engine pair staged"
```

**Step 2: Dry-run it**

Run: `pwsh -File build\migrations\cs007\repair-vault.ps1 -DryRun`
Expected: the DRY RUN line, no deletions.

**Step 3: Execute the repair**

Run: `pwsh -File build\migrations\cs007\repair-vault.ps1`
Expected: converter output — `session records: 44 written, 0 skipped`,
`workspaces: 4 created`, `index.md regenerated`; `repair complete`.

**Step 4: Commit (repair + regenerated vault + staged engine pair)**

```
git add brain build\migrations\cs007
git commit -m "cs007: vault repaired - wipe-and-regenerate under the corrected contract (D1, D17); engine pair committed (D5)"
```

### Task 8: Verification and CS sync

**Step 1: Integrity checks** (Validation checklist in the CS):

```
git status --short -- brain          # expected: clean
(Get-ChildItem brain -Filter *.md).Count   # expected: 52 (44 + 4 + 3 + index)
Select-String -Path brain\mpennell-virtual-agent.md -Pattern 'ea/repo|## Enterprise|EAT board keys'   # expected: no matches
Select-String -Path brain\*.md -Pattern '^status:' | Measure-Object   # expected: 0
Select-String -Path brain\repo-gtm-customs-efiling.md -Pattern 'EAT-20'   # expected: mined keys present
pwsh -File Tools\scripts\convert-to-brain.ps1 -DryRun   # expected: all SKIP, workspaces UPDATE, repo notes UPDATE
pwsh -File Tools\scripts\verify-skills.ps1              # expected: gate GREEN
```

**Step 2: Dangling-link sweep**

Run: a frontmatter-wikilink scan over `brain\*.md` (`workspace:`, `repo:`,
index links) resolving every target to an existing filename.
Expected: zero dangling.

**Step 3: Retrieval spot-checks** (the mechanical half of the brain test):
index-alone orientation; workspace → repo → sessions walk on
`gtm-customs-efiling`; `board-keys:` search across session records.

**Step 4: Sync the CS** — check off the CS's Implementation and Validation
checkboxes with receipts; commit.

```
git add Docs\cs007-second-brain-fixes.md
git commit -m "cs007: CS synced in place (stage-4 rule) - implementation and validation receipts"
```

---

**Execution notes:**

- One-time scripts live under `build\migrations\cs007\` and are deleted at
  close (stage-6 rule).
- `Docs (at merge)` items (design doc, README, ideas Done) execute at
  merge, not in this plan — stage 5/6 flow.
- The master session's next startup pass carries the first live vault
  commit under D14; the repair commit on this branch is the CS's own.
