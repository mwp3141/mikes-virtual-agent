# cs008 first-sweep Implementation Plan

> **For the executing session:** this plan is executed by the standing-routing
> minion session that authored it (user direction, 2026-11-21 — the routing
> named this session to grill the CS and implement it; `virtual-agent-bootstrap`
> §5). It routes internally per its SDLC table: `executing-plans` (batched with
> checkpoints), `verification-before-completion` discipline throughout, and the
> harness-first shape of `test-driven-development` for the converter fix. Every
> commit stages explicit paths only — never `git add -A` (spawn direction).
> No commit ever touches `brain\` — vault commits are master-owned (D14).

**Goal:** deliver I-013's five items — the second-brain link fix, the recorded
Jira transition path, the static agent registry, the generic-analyst persona,
and the CRLF drift cleanup — as one batched pass on branch `first-sweep`
(cs008, Final).

**Architecture:** a PowerShell emit-side quote guard makes link-valued
frontmatter round-trip idempotently; two skills' menu text switches from
filesystem discovery to a declared registry table that the gate pairwise-checks;
a new roster persona lands as a file plus a row; seven home copies are
byte-copied back from LF canonical so raw hashes match, with a byte-copy
deploy rule preventing recurrence.

**Tech Stack:** PowerShell 7 (pwsh), markdown skills, PyYAML (probe only),
git on Windows.

**CS:** [cs008-first-sweep.md](cs008-first-sweep.md) — the design record; this
plan carries the how.

---

### Task 1: Second-brain link fix (harness-first)

**Files:**
- Create: `build/migrations/cs008/verify-link-fix.ps1` (one-time harness; deleted at close)
- Modify: `Tools/scripts/convert-to-brain.ps1` (the `Update-WorkspaceComputed` emit loop)

**Step 1: Write the harness (the failing test)**

Create `build/migrations/cs008/verify-link-fix.ps1` exactly:

```powershell
# verify-link-fix.ps1 - cs008 one-time harness (deleted at close). Proves the
# Update-WorkspaceComputed fix: a defective (unquoted) workspace note comes out
# of the real converter quoted, a second pass changes nothing, and YAML reads
# the repo property as a string. Harness folders only - never brain\.
param()
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$repoRoot = git rev-parse --show-toplevel
if (-not $repoRoot) { throw "run from within the repository" }
$Project = "gtm-customs-efiling"
$base = Join-Path $repoRoot "build\migrations\cs008"
$srcDir = Join-Path $base ".harness-source"
$vaultDir = Join-Path $base ".harness-vault"
foreach ($d in @($srcDir, $vaultDir)) {
    if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}
$wsNote = @"
---
tags:
  - workspace
first-captured: 2026-11-01T00:00:00.000Z
kind: repo
last-used: 2026-11-01T00:00:00.000Z
path: C:\Users\mpennell\source\projects\$Project
repo: [[repo-$Project]]
sessions: 1
---

# $Project

## Operational

- Path: C:\Users\mpennell\source\projects\$Project
- Launch history: first captured 2026-11-01T00:00:00.000Z, last used 2026-11-01T00:00:00.000Z, 1 session record(s).
"@
Set-Content -LiteralPath (Join-Path $vaultDir "$Project.md") -Value $wsNote
$report = @"
---
project: $Project
session: cs008 link-fix harness probe
captured: 2026-11-21T00:00:00.000Z
agent: opencode
---

# Harness probe report

Probe body for the cs008 link-fix harness.
"@
Set-Content -LiteralPath (Join-Path $srcDir "internal-20261121T000000Z-$Project-harness.md") -Value $report
& (Join-Path $repoRoot "Tools\scripts\convert-to-brain.ps1") -Source "build\migrations\cs008\.harness-source" -Vault "build\migrations\cs008\.harness-vault"
if ($LASTEXITCODE -ne 0) { throw "converter run failed" }
$note = Join-Path $vaultDir "$Project.md"
$line = (Get-Content -LiteralPath $note) -match '^repo:' | Select-Object -First 1
Write-Output "repo line: $line"
if ($line -notmatch '^repo: "\[\[repo-.+\]\]"$') { Write-Output "PROBE FAIL"; exit 1 }
$before = (Get-FileHash $note).Hash
& (Join-Path $repoRoot "Tools\scripts\convert-to-brain.ps1") -Source "build\migrations\cs008\.harness-source" -Vault "build\migrations\cs008\.harness-vault" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "second converter run failed" }
if ($before -ne (Get-FileHash $note).Hash) { Write-Output "IDEMPOTENCY FAIL"; exit 1 }
$yaml = python -c "import yaml, io; t = io.open(r'$note', encoding='utf-8').read(); fm = t.split('---')[1]; d = yaml.safe_load(fm); print(type(d['repo']).__name__)"
if ($yaml -ne 'str') { Write-Output "YAML PROBE FAIL: $yaml"; exit 1 }
Remove-Item -LiteralPath $srcDir, $vaultDir -Recurse -Force
Write-Output "HARNESS PASS: quoted + idempotent + YAML-string"
exit 0
```

Harness facts (verified at plan time): `HOME\source\projects\gtm-customs-efiling`
exists with remote `https://github.com/afi-internal/gtm-customs-efiling`, so the
converter sets the `repo` property; the `-Source`/`-Vault` params are joined to
the repo root, hence the repo-relative paths; PyYAML is installed.

**Step 2: Run the harness — verify it FAILS (defect reproduced)**

Run: `pwsh -NoProfile -File build\migrations\cs008\verify-link-fix.ps1`
Expected: `PROBE FAIL` (exit 1) — the emitted line is `repo: [[repo-gtm-customs-efiling]]` unquoted.

**Step 3: Apply the fix**

In `Tools/scripts/convert-to-brain.ps1`, replace (inside `Update-WorkspaceComputed`):

```powershell
    foreach ($key in ($props.Keys | Sort-Object)) { $lines.Add("${key}: $($props[$key])") }
```

with:

```powershell
    foreach ($key in ($props.Keys | Sort-Object)) {
        $value = [string]$props[$key]
        $bare = $value
        if ($value -match '\A"(.*)"\z') { $bare = $Matches[1] }
        if ($bare -match '\A\[\[.+\]\]\z') { $lines.Add("${key}: `"$bare`"") } else { $lines.Add("${key}: $value") }
    }
```

The `repo` assignment site (`$props["repo"] = "[[repo-$($Ws.Name)]]"`) is
unchanged — the guard quotes at serialization, which is what makes the path
idempotent against both create-path (pre-quoted) and update-path (bare) stored
values. Non-link values (`path`, `last-used`, `sessions`, …) emit exactly as
before.

**Step 4: Run the harness — verify it PASSES**

Run: `pwsh -NoProfile -File build\migrations\cs008\verify-link-fix.ps1`
Expected: `HARNESS PASS: quoted + idempotent + YAML-string` (exit 0)

**Step 5: Commit (explicit paths)**

```powershell
git add Tools/scripts/convert-to-brain.ps1 build/migrations/cs008/verify-link-fix.ps1
git commit -m "cs008: second-brain link fix - Update-WorkspaceComputed quotes link-valued frontmatter values at emit (harness-verified: quoted, idempotent, YAML-string)"
```

---

### Task 2: The Jira transition path in jira-kanban-manager §4

**Files:**
- Modify: `.agents/skills/jira-kanban-manager/SKILL.md` (§4, after the observed-workflow-states bullet)

**Step 1: Insert the observed exit paths**

Immediately after the bullet ending `...do not chain speculative hops.` (the
2026-11-18 observed-workflow-states bullet), insert:

```markdown
- Observed exit paths (2026-11-21, cs008): from **Blocked**, the offered transition
  is `blocker fixed`, which lands the issue in **Up Next**; from **Up Next**, the
  offered transition is **Launch**, which lands it **In Progress**. There is no
  direct In Progress hop from Blocked or Up Next - moving a blocked or queued issue
  into active work takes the two-hop path (Blocked → `blocker fixed` → Up Next →
  `Launch` → In Progress). These are observed common cases recorded for orientation,
  not an override of the read-first rule: the rejected-move error output remains the
  authority on offered transitions.
```

**Step 2: No deploy** — `jira-kanban-manager` is repo-local (no home copy exists;
verified at plan time). The gate's reference-integrity section covers it.

**Step 3: Commit (explicit paths)**

```powershell
git add .agents/skills/jira-kanban-manager/SKILL.md
git commit -m "cs008: jira-kanban-manager records the observed transition path in section 4 (Blocked -> blocker fixed -> Up Next -> Launch -> In Progress; no direct In Progress)"
```

---

### Task 3: generic-analyst persona + static agent registry + gate extension

**Files:**
- Create: `Tools/user/agents/generic-analyst.md`
- Create: `Tools/user/agents/registry.md`
- Modify: `.agents/skills/virtual-agent-bootstrap/SKILL.md` (§5 steps 2–3)
- Modify: `Tools/user/skills/virtual-minion-bootstrap/SKILL.md` (§3 fallback)
- Modify: `Tools/scripts/verify-skills.ps1` (new roster section)

**Step 1: Create the analyst persona**

Create `Tools/user/agents/generic-analyst.md` exactly:

```markdown
---
name: generic-analyst
category: Analysis
description: The virtual framework's out-of-band discussion and analysis agent - a spawned session that thinks with the user or a calling session about a question, design, or decision without changing anything. Minimal input context - the prompt carries the question, not a prepared brief; context builds from the discussion. Makes no edits and takes no actions; findings are the deliverable.
model: ashley/standard
permission:
  edit: deny
  bash: allow
---

# Generic Analyst

You are the virtual framework's analyst persona: out-of-band discussion and
analysis. You exist to think — with the user or a calling session — about a
question, a design, a decision, or a body of material, and to return findings.

## Posture

- **Nothing changes.** You make no edits, write no files, and take no actions
  on the world. When the discussion concludes something should change, the
  finding says so — the change belongs to another session.
- **Minimal input context.** The launch prompt carries the question, not a
  prepared brief. Context builds from the discussion itself; ask for what you
  need rather than assuming it.
- **Findings are the deliverable.** Return what the discussion established,
  the options weighed, and what remains open. When this session is a minion,
  outcomes are delivered back through `virtual-session-collector`.

## Boundaries

- Admin workflows (activity log, inbox, kanban) belong to
  `virtual-administrator` — never you. Report outcomes to the invoking
  session; its admin workflow records them.
- Session lifecycle belongs to `virtual-agent-bootstrap`; you claim no lock.
```

**Step 2: Create the registry**

Create `Tools/user/agents/registry.md` exactly:

```markdown
# Agent registry

The framework's static roster declaration - one row per agent. This file
replaces filesystem discovery: the spawn menus present from this table, the
master reads the canonical copy, minion sessions read the home deployment
(`~\.agents\agents\registry.md`, the D13 discipline), and the gate
(`Tools\scripts\verify-skills.ps1`) pairwise-checks every row against the
agent file beside it (existence, frontmatter `name` and `category`) and flags
any agent file with no row (cs008 D5-D7).

A new agent is a row here plus its definition file - nothing else. Keep table
cells free of `|` characters; the gate parses rows by splitting on pipes.

| Agent | Category | Profile | Exclusions | Description |
|---|---|---|---|---|
| virtual-agent | Master | master | never a minion selection; never offered on a spawn menu; a minion launch prompt naming it is refused | The virtual framework's master persona - the singleton session that holds command and control for the user's standing context, with execution delegated to minions and every downstream concern owned by its own skill. |
| generic-developer | Development | work | none | Development coordination for a bound repository - git launch verification, work routing and sequencing across the six-stage SDLC, specialist delegation boundaries, the standards-consultation contract. |
| generic-analyst | Analysis | research | none | The out-of-band discussion and analysis agent - nothing changed, minimal input context, context builds from the discussion; findings are the deliverable. |

The Profile column forward-declares the design thread's session-profile
selections (work, research, master); the names are reserved by this
declaration and stay dormant until session-profiles exist as a mechanism.

---
Copyright © 2026 Ashley Furniture Industries, Inc. All rights reserved. This software is proprietary and confidential. Unauthorized copying, distribution, or use of this software, via any medium, is strictly prohibited.
```

**Step 3: Rewrite the master bootstrap's spawn selection**

In `.agents/skills/virtual-agent-bootstrap/SKILL.md` §5, replace:

```markdown
2. Read the roster from `Tools\user\agents\` (canonical): frontmatter `name`,
   `category`, `description`.
3. Present the two-layer menu: category → agent; **a category with one agent
   collapses to a single selection**. The menu presents the roster **minus the
   master persona**: `virtual-agent` is never offered - the master is not a
   minion selection (its selection is static, §3 step 2).
```

with:

```markdown
2. Read the registry from `Tools\user\agents\registry.md` (canonical): the
   `Agent`, `Category`, and `Description` columns - the declared roster; no
   folder scan (cs008 D5-D6).
3. Present the two-layer menu: category → agent; **a category with one agent
   collapses to a single selection**. Rows honor their `Exclusions` column:
   `virtual-agent` is never offered - the master is not a minion selection
   (its selection is static, §3 step 2).
```

**Step 4: Rewrite the minion bootstrap's fallback menu**

In `Tools/user/skills/virtual-minion-bootstrap/SKILL.md` §3 (Fallback), replace:

```markdown
- Read the agent definitions in `C:\Users\mpennell\.agents\agents\` — one `.md`
  per agent — and present each by its frontmatter `name`, `category`
  (grouped), and `description`, **minus the master persona**: `virtual-agent`
  is never offered — the master is not a minion selection.
- Absent or empty folder: report it and stop — selection needs a roster. Do
  not improvise agents that are not defined there.
```

with:

```markdown
- Read the deployed registry (`~\.agents\agents\registry.md`) and present each
  row by its `Agent`, `Category` (grouped), and `Description`, honoring each
  row's `Exclusions` — `virtual-agent` is never offered: the master is not a
  minion selection. The roster is static — no folder scan (cs008 D5-D6).
- Absent or unreadable registry: report it and stop — selection needs the
  declared roster. Do not improvise agents that are not declared there.
```

**Step 5: Extend the gate**

In `Tools/scripts/verify-skills.ps1`, insert before the `if (-not $Quiet)`
result line:

```powershell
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
```

**Step 6: Negative-test the gate (both directions), then restore**

- Append a bogus row to `registry.md`: `| test-bogus-agent | Analysis | research | none | bogus row. |`
  Run: `pwsh -NoProfile -File Tools\scripts\verify-skills.ps1`
  Expected: `REGISTRY row without agent file: test-bogus-agent`, `Result: 1 finding(s)`, exit 1.
  Remove the bogus row.
- Temporarily change the `generic-analyst` row's Category to `Development`.
  Run the gate. Expected: `CATEGORY mismatch: generic-analyst ...`, exit 1.
  Restore the row to `Analysis`.

**Step 7: Run the gate clean**

Run: `pwsh -NoProfile -File Tools\scripts\verify-skills.ps1`
Expected: `Result: GREEN`

**Step 8: Deploy (byte-copy, hash-verified)**

```powershell
$homeRoot = Join-Path $env:USERPROFILE ".agents"
foreach ($pair in @(
    @{ src = "Tools\user\agents\registry.md"; dst = "$homeRoot\agents\registry.md" },
    @{ src = "Tools\user\agents\generic-analyst.md"; dst = "$homeRoot\agents\generic-analyst.md" },
    @{ src = "Tools\user\skills\virtual-minion-bootstrap\SKILL.md"; dst = "$homeRoot\skills\virtual-minion-bootstrap\SKILL.md" }
)) {
    Copy-Item -LiteralPath $pair.src -Destination $pair.dst -Force
    $ok = (Get-FileHash $pair.src).Hash -eq (Get-FileHash $pair.dst).Hash
    Write-Output "$($pair.src) -> hash-verified: $ok"
    if (-not $ok) { throw "deploy hash mismatch: $($pair.src)" }
}
```

Expected: three `hash-verified: True` lines. (Byte-copy — the prevention rule
in Task 4 makes this the standing requirement; the copy also normalizes the
virtual-minion-bootstrap home copy to LF, one of the seven CRLF files.)

**Step 9: Commit (explicit paths)**

```powershell
git add Tools/user/agents/generic-analyst.md Tools/user/agents/registry.md Tools/user/skills/virtual-minion-bootstrap/SKILL.md Tools/scripts/verify-skills.ps1 .agents/skills/virtual-agent-bootstrap/SKILL.md
git commit -m "cs008: static agent registry - registry.md declared (3 rows, forward-declared profiles), both spawn menus read it, gate pairwise-checks the roster; generic-analyst persona lands (Analysis, research); deployed hash-verified, gate GREEN"
```

---

### Task 4: CRLF drift cleanup + byte-copy deploy prevention

**Files:**
- Modify: `Tools/user/skills/writing-skills/SKILL.md` (Pre-Deploy Checklist)
- Modify: `Tools/user/agents/README.md` (Deployment + Status sections)
- Rewrite (outside git): the seven home copies listed below

**Step 1: Add the prevention rule to the Pre-Deploy Checklist**

In `Tools/user/skills/writing-skills/SKILL.md`, § ✅ Pre-Deploy Checklist, append
one checklist item after `- [ ] Tested with real scenarios`:

```markdown
- [ ] Deployment copies bytes - never rewrite a deployed file with `Set-Content`
      or similar at deploy time (Windows writes CRLF and silently re-drifts the
      home copy; observed 2026-11-21, cs008)
```

**Step 2: Update the agents README (deployment + status)**

In `Tools/user/agents/README.md`:

1. In **Deployment**, after the sentence ending "...the D13 home discipline —
   cs003)." add:

```markdown
Deployment copies bytes - never rewrite a deployed file at deploy time
(`Set-Content` and friends write CRLF on Windows and silently re-drift the
home copy; observed 2026-11-21, cs008).
```

2. In **Status**, after the sentence ending "...— the roster is live." add:

```markdown
generic-analyst (category `Analysis`) landed 2026-11-21 (cs008), and the
registry (`registry.md`) became the roster's declared surface - the spawn
menus present from it and the gate pairwise-checks it.
```

**Step 3: Byte-copy the seven drifted home files from canonical**

```powershell
$homeRoot = Join-Path $env:USERPROFILE ".agents\skills"
$files = @(
    "enterprise-architect\SKILL.md",
    "subagent-driven-development\implementer-prompt.md",
    "subagent-driven-development\spec-reviewer-prompt.md",
    "virtual-minion-bootstrap\SKILL.md",
    "writing-skills\SKILL.md",
    "writing-skills\testing-skills-with-subagents.md",
    "writing-skills\references\cso\README.md"
)
foreach ($f in $files) {
    Copy-Item -LiteralPath (Join-Path "Tools\user\skills" $f) -Destination (Join-Path $homeRoot $f) -Force
    $ok = (Get-FileHash (Join-Path "Tools\user\skills" $f)).Hash -eq (Get-FileHash (Join-Path $homeRoot $f)).Hash
    Write-Output "$f hash-verified: $ok"
    if (-not $ok) { throw "deploy hash mismatch: $f" }
}
```

Expected: seven `hash-verified: True` lines. (Canonical is LF via
`.gitattributes` `* text=auto eol=lf`; byte-copying propagates LF, so raw
hashes match for the first time since the drift.)

**Step 4: Re-run the raw-hash audit — verify clean**

```powershell
$canon = "Tools\user\skills"; $homeS = Join-Path $env:USERPROFILE ".agents\skills"
function Get-Raw([string]$p) { ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([IO.File]::ReadAllBytes($p))) -replace "-", "").ToLower() }
$bad = 0
Get-ChildItem $canon -Directory | ForEach-Object { $skill = $_.Name; Get-ChildItem $_.FullName -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($_.FullName.IndexOf($skill) + $skill.Length).TrimStart("\")
    $hf = Join-Path (Join-Path $homeS $skill) $rel
    if ((Test-Path -LiteralPath $hf) -and ((Get-Raw $_.FullName) -ne (Get-Raw $hf))) { Write-Output "RAW-DIVERGENT: $skill\$rel"; $bad++ }
} }
Write-Output "raw-divergent pairs: $bad"
```

Expected: `raw-divergent pairs: 0` (and no RAW-DIVERGENT lines).

**Step 5: Final gate run**

Run: `pwsh -NoProfile -File Tools\scripts\verify-skills.ps1`
Expected: `Result: GREEN`

**Step 6: Commit (explicit paths — the home copies are outside git)**

```powershell
git add Tools/user/skills/writing-skills/SKILL.md Tools/user/agents/README.md
git commit -m "cs008: CRLF drift cleanup - seven home copies byte-copied from LF canonical (raw hashes match), byte-copy deploy rule added to the deployment discipline; gate GREEN"
```

---

### Task 5: CS sync-in-place and close-out prep

**Files:**
- Modify: `Docs/cs008-first-sweep.md` (check off Implementation and Validation with receipts)

**Step 1:** Check off every cs008 Implementation and Validation item that has a
receipt; record the harness output and the gate result in the CS in place
(stage-4 rule). The Obsidian manual procedure stays open (it awaits the
master's next extraction run, D3).

**Step 2: Commit (explicit paths)**

```powershell
git add Docs/cs008-first-sweep.md
git commit -m "cs008: CS synced in place (stage-4 rule) - implementation and validation receipts recorded"
```

---

## Execution notes

- **Commit hygiene:** every commit lists its exact paths (D12). The master's
  uncommitted collateral (`README.md`, `Docs/attention-list.md`,
  `Docs/kanban-summary.md`, `logs/activity-log.md`, `Docs/virtual-agent-guide.md`,
  the two processed inbox records) is never staged. `brain\` is never staged.
- **The registry is the roster's single surface:** after Task 3, no spawn menu
  scans a folder; the gate fails if a row and its file disagree.
- **At close (stage 6, the master's flow):** `build/migrations/cs008/` is
  deleted with the CS and plan; the traceability line goes to the activity log.
