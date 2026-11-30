---
name: board-manager
description: Use when managing the user's work on the local markdown board (Docs\board.md) - organizing tasks and subtasks, associating inbox work updates with tasks, task lifecycle and status moves, deciding when new tasks or subtasks are needed, and progress or acknowledgement notes on long-running or neglected tasks. Triggers include "board", "kanban", "task", "subtask", "task lifecycle", "stale task", "task status", "move T-".
metadata:
  category: workflow
  triggers: board, kanban, task, subtask, task lifecycle, stale task, long-running, task status, blocked, in review, T-
---

# Board Manager

This skill owns the virtual agent's work board: everything about how the user's work is
organized and kept current on the **local markdown board**, `Docs\board.md`. It is a
delegation target of `virtual-administrator`, which handles the ingestion loop and the
activity log; this skill handles the board itself.

The board replaced the Jira EA Kanban at the 2026-11-27 environment migration (no Jira in
this environment). The lifecycle policies below carry over from that board unchanged;
only the storage moved.

**Framework role:** stage-1 and stage-6 serving skill in the `portable-sdlc` methodology -
board intake, task lifecycle, and the close disposition.

## Scope boundaries

| Concern | Owner |
|---|---|
| Inbox ingestion lifecycle (status changes, file moves) | `virtual-administrator` |
| Activity log (format, monthly rotation) | `virtual-administrator` |
| Everything about the board itself | `board-manager` (this skill) |

## 1. The board file

`Docs\board.md` is the **source of truth** - not a summary of something else. Edit it in
place; never regenerate it from memory. Create it on first use with the skeleton below.

```markdown
# Board

Last updated: <YYYY-MM-DDTHH:MM:SSZ> (UTC) · next key: T-<nnn>

## In Progress
## Up Next
## Blocked
## In Review
## Done
```

Every task is one entry under its status section:

```markdown
### T-007 <summary>
- Created: 2026-11-27 · Last activity: 2026-11-27
- Parent: T-003 - omit when none
- Subtasks: T-008, T-009 - omit when none
- Inbox: <inbox file name(s) associated with this task> - omit when none
- Long-running: yes - omit when not
- Source: home-lab-kreature cs003 - omit when none (cs020: the owned-repo CS this task tracks)
- Stage: 2 Design - present only with Source (cs020: the CS's portable-sdlc stage)
- Notes:
  - 2026-11-27 - <dated note: what happened, decision, evidence>
```

- **Keys:** `T-` plus a zero-padded three-digit number (`T-001`), allocated from the
  header's `next key`, which is incremented in the same edit. Keys are never reused; a
  canceled task keeps its key. The brain's converter mines `T-###` keys from posts into
  `board-keys:`, so always write keys verbatim.
- **Notes are the comments.** A dated note under the task replaces what a board comment
  was: progress, decisions, acknowledgements, associations. Append, newest last; never
  rewrite an earlier note.
- `Last activity` is the date of the latest note or status move. `Last updated` in the
  header is refreshed on every write.
- **Status is the section.** Moving a task means moving its entry to another section and
  adding a dated note saying so.
- **Tracked CS tasks (cs020).** A task with a `Source:` line tracks one open CS in an
  owned repo (`Docs\virtual-agent-owned-repos.md`, whose **Open work** table carries the
  same CS as a row - the two agree, cs020 D9). Its `Stage:` changes only from a
  close-out's **Tracked work** line or the user's word - applied by
  `virtual-administrator` §2 - each change with a dated note naming its source.
  Placement follows the stage: 2-4 In Progress, 5-6 In Review; Done stays the user's
  (§4). A stage never moves backward without the user's word.
- **Done archive:** when `virtual-administrator` rotates the activity log at a month
  boundary, move `Done` entries whose last activity is in an earlier month to
  `logs\archive\board-done-<yyyy>-<MM>.md` (appended, same entry format). `Canceled`
  tasks go to Done with a `canceled` note.

## 2. Organize work into tasks and subtasks

- The default unit of work is a **task**. Create a **subtask** (a task with a `Parent:`
  line, listed in the parent's `Subtasks:`) only when a task needs decomposition: three or
  more independently trackable steps, pieces with distinct outcomes, or steps that will
  progress at different times.
- One coherent outcome per task. When a task grows past that, propose splitting it.
- Summaries are imperative, specific, under 80 characters; the first note carries enough
  context to execute without re-discovery.

## 3. Associate inbox work updates with tasks

During ingestion - which `virtual-administrator` performs - this skill decides which
task each update belongs to:

1. Read the item's frontmatter (`project`, `session`) and its body, especially the
   **Board items** and **Follow-ups** sections.
2. Match to open work, in order of strength:
   - an explicit `T-###` key mentioned in the item;
   - work whose content clearly matches an open task in the same subject area;
   - a follow-up that continues work recorded on a specific task.
3. Record the association: add the file name to the task's `Inbox:` line, and add a dated
   note when the update changed the task's state, added decisions, or carries new work -
   concise, referencing the inbox file name, not pasting the summary.
4. An update that matches no open work is a candidate for a new task (§5): draft it and
   confirm with the user; never create it silently.

Items in `inbox\internal\processed\` are history: use them to explain existing
associations, never to re-ingest.

## 4. Maintain the task lifecycle

- Flow: **Up Next → In Progress → In Review → Done**, with **Blocked** as a side state
  (note what it is blocked on). Any status may move directly to any other - there is no
  workflow engine - but each move gets a dated note.
- **The agent promotes to In Review; Done is the user's** (user policy, 2026-11-16). When
  work reaches a verified outcome - session outcome, inbox item, or user report of
  completion - move the task to In Review, never to Done. The user reviews the board
  (ideally at end of day) and assigns Done themselves. This holds for subtasks and
  parents alike. Items in In Review are expected state; each refresh surfaces them on the
  attention list. The only override is an explicit user direction at the moment ("move
  T-007 to Done").
- Parent/subtask rules: a parent moves to In Progress when its first subtask starts. A
  parent whose subtasks are all Done and whose outcome is verified goes to In Review.
- **Status follows activity - apply, do not merely propose** (user policy, 2026-11-09).
  When a status update shows work underway on a task that is not In Progress, move it to
  In Progress in the same pass, and record it in the receipt and the activity log. Never
  leave a task in Up Next while known activity says the work is running.
- At every refresh, check for contradictions: a task whose status disagrees with known
  activity (In Progress though the user parked it, In Review though work resumed).
  Propose the correcting move and confirm with the user before applying it.

## 5. Identify when a new task or subtask is needed

Create a new task when the user agrees to new work that has no existing parent; when an
inbox update carries follow-ups that belong to no open task; or when a piece of work
recurs often enough to deserve its own tracker. Create a subtask when an open task gains
distinct steps worth tracking (§2 thresholds) or an inbox update maps to part of a task
not yet broken out.

Do **not** create duplicates (search the board first), speculative tasks the user has not
agreed to, or junk-drawer tasks bundling unrelated outcomes.

Draft before writing unless the user directly asked for the task: show summary, first
note, parent, and status, then create after the user confirms. New tasks land in **Up
Next**, or **In Progress** when the work is already underway. Report the receipt: key,
status, parent.

**Exception - tracked CS tasks (cs020 D3):** when a **Tracked work** line first names a
CS that has no task, create the task without drafting: summary = the CS title, the
`Source:` and `Stage:` lines, a first note citing the close-out, placement by stage
(§1). An open CS is already the user's decision; confirming its task adds nothing.

## 6. Progress notes on long-running tasks

Long-running tasks (`Long-running: yes` - a standing responsibility, steady-state
maintenance, a watchdog duty) stay open indefinitely and record activity as dated notes
instead of churning through close/reopen.

- Cadence: at each refresh, if a long-running task's latest note is older than seven days,
  append a progress note built from known activity (activity log, inbox items, session
  outcomes). If nothing new happened, say exactly that - never pad.
- Never close a long-running task for staleness; it closes only by user decision.

## 7. Acknowledge tasks not receiving attention

An open task is **neglected** when it has had no status move and no note for 14 days and
is not long-running. At refresh, append an acknowledgement note recording its
disposition - **parked** (until a date or condition), **waiting** (on a named
dependency), **needs attention** (propose what would move it), or **candidate for
closure**. The note is the signal: do not change status as part of acknowledging; any
move is proposed separately and confirmed first. Flagged items surface in the refresh
output.

## Operating rules

- After every write, report the receipt: key, what changed.
- Every board write reaches `logs\activity-log.md` through `virtual-administrator` §3 -
  whether it came from an admin pass or a direct user prompt. Never leave a write unlogged.
- The cadence numbers (7-day progress, 14-day neglect) are defaults, not policy - the
  user's stated cadence wins.
