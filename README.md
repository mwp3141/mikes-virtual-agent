# virtual-agent — the virtual agent framework

## Description

The virtual agent is a dedicated Claude Code session that serves as the
user's primary interaction point for work management: it keeps the local
markdown board (`Docs\board.md`) current, ingests session summaries from an
inbox, maintains an activity log, distills session knowledge into the second
brain (`brain\`, an Obsidian vault), and spawns minion sessions from a
framework-owned agent roster for development work in project repositories.
The framework is authored as skills: the session lifecycle in
`virtual-agent-bootstrap`, admin workflows in `virtual-administrator`, board
mechanics in `board-manager`, knowledge extraction in `second-brain`, minion
binding in `virtual-minion-bootstrap` (personas from the framework roster in
`Tools\user\agents\`), and the unified six-stage SDLC methodology in
`portable-sdlc`. Process documents follow the portable-docs standard
(README, design, ideas, and change specs).

The framework was migrated on 2026-11-27 from its original AshleyCode
(opencode) and Jira environment to this isolated one: Claude Code replaces
opencode, and the local board replaces the Jira EA Kanban. The change
history before the migration lives in `Docs\history\`.

## Prerequisites

- Claude Code (`claude` on PATH)
- PowerShell 7 (`pwsh`) — the framework scripts use .NET Core APIs and do
  not run under Windows PowerShell 5.1
- Windows Terminal (`wt`) for the window/tab placement pattern
- Git
- The user-level deployments: framework skills in `~\.agents\skills\` (junctioned into `~\.claude\skills\`), the
  agent roster in `~\.agents\agents\`, the rules in `~\.agents\rules\`
  imported by `~\.claude\CLAUDE.md`, and the permission grants in
  `~\.claude\settings.json` that let sessions in other projects write to this
  repo's inbox and read its logs (`virtual-session-collector` §4)

## Installation / Deployment

The session runs only in this repository. Launch it with the standard
pattern (a function in the user's PowerShell profile):

```powershell
function run-virtual-agent {
    cd "$HOME\source\repos\mikes-virtual-agent"
    claude.exe "Load the virtual-agent-bootstrap skill"
}
Set-Alias -Name myagent -Value run-virtual-agent
```

The same profile (canonical `Tools\user\shell\profile.ps1`) carries
`pullagent` and `pushagent`, which wrap `sync-workstation.ps1 -Direction
In` and `-Direction Out`.

Repo-local skills (`virtual-agent-bootstrap`, `virtual-administrator`,
`board-manager`, `second-brain`) live in `.claude\skills\` and load in
sessions started in this repository. Skills with user-level deployments
(`portable-docs`, `portable-sdlc`, `repo-analysis`,
`virtual-minion-bootstrap`, `virtual-session-collector`,
`virtual-session-tools`, and the SDLC execution stack) have canonical copies
in `Tools\user\skills\`. Edit the canonical copy, then deploy and verify:

```powershell
pwsh Tools\scripts\deploy-user.ps1
pwsh Tools\scripts\verify-skills.ps1
```

`deploy-user.ps1` byte-copies `Tools\user\` to its homes (skills, agents,
rules); `verify-skills.ps1` checks content-normalized canonical↔home hashes,
reference integrity, and the agent registry (cs004 D12/D4, cs008; expected
result `GREEN`). Record each deployment in `Docs\profile-change-log.md`.

## Usage

- **Start:** the first prompt loads `virtual-agent-bootstrap`, which claims
  the session lock, states the role, and runs the startup admin pass —
  ingest any new inbox items and bring the board current.
- **Work:** the user's request is the task; admin maintenance runs alongside
  under `virtual-administrator`.
- **Development work:** the session spawns a minion bound to the project
  repository under development — always in its own terminal window
  (one agent per window) — assuming the selected agent's persona
  (`generic-developer` seeds the roster) with the selection injected in the
  launch prompt; work routes per the six-stage SDLC methodology, and the
  minion delivers outcomes back through `virtual-session-collector`.
- **Shutdown:** pending writes are confirmed, the session submits its own
  session report to `inbox\internal\` (ingested by the next session), the
  lock is cleared, and what remains is reported.
- **Changing workstations:** the agent runs on one workstation at a time and
  moves between them through the remote, and the session syncs itself
  (cs019): startup pulls (then runs `setup-workstation.ps1` to apply what was
  pulled) and pushes a host-stamped lock claim; `goodbye` commits everything,
  clears the lock, and pushes. A lock held on another machine refuses the
  start. `pullagent` and `pushagent` remain as manual fallbacks.
- **New workstation:** install PowerShell 7, git, and Claude Code
  (`winget install Microsoft.PowerShell Git.Git`), clone the repo to
  `$HOME\source\repos\mikes-virtual-agent`, then run
  `pwsh -File Tools\scripts\setup-workstation.ps1`. It deploys the single
  PowerShell 7 profile (`Tools\user\shell\profile.ps1` to `$PROFILE`), retires Windows
  PowerShell 5.1 profiles, sets PowerShell 7 as the Windows Terminal default,
  deploys `~\.claude\CLAUDE.md` (`Tools\user\claude\CLAUDE.md`) and the
  framework, and verifies it. Idempotent: re-run it on any workstation after
  changing a canonical file under `Tools\user\`. Every workstation is
  Windows 11 under the same Microsoft account, and the repo's configuration
  takes precedence: live files are overwritten without backups, so edit the
  canonicals, never the deployed copies.

## Configuration

- `.state\session-lock.json` — single-instance lock (24-hour staleness
  default)
- `.state\recent-workspaces.json` — the spawn menu's workspace memory
- `.claude\skills\` — the repo-local skills
- The board format, task keys (`T-###`), and lifecycle policy live in the
  `board-manager` skill

## Documentation

- [virtual-agent-guide.md](Docs/virtual-agent-guide.md) — the user's guide:
  the detailed, help-style companion to this README, organized around
  experience — the virtual agent, minions, the SDLC and docs, shortcuts and
  keywords, the second brain, and where everything lives
- [virtual-agent-design.md](Docs/virtual-agent-design.md) — how the
  framework works: the skills, the six-stage methodology they execute, the
  deployment model, and the decision record
- [virtual-agent-ideas.md](Docs/virtual-agent-ideas.md) — the owner's
  backlog of improvements to this agent, with the bucket mechanism (I-009)
- [history/README.md](Docs/history/README.md) — the closed-change archive:
  every change spec, plan, and retired document (cs001–cs016 and the
  AshleyCode-era documents), indexed
- [board.md](Docs/board.md) — the board: the user's tasks and their status
- [attention-list.md](Docs/attention-list.md) — what needs the user's
  review, decision, or action (derived from the board and session outcomes)
- [profile-change-log.md](Docs/profile-change-log.md) — the ledger of
  user-level configuration changes outside this repository
- [activity-log.md](logs/activity-log.md) — append-only activity log,
  rotated monthly to `logs\archive\`
- `inbox\README.md` — the inbox contract; session summaries under
  `inbox\internal\`, ingested items archived to `inbox\internal\processed\`
- Change specs live in `Docs\` as `cs###-<branch>.md` while open and move to
  `Docs\history\` at close (cs016 D5); the close records a traceability
  line in the activity log

Product documents — this README, the guide, the design doc, the ideas doc,
and change specs — describe the framework. The board is the operational
source of truth for the user's work; the attention list is derived from it.
The activity log, inbox, and session lock are transport, audit, and runtime
records; they share the repository without being part of the product doc
set.

---

Copyright © 2026 Ashley Furniture Industries, Inc. All rights reserved. This
software is proprietary and confidential. Unauthorized copying, distribution,
or use of this software, via any medium, is strictly prohibited.
