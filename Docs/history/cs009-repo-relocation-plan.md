# cs009 repo-relocation Implementation Plan

> **For the executing session:** this plan is executed in the session that wrote it — the standing-routing minion itself (virtual-agent-bootstrap §5: create the CS, grill it to Final, generate the plan, implement). Routing per the SDLC table: `executing-plans` (batched with checkpoints) — the work is small and bounded; subagent dispatch would be overhead. Explicit-path staging throughout (D12); never `git add -A`.

**Goal:** Host this repo on GitHub (`afi-sandbox/mpennell-virtual-agent`, private) and repoint every live surface from `source\projects` to `source\repos`, with the physical move staged as a post-session manual procedure.

**Architecture:** Work-then-move (D2): all edits, commits, and the push happen at the old path; the folder relocates after both sessions end. The vault self-heals via a small converter rule (D4) rather than vault writes (minions are read-only to `brain\`). Home deployments and the shell profile are updated by byte-copy/direct edit with receipts in the CS.

**Tech stack:** PowerShell 7 (`pwsh`), git (HTTPS via Git Credential Manager), Markdown skill/doc canonicals, the standing gate `Tools\scripts\verify-skills.ps1`.

**CS:** [cs009-repo-relocation.md](cs009-repo-relocation.md) — Final; 13 decisions, all 7 open questions resolved.

---

### Task 1: Create the work branch

**Step 1: Create and switch**

```powershell
git checkout -b repo-relocation
```

Expected: `Switched to a new branch 'repo-relocation'`. The master's uncommitted collateral (brain files, attention-list, kanban-summary, activity-log, untracked inbox/brain items) rides the working tree — never staged.

### Task 2: CS-creation commit (Commit A)

**Files:**
- Modify: `Docs\cs009-repo-relocation.md` (none — already Final on disk)
- Modify: `Docs\virtual-agent-ideas.md`

**Step 1: Add the In-progress marker** — directly under the `## I-012 — Host the virtual agent repo on GitHub...` heading, insert:

```markdown
> **In progress:** [cs009](cs009-repo-relocation.md)
```

**Step 2: Stage by path and commit**

```powershell
git add Docs/cs009-repo-relocation.md Docs/virtual-agent-ideas.md
git commit -m "cs009: CS Final + ideas-doc In-progress marker - I-012 grilled to Final in-session (13 decisions, all 7 open questions resolved); the who-creates refinement rides the CS-creation commit"
```

Expected: commit created; `git status` still shows the master's collateral as unstaged.

### Task 3: The reference sweep (Commit B)

**Files:**
- Modify: `README.md` (line 39)
- Modify: `.agents\skills\virtual-agent-bootstrap\SKILL.md` (lines 29, 125, 167)
- Modify: `Tools\user\skills\virtual-minion-bootstrap\SKILL.md` (line 36)
- Modify: `Tools\user\skills\virtual-session-collector\SKILL.md` (lines 10, 31, 33, 65, 114, 115)
- Modify (outside repo): `%USERPROFILE%\OneDrive - Ashley Furniture Industries, Inc\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` (the `My-Virtual-Agent` `cd`)

**Step 1: Edit the four in-repo files** — every `source\projects\mpennell-virtual-agent` becomes `source\repos\mpennell-virtual-agent`, including the two escaped forms in the collector (`C:\\Users\\mpennell\\source\\projects\\...` → `C:\\Users\\mpennell\\source\\repos\\...`). Exact strings:

- `README.md:39` — `    cd "C:\Users\mpennell\source\projects\mpennell-virtual-agent"` → repos
- `virtual-agent-bootstrap:29` — `` (`C:\Users\mpennell\source\projects\mpennell-virtual-agent`). Invoked from any other `` → repos
- `virtual-agent-bootstrap:125` — `    cd "C:\Users\mpennell\source\projects\mpennell-virtual-agent"` → repos
- `virtual-agent-bootstrap:167` — `wt -w new nt -d "C:\Users\mpennell\source\projects\mpennell-virtual-agent" pwsh ...` → repos
- `virtual-minion-bootstrap:36` — the vault location line → repos
- `virtual-session-collector:10,31,33,65` — the four prose/code paths → repos
- `virtual-session-collector:114,115` — the two escaped permission paths → repos

**Step 2: Verify the sweep** — a full-repo grep for `source.projects` must return only the deliberately-unchanged surfaces:

```powershell
git grep -n "source.projects"
git grep -n "source..projects" -- Tools/user/skills/virtual-session-collector/SKILL.md
```

Expected: only `Tools\user\agents\README.md` (the archive path — different repo, stays), historical records (ideas doc, profile-change-log, activity log, brain), and zero live references elsewhere.

**Step 3: Byte-copy the two home deployments and hash-verify**

```powershell
Copy-Item Tools\user\skills\virtual-minion-bootstrap\SKILL.md "$HOME\.agents\skills\virtual-minion-bootstrap\SKILL.md" -Force
Copy-Item Tools\user\skills\virtual-session-collector\SKILL.md "$HOME\.agents\skills\virtual-session-collector\SKILL.md" -Force
(Get-FileHash Tools\user\skills\virtual-minion-bootstrap\SKILL.md).Hash -eq (Get-FileHash "$HOME\.agents\skills\virtual-minion-bootstrap\SKILL.md").Hash
(Get-FileHash Tools\user\skills\virtual-session-collector\SKILL.md).Hash -eq (Get-FileHash "$HOME\.agents\skills\virtual-session-collector\SKILL.md").Hash
```

Expected: both comparisons `True` (byte-copy, raw hashes match — the cs008 D11 rule).

**Step 4: Edit the shell profile** — in `%USERPROFILE%\OneDrive - Ashley Furniture Industries, Inc\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`, the `My-Virtual-Agent` function's `cd` becomes:

```powershell
    cd "$HOME\source\repos\mpennell-virtual-agent"
```

Receipt recorded in the CS (D10). The launcher is stale until the move — noted in the CS manual procedures.

**Step 5: Run the gate**

```powershell
pwsh Tools\scripts\verify-skills.ps1
```

Expected: `Result: GREEN`.

**Step 6: Commit**

```powershell
git add README.md .agents/skills/virtual-agent-bootstrap/SKILL.md Tools/user/skills/virtual-minion-bootstrap/SKILL.md Tools/user/skills/virtual-session-collector/SKILL.md
git commit -m "cs009: reference sweep - the four live surfaces repointed to source\repos (README launcher, virtual-agent-bootstrap binding+launchers, minion bootstrap's vault location, session-collector paths incl. escaped forms); home deploys byte-copied hash-verified; the profile launcher function updated (D10)"
```

### Task 4: The converter path rule (Commit C) — harness-first

**Files:**
- Test: `build\migrations\cs009\verify-path-rule.ps1` (created first, run to fail)
- Modify: `Tools\scripts\convert-to-brain.ps1` (`Update-WorkspaceComputed`, lines ~182-219)

**Step 1: Write the harness** — `build\migrations\cs009\verify-path-rule.ps1`, modeled on the cs008 harness (deleted; text in git history, `adfa954`). It simulates the post-move state: the converter probes `$HOME\source\repos` for the probe project, so a throwaway folder there makes the record carry the NEW path while the seeded note carries the old one.

```powershell
# verify-path-rule.ps1 - cs009 one-time harness (deleted at close). Proves the
# Update-WorkspaceComputed path rule: a note carrying the pre-move path comes out
# of the real converter carrying the post-move path (frontmatter AND body), a
# note for a workspace absent on this machine keeps its path, and a second pass
# changes nothing. Harness folders only - never brain\.
param()
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$repoRoot = git rev-parse --show-toplevel
if (-not $repoRoot) { throw "run from within the repository" }
$Probe = "cs009-harness-probe"      # folder is created under source\repos, removed in cleanup
$Nowhere = "cs009-harness-nowhere"  # folder exists in no root - the empty-path case
$base = Join-Path $repoRoot "build\migrations\cs009"
$srcDir = Join-Path $base ".harness-source"
$vaultDir = Join-Path $base ".harness-vault"
$probeFolder = Join-Path $HOME "source\repos\$Probe"
foreach ($d in @($srcDir, $vaultDir)) {
    if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}
New-Item -ItemType Directory -Force -Path $probeFolder | Out-Null

function New-HarnessNote {
    param([string]$Project, [string]$OldPath)
    @"
---
tags:
  - workspace
first-captured: 2026-11-01T00:00:00.000Z
kind: folder
last-used: 2026-11-01T00:00:00.000Z
path: $OldPath
sessions: 1
---

# $Project

## Operational

- Path: $OldPath
- Launch history: first captured 2026-11-01T00:00:00.000Z, last used 2026-11-01T00:00:00.000Z, 1 session record(s).
"@
}
Set-Content -LiteralPath (Join-Path $vaultDir "$Probe.md") -Value (New-HarnessNote $Probe "C:\Users\mpennell\source\projects\$Probe")
Set-Content -LiteralPath (Join-Path $vaultDir "$Nowhere.md") -Value (New-HarnessNote $Nowhere "C:\Users\mpennell\source\projects\$Nowhere")

$report = @"
---
project: $Probe
session: cs009 path-rule harness probe
captured: 2026-11-21T00:00:00.000Z
agent: opencode
---

# Harness probe report

Probe body for the cs009 path-rule harness.
"@
Set-Content -LiteralPath (Join-Path $srcDir "internal-20261121T000000Z-$Probe-harness.md") -Value $report

$reportNowhere = @"
---
project: $Nowhere
session: cs009 path-rule harness probe (empty-path case)
captured: 2026-11-21T00:00:00.000Z
agent: opencode
---

# Harness probe report (empty-path case)

The converter must see a report for this project for its workspace to enter the
update path with an empty record path (no folder exists in any root).
"@
Set-Content -LiteralPath (Join-Path $srcDir "internal-20261121T000001Z-$Nowhere-harness.md") -Value $reportNowhere

& (Join-Path $repoRoot "Tools\scripts\convert-to-brain.ps1") -Source "build\migrations\cs009\.harness-source" -Vault "build\migrations\cs009\.harness-vault"
if ($LASTEXITCODE -ne 0) { throw "converter run failed" }

$newPath = "C:\Users\mpennell\source\repos\$Probe"
$probeNote = Join-Path $vaultDir "$Probe.md"
$probeText = Get-Content -LiteralPath $probeNote -Raw
if ($probeText -notmatch [regex]::Escape("path: $newPath")) { Write-Output "FRONTMATTER REFRESH FAIL"; exit 1 }
if ($probeText -notmatch [regex]::Escape("- Path: $newPath")) { Write-Output "BODY REFRESH FAIL"; exit 1 }
if ($probeText -match [regex]::Escape("source\projects")) { Write-Output "STALE PATH REMAINS"; exit 1 }

$nowhereNote = Join-Path $vaultDir "$Nowhere.md"
$nowhereText = Get-Content -LiteralPath $nowhereNote -Raw
$oldNowhere = "C:\Users\mpennell\source\projects\$Nowhere"
if ($nowhereText -notmatch [regex]::Escape("path: $oldNowhere")) { Write-Output "EMPTY-PATH CASE FAIL (frontmatter changed)"; exit 1 }
if ($nowhereText -notmatch [regex]::Escape("- Path: $oldNowhere")) { Write-Output "EMPTY-PATH CASE FAIL (body changed)"; exit 1 }

$probeBefore = (Get-FileHash $probeNote).Hash
$nowhereBefore = (Get-FileHash $nowhereNote).Hash
& (Join-Path $repoRoot "Tools\scripts\convert-to-brain.ps1") -Source "build\migrations\cs009\.harness-source" -Vault "build\migrations\cs009\.harness-vault" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "second converter run failed" }
if ($probeBefore -ne (Get-FileHash $probeNote).Hash) { Write-Output "IDEMPOTENCY FAIL (probe)"; exit 1 }
if ($nowhereBefore -ne (Get-FileHash $nowhereNote).Hash) { Write-Output "IDEMPOTENCY FAIL (nowhere)"; exit 1 }

Remove-Item -LiteralPath $srcDir, $vaultDir, $probeFolder -Recurse -Force
Write-Output "HARNESS PASS: refresh + empty-path preserved + idempotent"
exit 0
```

**Step 2: Run the harness to verify it fails** (the rule does not exist yet)

```powershell
pwsh build\migrations\cs009\verify-path-rule.ps1
```

Expected: `FRONTMATTER REFRESH FAIL`, exit 1. (If it passes before the fix, the harness is wrong — stop and fix the harness first.)

**Step 3: Implement the rule** in `Update-WorkspaceComputed` — after the computed-prop block (`last-used`/`sessions`/`repo`, converter lines ~189-192), add:

```powershell
    if ($Ws.Path) { $props["path"] = $Ws.Path }
```

and in the body section, after the Launch-history rewrite (~line 207), add:

```powershell
    if ($Ws.Path) { $body = $body -replace "(?m)^- Path: .*$", "- Path: $($Ws.Path)" }
```

Notes: the `$Ws.Path` guard is the local-present case (D4) — a workspace absent on this machine keeps its recorded path; assignment is idempotent (a second run writes the same value); the frontmatter emit loop sorts keys, so `path` lands in alphabetical position exactly as the create path emits it.

**Step 4: Parse-check the converter**

```powershell
pwsh -NoProfile -Command "$e=$null; [void][System.Management.Automation.Language.Parser]::ParseFile('Tools\scripts\convert-to-brain.ps1',[ref]$null,[ref]$e); if ($e.Count) { $e; exit 1 } else { 'PARSE OK' }"
```

Expected: `PARSE OK`.

**Step 5: Run the harness to verify it passes**

```powershell
pwsh build\migrations\cs009\verify-path-rule.ps1
```

Expected: `HARNESS PASS: refresh + empty-path preserved + idempotent`, exit 0. (Also the converter's parse receipt.)

**Step 6: Run the gate again**

```powershell
pwsh Tools\scripts\verify-skills.ps1
```

Expected: `Result: GREEN`.

**Step 7: Commit**

```powershell
git add Tools/scripts/convert-to-brain.ps1 build/migrations/cs009/verify-path-rule.ps1
git commit -m "cs009: converter path rule - Update-WorkspaceComputed refreshes path frontmatter and body Path line for locally-present workspaces (empty-path case preserved); harness-verified (refresh + empty-path + idempotent)"
```

### Task 5: Stage-4 sync (Commit D)

**Files:**
- Modify: `Docs\cs009-repo-relocation.md`

**Step 1:** check off Implementation items 1-5 and the Validation items in place, each with its receipt (commit hashes, harness output line, gate result, hash comparisons). Docs (at merge) items stay unchecked until the close.

**Step 2: Commit**

```powershell
git add Docs/cs009-repo-relocation.md
git commit -m "cs009: CS synced in place (stage-4 rule) - implementation and validation receipts recorded; the move and post-move vault receipts stay open as manual procedures"
```

### Task 6: Stage 5 — finish (the user's one approval)

**Step 1: Verify the branch state**

```powershell
git status --short --branch
git log main..repo-relocation --oneline
```

Expected: clean of staged items; the four cs009 commits listed.

**Step 2: Ask the user** — merge `repo-relocation` to main now? (The one approval point, D13.)

**Step 3: On approval, merge**

```powershell
git checkout main && git merge --ff-only repo-relocation
```

Expected: fast-forward; `main` carries all four cs009 commits.

### Task 7: Stage 6 — close

**Files:**
- Modify: `Docs\virtual-agent-design.md` (the D18 decision row)
- Modify: `Docs\virtual-agent-ideas.md` (I-012 → Done)
- Delete: `Docs\cs009-repo-relocation.md`, `Docs\cs009-repo-relocation-plan.md`, `build\migrations\cs009\`
- Append (uncommitted): `logs\activity-log.md` (the traceability line)

**Step 1: Fold into the design doc** — add the D18 row to the Decisions table: the hosting decision (GitHub afi-sandbox, private, direct-to-main stays), the work-then-move sequencing with the post-session manual move, the reference-sweep inventory (four in-repo surfaces + profile + home deploys), and the converter path rule (workspace notes self-heal their path at the next extraction run; local-present case only). If the implementation-structure section states the repo's local location, update it (verified: no path reference today).

**Step 2: Check the guide** — `Docs\virtual-agent-guide.md` for any launch-instruction path naming (verified none in the sweep; correct at merge if the check finds one).

**Step 3: Mark I-012 Done** — move the idea entry to the Done section with `**✅ Done 2026-11-21.** Executed and closed in cs009 (merged to main 2026-11-21): ...` — the delivery callout naming what landed and what stays open (the manual move, the post-move vault receipts). Remove the In-progress marker with the move.

**Step 4: Delete the CS, plan, and migration harness**

```powershell
git rm Docs/cs009-repo-relocation.md Docs/cs009-repo-relocation-plan.md
Remove-Item -Recurse -Force build\migrations\cs009
```

**Step 5: Write the traceability line** to `logs\activity-log.md` (rides uncommitted with the master's collateral, per the cs008 direction): source (cs009 + branch `repo-relocation`), timing (merge/close 2026-11-21), disposition ("removed; text in git history").

**Step 6: Commit the close**

```powershell
git add Docs/virtual-agent-design.md Docs/virtual-agent-ideas.md
git commit -m "cs009: merged and closed (stage 6) - I-012 Done with the delivery callout; design doc D18 row (hosting, the move, the converter rule); CS, plan, and migration harness deleted per D11 (text in git history); traceability line in the activity log; the move and post-move vault receipts stay open as manual procedures"
```

### Task 8: Branch cleanup, remote, and the push

**Step 1: Retire the branches**

```powershell
git branch -d repo-relocation
git branch -d second-brain
```

Expected: both deleted (fully merged — verified pre-plan: zero unmerged commits on `second-brain`).

**Step 2: Attach the remote**

```powershell
git remote add origin https://github.com/afi-sandbox/mpennell-virtual-agent.git
git remote -v
```

Expected: origin listed (fetch + push).

**Step 3: Push**

```powershell
git push -u origin main
```

Expected: `main` pushed and tracking set. A GCM browser flow may appear on first push — the user completes it if so.

**Step 4: Verify the remote**

```powershell
git ls-remote origin
git status --short --branch
```

Expected: `refs/heads/main` listed with the local HEAD's hash; `## main...origin/main` with no divergence.

### Task 9: Post the close-out report

**Files:**
- Create: `inbox\internal\internal-<timestamp>Z-mpennell-virtual-agent-cs009-repo-relocation.md` (uncommitted; `status: new` frontmatter)

**Step 1:** author the session summary per `virtual-session-collector` — request, work performed, decisions (D1-D13), receipts, follow-ups (the manual move, the post-move vault receipts), open questions (none). Post it to `inbox\internal\` with `status: new`. The master's next startup pass ingests it.

---

## Checkpoints

- After Task 3: the sweep grep is clean and the gate is GREEN before any commit beyond A.
- After Task 4: the harness passes and the gate stays GREEN before Task 5.
- Task 6 Step 2: the merge waits for the user's explicit approval.
- Task 8 Step 3: the push waits for everything else to be done — the remote's first state is the fully closed repo.
