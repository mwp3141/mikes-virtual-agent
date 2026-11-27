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
- Run it from the session's shell (pwsh), quoting the directory. `wt` returns immediately -
  the tab opens with the default profile on the given directory.
- Example - a tab on a project repo:

```powershell
wt -w 0 nt -d "C:\Users\mpennell\source\repos\gtm-customs-efiling"
```

- If `wt` is not found (Windows Terminal missing or not on PATH), fall back to
  `Start-Process pwsh -WorkingDirectory "<directory>"` - a new window instead of a tab -
  and tell the user which form you used.

## 3. Open a spawned agent session in its own window

A spawned agent session (minion) always gets its own new window — one
agent per window (user policy, 2026-11-19; tabs are reserved for the
user's own interactions, on every repo including `mpennell-virtual-agent`).
Combine the window mechanics with the launch commandline from the launcher
pattern in §5 of `virtual-agent-bootstrap`:

```powershell
wt -w new nt -d "<directory>" pwsh -NoExit -Command "<launch command>"
```

- `-w new` forces a new Windows Terminal window regardless of any "use existing window"
  setting; `nt -d` starts the window's first tab on the given directory.
- `<launch command>` is the launcher body, e.g.
  `ashleycode auth exec -- opencode --prompt 'Load the virtual-minion-bootstrap skill and assume the <agent> persona.'`.
- **`wt` treats `;` as a command separator** (observed 2026-11-19): an
  injected prompt containing a semicolon splits the launch into two tabs,
  the second failing with `0x80070002` ("The system cannot find the file
  specified"). Inject prompts without semicolons — use periods — or escape
  as `\;`.
- `-NoExit` keeps the tab open if the launch fails, so the error stays visible.
- If `wt` is not found, fall back to `Start-Process pwsh -WorkingDirectory "<directory>"
  -ArgumentList "-NoExit","-Command","<launch command>"` - Start-Process always opens its
  own window - and tell the user which form you used.

## 4. Sync session approvals to the central config

Session approvals are not persisted between sessions: an "allow once" grant dies with
the session, an "always allow" grant lives only in the running session's memory
(observed 1.18.23, 2026-11-13 - the generalized rules materialize mid-session but are
absent from every config file), and opencode's `permission` table in
`~\.local\share\opencode\opencode.db` exists but is unused in current builds (zero
rows). Every session therefore re-prompts for the same operations. This action promotes
the grants a session needed into the central user config so later sessions - and
restarts - run without re-approval.

Target: `~\.config\opencode\opencode.jsonc` (the global config; project configs
deep-merge over it, so a rule there covers every project). Procedure:

1. Collect what prompted: the bash command patterns the session ran that were not
   already allowed, and the outside-workspace paths it read. Include only operations
   the session actually performed - this is a record of need, not a wish list.
   **Capture per segment**: opencode evaluates bash permissions per pipeline and
   compound-command segment, not per command (observed in opencode.log,
   2026-11-13 - one `evaluated permission=bash` line per segment; a granted
   `Get-ChildItem` still prompts when the command pipes to an ungranted
   `Select-Object`). Capture the PowerShell plumbing segments the session actually
   used - Select-Object, Where-Object, Sort-Object, Out-Null, Get-Content,
   ConvertTo-Json, ConvertFrom-Json, Measure-Object - not only the leading cmdlet.
2. Read the central config's `permission` block and merge, never weaken:
   - bash `allow` entries go **after the `"*": "ask"` catch-all but before the first
     redirect ask rule** (e.g. `*>/etc*`) in the bash object - the last matching rule
     wins, so ordering decides; appending at the end would silently override the
     redirect and destructive-command ask rules.
   - `external_directory` entries are appended as path globs in the existing
     `C:\\...\\**` style. The standard set: the session's project inbox and logs,
     `~\.config\opencode\**`, `~\.agents\**`, `AppData\Local\Temp\opencode\**`, and
     the `~\.local\share\opencode\` subtrees actually used (`tool-output\**`,
     `log\**`).
   - Never convert an existing `ask`/`deny` rule to `allow`. Never allow a tree that
     holds credentials (e.g. all of `~\.local\share\opencode\` - `auth.json` lives
     there); scope to the subdirectory actually used.
   - Write-command gates stay `ask` unless the user explicitly directs otherwise
     (user policy 2026-11-13: New-Item, Set-Content, Out-File, and jira
     create/move/comment stay prompted; read verbs may be allowed). ForEach-Object
     also stays `ask` (same policy) - it executes arbitrary script blocks; sessions
     avoid it with `Get-ChildItem -Name` and plain output instead.
   - Skip anything already present - dedupe exactly.
3. Preserve `$schema`, every existing rule, and any comments (the file is JSONC).
4. Validate after writing: parse the file and assert the merged rules are present,
   the catch-all is still the first bash key and still `ask`, the redirect asks still
   follow the allows, and no excluded rule became `allow`. Then report the receipt:
   what was added and where it was inserted. Config is read once at startup - tell
   the user to quit and restart opencode for it to apply.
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
