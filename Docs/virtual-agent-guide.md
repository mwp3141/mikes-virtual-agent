# virtual-agent-guide — the user's guide to the virtual agent

This is the detailed, help-style companion to the README. The README is the
on-ramp — what the framework is and how to install it. This guide is how you
*use* it day to day: what to say, what happens when you say it, and where
everything lands.

Everything here describes the framework as it exists today. If this guide and
a skill disagree, the skill is the law; this guide is the map.

---

## 1. What the virtual agent is

The virtual agent is **one dedicated Claude Code session**, run in this
repository, that holds command and control for your standing context: your
board, your inbox of session reports, your activity log, your ideas, and the
knowledge base built from all of it. You talk to it; it routes work.

Three things define it:

- **It is a singleton.** Exactly one virtual agent session exists at a time,
  guarded by a lock file (`.state\session-lock.json`). Starting a second is
  refused — the refusal shows the evidence: the existing session's id and
  start time, whether it posted a shutdown report, and how long since its
  transcript was last written. If that session is truly gone, tell the new
  session so (rather than deleting the lock): it takes over and posts a
  reconstructed close-out of the lost session from the activity log and
  commits (cs017). Deleting the lock by hand still works but skips that
  recovery; 24 hours of staleness also frees the lock automatically.
- **It holds command, not execution.** Big work — development, CS
  implementation, batch conversion — goes to **minions** (spawned sessions
  with disposable context, section 3). The agent keeps the decisions, the
  state, and the receipts.
- **It is also your administrator.** At every startup it ingests new inbox
  reports, brings the board current, refreshes your attention list, and
  fires a background brain-extraction run. That maintenance runs alongside
  whatever you ask for.

### Common interactions

| You say | What happens |
|---|---|
| *(launch)* `Virtual-Agent-Bootstrap` | A session starts: lock claimed, persona assumed, startup admin pass runs, and you get the **session-state report** (below). |
| Give it a task ("analyze X", "draft Y") | That becomes the session's task; admin maintenance continues alongside. |
| "show my attention list" / "what needs my attention?" | The current attention list, refreshed from live state, presented in the reply. |
| "what's on the board?" | The board (`Docs\board.md`), full listing — one line per task. |
| "record this" (+ the activity) | One line in the activity log. Include the identifier (a request number, task key) — the ID is the record. |
| "add a task for X" | A new task on the board (`T-###`), in Up Next — or In Progress if the work is already underway. |
| "move T-### to \<status\>" / "note on T-###: …" | A direct board write, logged, receipt returned. |
| Direct a small change ("capture this…") | A **one-line bucket item** — the agent catches, never triages; what you merely say in passing produces nothing without an explicit handoff word. Sorted and applied at the next sweep. |
| "start one idea, call it X" | A full idea record in the ideas doc, not a bucket line. |
| Ask a knowledge question ("what repos do you know?") | Answered from the second brain, with citations (section 6). |
| `goodbye` | Complete shutdown, immediately (section 7). |

### The startup report

Every session opens with a session-state report. Expect these parts:

- **What was ingested** — the inbox reports processed this pass (each moved
  to `inbox\internal\processed\` and recorded in the activity log).
- **What is open on the board** — the full board listing, one line per
  task (key, summary, status), never compressed.
- **What needs your attention** — the attention list (section 2).
- **Open work** — one row per open numbered idea and CS in every owned
  repo (Repo, Number, Short description, Status), never a count; then any
  drift or skipped rows from the drift check (see *Open work* below). The
  bucket isn't reported: bucket lines and Candidates stay out of the report
  until you pull one out as a numbered idea.
- **The brain-backlog line** — processed reports with no note in `brain\`
  yet; when any exist, an extraction run is offered or fired.

---

## 2. Your attention list

`Docs\attention-list.md` is the standing view of **what you owe** — nothing
the agent does on its own cadence appears there. It is grouped by the kind
of action:

- **Review** — work sitting In Review awaiting your Done assignment.
- **Decide** — dispositions you owe: push or commit directions, resume/park/
  close calls, queued-vs-apply choices.
- **Act** — things to do: runtime receipts awaiting a test, external teams
  you are driving.

Ask for it any time; it is also refreshed automatically at startup and after
anything that adds or clears an item. It is derived state — regenerated from
a fresh board read, never hand-edited.

### The board

`Docs\board.md` is your work board — a plain markdown file, and the source
of truth (the `board-manager` skill owns its format). Tasks carry `T-###`
keys and sit under their status heading: **In Progress, Up Next, Blocked,
In Review, Done**. Each task has dated notes in place of comments. Because
it is a file, you can read or edit it directly in any editor; edits you make
outside a session are noticed and logged at the next startup.

### Open work

Every open numbered idea (`I-###`) and change spec (`cs###`) in every repo
you own is tracked here, with its SDLC stage (cs020):

- **Where it lives.** `Docs\virtual-agent-owned-repos.md` lists your owned
  repos and holds the **Open work** table. Each open CS also has a board
  task with `Source:` and `Stage:` lines, In Progress at stages 2–4 and In
  Review at 5–6. A CS waiting for your acceptance to proceed (stage 2→3) or
  for your acceptance of the delivery (stage 5) also appears on your
  attention list.
- **How it shows up.** The startup report copies the table in full. Ask
  "what's open?" or "how many ideas and CSs are open?" any time and you get
  the same table, not a count.
- **How it stays current.** Minions report what they changed in their
  close-out's **Tracked work** section, and the next admin pass applies it.
  The record never comes from the other repos' clones, so a stale clone on
  this workstation can't mislead it. A stage only moves forward; a report
  that would move one back is put to you instead.
- **Work done outside a minion.** If you open, advance or close an idea or
  CS yourself, just tell the master, for example "kreature cs003 is closed"
  or "hogwarts I-012 is open". It's applied the same way, with you as the
  source.
- **Drift and skipped rows.** After each ingestion the drift check reads
  each owned repo's clone and compares it with the record. It never writes.
  - A **skipped** row means it couldn't trust that clone, and gives the
    reason: the path is missing, `git fetch` failed, the tree is dirty, a
    different branch is checked out, or it's ahead of or behind upstream.
    That's normal for a repo you're mid-work in; nothing is wrong with the
    record.
  - A **differs** row means the current clone shows a different stage than
    the record, for example "board says stage 4, clone says stage 5".
    Nothing changes until you confirm, and a stage never moves backward.
  - A **malformed** row or a `registry/board` note means the record itself
    is inconsistent (a bad table row, or a table row and board task that
    disagree). The master fixes it from the close-out or your word.

---

## 3. Minions

A **minion** is a spawned Claude Code session: a dedicated process in its own
terminal window, bound to a repository, that assumes a persona from the
framework roster and does bounded work. Minions exist so the virtual agent's
context stays lean — the minion accumulates the messy middle (discovery,
files, debugging) and returns only the summary.

### Personas

The roster is the **static agent registry** — `Tools\user\agents\registry.md`
(cs008): one declared surface carrying existence, category, exclusions, and
each agent's profile selection. Both spawn menus read it — no dynamic
filesystem discovery — and the deploy gate pairwise-checks its rows against
the agent files. Today:

| Persona | Category | What it is |
|---|---|---|
| `generic-developer` | Development | The general-purpose worker: implements CSs, runs ceremonies, executes plans. |
| `generic-analyst` | Analysis | The out-of-band discussion/analysis agent: nothing changed, minimal input context, context builds from the discussion; findings are the deliverable (read-only posture, `edit: deny`). |
| `virtual-agent` | Master | The master persona — **never offered as a minion**. The master's selection is static (the bootstrap names it at startup); a spawn menu never lists it and a launch prompt naming it is refused. |

### How spawning works

1. **You ask** — "spawn a developer on \<repo\>" (or on this repo itself).
2. **The menu** — the agent reads the **static agent registry** and offers
   category → agent (no dynamic discovery — cs008). A category with one
   agent collapses to a single selection; `virtual-agent` is never offered.
3. **The location** — if you did not give one, the agent offers
   recent workspaces, most-recent/frequent first, by their **workspace
   note** names when the brain knows them. Your choice updates the
   recent-workspaces memory.
4. **The window** — the minion always opens in **its own new window** (one
   agent per window — never a tab), bound to the chosen repository via
   `virtual-minion-bootstrap`, which verifies the repo and binds the persona.
5. **The work** — you direct task content to the minion in its window; the
   master session stays your channel for state and decisions.

### Common interactions

- **Spawn and steer**: spawn, then drive the work in the minion's window.
- **Analyze a repository**: ask for a repo analysis — the virtual agent
  locates or clones the target (a locally-present repo is reused as-is),
  spawns the analyst on it, and the run produces the standardized baseline
  (the GitHub profile, the deployment environment, the external
  dependencies) plus your investigative questions as an analysis-report
  artifact. On-demand; a re-run produces a new report.
- **The close-out report**: when a minion finishes, it posts a session
  summary to `inbox\internal\`. The virtual agent ingests it (at its next
  startup pass, or live), captures it to the activity log, and applies any
  board changes it implies. A minion with a mission (CS work, a repo
  analysis) posts it as soon as its last deliverable is done, and at each
  point where it waits for you, listing every deliverable as delivered, held,
  or not delivered.
- **Knowing a minion is done**: an extraction window closes by itself when
  its run finishes (it stays open only on a failure). A minion with a
  mission ends with the line *Mission complete. Close-out posted. This
  window may be closed.* (or *Mission incomplete: ...*). The startup report
  lists any launch still without a close-out after 24 hours.
- **Ending a minion**: `goodbye` in the minion's window runs the same
  shutdown discipline there.
- **The standing routing for ideas** (this repo): idea curation — capture,
  bucket sweeps, promotion, refinement — stays in the master session. At
  the **CS-creation point** the master branches to a minion: the minion
  creates the CS from the idea record, grills it to Final *with you* (you
  answer the grill in the minion window), generates the plan, and
  implements it.
- **CS worktrees** (cs021): the master creates a git worktree for each CS
  at that spawn (`.worktrees\<branch>`), and the minion's window opens in
  it; this checkout stays on `main`. The minion closes its own CS on your
  acceptance — merging into `main`, then removing the worktree and the
  branch. If its window is gone, the master launches a completion minion
  into the same worktree. Startup reports any stale worktrees; they are
  removed only on your word.

---

## 4. The SDLC and the docs (portable-sdlc / portable-docs)

Two skills govern how work becomes done and recorded. **portable-docs**
defines the documents; **portable-sdlc** defines the process that moves
them.

### The six stages

**capture → design → plan → execute → finish → close.**

- **Capture:** an idea lands in `Docs\virtual-agent-ideas.md` (full idea, or
  a one-line bucket item — see below). Ideas carry design hints, not design.
- **Design:** an idea that merits ceremony becomes a **Change Spec**
  (`cs###-<branch>.md`). The **formal-or-extension test** decides: needs
  decisions of its own, spans resources, or outgrows a line → formal CS;
  small and unambiguous → an ad-hoc extension with no CS.
- **Plan:** at CS **Final** you **accept to proceed** in the session (the
  gate between Final and plan — no spend on the plan without your word), and
  the plan (`cs###-<branch>-plan.md`) is generated — bite-sized tasks with
  exact files and commits.
- **Execute:** the plan is implemented (by a minion under the standing
  routing), one commit per boundary, on the CS's branch.
- **Finish:** verification against the CS's validation checklist; merge to
  `main`; the CS's design folds into the current-state docs.
- **Close:** the CS, plan, and any CRs **move to `Docs\history\`** (the
  archive README indexes them), and a traceability line in the activity log
  records the disposition.

### The change files

| File | Purpose | Lifetime |
|---|---|---|
| `cs###-<branch>.md` | The design + implementation plan for one iteration | `Docs\` while active; moved to `Docs\history\` at close (the archive README indexes it) |
| `cs###-<branch>-plan.md` | The execution record for one CS | Same |
| `cr###x-<branch>.md` | A standalone request to a team/repo you don't own | Same — the issued CR is the record of what was asked |

A change spanning repos uses the **same branch name in every repo** — the
branch is the correlation key. Owned peer repos get a **secondary CS**;
unowned teams get a **CR**.

### How you interact with it

- Say an idea → it's captured (bucket or full idea, your call).
- Say "it's ready" (or "promote it") → the routing spawns a minion, and the
  grill happens **in the minion window**: open questions resolved one by
  one, decisions recorded, until the CS is Final.
- You review the CR/CS text in the window or in the editor; your answers
  during the grill are the decisions.
- After merge: the agent adds the completion note and moves the board task
  to **In Review** — **Done is always your assignment** on the board.

### Buckets and sweeps

Small framework changes shouldn't cost a CS each. **Ask, and it lands:** say
you want an idea captured and it becomes one line in the **open bucket** —
the agent adds nothing on its own reading of the conversation (coding
requests, discussion, and exploration are not captured); the bucket is the
**scratch pad** (mix, match, remove), and everything past it (the ideas doc
proper, the attention list, board writes) is promotion, and promotion is
your word. A numbered (I-###) or CS-ready idea you ask for generally means
high priority. At each sweep (weekly default) you and the agent read the
bucket together: items are sorted to standing buckets ("framework skills &
configuration", "this repo"), promoted to ideas or CSs, dropped, or applied in one
batched pass. Urgent or broken work skips the bucket and is handled ad hoc
on your word.

---

## 5. Shortcuts and keywords

| Phrase | Effect |
|---|---|
| `goodbye` | **The close-out keyword.** Complete shutdown immediately — every step, no clarifying question, no interpretation. Other farewell language ("see you Monday", "shut it down") is judged; when the intent is unclear, the agent asks one question rather than guessing. |
| *(shutdown, any form)* | Pending writes confirmed → the session's own report posted to `inbox\internal\` → lock cleared → a what-remains report (open board items, what resumes next session), plus a reminder to complete your board review **while the session is live** so your dispositions are logged with it — or edit `Docs\board.md` afterwards and the next startup logs the changes. |
| "show my attention list" | Refreshed attention list in the reply. |
| "spawn a minion/developer on \<repo\>" | The spawn flow (section 3). |
| "record this: …" | Activity-log entry (include the identifier). |
| "slow down" / "start one idea, call it X" | Halts any premature CS drafting; records a full idea instead. |
| "don't do anything except …" | Analysis-only turns: the agent analyzes and records, executes nothing. |
| "move T-### to Done" | The agent's **only** path to Done — explicit user direction at the moment (or your own edit of the board). Otherwise the agent stops at In Review. |
| Brain questions (section 6) | Answered from the vault with citations. |
| "sync my permissions" / "push my approvals" | The approval sync (section 9) — the grants sessions actually needed are merged into your user settings; new sessions pick them up. |

---

## 6. The second brain

`brain\` is a standalone Obsidian vault inside this repository — the
framework's persistent knowledge layer. What sessions produce and learn
survives the session: the vault holds it, and any session can retrieve from
it.

### What's in it

- **Session records** (`#session-record`) — one per processed session
  report: frontmatter (`project`, `captured`, mined `board-keys`, a
  `workspace:` link), a near-verbatim curated body. The filename is the
  identity binding to the source report.
- **Workspace notes** (`#workspace`) — one per workspace the framework has
  touched: path, launch history, session count, a derived **Recent
  sessions** list (the 5 most recent, as titled links). Generic-folder
  facts only. The **locationless** note (`locationless.md`) is the one
  exception: it binds by question rather than by path — question-only
  analysis attributes its work there instead of to whatever folder the
  session ran in.
- **Repo notes** (`#ea-entity/repo`) — the EA entity record for a
  repository: remote URL, mined board keys, characteristics and
  relationships. **Identity-gated:** a repo note exists only when a remote
  anchors the repository.
- **Analysis reports** (`#analysis-report`) — the refined output
  of an analysis session, authored for human **and** machine consumption:
  a short-form `question:`, the workspace and session links, and a guided
  body (question → method → findings → options → recommendation →
  limitations). **Authored once** at the analysis close, live-reviewed with
  you in the analyst's window, posted as an artifact, and immutable after
   conversion — the vault copy lands at the next extraction run's tail (the
   live surface is the analyst's window). Re-analysis of the same question
   makes a new note; the `question:` property groups the series. The report
   is the shared output; the artifact set shipped alongside it is the
   internal evidence layer, handed over on challenge — internal ≠ lesser:
   the preserved class is the evidence-grade tier, and its referential
   detail compounds across the progressive-report series as the citation
   bank (cs016).
- **Reference notes** (`#artifact-summary`) — the knowledge record for one
  preserved artifact, one per artifact, flat at the vault root: a summary
  body, a `workspace:` binding, and an `artifact:` link to its evidence.
- **The artifact seam** (`artifacts\`) — raw text preserved
  **byte-identical**, taxonomy-free by construction (no frontmatter, no
  tags), full-text searchable, excluded from the graph view by design.
  Artifact posts (`kind: artifact`) land here at conversion; anything you
  hand over preserves as-is — no reformatting to fit Obsidian, no size
  gate (the ship decision is the judgment; secrets and enormous material
  escape via a reference note alone with a `source:` pointer).
- **`index.md`** — regenerated wholesale by every run: counts, the workspace
  and repo directories, the 12 most recent session records. Start here; it
  is presentation, never truth.

### How it is fed

At each admin pass's tail, a fire-and-forget **extraction run** (a background
Agent in the master's session, running `Tools\scripts\convert-to-brain.ps1`
under PowerShell 7) converts newly processed inbox reports into session
records, analysis reports, and preserved artifacts (the seam + reference
notes), and refreshes the derived notes and the index. The run never
commits; the master session commits the vault on `main` (at its next
startup pass, or sooner on your direction). A missed run surfaces as
unconverted backlog on the next startup report and self-heals.

### Interaction hints

- **Just ask.** "What repos do you know?", "what work happened on
  T-###?", "what did we decide about X last week?" The retrieval recipe:
  orient on the index, scope by tag or property, read the self-contained
  notes, answer **with citations** to the notes used.
- **Retrieval is read-only.** Answers never write back; nothing is invented.
  A missing fact is omitted, not guessed.
- **Your Obsidian edits are your own.** The owner's hand is always welcome
  in the vault — direct edits live outside the mechanism and are never
  overwritten by a run. Curated content you add to a repo note's
  Relationships or Key-docs sections survives regeneration.
- **The vault behaves identically on every machine.** The `.obsidian\`
  config follows a two-list contract: engine configuration commits, desktop
  UI state (panel layouts, appearance) is gitignored.
- **Minions read it too.** Any session — including minions bound to other
  repositories — may retrieve from the vault, read-only.

---

## 7. Where everything lives

| Path | What it is |
|---|---|
| `README.md` | The on-ramp: what the framework is, install, configuration. |
| `Docs\virtual-agent-guide.md` | This guide. |
| `Docs\virtual-agent-design.md` | How the framework works inside (skills, decisions). |
| `Docs\virtual-agent-ideas.md` | The ideas backlog, buckets, and Done records. |
| `Docs\history\` | The closed-change archive: CSs, plans, and CRs move here at close; `README.md` indexes them; `Tools\scripts\materialize-history.ps1` materializes older history from git on demand. |
| `Docs\board.md` | The board — your tasks and their status; the source of truth (section 2). |
| `Docs\attention-list.md` | What needs *your* attention (section 2). |
| `Docs\virtual-agent-owned-repos.md` | Your owned repos and the **Open work** table: every open numbered idea and CS (section 2). |
| `Docs\profile-change-log.md` | The ledger of changes the framework makes to configuration outside this repo (`~\.claude\`, `~\.agents\`). |
| `.claude\skills\` | The repo-local skills (bootstrap, administrator, board, brain). |
| `Tools\user\` | Canonical user-level skills, personas, and rules (deployed with `Tools\scripts\deploy-user.ps1`), plus your shell profile (`shell\profile.ps1`) and `claude\CLAUDE.md` — all deployed by `Tools\scripts\setup-workstation.ps1` (section 10). |
| `Tools\scripts\survey-launches.ps1` | The launch check: matches each minion launch to its close-out by session id; the admin pass and the startup report list launches still open after 24 h. Read-only. |
| `Tools\scripts\sync-workstation.ps1` | The workstation sync: run by the session at startup (`In`, `Claim`) and at `goodbye` (`Out`), and behind the `pullagent` / `pushagent` fallbacks (section 10). |
| `logs\activity-log.md` | Append-only record of everything done for you; rotates monthly to `logs\archive\`. |
| `inbox\internal\` | Framework posts awaiting ingestion (`status: new`) — session summaries, analysis reports, and artifact transport posts; the post's `kind:` header says which. Ingested copies move to `inbox\internal\processed\` and are never rewritten. |
| `inbox\` root | The drop zone for informal documents — anything with no producer contract; the admin pass reports items awaiting curation, and on your word a curating session routes each arrival: the preserve-first default authors an artifact post (raw content preserved in the brain's `artifacts\` seam with a reference note), or an analysis session ships the set — never pooled. |
| `brain\` | The second brain (section 6). |
| `.state\session-lock.json` | The singleton lock, stamped with the host; the one tracked file in `.state\`, so every workstation sees it. |
| `.state\recent-workspaces.json` | The recent-workspaces memory feeding the spawn offer. |

---

## 8. Good to know

- **One agent per window.** Minions always open in their own new window;
  tabs are reserved for your own interactions.
- **The board's Done is yours.** The agent promotes verified work to
  In Review and stops there. Review the board (ideally end of day) and
  assign Done yourself — or direct it explicitly in the moment.
- **Posted reports are immutable.** An ingested session summary is never
  rewritten — only its status changes. Corrections become new records.
- **The attention list fixes itself.** It is regenerated from live state;
  drift is corrected on the next read, not hand-patched. The board is
  different — it is the record itself, edited in place.
- **Approvals stay in their project.** A "don't ask again" grant is saved
  only for the repo where you gave it — ask for the approval sync
  (section 9) when the same prompts keep re-appearing across repos.
- **The framework is skills.** Every behavior described here lives in a
  skill in this repo (`.claude\skills\`, repo-local) or `Tools\user\skills\`
  (canonical, deployed to `~\.agents\skills\`, junctioned into `~\.claude\skills\`) — edited via the
  deploy-and-verify gate, never in the deployed copy.
- **PowerShell 7 is the only shell.** The framework scripts (deploy, verify,
  the brain converter, the workstation pair) run under `pwsh`; Windows
  PowerShell 5.1 is retired, and your one profile is `$PROFILE` (section 10).
- **One workstation at a time.** The session syncs itself: `myagent` pulls
  and claims the lock, `goodbye` pushes and frees it, and a lock held on
  another machine refuses the start (section 10).

---

## 9. Session permissions and the approval sync

Claude Code saves a "don't ask again" approval only for the project where
you gave it (in that repo's `.claude\settings.local.json`), so every other
repo re-asks for the same operations. The fix is the **approval sync** — the
session promotes what sessions actually needed into your user settings so
every repo, and every later session, runs without re-approval.

Ask for it with **"sync my permissions"** (or "push my approvals"). The
session then:

1. **Collects what prompted.** The `permissions.allow` entries your projects'
   local settings accumulated, plus any tool patterns the session was asked
   about — a record of need, not a wish list.
2. **Merges, never weakens.** New rules go into `~\.claude\settings.json`
   (user scope — project and local settings merge over it), in Claude Code's
   rule syntax (`Bash(git status:*)`, `PowerShell(Get-ChildItem:*)`,
   `Read(…)`), using the narrowest prefix that covers the observed use.
   Folders outside the working repo go in `permissions.additionalDirectories`
   — never a credential-bearing path.
3. **Keeps the gates.** Write commands (`New-Item`, `Set-Content`,
   `Out-File`) stay prompted unless you explicitly direct otherwise;
   `ForEach-Object` stays prompted (it executes arbitrary script blocks). No
   existing `ask`/`deny` rule is ever converted to `allow`.
4. **Preserves the file.** Every existing key (theme, update channel,
   hooks) survives the merge.
5. **Validates and reports.** The merged file is re-parsed and asserted,
   then the receipt names what was added. The sync is logged in the activity
   log and the configuration ledger like any other action. New sessions pick
   up the change.

Claude Code's auto mode may refuse an agent's write to the permission
settings as a self-grant; when it does, the session gives you the exact
JSON to add yourself.

---

## 10. Workstations

The agent runs on three Windows 11 workstations under the same Microsoft
account — **one at a time, never simultaneously**. The repo on GitHub is
what carries it between them, and the session does the carrying (cs019):
startup pulls and then pushes a lock stamped with the machine's name
(`sync: claim <host> <utc>`), and `goodbye` commits everything, clears the
lock, and pushes (`sync: depart <host> <utc>`). The lock is the one tracked
file in `.state\`, so a session started on another machine sees it and
refuses, naming the host that holds it. Work left uncommitted or unpushed on
a machine stays there until you are back at it.

**The repo's configuration takes precedence.** Your PowerShell profile,
`~\.claude\CLAUDE.md`, and the framework skills, personas, and rules all have
canonical copies under `Tools\user\`; every workstation is set up from them
and live copies are overwritten without backups. To change your profile,
edit `Tools\user\shell\profile.ps1` (or ask the agent) — an edit made only in
`$PROFILE` is lost at the next setup.

**One shell, one profile.** PowerShell 7 (`pwsh`) is the only shell;
Windows PowerShell 5.1 is retired. The single profile is `$PROFILE`
(`notepad $profile` opens it), and it carries three commands:

| Command | When | What it does |
|---|---|---|
| `pullagent` | Fallback only — the session pulls at startup | Refuses if the session lock is held or the tree has uncommitted changes; fetches, keeps this checkout on `main` (switching back with a warning when it is found on another branch), fast-forward pulls, reports stale CS worktrees, then runs `setup-workstation.ps1` to apply what was pulled. CS branches live in worktrees and travel through the remote. |
| `myagent` | To start the agent | Opens Claude Code in this repo and loads `virtual-agent-bootstrap`, which pulls, claims the lock, and pushes the claim. |
| `pushagent` | Fallback only — `goodbye` pushes; use it when that push failed (`PUSH FAILED`) | Refuses if the session lock is held; asks first if any `claude` process is still running (close minion windows); commits everything as `sync: depart <host> <utc>` and pushes. |

**Moving to another workstation:**

1. On the one you are leaving: close any minion windows, then say `goodbye`.
   The session pushes its work and frees the lock.
2. On the one you are arriving at: run `myagent`. The session pulls first,
   then claims the lock.

**A brand-new workstation** (once):

```powershell
winget install Microsoft.PowerShell Git.Git      # plus Claude Code
git clone https://github.com/mwp3141/mikes-virtual-agent "$HOME\source\repos\mikes-virtual-agent"
pwsh -File "$HOME\source\repos\mikes-virtual-agent\Tools\scripts\setup-workstation.ps1"
```

`setup-workstation.ps1` is idempotent: it checks git and Claude Code,
deploys the profile to `$PROFILE` (removing any 5.1 or all-hosts profile),
sets PowerShell 7 as the Windows Terminal default, deploys `CLAUDE.md`, runs
the framework deploy, and verifies it (`GREEN`). Open Windows Terminal once
before the first run so its settings file exists. `-DryRun` shows what it
would change. `~\.claude\settings.json` stays yours to manage.
