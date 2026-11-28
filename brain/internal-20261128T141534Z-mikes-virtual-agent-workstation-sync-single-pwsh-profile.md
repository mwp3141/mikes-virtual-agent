---
tags:
  - session-record
project: mikes-virtual-agent
session: virtual-agent-master-2026-11-28
captured: 2026-11-28T14:15:34.000Z
agent: claude-code
board-keys:
  - T-001
source: inbox/internal/processed/internal-20261128T141534Z-mikes-virtual-agent-workstation-sync-single-pwsh-profile.md
workspace: "[[mikes-virtual-agent]]"
---


# Multi-workstation sync, migration branch retired, single PowerShell 7 profile

## Request

The user loaded `virtual-agent-bootstrap`. During the session they:

- asked, in-line with no idea captured, for a way to run the agent from three workstations one at a time, syncing through the remote
- asked about the inconsistent state, then had the migration branch cleaned up ("the migration is done")
- had the shell standardized on one PowerShell version with exactly one profile
- asked for setup to be repeatable on the other two workstations
- asked for an ad-hoc update to the user guide
- opened PowerShell tabs, then closed with `goodbye`

## Work performed

- **Startup** at 13:17:58Z (session `83c01091`). No lock was on disk, so the claim was clean. The `virtual-agent` persona was taken on and the vault was clean.
- **Startup pass:**
  - Ingested the prior master close-out (`-7`) and the home-lab-operations minion -7 report. That minion's strategy was never approved and it changed no files.
  - Fired extraction minion `minion-generic-developer-2026-11-28` (backlog of 2). Its close-out (3 records, backlog zero) was ingested in-session and the vault committed as `3aa8f1c`.
- **Migration branch retired:** there is no open CS (cs017 and cs018 are both in `Docs\history\`). `migrate-isolated-env` was identical to `main` at `306c27b` and never pushed. The worktree was switched to `main` and the local branch deleted.
- **Workstation sync:** `Tools\scripts\sync-workstation.ps1`:
  - `-Direction In` refuses on a held lock or a dirty tree, fetches, follows the most recently pushed branch, fast-forward pulls, then runs `setup-workstation.ps1 -FromSync`.
  - `-Direction Out` refuses on a held lock, asks first when `claude` processes are running, commits everything as `sync: depart <host> <utc>`, and pushes.
  - The first draft went into the user's `profile.txt`. The user found it too elaborate, so it moved into the script and `profile.txt` was reverted.
- **Workstation setup:** `Tools\scripts\setup-workstation.ps1` (idempotent, `-DryRun`) does the following:
  - checks prerequisites (git, claude.exe)
  - deploys the profile from the new canonical `Tools\user\shell\profile.ps1` to `$PROFILE`, and removes any all-hosts `profile.ps1` and any Windows PowerShell 5.1 profiles, `.bak` files included
  - sets the Windows Terminal default to PowerShell 7
  - deploys `~\.claude\CLAUDE.md` from the new canonical `Tools\user\claude\CLAUDE.md`
  - runs `deploy-user.ps1` and `verify-skills.ps1`

  Live on MERCURY it exits 0 with verify GREEN.
- **Single PowerShell 7 profile:** the only profile file is `~\OneDrive\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`. The user then edited it, adding `pullagent`/`pushagent` (wrapping the sync script) and renaming `myagent` to `runagent`. Those edits were promoted to the canonical so setup no longer reverts them.
- **Docs updated:**
  - README: Usage bullets for changing workstations and for a new workstation, and the launcher alias.
  - Design doc: the scripts line and the launcher alias.
  - `virtual-agent-bootstrap` §5: the profile note and the `runagent` alias.
  - User guide: a new §10 Workstations, plus updates to §7 and §8.
  - `Docs\profile-change-log.md`: a new Shell section with 5 rows, and a row for the canonical `CLAUDE.md` and the redeploy.
- **Memory:** `environment-migration` was updated (migration complete, work on `main`). A new `workstations` memory records three Windows 11 machines, the same Microsoft account, and that repo configuration takes precedence.

## Decisions

- Workstations run one at a time and the remote carries the state. `.state\` stays gitignored, so the lock is per machine (user: "not simultaneously").
- The migration is done. New work goes on `main`, and the migration branch is retired (user).
- PowerShell 7 is the only shell. Windows PowerShell 5.1 is retired, with exactly one profile at `$PROFILE` (user: "having 2 profiles sounds like an antipattern"). `$PROFILE` won over the all-hosts profile because `notepad $profile` must open it.
- Repo configuration takes precedence on every workstation. Live files are overwritten from the canonicals under `Tools\user\` with no backups (user, 2026-11-28).
- Linux is out of scope (user).

## Board items

None. T-001 is unchanged in Up Next.

## Follow-ups

- **Uncommitted on `main`:** all of this session's work. The user's `pushagent` after this shutdown is the first live test of the Out path, and the In path's first live test is the next workstation's `pullagent`.
- **The other two workstations:** each needs PowerShell 7, git and Claude Code installed, the repo cloned, and `setup-workstation.ps1` run once.
- The extraction minion's window may still be open. `pushagent` asks before it continues while any `claude` process runs.
- The PowerShell VS Code extension's terminal (a separate host) does not load `$PROFILE`. The plain VS Code terminal does.

## Open questions

- The home-lab-operations portable migration strategy still needs approval, plus its two questions: add a Buckets section, and push the `cs001-precursor` tag.
- These carry over:
  - closing cs017 without a user acceptance hold
  - T-001: CS or immediate fix
  - the five portable-sdlc findings
  - confirming I-011 and I-019
  - the dual-runtime idea
  - the `additionalDirectories` grant, still absent
