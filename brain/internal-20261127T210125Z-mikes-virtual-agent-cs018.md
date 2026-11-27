---
tags:
  - session-record
project: mikes-virtual-agent
session: minion-generic-developer-2026-11-27-5
captured: 2026-11-27T21:01:25.453Z
agent: claude-code
source: inbox/internal/processed/internal-20261127T210125Z-mikes-virtual-agent-cs018.md
workspace: "[[mikes-virtual-agent]]"
---


# cs018 close-out — I-024 framework layout cleanup

## Request

Take I-024 per the standing routing (`virtual-agent-bootstrap` §5):

- create the CS from the idea record
- grill it to Final with the user
- plan and implement it

Stay on `migrate-isolated-env` and commit only this work's files.

## Work performed

- **Launch:** repo root `mikes-virtual-agent`, branch `migrate-isolated-env`. The worktree held the master's uncommitted ideas-doc edit (the I-024 minting), the activity-log edit, and an untracked root `.obsidian\`.
- **CS and plan:** created `Docs\cs018-migrate-isolated-env.md` and grilled it with the user (rulings under Decisions). Final was accepted, and the plan is `Docs\cs018-migrate-isolated-env-plan.md`.
- **Implemented, commit `3268730`:**
  - `deploy-user.ps1` deploys skills to `~\.agents\skills\<skill>\`, then makes each `~\.claude\skills\<skill>` a directory junction to it. Legacy copies are replaced; existing junctions are deleted as links only.
  - `verify-skills.ps1` uses the new home, adds a junction check (1b), and builds the known-skill set from both roots.
  - `generic-developer.md`: the Standards consultation section is removed.
  - `.gitignore`: `/.obsidian/` added.
  - Deployment-path lines updated in `README.md`, `Tools\README.md`, the guide, `portable-sdlc`, `virtual-minion-bootstrap`, `virtual-session-collector`, and `virtual-administrator` (repo-local).
  - Design doc: new D28, plus annotations on D13 and D27 and updated scope/structure lines.
  - Two ledger rows in `Docs\profile-change-log.md`; the `~\.agents\` section header now includes `skills\`.
  - I-024 set to Implementing.
- **Deployed and verified:**
  - 26 canonicals now sit in `~\.agents\skills\`, and all 26 `~\.claude\skills\` entries are junctions. `grill-me` and `synced` are untouched.
  - `verify-skills.ps1` is GREEN.
  - Negative test: deleting one junction gave 1 finding (exit 1); a redeploy restored GREEN, which also showed a second run is idempotent.
  - A backup of the old `~\.claude\skills\` is at `C:\Users\mwp31\AppData\Local\Temp\claude\4bf153bfc6749f71\4e3b5739-a1c9-4ce8-95b2-f04f6a55d9c2\scratchpad\claude-skills-backup` (temporary; it can be cleared).

## Decisions

User rulings, 2026-11-27:

- **Skills:** the requirement is to get the deployed skills out of `~\.claude\skills` and into `~\.agents`, next to the agents and rules. Per-skill junctions keep Claude Code discovery. Repo-local `.claude\skills\` stays put, and the dual-runtime idea stays separate.
- **ashley-standards:** "will never be reachable again" — removed with no replacement.
- **`brain\.obsidian\` untrack:** **dropped**. The user's words: "you came up with that idea, not me. if you don't know what it means, drop it." It also conflicted with the `second-brain` `.obsidian\` contract.
- **Root `.obsidian\`:** ignored in the root `.gitignore`.

## Board items

None. No task was named.

## Follow-ups

- **Acceptance hold:** cs018 is at Implementing. The user confirms that the next new Claude Code session lists the framework skills, which shows Claude Code follows the junctions.
- **Stage-6 close after acceptance:**
  - Move the CS and plan to `Docs\history\` and update the index.
  - Mark I-024 Done.
  - Record the traceability line in the activity log (the master owns this).
- `logs\activity-log.md` was left uncommitted. It is the master's edit.

## Open questions

- The `second-brain` contract says `brain\.gitignore` enforces the `.obsidian\` ignore list, but that file does not exist. This was not acted on (the item was dropped) and is noted for the master only.
