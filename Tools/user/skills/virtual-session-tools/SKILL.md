---
name: virtual-session-tools
description: Use when any virtual session needs a generic cross-cutting ability - capabilities that serve every session variant rather than one variant or the admin workflows, such as opening a new shell tab in the current console window for user-facing actions, opening a spawned agent session in its own new window, opening VS Code on a folder, opening a URL in the Edge browser, or syncing session permission approvals to the centralized user config. Nothing here belongs to a single variant; variant-specific abilities live with their variant, admin workflows with virtual-administrator. Triggers include "open a new tab", "new shell tab", "terminal tab", "new window", "session tools", "open vs code", "vs code", "open edge", "launch edge", "edge browser", "open url", "sync approvals", "sync permissions", "permission sync", "central config".
metadata:
  category: workflow
  triggers: new tab, shell tab, terminal tab, open terminal, new window, open a window, session tools, wt, open vs code, vs code, open edge, launch edge, edge browser, open url, sync approvals, sync permissions, permission sync, central config
---

# Virtual Session Tools

This skill collects generic abilities that are useful in every virtual session, whatever
variant it runs as - the virtual agent, the virtual developer, or the variants that follow.
It is deliberately cross-cutting: nothing here belongs to one variant or to the admin
workflows. If a capability becomes variant-specific, it moves to that variant's skill.

## 1. The window and tab pattern

Agent sessions are processes with their own console window - the launcher pattern in §5 of
`virtual-agent-bootstrap` opens one per session. A spawned agent session (minion) always
gets its own new window — **one agent per window** (user policy, 2026-11-19, superseding
the 2026-11-12 tab rule). The user keeps secondary tabs for their own interactions
(prompts, k9s and similar); tabs are never minion placements.

Shell tabs in the current window are for user actions: when a session needs to
give the user a live shell - a dev server to watch, a CLI to interact with - it opens a tab
in the current console window, not another window.

## 2. Open a new shell tab in the current window

```powershell
wt -w 0 nt -d "<directory>"
```

- `-w 0` targets the current Windows Terminal window; `nt` opens a new tab; `-d` sets the
  tab's starting directory.
- Run it from the session's shell (pwsh - PowerShell 7, required by the framework scripts), quoting the directory. `wt` returns immediately -
  the tab opens with the default profile on the given directory.
- Example - a tab on a project repo:

```powershell
wt -w 0 nt -d "C:\Users\mwp31\source\repos\home-lab-operations"
```

- If `wt` is not found (Windows Terminal missing or not on PATH), fall back to
  `Start-Process pwsh -WorkingDirectory "<directory>"` - a new window instead of a tab -
  and tell the user which form you used.

## 3. Open a spawned agent session in its own window

A spawned agent session (minion) always gets its own new window — one
agent per window (user policy, 2026-11-19; tabs are reserved for the
user's own interactions, on every repo including `mikes-virtual-agent`).
Combine the window mechanics with the launch commandline from the launcher
pattern in §5 of `virtual-agent-bootstrap`:

```powershell
wt -w new nt -d "<directory>" pwsh -NoExit -Command "<launch command>"
```

- `-w new` forces a new Windows Terminal window regardless of any "use existing window"
  setting; `nt -d` starts the window's first tab on the given directory.
- `<launch command>` is the launcher body, e.g.
  `Get-ChildItem env:CLAUDE* | Remove-Item \; claude.exe 'Load the virtual-minion-bootstrap skill and assume the <agent> persona.'`.
- **Clear the inherited `CLAUDE*` variables first** (observed 2026-11-30): the new
  window inherits the calling session's environment, and a `claude.exe` started with
  its `CLAUDE*` variables never writes its session transcript. The clear is the one
  deliberate, escaped `\;` in the line.
- **`wt` treats `;` as a command separator** (observed 2026-11-19): an
  injected prompt containing a semicolon splits the launch into two tabs,
  the second failing with `0x80070002` ("The system cannot find the file
  specified"). Inject prompts without semicolons — use periods — or escape
  as `\;`.
- `-NoExit` keeps the tab open if the launch fails, so the error stays visible.
- If `wt` is not found, fall back to `Start-Process pwsh -WorkingDirectory "<directory>"
  -ArgumentList "-NoExit","-Command","<launch command>"` - Start-Process always opens its
  own window - and tell the user which form you used. Start-Process passes no command
  line through `wt`, so write the clear's separator as a plain `;` there, not `\;`.

## 4. Sync session approvals to the central config

Claude Code persists a "don't ask again" approval only in the project where it was
given (`<repo>\.claude\settings.local.json`), so every other project re-prompts for the
same operations. This action promotes the grants sessions actually needed into the
user-level settings so every project - and every later session - runs without
re-approval.

Target: `~\.claude\settings.json` (user scope; project and local settings merge over
it). Procedure:

1. Collect what prompted: the `permissions.allow` entries in the project
   `.claude\settings.local.json` files the sessions wrote, plus any tool patterns the
   session was prompted for. Include only operations actually performed - this is a
   record of need, not a wish list.
2. Read the target's `permissions` block and merge, never weaken:
   - `allow` entries use Claude Code rule syntax - `Bash(git status:*)`,
     `PowerShell(Get-ChildItem:*)`, `Read(//c/Users/mwp31/source/repos/**)`,
     `Edit(...)`. Prefer the narrowest prefix that covers the observed use.
   - Directories outside the working folder that sessions must reach (the
     framework repo's `inbox\` and `logs\` for collector posts from other
     projects, `~\.agents\`) go in `permissions.additionalDirectories`.
   - Never move an `ask` or `deny` rule to `allow`. Never allow a tree that holds
     credentials (e.g. `~\.claude\.credentials.json`); scope to what is used.
   - Write-command gates stay prompted unless the user explicitly directs otherwise
     (user policy 2026-11-13: New-Item, Set-Content, Out-File stay prompted; read
     verbs may be allowed). ForEach-Object also stays prompted (same policy) - it
     executes arbitrary script blocks.
   - Skip anything already present - dedupe exactly.
3. Preserve every existing key in the file (theme, update channel, hooks, and so on).
4. Validate after writing: parse the JSON and assert the merged rules are present and
   no `ask`/`deny` rule became `allow`. Report the receipt: what was added. Settings
   changes apply to new sessions.
5. Log the sync in `logs\activity-log.md` (per `virtual-administrator` §3).

## 5. Open a folder in VS Code

```powershell
code "<directory>"
```

- `code` is the VS Code CLI, resolved from PATH (observed at
  `C:\Program Files\Microsoft VS Code\bin\code.cmd`). For the agent's current working
  folder, use the fixed form `code .` - the most stable command string and the easiest
  permission pattern to sync. A different folder is the same shape:
  `code "C:\path\to\folder"`.
- `code` hands off to the running (or newly started) VS Code instance and returns
  immediately; the folder opens as a workspace.
- **No fallback.** If `code` is not found (VS Code not installed or not on PATH), report
  it and stop - do not improvise an alternative launch method. Installing VS Code or
  adding its CLI to PATH is the user's action.
- This is a user-facing action: state what was opened and where, then let the user drive
  the editor.

## 6. Open a URL in Edge

```powershell
Start-Process msedge "<url>"
```

- `msedge` resolves without a full path (registered under App Paths - observed working
  2026-11-16). `Start-Process` launches Edge with the URL and returns immediately.
- If Edge is already running, the URL opens as a new tab in the existing window; if not,
  a new window opens. For a dedicated new window regardless:
  `Start-Process msedge -ArgumentList "--new-window","<url>"`.
- **No fallback.** If `msedge` does not resolve (Edge not installed), report it and stop
  - do not improvise an alternative launch method. Installing Edge is the user's action.
- This is a user-facing action: state what was opened, then let the user drive the browser.

## Scope boundaries

| Concern | Owner |
|---|---|
| Generic session abilities - window/tab pattern, shell tabs, spawned-session windows, approval sync, VS Code launch, Edge URL launch | `virtual-session-tools` (this skill) |
| Agent session lifecycle - windows, lock, startup, shutdown | `virtual-agent-bootstrap` |
| Persona-specific abilities (e.g., development disciplines) | the assumed agent's definition (the framework roster) |
| Admin workflows - activity log, inbox, kanban | `virtual-administrator` |
