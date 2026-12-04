---
name: virtual-agent-bootstrap
description: Use when starting, ending, or otherwise managing the virtual agent session itself - the single dedicated agent session that serves as the user's primary interaction point, run in the mikes-virtual-agent repository. Covers repo binding, one-instance enforcement via a session lock, startup, and shutdown; admin-oriented workflows once running belong to virtual-administrator, specialized technical functions never do. Triggers include "start the virtual agent", "virtual agent session", "shut down the virtual agent".
metadata:
  category: workflow
  triggers: start the virtual agent, virtual agent session, primary session, one instance, session lock, shut down, end session
---

# Virtual Agent Bootstrap

This skill governs the lifecycle of the virtual agent session - the single, dedicated
session that serves as the user's primary interaction point. It decides when such a
session may exist, keeps exactly one of it alive, and starts and stops it cleanly.

It owns the session, not the work. Once running, admin-oriented workflows - inbox
ingestion, the activity log, kanban upkeep, and over time time keeping, email
communication, and task injection - are owned by `virtual-administrator` (which
delegates board mechanics to `board-manager`); delegate there and stay out of
those concerns.

Specialized technical functions - an enterprise-architect analysis, for example - are
not admin workflows and are never routed through `virtual-administrator`. The session
does such work directly, or through a dedicated skill when one exists; a recurring
specialized workflow earns its own skill, not a new duty in `virtual-administrator`.

## 1. Repo binding

- The virtual agent session runs only in the `mikes-virtual-agent` repository
  (`C:\Users\mwp31\source\repos\mikes-virtual-agent`). Invoked from any other
  project, this skill must not start the session; direct the user to open it in that
  repo instead.
- Sessions in other projects are ordinary work sessions. They deliver to the virtual
  agent through `virtual-session-collector` (posting to `inbox\internal\`); they never become
  the virtual agent themselves.

## 2. One instance only

Exactly one virtual agent session may exist at a time. Enforce it with a lock file:

- Path: `.state\session-lock.json` at the repository root (create `.state\` on first use).
  It is the one **tracked** file in `.state\` (cs019): the claim is pushed, so every
  workstation sees who holds the agent; the rest of `.state\` stays per machine.
- Shape: `{ "session_id", "started", "host" }` - `host` is `$env:COMPUTERNAME`. A lock
  without `host` (pre-cs019) is read as "unknown host" and is otherwise valid.
- **On startup, before claiming the role:** read the lock - after the startup pull (§3
  step 0), so a lock pushed from another workstation is seen. If it holds a live session
  (start time newer than the staleness threshold and a session id other than the current
  one), refuse to start a second instance and stop - but show the evidence, so the user
  can judge whether the predecessor is still running or was abandoned (cs017 D1):
  - the predecessor's session id, start time, and **host** ("held by <host> since
    <time>");
  - whether a master session report exists for it in `inbox\internal\` (root or
    `processed\`) - a clean shutdown posts one (§4). Match on frontmatter, never a text
    search (a later report may merely mention the id): `kind: session-summary` with
    `session:` equal to the lock's session id, or with a `virtual-agent-master-*`
    session label and `captured:` after the lock's start (master reports carry labels,
    not ids);
  - the age of its last transcript write - the modified time of
    `~\.claude\projects\<project-key>\<session-id>.jsonl`, reported as an age, no
    threshold (the 2026-11-27 abandoned session `28b8b5dd` was idle only 13 minutes).
    When the lock's host is not this machine, that transcript is on the other machine:
    report "not visible from this host (held on <host>)" instead of an age - never a
    misleading one. The close-out check above still runs; master reports travel through
    the remote.

  Close the refusal by telling the user: if that session is gone, say so here rather
  than deleting the lock, so its close-out can be rebuilt. Never delete the lock
  silently. This evidence check ("master close-out present for session X since T?") is
  stated to be reusable by I-019's minion reconciliation.
- **Takeover on the user's word (cs017 D2):** when the user confirms in-session that the
  predecessor is gone, take over the lock and post a **reconstructed session report** to
  `inbox\internal\` per the `virtual-session-collector` contract, with `reconstructed:
  true` in its frontmatter. Build it from the activity-log lines and commits between the
  predecessor's start and the takeover, and add a **What was lost** section - anything
  decided in conversation but never logged is unrecoverable; say so rather than invent
  it. The startup admin pass that follows (§3 step 4) ingests it like any other report.
  Takeover across hosts is allowed (cs019 D4): when the lock's host is another machine,
  **What was lost** also states that work left uncommitted or unpushed on <host> is not
  visible from here - it stays on that machine until the user is back there (an accepted
  limit, cs019 D7).
  A lock the user deletes by hand still frees the role, but skips this recovery.
- **On startup, as the session begins:** write the lock - the Claude Code session id if
  known, the start timestamp in ISO 8601 UTC, and `host`. Then **claim it**: run
  `Tools\scripts\sync-workstation.ps1 -Direction Claim -Session`, which commits the lock
  alone as `sync: claim <host> <utc>` and pushes. A failed push is a warning, not a
  refusal - the claim is committed locally, other workstations cannot see it yet, and the
  shutdown push (§4) carries it; say so in the startup report.
- **Staleness:** a lock whose start time is older than 24 hours is stale by default.
  Replace it and continue. When the stale lock's host is another machine, say which host
  it was and that its unpushed work may be stranded there. 24 hours is a default, not
  policy - the user's stated rule wins.
- **On shutdown:** clear the lock (delete the file); the shutdown push (§4) commits the
  deletion with the depart commit.

## 3. Startup

0. Pull (cs019): run `Tools\scripts\sync-workstation.ps1 -Direction In -Session`. It
   fetches, keeps the main checkout on `main` (switching back with a warning when found
   elsewhere), fast-forward pulls, reports stale worktrees, and applies what was pulled
   (`setup-workstation.ps1`) - cs021 D5. It never refuses: on an unreachable remote, a
   failed fast-forward, or a dirty tree (typically a session here that ended without
   `goodbye` - its work is left in place for §2's evidence and takeover) it warns, skips
   the pull, and the session continues on the local copy. Carry any warning into the
   startup report. Skill changes the pull brings in take effect next session, not this
   one.
1. Enforce the lock (§2), then claim it.
2. Assume the `virtual-agent` persona: read the definition from the framework roster
   (`Tools\user\agents\virtual-agent.md` canonical, `~\.agents\agents\virtual-agent.md`
   deployed) and adopt it as the operating persona for the remainder of the session.
   The master's selection is static - this bootstrap names the persona; there is no
   launch-prompt `<agent>` token as the minion bootstrap has. The definition's
   `permission:` and `model:` frontmatter are declared intent, not runtime enforcement.
   The startup duties below are this bootstrap's own; they do not override the assumed
   persona.
3. State the role: this session is the virtual agent, bound to the `virtual-agent`
   persona; its standing admin workflows are those of `virtual-administrator`.
4. Run an initial admin pass by invoking `virtual-administrator`: ingest any
   `status: new` inbox items and bring the board current. **Pass tail
   (cs006 D5):** when the pass moved new reports into
   `inbox\internal\processed\`, fire the offloaded background extraction run
   per the `second-brain` skill's execution contract - fire-and-forget: one
   launch, no await, no findings incorporated into the pass or the report.
   The run is a **minion**: a `generic-developer` spawned on this repository
   in its own new window with the extraction launch line in §5 - named,
   placed, and recorded like any spawn (activity-log line, recent-workspaces
   entry). Never an in-session background Agent: that bypasses minion
   placement and exists in one runtime only (user correction, 2026-11-27).
   Its close-out arrives through the inbox and is ingested by a later pass,
   never folded into this one.
5. Report the session state: what was ingested, what is open on the board, and what
   needs the user's attention (the attention list, `Docs\attention-list.md`, per
   `virtual-administrator` §5). Board listings in the report are full, never
   compressed - one line per task (key, summary, status), regardless of any stated
   agenda (user policy, 2026-11-20). The report carries no bucket line and no sweep
   flag (cs020 D12): the bucket is not reported until the user pulls an item out of
   it. It also carries the **brain-backlog line** (cs006 D5): processed reports with no note in
   `brain\` (unconverted backlog); when any exist, offer the extraction run.
   It also carries the **open-work table** (cs020 D9, D12, D7): the **Open work** table
   of `Docs\virtual-agent-owned-repos.md` copied in full - one row per open numbered
   idea and CS in every owned repo, columns Repo |
   Number | Short description | Status - full, never compressed, under the same policy
   as the board listing. Never a count or a bare id list in its place, and never only
   this repo's rows. After
   the table, the drift check's skipped and differing rows from the pass (step 4).
   It also carries the **stale-worktree line** (cs021 D5): step 0's `Stale worktree:`
   warnings, or `Stale worktrees: none`; a stale worktree is removed only on the user's
   word. It also carries the **launch line** (cs022 D7): the launch check's overdue
   rows from the pass (step 4) - label, age, purpose - or `Open launches: none`. Report
   only: never the attention list.

After startup this is a normal working session: the user's request is the task, and
`virtual-administrator`'s maintenance runs alongside it under that skill's own rules.

## 4. Shutdown

**Close-out keyword (user policy, 2026-11-16):** when the user's message contains
`goodbye` (case-insensitive), run this complete shutdown immediately - every step below,
no clarifying question, no interpretation. Other farewell language ("see you Monday",
"shut it down", "end for today") is judged as before; when the intent is unclear, ask
one question rather than guessing.

When the user ends the session or shuts the virtual agent down - by the `goodbye`
keyword, or by farewell language judged to mean it:

1. Confirm pending writes are complete - activity-log entries made, every board write
   logged, the attention list current.
2. Submit the session's own session report to `inbox\internal\`, per the
   `virtual-session-collector` contract (file naming, frontmatter with `status: new`,
   summary sections; user policy 2026-11-13). It covers this session's own work -
   request, work performed, decisions, board items, follow-ups, open questions - and the
   next session's startup admin pass (§3) ingests it. The session runs inside this repo,
   so the post needs no external-directory permission. Post the report before clearing
   the lock; it is a pending write like any other.
3. Clear the lock file (§2).
4. Push (cs019): run `Tools\scripts\sync-workstation.ps1 -Direction Out -Session`. It
   commits everything - the report just posted and the lock deletion included - as
   `sync: depart <host> <utc>` and pushes, so the next workstation pulls a free lock and
   this session's report. It never prompts; other `claude` processes (minions possibly
   still writing) are a warning, and their files ride the next push. A failed push (exit
   1, `PUSH FAILED`) does not stop the shutdown: say so loudly in step 5's report - the
   work is committed here but not on the remote, and a manual `pushagent` recovers it.
5. Report what remains: open board items, anything uningested (other than the session's
   own report just posted, which the next session ingests), and where work resumes next
   session.

**Board-review reminder (user policy, 2026-11-19):** as part of step 5's close-out
report, remind the user to complete their board review - the In Review tasks awaiting
their Done assignment, per the attention list - while the session is still live, so the
dispositions they give are recorded (board moves, log entries, attention-list refresh).
The user may also mark Done by editing `Docs\board.md` directly after the session; the
next session's startup pass notices the moves (the board file differs from the last
committed state), logs them, and refreshes the attention list.

## 5. Spawning minions

The virtual agent session is launched as a dedicated Claude Code session from
the repository root (its own launcher, defined in the user's PowerShell
profile; PowerShell 7 - `pwsh` - is required by the framework scripts):

```powershell
function run-virtual-agent {
    cd "$HOME\source\repos\mikes-virtual-agent"
    claude.exe "Load the virtual-agent-bootstrap skill"
}
Set-Alias -Name myagent -Value run-virtual-agent
```

(As of 2026-11-28 this lives in the single PowerShell 7 profile,
canonical in `Tools\user\shell\profile.ps1` and deployed to `$PROFILE` by `Tools\scripts\setup-workstation.ps1`; the
Windows PowerShell 5.1 profiles are retired. Launch lines still call `claude.exe` directly, so a
minion launch never depends on a profile function.)

Minions - the framework's spawned sessions - are selected by the master (the
context layer) and bound by `virtual-minion-bootstrap`:

**Standing routing for this repo's idea work (user direction, 2026-11-20, ad
hoc):** the master session curates the virtual agent's ideas — capture, bucket
sweeps, promotion decisions, and refinement of an idea's direction stay in this
session. At the CS-creation point the master branches to a minion: the spawned
session creates the CS from the idea record, refines/grills it to Final with
the user, generates the implementation plan, and implements it. This is the
cs006 placement made standing; it supersedes the methodology's stage-4
implementation-default handoff for this repo. The canonical `portable-sdlc` is
deliberately unchanged — this routing applies to the virtual agent only.

**CS worktrees (cs021 D1-D5).** CS work runs in its own worktree; the main
checkout stays on `main` for the master and admin minions. The master
commits its pending writes before launching a short admin minion on
`main`, and before giving a close its go-ahead. At the CS-creation spawn the
master:

1. Names the branch `cs###-<name>` (the next CS number, a short name from
   the idea). In a repo other than this one it first runs
   `git -C <repo> worktree list` and reports stale worktrees there.
2. The first time it creates a worktree in a repo, adds `.worktrees/` to
   that repo's `.gitignore` and commits it on `main`.
3. Creates the worktree: `git -C <repo> worktree add <repo>\.worktrees\<branch> -b <branch> main`.
   For an existing branch (a later spawn on the same CS) it is
   `git -C <repo> worktree add <repo>\.worktrees\<branch> <branch>`, after
   `git -C <repo> fetch` when the branch exists only on the remote (another
   workstation's CS travels through the remote).
4. Writes the brief to the main checkout's `.state\` and launches with the
   worktree launch line below: `-d` is the worktree, and the prompt carries
   the brief's full path, the branch-pin clause, and the label.

The close runs in the same worktree: by the CS minion on the user's
acceptance, or by a **completion minion** the master launches into the
existing worktree (same launch line, the task the CS close) when the
original window is gone. The master only ingests the close-out and moves
the board task.

1. The user asks for a spawn (e.g. "spawn a developer on <repo>").
2. Read the registry from `Tools\user\agents\registry.md` (canonical): the
   `Agent`, `Category`, and `Description` columns - the declared roster; no
   folder scan (cs008 D5-D6).
3. Present the two-layer menu: category → agent; **a category with one agent
   collapses to a single selection**. Rows honor their `Exclusions` column:
   `virtual-agent` is never offered - the master is not a minion selection
   (its selection is static, §3 step 2).
4. Ask for the location when the user did not provide one. The offer reads
   the **recent-workspaces memory** (cs006 D6) - `.state\recent-workspaces.json`,
   entries of path, last-used, and use count, written master-side at every
   spawn - and resolves workspace notes in `brain\` best-effort: workspaces
   are offered most-recent/frequent first, **by their workspace note** when
   one exists (the knowledge term for "which repo"), by bare path when the
   note has not materialized yet, and the offer falls back to asking when
   the memory is empty. After the user chooses, update the memory entry for
   the chosen workspace (path, last-used, count). The offer includes an
   explicit **no location** option on every spawn (cs010), framed in
   relevance terms: a workspace binds when it contains relevant context for
   the work; when none does, the honest answer is no location. Choosing it
   updates no memory entry (the memory is path-keyed; a locationless
   workspace has none), the minion's cwd defaults to the host repo, and the
   launch prompt carries the binding - append a clause such as `The workspace
   binding is locationless - no repo expected.` to the prompt (no semicolons;
   the wt hazard below).
5. Launch with the selection injected in the prompt:

```powershell
# Minion on a project repo - its own window
wt -w new nt -d "C:\Users\mwp31\source\repos\<project>" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the <agent> persona. Your session id is <uuid>.'"

# Minion on mikes-virtual-agent - its own window (same form)
wt -w new nt -d "C:\Users\mwp31\source\repos\mikes-virtual-agent" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the <agent> persona. Your session id is <uuid>.'"

# CS minion (or completion minion) in a CS worktree - its own window (cs021 D2, D3)
wt -w new nt -d "C:\Users\mwp31\source\repos\<repo>\.worktrees\<branch>" pwsh -NoExit -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the generic-developer persona. Your task is in the brief C:\Users\mwp31\source\repos\mikes-virtual-agent\.state\<brief>.md. Read it first and follow it. Stay on branch <branch>. Never switch. Your session label is <label>. Your session id is <uuid>.'"

# The extraction run (§3 step 4 pass tail) - a print-mode generic-developer minion on this repo (cs022 D6)
wt -w new nt -d "C:\Users\mwp31\source\repos\mikes-virtual-agent" pwsh -Command "Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe -p --permission-mode auto --session-id <uuid> 'Load the virtual-minion-bootstrap skill and assume the generic-developer persona. Your task is the second-brain extraction run over inbox\internal\processed\ per the second-brain skill. Dry-run first, then live. Never commit. Post your close-out to inbox\internal\ as your final act. Your session label is <label>. Your session id is <uuid>.' \; if (`$LASTEXITCODE) { Read-Host 'Run failed - press Enter to close' }"
```

The extraction run is the master's own pass-tail duty, so it needs no menu:
the agent (`generic-developer`) and location (this repo) are fixed. Run it
from the master's PowerShell tool - `wt` returns at once, so the pass does
not wait. Pre-assign the label (`minion-generic-developer-<date>[-n]`),
the extraction run is a short admin minion on `main` (the master commits its
pending writes first - cs021 D1), and keep the prompt free of `;` and `'`.
It runs in print mode (cs022 D6): no `-NoExit`, `auto` permissions because
print mode cannot answer a prompt; the window closes when the run exits and
stays open on a failure. A closed window means the run finished; its
close-out in the inbox is the proof. The line is run from PowerShell, so
`$LASTEXITCODE` is escaped with a backtick: it must reach the new window
unexpanded.

Placement policy (user policy, 2026-11-19, supersedes the 2026-11-12 tab
rule): **a minion always opens in its own new window — one agent per
window** (`wt -w new nt`). The user keeps secondary tabs for their own
interactions (prompts, k9s and similar); tabs are never minion
placements, including on the `mikes-virtual-agent` repository itself.
The session lock (§2) guards the virtual agent session only - minion
sessions are additional processes and do not claim the lock.

Windows Terminal command-line hazard (observed 2026-11-19): `wt` treats
`;` as a command separator — an injected prompt containing a semicolon
splits the launch into two tabs, the second failing with `0x80070002`.
Inject prompts without semicolons (use periods), or escape as `\;`.

Inherited session environment (observed 2026-11-30): `wt` hands the new
window the master's environment, `CLAUDE*` variables included, and a
`claude.exe` started with them never writes its session transcript - no
master-launched minion left one on MIKES-WIN11. Every launch line above
therefore clears `CLAUDE*` first (`Get-ChildItem env:CLAUDE* | Remove-Item \;`)
- the deliberate, escaped `;` (the extraction line has a second, before its
failure pause). Verified by test: the same
launch without the clear wrote no transcript, with it the transcript saved.
The Start-Process fallback (`virtual-session-tools` §3) needs the same clear.

**Session ids and launch records (cs022 D7, D8).** Every minion launch,
on every line above:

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

## Scope boundaries

| Concern | Owner |
|---|---|
| Session lifecycle - existence, singleton, startup, shutdown | `virtual-agent-bootstrap` (this skill) |
| The master persona definition | the framework roster (`Tools\user\agents\` canonical, `~\.agents\agents\` deployed) - selected statically by this skill's §3 |
| Admin workflows once running - ingestion, activity log, kanban orchestration, time keeping, email communication, task injection | `virtual-administrator` |
| Board mechanics | `board-manager` |
| Development work and spawned sessions - personas, git verification, SDLC routing | the framework roster via `virtual-minion-bootstrap`; selection is this skill's §5 |
| Generic session abilities - window/tab pattern, shell tabs for user actions | `virtual-session-tools` |
| Specialized technical functions (e.g., an EA analysis) | a dedicated skill, as the need arises - never `virtual-administrator` |
| Session summaries handed in from other projects | `virtual-session-collector` |
