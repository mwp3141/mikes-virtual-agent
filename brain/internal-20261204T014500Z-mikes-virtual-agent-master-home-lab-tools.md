---
tags:
  - session-record
project: mikes-virtual-agent
session: b09320bd-667b-4ba3-afec-5ddbf1ef971b
captured: 2026-12-04T01:45:00.000Z
agent: claude-code
board-keys:
  - T-004
source: inbox/internal/processed/internal-20261204T014500Z-mikes-virtual-agent-master-home-lab-tools.md
workspace: "[[mikes-virtual-agent]]"
---


# Master session: home-lab-tools registered, kit sync applied, repo note linked

Session label: virtual-agent-master-2026-12-04-1 (host MIKES-WIN11).

## Request

The user loaded `virtual-agent-bootstrap`. They asked whether home-lab-tools has a
remote and whether mwp3141 owns it, which led to registering it. They then asked the
master to "just fix it ad hoc", then to fix "no repo connected to home lab tools",
and closed with `goodbye`.

## Work performed

- **Startup:** the `In -Session` pull was GREEN and already up to date, with
  `Stale worktrees: none`. No lock was on disk, so the session claimed it and pushed
  `f0065ba`.
- **Startup pass:** ingested extraction -31 and the previous master's close-out
  (internal-20261204T013054Z). Commit `49fbdd0`. The drift check found no
  differences, and the launch check found both records matched. Pass tail: launched
  print-mode extraction minion -12-04-5
  (`launch: minion-generic-developer-2026-12-04-5 066b2664-ef21-4445-8453-5a6266f415fa
  2026-12-04T01:33:40Z`). Its close-out (-32) was ingested later in the session.
- **home-lab-tools registered** as an owned repo on the user's word ("well that's
  me"). It is the `labtools` prefix at https://github.com/mwp3141/home-lab-tools.
  - Cloned to `C:\Users\mwp31\source\repos\home-lab-tools`.
  - Registry row added (commit `20705cb`). The drift check covers it and shows no
    differences.
- **Kit sync, done ad hoc** (the user: "just fix it ad hoc", taken to mean the
  repo's only bucket line, "Sync kit from master"):
  - `kit\agents`, `kit\skills` and `kit\rules` now mirror `Tools\user` (82 files).
  - Added the re-runnable `kit\sync-from-master.ps1` (robocopy /MIR) and updated
    `kit\README.md`.
  - Bucket line cleared. home-lab-tools commit `cda6c82`, pushed.
- **Brain repo link:** the home-lab-tools workspace note was captured as a plain
  folder before the repo existed. After the clone, a live conversion run relinked it
  as a repo and created `brain\repo-home-lab-tools.md`. Vault commit `1e155e8`, and
  ingest of -32 in `80ad59c`.

## Decisions

- home-lab-tools is an owned repo (the user's word).
- The kit is a mirror of the master copy. Edits go to mikes-virtual-agent
  `Tools\user`, then the script is re-run. Nothing syncs automatically.

## Board items

None touched. T-004 (Back up OPNsense) is unchanged, Up Next.

## Tracked work

None. home-lab-tools has no open numbered ideas or CSs, and its bucket is empty.

## Follow-ups

- "No repo connected" was read as the brain's workspace note. If the user meant
  another surface (GitHub Desktop, VS Code, the Claude Code project list), it is
  still open.
- The `gh` CLI is not installed on MIKES-WIN11.
- Still not ordered by the user: the four decided skill changes and the
  closing-friction fix.
