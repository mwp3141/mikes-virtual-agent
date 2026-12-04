# cs022 — Session handshaking: the three-case minion lifecycle

> **Status:** Closed 2026-12-04 — accepted on the user's word after the live test ("window closed, accepted"); merged `--no-ff` into `main` from the main checkout (the merge commit is in the close-out), then redeployed with `deploy-user.ps1` — branch `cs022-session-handshaking` (worktree `.worktrees\cs022-session-handshaking`)

**Addresses:** [I-019](../virtual-agent-ideas.md#i-019--session-handshaking-the-three-case-minion-lifecycle-and-the-completion-contract)

**Sources:** I-019 (grandfathered number, promoted 2026-11-24). No board task.

**Plan:** [cs022-session-handshaking-plan.md](cs022-session-handshaking-plan.md)

## Overview

A minion's close-out is posted only when the user says `goodbye`, and nothing
enforces it. On 2026-11-23 two extraction runs finished their work and never
posted. A user looking at a minion window cannot tell whether it is done or
waiting for input. I-019 agreed a fix on 2026-11-24 (the user's three-case frame):
one close-out contract with three endings, chosen by the session's mission and
mode. The design was written for opencode. This CS carries it over to Claude Code.

- **In scope:**
  - The three session cases and their endings in `virtual-minion-bootstrap` (D1-D4).
  - The Deliverables checklist for missioned minions and the audited close-out
    in `virtual-session-collector` (D3, D5).
  - The terminal completion line (D4).
  - The background launch line for the extraction run in `virtual-agent-bootstrap`
    §5 and `second-brain` §5 (D2, D6).
  - The master's check of launches against close-outs in `virtual-administrator` §2
    (D7).
  - Stamping the session id at launch (D8).
- **Out of scope:**
  - The extraction loop's self-feeding. During test and development the loop is
    wanted (I-019, problem 3).
  - Any change to the CS worktree mechanics (cs021). The worktree launch line keeps
    its `-d` path.
- **Dependencies:**
  - ✅ cs021 worktree launch lines and the **Stages** line.
  - ✅ The `CLAUDE*` environment clear in every launch line (2026-11-30).
  - ✅ Claude Code's `-p` (print) mode and `--session-id` flag, available in the
    installed CLI.

## Design changes

| # | Decision | Status |
|---|---|---|
| D1 | One close-out contract, three endings, chosen by mission and mode | Decided (I-019, 2026-11-24) |
| D2 | Case 1, the background minion: finishes its task, posts its close-out, exits itself | Decided (Q3) |
| D3 | Case 2, the missioned interactive minion: a Deliverables checklist in the brief, audited in the close-out, never blocking, posted at completion | Decided (Q1, Q2) |
| D4 | The terminal completion line for a missioned minion | Decided (I-019) |
| D5 | Case 3, the unmissioned interactive minion: a plain summary at `goodbye` | Decided (I-019) |
| D6 | The background launch line: print mode, `auto` permissions, the window closes on success | Decided (Q3) |
| D7 | The master checks launches against close-outs: a `launch:` token, `survey-launches.ps1`, 24 h, report only | Decided (Q4) |
| D8 | Every launch stamps a UUID session id, carried to the close-out's `session-id:` field | Decided (Q5) |

### D1 — One contract, three endings

The mission decides the ending. Every minion owes one close-out through
`virtual-session-collector`.

| Case | Session | Ending |
|---|---|---|
| 1 | Background, task given in the launch prompt, no user in the loop | Task done → close-out posted → the session exits itself |
| 2 | Interactive, with a mission (CS work, repo analysis) | Last deliverable delivered, or a hold, or `goodbye` → close-out audited against the Deliverables checklist |
| 3 | Interactive, no mission | `goodbye` → close-out as a plain summary |

The master's check of launches against close-outs (D7) catches all three cases.

### D2 — Case 1: the background minion

The extraction run is the case-1 subject. It stays a minion in its own window
(the 2026-11-27 correction). When its task is done it posts its close-out and the
session ends. A closed window means done; an open window means still working. The
close-out in the inbox shows the exit was clean. The session runs in print mode
and exits when its task does (D6). A print-mode session never receives `goodbye`,
so posting the close-out is the run's final act, triggered by finishing the task
(Q6).

### D3 — Case 2: the Deliverables checklist

A missioned minion carries a **Deliverables checklist**. The master writes it at
spawn, because it knows the mission it is issuing. For a mission given in the
window, the minion drafts the checklist and confirms it with the user before
starting. At `goodbye` the close-out lists every deliverable as delivered, or as
not delivered with the reason.

Gating and timing (Q2):

- **Never blocking.** The close-out always posts. Undelivered items are listed
  with their reasons. A blocked close-out would bring back the missing-close-out
  failure.
- **Posted at completion.** When the last deliverable is delivered, the minion
  posts its close-out at once, without waiting for `goodbye`, and prints the
  terminal line (D4). Work in the window after that is covered by a short second
  close-out at `goodbye`.
- **Holds are completion points.** A minion stopping at a hold (the stage-3
  gate, the stage-5 acceptance hold) posts a close-out there. The held
  deliverable is marked *held*, with what it waits for.

User: "i agree".

Where it lives (Q1):

- **Every missioned launch gets a brief** in the main checkout's `.state\`. The
  repo-analysis launch moves from an inline prompt to a brief, so every mission has
  one shape.
- **The brief has a `## Deliverables` section**, a `- [ ]` list the master writes
  at spawn. For a CS minion: the stage outcomes. For an analysis: the report and
  the artifact post.
- **The brief is read-only to the minion** (cs021 D8: minions never write
  `.state\`). No scratch file. The audit is recorded once, in the close-out's new
  **Deliverables** section (`virtual-session-collector`).
- **A mission given in the window** has no brief: the minion drafts the list in
  the window, the user confirms it, and the close-out carries it the same way.
- **The mission decides the case.** A brief with Deliverables, or a confirmed
  in-window list, is case 2. Neither is case 3.

User: "i agree".

### D4 — The terminal completion line

When every deliverable is delivered and the close-out is posted, the minion's last
output is:

> Mission complete. Close-out posted. This window may be closed.

This is the "close me now" signal the user asked for on 2026-11-24.

When `goodbye` comes with deliverables still open, the last line is the partial
ending (Q2):

> Mission incomplete: N deliverables open (listed in the close-out). Close-out
> posted. This window may be closed.

The terminal line is printed only when the session ends, never at a hold.

### D5 — Case 3: the plain summary

Today's behavior: `goodbye` posts the close-out as a session summary. No checklist
is owed.

### D6 — The background launch line (Q3)

The extraction run launches in print mode, without `pwsh -NoExit`:

```powershell
wt -w new nt -d "C:\Users\mwp31\source\repos\mikes-virtual-agent" pwsh -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe -p '<prompt>' --permission-mode auto --session-id <uuid> \; if (`$LASTEXITCODE) { Read-Host 'Run failed - press Enter to close' }"
```

- `-p` runs the task, prints the result and exits. The window closes with it.
- On a non-zero exit the window stays open so the error can be read.
- Print mode cannot answer permission prompts, so the run uses `auto`.
- The trade-off: the user cannot step into a running extraction window. Accepted.

User: "agreed, print mode with auto".

### D7 — Launches against close-outs

The master compares the launches it has made with the close-outs it has received
(Q4):

- **Launch record.** Every launch line in the activity log ends with the fixed
  token `launch: <label> <uuid> <utc>`. The `<utc>` (`yyyy-MM-ddTHH:mm:ssZ`)
  gives the launch its age; log lines carry only a date heading (refined at the
  plan).
- **The script.** A new `Tools\scripts\survey-launches.ps1`, read-only, with a test
  harness (`test-survey-launches.ps1`), like `survey-open-work.ps1`. It lists every
  `launch:` token in the current activity log. For each, it looks for a post whose
  `session-id:` matches in `inbox\internal\` or `inbox\internal\processed\`. Each
  launch is *matched* or *open*, with its age.
- **When.** At each startup pass and admin pass, after ingestion, beside the drift
  check (`virtual-administrator` §2, `virtual-agent-bootstrap` §3).
- **Reporting.** Open launches older than 24 h are listed in the pass output and the
  startup report (label, age, purpose). Report only: never the attention list,
  never the board.
- **Clearing.** A late close-out clears the row at the next pass. A launch the user
  says was abandoned is cleared by the master's activity-log line
  `launch-closed: <uuid> <reason>`.
- **Scope.** Launches from cs022 on. Older launches carry no UUID and are not
  checked.

User: "i agree".

### D8 — Session id at launch

The session label (`minion-<persona>-<date>[-n]`) stays, in the `session:` field.
Every minion launch also stamps the true Claude Code session id (Q5):

- The master generates a UUID (`[guid]::NewGuid()`) and launches with
  `claude.exe --session-id <uuid>`, on every launch line.
- It records the UUID beside the label in the activity log's launch line, and in the
  brief when there is one.
- The prompt says `Your session id is <uuid>.` The minion stamps it in a new
  `session-id:` frontmatter field on every post it makes.
- The close-out then points to its transcript,
  `~\.claude\projects\<project>\<uuid>.jsonl`, and the launch check (D7) matches
  on the id.

User: "agreed, uuid on every launch".

## Implementation

Canonical sources only. The redeploy (`Tools\scripts\deploy-user.ps1`) runs at the
close, after the merge.

### The launch check script (D7)

- [x] `Tools\scripts\test-survey-launches.ps1`: a fixture harness first (TDD).
  Cases: a matched launch (in `internal\`, in `processed\`), an open launch under
  and over 24 h, a `launch-closed:` line clearing a launch, lines without a token
  ignored, a malformed token reported.
- [x] `Tools\scripts\survey-launches.ps1`: read-only. Parameters for the log and
  inbox paths (defaults: the main checkout's), the threshold (default 24 h). It
  outputs row objects (Label, SessionId, Launched, AgeHours, State, Purpose).

### Skills

- [x] `virtual-minion-bootstrap` (`Tools\user\skills\`): a new section, the three
  cases and their endings (D1-D5): how the minion knows its case (print mode,
  a brief with Deliverables, an in-window mission, none), the close-out posted at
  completion and at holds, the case-1 final act, the terminal and partial-ending
  lines, and the session id from the launch prompt (D8).
- [x] `virtual-session-collector` (`Tools\user\skills\`): the `session-id:`
  frontmatter field (D8). A **Deliverables** section in the summary, each item
  delivered, held, or not delivered with the reason (D3). The posting rules:
  case 1 posts unprompted as its final act, case 2 at completion, at holds and at
  `goodbye`. These are standing authorizations, like the master's own self-report.
- [x] `virtual-agent-bootstrap` §5 (`.claude\skills\`): the UUID step on every
  launch, `--session-id` on every launch line, the `launch: <label> <uuid>` token
  in the activity-log record (D7, D8). The extraction line in print mode (D6).
  Missioned launches write a brief with `## Deliverables` (D3).
- [x] `virtual-agent-bootstrap` §3: the startup report runs `survey-launches.ps1`
  and lists open launches past 24 h (D7).
- [x] `virtual-administrator` §2: the launch check after ingestion, beside the drift
  check. Report only. `launch-closed:` on the user's word (D7).
- [x] `second-brain` §5 (`.claude\skills\`): the executor runs in print mode and
  exits after posting its close-out (D2, D6).
- [x] `repo-analysis` (`Tools\user\skills\`) §1 step 3: the launch writes a brief
  with `## Deliverables` (the report, the artifact post) and the prompt points to it
  (D3).

### Docs (at merge)

- [x] `Docs\virtual-agent-design.md`: a new decision row, D31 — Session
  handshaking (cs022), summarizing D1-D8. The Architecture / internals passage on
  the close-out (around step 5, line 124) names the three endings. The
  Implementation structure lists `survey-launches.ps1` and its harness.
- [x] `Docs\virtual-agent-guide.md`: the minions section (**The close-out
  report**, **Ending a minion**): the three endings, the terminal line, and that
  an extraction window closes itself. The scripts table gains
  `survey-launches.ps1`.
- [x] `Docs\virtual-agent-ideas.md`: I-019 to Done at the close.

## Validation

- [x] `test-survey-launches.ps1` passes.
- [ ] `Tools\scripts\verify-skills.ps1` GREEN on the deployment after the redeploy
  at close. Before the merge it reports only the expected drift: the three edited
  canonical skills (repo-analysis, virtual-minion-bootstrap,
  virtual-session-collector) differ from their deployed copies.
- [x] Every launch line in `virtual-agent-bootstrap` §5 carries `--session-id`, and
  no line contains an unescaped `;`.
- [x] The live test in Acceptance: session `8efa621c-f42c-4a03-a434-a3cf45baf434`, window closed
  itself, close-out `internal-20261204T012016Z-mikes-virtual-agent-second-brain-extraction-30.md`
  carried the `session-id:`, the check showed it matched (2026-12-04).

## Acceptance

The minion verifies the script, the harness and the skill edits (Validation). The
live test is user-side, so stage 5 ends at **Delivered — awaiting user
acceptance** (the branch stays open):

- **Test.** On the user's OK, the minion fires one print-mode extraction launch
  from this worktree with the new line, a fresh UUID and a `launch:` record. The
  user confirms: (1) the window closed by itself, (2) a close-out with that
  `session-id:` is in `inbox\internal\`, (3) `survey-launches.ps1` shows the launch
  as *matched*.
- **Receipt.** The user's word, e.g. "accepted".
- **Not gating.** The case-2 terminal line and the brief's Deliverables section
  take effect only after the redeploy at close. Their first real use (the next CS
  spawn) shows them working. This is a follow-up, not a criterion.

Settled at the grill: "i agree" (2026-12-04).

## Open questions

1. ~~**Where the checklist lives.**~~ Resolved: a `## Deliverables` section in
   the brief, read-only to the minion, audited in the close-out (D3). Original
   proposal: in the launch prompt's brief (the
   `.state\` brief file a CS minion already reads). The alternative is a scratch
   file the minion updates as it goes.
2. ~~**Does the checklist gate the close-out?**~~ Resolved: never blocking;
   posted at completion; the partial-ending line; holds are completion points
   (D3, D4). Original proposal: no. The close-out posts
   with every undelivered item listed and its reason. A blocked close-out would
   bring back the missing-close-out failure.
3. ~~**How a case-1 session ends under Claude Code.**~~ Resolved: print mode
   with `auto` permissions; the window closes on success and stays open on
   failure (D6). Original question: an interactive `claude.exe`
   session stays open. Proposed: launch the extraction run in print mode,
   `claude.exe -p '<prompt>' --permission-mode <mode>`, without `pwsh -NoExit`.
   The session runs the task, prints its result and exits, and the window closes
   with it. Open sub-points: which permission mode the run gets, and whether a
   window should stay open on failure so the error can be read.
4. ~~**The check's shape.**~~ Resolved: the `launch:` token,
   `survey-launches.ps1`, 24 h, report only, `launch-closed:` on the user's word
   (D7). Original proposal: at each startup pass, the master lists the
   activity log's minion launches since the last pass, by label. It matches each
   to a close-out by the `session:` frontmatter. A launch with no close-out after
   an age threshold is reported in the startup report. Open: the threshold, and
   whether an unmatched launch is reported only, never added to the attention
   list.
5. ~~**Stamping the session id.**~~ Resolved: a UUID on every launch, a new
   `session-id:` frontmatter field, the label kept (D8). Original proposal: the master generates a UUID at launch,
   passes it as `claude.exe --session-id <uuid>`, and records it in the launch line
   of the activity log and in the brief. The close-out carries it beside the label.
6. ~~**Re-test against Claude Code.**~~ Resolved by inspection of the installed
   CLI: `-p`, `--session-id <uuid>` and `--permission-mode auto` exist, print-mode
   sessions save their transcript by default, and skills load in print mode. A
   print-mode session never receives `goodbye`, so case 1's close-out is its final
   act (D2). Cases 2 and 3 carry over unchanged. Original question: I-019's
   migration note asks the grill to
   re-test the whole design against Claude Code before a CS is finalized.
