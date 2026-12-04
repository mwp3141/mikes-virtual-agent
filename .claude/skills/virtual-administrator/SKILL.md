---
name: virtual-administrator
description: Use when the virtual agent performs its standard workflows - ingesting inbox session summaries, keeping the user's work current on the local markdown board (board mechanics delegated to board-manager), and maintaining an activity log of work done on the user's behalf, including small activities the user reports and asks to record (e.g. a submitted support request).
metadata:
  category: workflow
  triggers: activity log, log this, record this, request ID, board entry, virtual admin
---

# Virtual Admin

This skill defines the standard workflows and recurring activities of the virtual agent.
They run as ongoing maintenance alongside whatever task the user asks for, not as one-off jobs.

## 1. Keep the board current

The user's active work lives on the **board**, `Docs\board.md` - a local markdown file
in this repository. The virtual agent keeps that board current as part of its standard
workflow.

The board specialization is owned by the `board-manager` skill: the board file's format,
organizing work into tasks and subtasks, associating inbox work updates with tasks, task
lifecycle, new task/subtask decisions, and progress and acknowledgement notes. Delegate
to that skill; do not improvise board operations here.

This skill's board duty is orchestration:

- Invoke `board-manager` when board maintenance is due - at the start of a session's
  admin work, after ingesting inbox items (§2), or when board state and known activity
  disagree.
- Ensure outcomes from sessions and inbox updates actually reach the board through that
  skill.
- Confirm board changes the user did not explicitly request and that `board-manager`
  does not apply by policy (new tasks, corrective status moves).

## 2. Ingest inbox items

Inbox items under `inbox\internal\` (contract defined by `virtual-session-collector`)
are internal posts — session summaries and analysis artifacts — posted with
`status: new`; the post's `kind:` field says what it is. On each admin pass:

0. **Commit the vault (cs007 D14):** if `git status --porcelain -- brain` shows changes
   beyond the ignored desktop state, commit them — `git add brain` then
   `git commit -m "second-brain: vault updates from extraction run(s)"` — on the current
   branch (normally main; the extraction run itself never commits).
1. For each `status: new` item, capture its content into the activity log (§3) — for an
   analysis artifact (`kind: analysis-report`), the log line captures what it is: the
   title, question, and project — then have `board-manager` associate it with
   tasks/subtasks (§3 of that skill) and apply any board changes it implies.
2. Set the item's frontmatter to `status: ingested` and move it to
   `inbox\internal\processed\`.
3. Never rewrite a posted item; only its status changes, and only once.
4. **Informal items (cs010):** the inbox root (`inbox\`, outside `internal\`) is the
   drop zone for documents with no producer contract. Report any informal items
   awaiting curation — count and names — in the pass's output; curation itself is the
   `second-brain` skill's on-demand ad-hoc ingestion, not a pass duty.
5. **Tracked work (cs020 D4):** for each ingested item's **Tracked work** lines - and
   any the user states in session ("kreature cs003 is closed"; source `user`):
   - a `cs###` line: have `board-manager` create or update the task (`Source:`,
     `Stage:`, a dated note citing the item, placement by stage - that skill's §1, §5);
   - every line, `cs###` or `I-###`: add or update the item's row in the **Open work**
     table of `Docs\virtual-agent-owned-repos.md` (cs020 D9, D12) - Repo, Number
     (exactly `I-###` or `cs###`), Short description (from the line), Status (`Open,
     stage 1` or `In progress, cs###` for an idea; `Stage <n>, <status>` for a CS).
     Remove the row when the idea is Done or Dropped or the CS closes at stage 6. A CS
     that newly addresses an idea turns that idea's row to `In progress, cs###`.
     Bucket lines and Candidates are bucket content and are never rows (cs020 D12):
     an item gets a row only when the user pulls it out of the bucket as an `I-###`;
   - stamp the repo row's `Last confirmed` with the date and the item's file name (or
     `user`).

   **Open work is reported as the table, never as counts (cs020 D9, D12):** wherever
   open work is reported - the startup report, the board summary, an on-demand
   question such as "how many ideas and CSs are open" - copy the registry's Open work
   table in full, one row per open numbered idea and CS (Repo, Number, Short
   description, Status), every owned repo. A count may follow the table; it never
   replaces it. The bucket is not reported.

   **Stages only advance:** a line that would move a recorded stage backward is not
   applied - it goes on the attention list (Decide) with both stages and the source.
   Several lines for one item resolve by the highest stage, not by arrival order. A
   repo not in the registry is reported, never added - the registry changes only on
   the user's word.

   **Stages check (cs021 D7):** for a CS minion's close-out, compare its
   **Stages** line against the stages its Tracked work lines and summary say
   it covered. A stage run without its owning skill (`portable-sdlc`), or a
   missing Stages line, gets an activity-log line and a dated note on the
   CS's board task — never an attention-list item (agent hygiene, not the
   user's to clear).
6. **Drift check (cs020 D7):** after ingestion, run
   `& .\Tools\scripts\survey-open-work.ps1 | Format-Table -AutoSize` in-process (a
   `pwsh -File` child returns text, not row objects) and read only its table. Carry skipped rows (repo and reason) and rows with
   `Differs` True into the pass's output; apply a difference only on the user's word,
   never backward. The script never writes, and neither does this step. Rows with Item
   `malformed` or a Note starting `registry/board` are faults in the record itself (a
   bad Open work row, or a row and board task that disagree) - fix the record from its
   source, the close-out or the user's word.
7. **Launch check (cs022 D7):** after the drift check, run
   `& .\Tools\scripts\survey-launches.ps1 | Where-Object { $_.Overdue -or $_.State -eq 'malformed' } | Format-Table -AutoSize`
   in-process. Carry the rows (label, age, purpose) into the pass's output.
   Report only: never the attention list, never the board. A late close-out
   clears its row at the next pass. When the user says a launch was
   abandoned, write `launch-closed: <uuid> <reason>` as an activity-log line;
   that clears it. A malformed row is a fault in the launch record: fix the
   log line from the launch's own record.

## 3. Maintain an activity log

Log every activity performed for the user in `logs\activity-log.md` at the repository
root (create the `logs` folder and the file on first use) - work the agent does, and
work the user reports and asks to have recorded. The log is append-only, grouped by
date, newest entries first, one line per activity.

Format:

```markdown
## 2026-10-29
- Created T-012 for the backup retention check; subtask of T-004
- Submitted support request REQ0012345 for the router firmware swap
- Moved T-009 to In Review - home-lab DNS cutover verified
- Explored Grafana dashboards for cluster monitoring
```

Include the board task key in an entry whenever one applies (as above). Entries without
a task key are fine for work that is not on the board.

### Write records safely (cs017 D3)

Framework records - the activity log, the board (`Docs\board.md`), the attention list,
the profile-change log, and the ideas doc - are written only with the Edit/Write tools
or PowerShell, never through bash (`echo`, `printf`, heredocs, `sed`): bash escape
handling strips backslashes and collapses Windows paths (the 2026-11-27 log line that
came out as `inboxinternalinternal-20261127T174130Z-...`). Paths in records stay
Windows-native, with backslashes.

### What gets logged, and when

Log at the moment the activity happens - never batch it for the next admin pass:

- **Prompted board entries.** When the user asks for an entry on the board - most
  commonly creating a task or subtask, or adding a note - log the activity as the
  write is made: task key, what was done. A write made on a direct user prompt is
  logged exactly like one that falls out of an admin pass.
- **User-reported activities.** Small activities the user did outside a session - no AI
  involved, such as submitting a support request - are logged when the user asks
  the agent to record them. If the user also wants a board entry for it, route the
  write through `board-manager`, then log one line covering both the reported
  activity and where it was recorded
  (e.g. `- Submitted support request REQ0012345 for the router firmware swap; recorded on T-004`).
- **Essential details.** Carry identifiers verbatim in the line - a request ID, a task
  key, a case number. If the user reports an activity without the
  identifier that names it, ask once before logging; the ID is the record.

### Monthly rotation

The log rolls over at each calendar month. Check on every write, and rotate lazily -
never on a schedule:

1. If `logs\activity-log.md` does not exist, create it and write.
2. If its newest entry is already dated in the current calendar month, keep writing to it.
3. Otherwise move the file to `logs\archive\activity-<year>-<month>.md`, named by the
   calendar month of its **newest** entry (the last month the file covers), then create a
   fresh, empty `logs\activity-log.md` and write there.

Compute the archive label with:

```powershell
"{0:yyyy}-{0:MM}" -f $date
```

Example: a log whose newest entry is dated 2026-10-30 archives as `activity-2026-10.md`.

Only archive files carry month labels; the current file is always `activity-log.md`. When
older context is needed, read `logs\archive\`, newest archive first.

## 4. Preserve the profile-changes ledger

Every change made to the user-level runtime configuration - `~\.claude\settings.json`,
`~\.claude\CLAUDE.md`, and the framework deployments under `~\.agents\` (skills junctioned into `~\.claude\skills\`) -
is appended to `Docs\profile-change-log.md` at the moment it is made: one
dated row saying what changed, where, and why. Deletions, edits, and additions all
belong there.

The user-level configuration lives outside this repository and outside git, so the
ledger is the surviving record of its deltas (user policy, 2026-11-16; re-targeted from
the AshleyCode profile at the 2026-11-27 environment migration). It complements the
activity log (§3), which captures the session narrative. Changes reported in ingested
inbox items (§2) get their row at ingestion, so this holds no matter which session
variant made the change. The "Last verified" line in each ledger section is refreshed
when the section is next checked against the live tree.

## 5. Maintain the user's attention list

The attention list (`Docs\attention-list.md`, created on first use) is the standing,
user-directed view of what needs the user's attention - the named artifact behind the
startup session-state report's "what needs the user's attention" line. The user revisits
it as the day progresses; keep it true at all times.

- **What belongs on it:** only items awaiting the user's action or decision - In Review
  issues awaiting their Done assignment, dispositions they owe (neglected or parked items),
  change requests and reviews awaiting their read, work outputs delivered to them
  (corrections, author questions, approvals), a CS awaiting the user's
  acceptance to proceed (the Final→plan gate, portable-sdlc stage 3) or the
  user's acceptance of delivered work (the stage-5 hold), and dated follow-ups whose named actor is
  the user. The agent's own cadence chores (progress comments, neglect re-triggers) stay
  off it; those live in the board summary.
- **Refresh triggers:** the startup admin pass (§3 of `virtual-agent-bootstrap`), after
  any ingestion or board write that adds or clears something the user owes, and whenever
  the user asks to see it ("show my attention list", "what needs my attention") - on
  request, present the current list in the reply and refresh the file.
- **Derived state, like the board summary:** always regenerate it from current known
  state (a fresh board read, ingested items, session outcomes); never hand-edit it to fix
  drift; overwrite the whole file on each refresh. `Last refreshed` is ISO 8601 UTC.
- **Format:** grouped by the kind of action (review / decide / act), one line per item
  with its key or identifier verbatim, what is needed, and the date it arose or is due.
- **Tracked CSs carry their stage (cs020 D3):** a CS at the acceptance-to-proceed gate
  or the stage-5 hold names repo, CS, and stage, e.g. `home-lab-kreature cs003 -
  stage 2 → 3: Final, awaiting your acceptance to proceed` or `... - stage 5:
  Delivered, awaiting your acceptance`.
- Every refresh is logged in the activity log (§3).

## 6. Launch the CS close on the acceptance receipt

The CS close runs in the CS's worktree, executed by a minion, not by this
pass (cs021 D3). When a CS's acceptance receipt arrives — given in-session
or ingested through this pass (§2) — the master commits its pending writes,
then gives the CS minion the go-ahead if its window is open, or launches a
**completion minion** into the existing worktree (`virtual-agent-bootstrap`
§5) to run the close: fold the design into the current-state docs, mark
the addressed ideas Done, move the CS and plan to `Docs\history\` and
regenerate the archive index (`Tools\scripts\materialize-history.ps1
-IndexOnly`; `portable-sdlc` stage 6 step 5, cs016 D5), merge `--no-ff`
from the main checkout, remove the worktree, and delete the branch locally
and on the remote. This pass ingests the close-out (the merge commit, the
Tracked work lines), writes the traceability line (§3), and moves the
board task.

The attention list (§5) carries both acceptance surfaces: a CS sitting at
**Final — awaiting your acceptance to proceed** (the stage-3 gate) and a
branch sitting at **delivered — awaiting user acceptance** (the stage-5
hold) surface until the user's word arrives.
