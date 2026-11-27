---
name: jira-kanban-manager
description: Use when managing the user's work on the EAT EA Kanban in Jira - organizing tasks and subtasks, maintaining the board summary in Docs\kanban-summary.md, associating inbox work updates with tasks, task lifecycle and transitions, assignee and status defaults on creation and status updates, deciding when new tasks or subtasks are needed, and progress or acknowledgement comments on long-running or neglected tasks. Triggers include "kanban", "board summary", "subtask", "task lifecycle", "stale task", "support responsibility", "assignee", "task status".
metadata:
  category: workflow
  triggers: kanban, board summary, subtask, task lifecycle, stale task, long-running, support responsibility, EA Kanban, assignee, task status, unassigned, blocked, external issue, Idea, cross-project
---

# Jira Kanban Manager

This skill owns the kanban specialization of the virtual agent: everything about how the
user's work is organized and kept current on the **EA Kanban** board (board id `5280`,
project **EAT**). It is a delegation target of `virtual-administrator`, which handles the
ingestion loop and the activity log; this skill handles the board itself.

**Framework role:** stage-1 and stage-6 serving skill in the `portable-sdlc` methodology — board intake, task lifecycle, and the close disposition.

## Scope boundaries

| Concern | Owner |
|---|---|
| Inbox ingestion lifecycle (status changes, file moves) | `virtual-administrator` |
| Activity log (format, monthly rotation) | `virtual-administrator` |
| How to operate the `jira` CLI (output, config, safety) | `jira-cli-adapter` |
| What well-formed Jira content looks like (draft-before-write, templates, receipts) | `jira-updates` |
| Everything about the board itself | `jira-kanban-manager` (this skill) |

Do not duplicate another owner's rules here; follow them by reference.

## Board facts

- Project **EAT**, board `5280`. "My work" means `assignee = currentUser()`.
- All operations go through the `jira` CLI; follow `jira-cli-adapter` for machine-readable
  output, config metadata, and safe execution.
- Always operate by issue key (`EAT-####`).
- Never guess issue type names, field names, or valid transitions. Read them from the jira
  config (`issue.types`, `issue.fields.custom`) and command help; a rejected
  `jira issue move` lists the valid states in its error output.
- Hierarchy is a Task with Sub-task children. Set the parent relationship with the parent
  field, never through labels, comments, or URLs (see `jira-updates`, "Jira Parent Field
  Rules"). Check `jira issue create --help` for the parent flag before creating subtasks.

Core commands (full safety and output rules in `jira-cli-adapter`):

```sh
# List open work
jira issue list -pEAT --plain --no-headers --columns key,summary,status \
  --jql "assignee = currentUser() AND statusCategory != Done"

# Create a task (confirm issue type and required fields against the jira config first;
# ALWAYS assign to the user - see §5 creation defaults)
jira issue create -pEAT -tTask -s"<summary>" -b"<description>" -a"mpennell@ashleyfurniture.com" --no-input

# Move a task (a rejected transition lists the valid states in its error output)
jira issue move EAT-1780 "In Progress"

# Comment on a task
jira issue comment add EAT-1780 "<note>" --no-input
```

## 1. Organize work into tasks and subtasks

- The default unit of work is a **Task**. Create a **Sub-task** only when a task needs
  decomposition: three or more independently trackable steps, pieces with distinct
  outcomes, or steps that will progress at different times.
- One coherent outcome per task. When a task grows past that, propose splitting it rather
  than overloading it.
- Summaries follow the `jira-updates` task standard: imperative, specific, under 80
  characters; the description carries enough context to execute without re-discovery.
- After creating a subtask, verify the parent link was actually accepted (read the issue
  back), then refresh the board summary (§2) and report the receipt.

## 2. Maintain the board summary in Docs

`Docs\kanban-summary.md` (create `Docs\` and the file on first use) is the standing,
human-readable summary of the board. It is **derived state**: always regenerate it from a
fresh board read, never hand-edit it to fix drift, and overwrite the whole file on each
refresh.

Structure:

```markdown
# EA Kanban summary

Last refreshed: <YYYY-MM-DDTHH:MM:SSZ> (UTC) · Project EAT · board 5280

## <Status group>

One section per open status (e.g. To Do, In Progress, Blocked), tasks grouped under them.

### EAT-#### <summary>
- Status: <status> · Last activity: <date of latest comment or state change>
- Subtasks: EAT-#### <summary> (<status>); ... — omit when none
- Inbox: <inbox file name(s) associated with this task> — omit when none
- Notes: long-running / parked / blocked by <thing> — omit when none

## Long-running tasks

Open tasks classified under §6, each with its last progress-comment date.

## Not receiving attention

Open items that triggered §7, each with the disposition recorded in its comment.
```

Refresh triggers: after any board write this skill makes; after ingesting inbox items;
when the user asks for board state; and whenever board state and known activity seem to
disagree. The `Last refreshed` timestamp is ISO 8601 UTC.

## 3. Associate inbox work updates with tasks

Inbox items (see `inbox\README.md`) are session summaries awaiting or past ingestion.
During ingestion - which `virtual-administrator` performs - this skill decides which
task/subtask each update belongs to:

1. Read the item's frontmatter (`project`, `session`) and its body, especially the
   **Jira items** and **Follow-ups** sections.
2. Match to open work, in order of strength:
   - an explicit `EAT-####` key mentioned in the item;
   - work whose content clearly matches an open task or subtask in the same subject area;
   - a follow-up that continues work recorded on a specific task.
3. Record the association:
   - always in the board summary (§2, the per-task `Inbox:` line, by file name);
   - as a dated comment on the task when the update changed its state, added decisions,
     or carries new work - concise, referencing the inbox file name, not pasting the
     summary.
4. An update that matches no open work is a candidate for a new task (§5): draft it and
   confirm with the user; never create it silently.

Items in `inbox\internal\processed\` are history: use them to explain existing
associations, never to re-ingest.

## 4. Maintain the task lifecycle

- Canonical flow: **To Do → In Progress → In Review → Done**, plus any intermediate states
  the project workflow defines. Read an issue before moving it when its current state
  matters.
- Observed workflow states (2026-11-18): the initial status is **Backlog**; the
  transitions offered from Backlog are **Up Next, Blocked, Canceled, Any, In Review,
  Review**. There is no literal "To Do" state on this workflow - **Up Next is the to-do
  equivalent** (issues sitting in the to-do column carry it). A rejected
  `jira issue move` lists the offered states; do not chain speculative hops.
- Observed exit paths (2026-11-21, cs008): from **Blocked**, the offered transition
  is `blocker fixed`, which lands the issue in **Up Next**; from **Up Next**, the
  offered transition is **Launch**, which lands it **In Progress**. There is no
  direct In Progress hop from Blocked or Up Next - moving a blocked or queued issue
  into active work takes the two-hop path (Blocked → `blocker fixed` → Up Next →
  `Launch` → In Progress). These are observed common cases recorded for orientation,
  not an override of the read-first rule: the rejected-move error output remains the
  authority on offered transitions.
- Move a task when evidence shows its state changed - session outcomes, inbox summaries,
  or user direction.
- **The agent promotes to In Review; Done is the user's** (user policy, 2026-11-16). When
  work reaches a verified outcome - session outcome, inbox item, or user report of
  completion - move the issue to In Review, never to Done. The user reviews the board
  (ideally at end of day) and assigns Done themselves. This holds for subtasks and parents
  alike, and regardless of how complete the work looks. Verified-outcome items sitting in
  In Review are expected state, not a contradiction to correct; each refresh surfaces them
  to the user so the review pass knows what is ready. The only override is an explicit user
  direction at the moment ("move EAT-#### to Done").
- Parent/subtask rules: a parent moves to In Progress when its first subtask starts. A
  parent whose subtasks are all Done and whose overall outcome is verified goes to In
  Review under the same rule - its Done is the user's assignment in their board review.
- **Status follows activity - apply, do not merely propose.** When a status update (user
  report, inbox item, or session outcome) shows work underway on an open issue that is not
  In Progress, move it to In Progress in the same pass. This promotion is user policy
  (2026-11-09) and needs no separate confirmation; record it in the receipt and the
  activity log. NEVER leave an issue sitting in Backlog or To Do while known activity
  says the work is running.
- **Unassigned open issues are defects.** Every issue this skill creates is assigned to
  the user at creation (§5). If a refresh finds an open issue with no assignee, assign it
  to the user under the same default and say so in the receipt - unless the user
  explicitly directed otherwise for that issue.
- At every refresh, check for remaining contradictions: a task whose status disagrees with
  known activity (e.g. In Progress though the user parked it, or In Review though work has
  clearly resumed). Propose the correcting move and confirm with the user before
  applying it.

## 5. Identify when a new task or subtask is needed

Create a new **Task** when:

- the user agrees to new work that has no existing parent on the board;
- an inbox update (§3) carries follow-ups that belong to no open task;
- a piece of work recurs repeatedly enough to deserve its own tracker.

Create a **Sub-task** when:

- an open task gains distinct steps worth tracking individually (§1 thresholds);
- an inbox update maps to part of a task that is not yet broken out.

Do **not** create:

- duplicates - search the board first (`jira issue list` with a summary/text JQL) before
  proposing anything new;
- speculative tasks the user has not agreed to;
- junk-drawer tasks bundling unrelated outcomes.

Always draft before writing (`jira-updates`): show summary, description, parent, and type,
then create only after the user confirms. After creation: verify the issue (assignee and
status included), refresh the board summary, and report the receipt (key, URL, parent,
assignee, status).

### Creation and assignment defaults (user policy, 2026-11-09)

- **Assignee: ALWAYS the user** (the configured login, currently
  `mpennell@ashleyfurniture.com`), set with the `-a` flag at creation. Only an explicit
  user instruction - a named other assignee, or "leave it unassigned" - overrides this.
  NEVER create an unassigned issue: it is invisible to the board's own query
  (`assignee = currentUser()`) and silently drops out of every refresh and summary.
- **Status: To Do by default.** Jira lands new issues in the workflow's initial status
  (observed: Backlog), so after creating, attempt `jira issue move <key> "To Do"`. When
  the user's intent is a to-do status and "To Do" is rejected (this workflow has none -
  see §4), move to the workflow's to-do equivalent, **Up Next**, which is offered
  directly from Backlog - one direct hop matching the user's stated intent is not a
  speculative chain. Report the state naming in the receipt. In any other rejected
  transition, report the offered states and leave the issue where it landed - do not
  chain speculative hops to force a status.
- **Active work: In Progress, not To Do.** If the tracked work is already underway when
  the issue is created (a live incident, ongoing coordination, work happening in this
  session), move it to In Progress in the same pass instead of To Do.

## 6. Progress comments on long-running tasks

Some work is long-running by design - a standing support responsibility, steady-state
maintenance, a watchdog duty. These tasks stay open indefinitely and should not churn
through close/reopen as activity pulses.

- Keep the task in its working state and record ongoing activity as dated progress
  comments instead.
- Use the `jira-updates` comment shape:

  ```markdown
  Update:
  - <what happened since the last comment>

  Evidence:
  - <activity-log entries, inbox items, incidents, or outputs>

  Next:
  - <what remains, or the next review point>
  ```

- Cadence: at each board refresh, if a long-running task's latest comment is older than
  seven days, append a progress comment built from known activity (activity log, inbox
  items, session outcomes). If nothing new happened, say exactly that - never pad.
- Never close a long-running task for staleness. It closes only when the responsibility
  itself ends, by user decision.

## 7. Acknowledge tasks not receiving attention

An open task or subtask is **neglected** when it has had no status change and no comment
for 14 days (default heuristic; use the user's stated cadence when one exists) and is not
classified long-running (§6).

At refresh, append a short acknowledgement comment that:

- marks the item as seen - it is not forgotten;
- records its current disposition, one of:
  - **parked** - deliberately deferred, until \<date or condition\>;
  - **waiting** - on \<named dependency\>;
  - **needs attention** - propose what would move it forward;
  - **candidate for closure** - propose closing or deprioritizing.

Rules:

- The comment is the signal; do not change status as part of acknowledging.
- Any status change that follows is proposed separately and confirmed first.
- List flagged items in the board summary (§2, "Not receiving attention") and surface them
  to the user in the refresh output.

## 8. Issue an external ask as an external-board issue

When a change request (the SDLC external path) is issued as an issue in the owning
team's Jira project - **only when the target team requests that channel**: teams are
domains free to run their own intake, process-interaction details by team and situation
are tracked outside Jira (user policy, 2026-11-18), and this pattern is validated for
GTM only (2026-11-18). When it applies, the board-side record is this:

- Create it in that project with `-p<KEY>` (mechanics, type discovery, and the
  read-back-after-create rule in `jira-cli-adapter`). Shape the content to that board's
  idiom - discovery-sized summaries and descriptions, not the CR pasted in; the full CR
  travels separately (attachment or the delivery channel agreed with the team).
- Link it **Relates** to the owning EAT task so the requesting side keeps its trace.
- Post a dated issuance comment on the EAT task naming the external key, the channel,
  and the delivery method. The external issue never appears in the EAT board query
  (`assignee = currentUser()` within project EAT), so the EAT task - and its
  board-summary Notes line carrying the external key - is the only board-side trace.
- Track responses on the EAT task as dated comments; the CR's own status log remains the
  authoritative record (SDLC external path). Do not poll or manage the external
  project's board - the owning team runs it.

## Operating rules

- Draft before any write the user did not explicitly request, and confirm externally
  visible changes (`jira-cli-adapter`, `jira-updates`).
- After every write, report the receipt: issue key, URL, what changed, and anything that
  could not be set.
- Never expose `JIRA_API_TOKEN` or credentials; `--debug` may print auth headers.
- Refresh the board summary after every board write so the doc never describes a stale
  board.
- Kanban actions are recorded in the activity log by `virtual-administrator` (§3 of that
  skill); this skill does not maintain the log itself. Never leave a write unlogged:
  after every board write - whether it came out of an admin pass or a direct user prompt -
  make sure the activity reaches `logs\activity-log.md` in that skill's format.
- The cadence numbers (7-day progress, 14-day neglect) are defaults, not policy - the
  user's stated cadence wins.
- The assignee and status defaults in §4-§5 are user policy, not preferences. "It was a
  quick write", "the user can assign it themselves later", and "the default status is
  fine" are NOT exceptions - the only exceptions are ones the user states.
