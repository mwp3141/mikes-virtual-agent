# cs022 Session Handshaking Implementation Plan

> **For the executing session:** this plan is executed by a spawned minion
(cs003 D12): the minion loads the plan and routes internally per its SDLC
table — `subagent-driven-development` (dispatch-per-task with two-stage
review) or `executing-plans` (batched with checkpoints) — inside its own
session. For cs022 the CS minion itself executes it with `executing-plans`
in the worktree `.worktrees\cs022-session-handshaking`.

**Goal:** Implement [cs022](cs022-session-handshaking.md) D1-D8: the three-case
minion lifecycle, the Deliverables checklist, the terminal line, the print-mode
extraction launch, UUID session ids, and the launch-to-close-out check.

**Architecture:** One new read-only PowerShell script (`survey-launches.ps1`) with
a fixture harness, built test-first. Everything else is skill prose in canonical
sources (`Tools\user\skills\` and `.claude\skills\`), plus current-state docs at
merge. No redeploy until the close.

**Tech Stack:** PowerShell 7 (`pwsh`), markdown skills, `verify-skills.ps1`.

**Refinement found while planning (CS updated first, per `portable-sdlc` stage 4):**
an activity-log line has only a date heading, no time, so the age in D7 needs a
time in the token. The token is `launch: <label> <uuid> <utc>`, with `<utc>` as
`yyyy-MM-ddTHH:mm:ssZ`.

---

### Task 0: Record the refinement and commit the CS

**Files:** Modify `Docs\cs022-session-handshaking.md` (D7 bullet **Launch record**;
the plan link).

- [ ] Step 1: In D7, change the token to `launch: <label> <uuid> <utc>` and add the
  sentence "The `<utc>` (`yyyy-MM-ddTHH:mm:ssZ`) gives the launch its age; log lines
  carry only a date heading." Change `**Plan:**` to link this plan.
- [ ] Step 2: Commit.

```powershell
git add Docs/cs022-session-handshaking.md Docs/cs022-session-handshaking-plan.md Docs/virtual-agent-ideas.md
git commit -m "cs022: CS Final, accepted to proceed; plan"
```

### Task 1: The failing harness

**Files:** Create `Tools\scripts\test-survey-launches.ps1`.

- [ ] Step 1: Write the harness.

```powershell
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
```

- [ ] Step 2: Run it and confirm it fails (the script does not exist yet).
  Run: `pwsh -NoProfile -File Tools\scripts\test-survey-launches.ps1`
  Expected: an error that `survey-launches.ps1` is not recognized; non-zero exit.

### Task 2: The script

**Files:** Create `Tools\scripts\survey-launches.ps1`.

- [ ] Step 1: Write the script.

```powershell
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
```

- [ ] Step 2: Run the harness. Expected: every line `PASS`, then `ALL PASS`, exit 0.
- [ ] Step 3: Run against the real log (read-only smoke):
  `pwsh -NoProfile -Command "& .\Tools\scripts\survey-launches.ps1 -LogPath C:\Users\mwp31\source\repos\mikes-virtual-agent\logs\activity-log.md -InboxPath C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal | Format-Table"`
  Expected: no rows and no error (no launch tokens exist yet).
- [ ] Step 4: Commit.

```powershell
git add Tools/scripts/survey-launches.ps1 Tools/scripts/test-survey-launches.ps1
git commit -m "cs022: survey-launches.ps1 and its harness (D7)"
```

### Task 3: `virtual-minion-bootstrap` — the session cases

**Files:** Modify `Tools\user\skills\virtual-minion-bootstrap\SKILL.md`: a new
section `## 5. The session case and its ending (cs022)` before `## 5. What it owns`
(renumber What it owns to 6 and Maintenance to 7). Add a row to Scope boundaries.

- [ ] Step 1: Insert the section:

```markdown
## 5. The session case and its ending (cs022)

Every minion owes one close-out through `virtual-session-collector`. Its
mission and mode decide when it posts and how the session ends (cs022 D1).
Decide the case at launch and state it in the launch report:

| Case | How the minion knows | Ending |
|---|---|---|
| 1 — background | Launched in print mode (`claude.exe -p`): the task is in the prompt, no user is in the loop | Task done → close-out posted → the session exits |
| 2 — missioned | A brief with a `## Deliverables` section, or a list drafted in the window and confirmed by the user | Last deliverable delivered, a hold, or `goodbye` → audited close-out |
| 3 — unmissioned | Neither | `goodbye` → plain summary close-out |

- **Case 1 (D2).** A print-mode session never receives `goodbye`. Posting
  the close-out is the run's final act, triggered by finishing the task,
  failed or not (a failed run posts what failed). Nothing follows it: the
  session ends and its window closes.
- **Case 2 (D3).** The brief's Deliverables are read-only (§1: never write
  `.state\`). For a mission given in the window, draft the list and confirm
  it with the user before starting. The close-out audits every item:
  delivered, held (with what it waits for), or not delivered (with why).
  The checklist never blocks the close-out. Post it:
  - when the last deliverable is delivered — at once, not waiting for
    `goodbye`; work in the window afterwards gets a short second close-out
    at `goodbye`;
  - at every hold (the stage-3 gate, the stage-5 acceptance hold);
  - at `goodbye`, whatever remains open.
- **The terminal line (D4).** When a case-2 session ends, its last output
  is exactly one of:
  - `Mission complete. Close-out posted. This window may be closed.`
  - `Mission incomplete: N deliverables open (listed in the close-out). Close-out posted. This window may be closed.`

  Never at a hold: a hold is not the end of the session.
- **Case 3 (D5).** Today's behavior: `goodbye` posts a plain session
  summary. No checklist, no terminal line.
- **The session id (D8).** The launch prompt carries `Your session id is
  <uuid>.` Stamp it as `session-id:` in every post the session makes,
  beside the `session:` label. A prompt without one (a user-launched
  session) omits the field.
```

- [ ] Step 2: In §1's close-out keyword bullet, append: "A case-2 session ends with
  its terminal line (§5)."
- [ ] Step 3: Add Scope boundaries row: `| The session case, its close-out timing and its terminal line | virtual-minion-bootstrap §5 (this skill); the close-out's content is virtual-session-collector's |`.

### Task 4: `virtual-session-collector` — the contract

**Files:** Modify `Tools\user\skills\virtual-session-collector\SKILL.md`.

- [ ] Step 1: In the intro's standing-exception paragraph, add after the
  master self-report sentence: "Minions carry a second standing authorization
  (cs022): a minion posts its close-out at the points its session case sets —
  a background run as its final act, a missioned minion at completion, at
  holds and at `goodbye` (`virtual-minion-bootstrap` §5) — with no per-post
  ask."
- [ ] Step 2: In §2's section list, after **Stages**, add:

```markdown
- **Deliverables** (cs022 D3) — a missioned minion's close-out lists every
  item of its Deliverables checklist (the brief's `## Deliverables`, or the
  list confirmed in the window), one line each: `- [x] <item> — delivered`,
  `- [ ] <item> — held: <what it waits for>`, or
  `- [ ] <item> — not delivered: <why>`. Never omit an item.
```

- [ ] Step 3: In §3's frontmatter block, add the line
  `session-id: <the Claude Code session id from the launch prompt - omit when the prompt carries none>`
  after `session:`, and after the `session:` paragraph add: "`session-id:` (cs022
  D8) is the UUID the master launched the session with (`--session-id`). The
  master's launch check (`survey-launches.ps1`) matches launches to posts by it,
  so it is copied exactly, in every post the session makes."

### Task 5: `virtual-agent-bootstrap` §3 and §5

**Files:** Modify `.claude\skills\virtual-agent-bootstrap\SKILL.md`.

- [ ] Step 1: §5, after the inherited-environment paragraph, add:

```markdown
**Session ids and launch records (cs022 D7, D8).** Every minion launch,
on every line below:

1. Generate a UUID: `$sid = [guid]::NewGuid().ToString()`.
2. Pass it as `claude.exe --session-id <uuid>` and in the prompt as
   `Your session id is <uuid>.`, and write it into the brief when there is
   one.
3. Record the launch in the activity log with the line ending in the
   token `launch: <label> <uuid> <utc>` (`<utc>` as
   `yyyy-MM-ddTHH:mm:ssZ`). `survey-launches.ps1` reads the token.

**Briefs for missions (cs022 D3).** A missioned launch (CS work, a
completion minion, a repo analysis) writes its brief to `.state\` with a
`## Deliverables` section: a `- [ ]` list of the outcomes the mission owes.
The minion reads it and never writes it; its close-out audits it.
```

- [ ] Step 2: Replace the four launch lines with:

```powershell
# Minion on a project repo - its own window
wt -w new nt -d "C:\Users\mwp31\source\repos\<project>" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the <agent> persona. Your session id is <uuid>.'"

# Minion on mikes-virtual-agent - its own window (same form)
wt -w new nt -d "C:\Users\mwp31\source\repos\mikes-virtual-agent" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the <agent> persona. Your session id is <uuid>.'"

# CS minion (or completion minion) in a CS worktree - its own window (cs021 D2, D3)
wt -w new nt -d "C:\Users\mwp31\source\repos\<repo>\.worktrees\<branch>" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the generic-developer persona. Your task is in the brief C:\Users\mwp31\source\repos\mikes-virtual-agent\.state\<brief>.md. Read it first and follow it. Stay on branch <branch>. Never switch. Your session label is <label>. Your session id is <uuid>.'"

# The extraction run (§3 step 4 pass tail) - a print-mode generic-developer minion on this repo (cs022 D6)
wt -w new nt -d "C:\Users\mwp31\source\repos\mikes-virtual-agent" pwsh -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe -p --permission-mode auto --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the generic-developer persona. Your task is the second-brain extraction run over inbox\internal\processed\ per the second-brain skill. Dry-run first, then live. Never commit. Post your close-out to inbox\internal\ as your final act. Your session label is <label>. Your session id is <uuid>.' \; if ($LASTEXITCODE) { Read-Host 'Run failed - press Enter to close' }"
```

- [ ] Step 3: In the paragraph after the launch lines ("The extraction run is the
  master's own pass-tail duty..."), add: "It runs in print mode (cs022 D6): no
  `-NoExit`, `auto` permissions because print mode cannot answer a prompt; the
  window closes when the run exits and stays open on a failure. A closed window
  means the run finished; its close-out in the inbox is the proof." Update the
  inherited-environment paragraph's "the one deliberate, escaped `;`" to "the
  deliberate, escaped `;` (the extraction line has a second, before its failure
  pause)".
- [ ] Step 4: §3 step 5, after the stale-worktree line, add: "It also carries the
  **launch line** (cs022 D7): the launch check's overdue rows from the pass (step
  4) — label, age, purpose — or `Open launches: none`. Report only: never the
  attention list."

### Task 6: `virtual-administrator` §2

**Files:** Modify `.claude\skills\virtual-administrator\SKILL.md`.

- [ ] Step 1: After step 6 (Drift check), add:

```markdown
7. **Launch check (cs022 D7):** after the drift check, run
   `& .\Tools\scripts\survey-launches.ps1 | Where-Object { $_.Overdue -or $_.State -eq 'malformed' } | Format-Table -AutoSize`
   in-process. Carry the rows (label, age, purpose) into the pass's output.
   Report only: never the attention list, never the board. A late close-out
   clears its row at the next pass. When the user says a launch was
   abandoned, write `launch-closed: <uuid> <reason>` as an activity-log line;
   that clears it. A malformed row is a fault in the launch record: fix the
   log line from the launch's own record.
```

### Task 7: `second-brain` §5 and `repo-analysis` §1

**Files:** Modify `.claude\skills\second-brain\SKILL.md` (§5 Executor bullet);
`Tools\user\skills\repo-analysis\SKILL.md` (§1 step 3).

- [ ] Step 1: second-brain §5 Executor bullet, after "(the extraction launch line
  in `virtual-agent-bootstrap` §5; never an in-session background Agent)", add:
  "The run is a print-mode session (cs022 D2, D6): it posts its close-out as its
  final act, then exits, and its window closes with it."
- [ ] Step 2: repo-analysis §1 step 3: replace the inline-prompt description with:
  the master writes a brief `.state\analysis-<slug>-<date>.md` holding the
  investigative questions and a `## Deliverables` list (`- [ ] analysis report
  posted (analysis-*.md)`, `- [ ] close-out posted`), and the prompt becomes
  `Load the virtual-minion-bootstrap skill and assume the generic-analyst persona. Your task is in the brief C:\Users\mwp31\source\repos\mikes-virtual-agent\.state\<brief>.md. Read it first and follow it. Your session label is <label>. Your session id is <uuid>.`
  (ASCII, no semicolons), launched per `virtual-agent-bootstrap` §5 with the
  session id and launch record.
- [ ] Step 3: Run `pwsh -NoProfile -File Tools\scripts\verify-skills.ps1` (or the
  canonical-only mode it offers) — expected GREEN for the canonical sources, or
  only the expected deployed-copy drift (the redeploy is at close).
- [ ] Step 4: Check no launch line has an unescaped `;`:
  `Select-String -Path .claude\skills\virtual-agent-bootstrap\SKILL.md -Pattern '^wt .*[^\\];'` — expected: no matches.
- [ ] Step 5: Commit.

```powershell
git add Tools/user/skills .claude/skills
git commit -m "cs022: session cases, Deliverables, session ids, print-mode extraction, launch check (D1-D8)"
```

### Task 8: Stage 5 — deliver and hold

- [ ] Step 1: Load `finishing-a-development-branch`; run its verification (harness,
  verify-skills).
- [ ] Step 2: Set the CS status to `Delivered — awaiting user acceptance`, tick the
  Implementation and Validation items done, commit.
- [ ] Step 3: Ask the user's OK for the live test (CS Acceptance). On the OK: write
  the launch record line (`launch:` token) to the main checkout's activity log,
  fire the print-mode extraction line with a fresh UUID from the worktree, and
  after it ends run `survey-launches.ps1` against the main checkout's log and inbox.
  The live run uses the deployed (old) skills; the prompt itself tells it to stamp
  `session-id:` in its close-out.
- [ ] Step 4: Post the hold close-out; hold for the receipt.

### Task 9: Stage 6 — close (on the receipt)

Per `portable-sdlc` stage 6 and `virtual-administrator` §6: the Docs (at merge)
checklist in the CS (design D31, the close-out passage, Implementation structure;
the guide's minion section and scripts table), I-019 to Done, the CS and plan to
`Docs\history\` with `Tools\scripts\materialize-history.ps1 -IndexOnly`, the
traceability line, then `finishing-a-development-branch` Option 1 (worktree form):
`--no-ff` merge from the main checkout, push, remove the worktree, delete the
branch locally and on the remote. Then redeploy with `Tools\scripts\deploy-user.ps1`
and run `verify-skills.ps1`.
