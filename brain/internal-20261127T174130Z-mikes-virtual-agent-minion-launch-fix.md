---
tags:
  - session-record
project: mikes-virtual-agent
session: virtual-agent-master-2026-11-27-4
captured: 2026-11-27T17:41:30.000Z
agent: claude-code
source: inbox/internal/processed/internal-20261127T174130Z-mikes-virtual-agent-minion-launch-fix.md
workspace: "[[mikes-virtual-agent]]"
---


# Lock takeover, log truncation, and the minion-launch fix

## Request

The user loaded `virtual-agent-bootstrap`. During the session they asked to truncate the pre-migration activity log, raised the dual-runtime goal (switching between Claude Code and opencode), asked to fix minion launching and to make the extraction run a minion again, spawned an analyst on `home-lab-operations`, and closed with `goodbye`.

## Work performed

- Startup at 14:22:50Z. A live lock was held by session `28b8b5dd`, started 14:04:31Z. That session ended without `goodbye`, so it posted no report and never cleared its lock. On the user's confirmation that it was gone, this session took over the lock. That session's work is already recorded in the activity log, so nothing was lost. Its report label (`-3`) is unused, and this session is `-4`.
- Admin pass: committed the vault D14 as `6731899` (the abandoned session's extraction writes). Zero ingestions, the board was empty, there were no informal items, the open bucket was empty, and the brain backlog was zero.
- Truncated the activity log on the user's word. All entries dated 2026-11-19 through 2026-11-26 were removed and can be recovered from git at `6731899`. This cleared the acceptance-cycle attention item.
- Minion-launch fix, on the user's direction:
  - The extraction run is once again a `generic-developer` minion in its own window. This is in bootstrap §3 step 4, a new fixed extraction launch line in §5, and second-brain §5. The background-Agent form introduced at the migration had bypassed minion placement.
  - Every launch line now calls `claude.exe` directly, because pwsh 7 has no profile. The user's `run-virtual-agent` (alias `myagent`) lives in the Windows PowerShell 5.1 profile.
  - The master launcher is now documented as the real `run-virtual-agent` function, in the bootstrap, the README and the design doc.
  - Updated I-019's migration note and its open question 3.
  - Redeployed `virtual-session-tools`; `verify-skills` was GREEN. Added a ledger row.
- Spawned `generic-analyst` on `home-lab-operations` (branch `next-gen`) at 17:36Z with label `minion-generic-analyst-2026-11-27`. This was the first live use of the corrected launch line. Also created the recent-workspaces memory.

## Decisions

- The extraction run is always a minion in its own window, never an in-session background Agent (user correction).
- Launch lines call `claude.exe` explicitly.

## Board items

None. The board is empty.

## Follow-ups

- The analyst has already posted two items, which the next startup pass ingests along with this report: `analysis-20261127T173937Z-home-lab-operations-standard-baseline.md` and `internal-20261127T173937Z-home-lab-operations-minion-generic-analyst.md`.
- Dual-runtime user folders (Claude Code and opencode in this environment): the proposed numbered idea is not yet captured, pending the user's word. It covers:
  - deploying to a shared `~\.agents\`, so skills go there too
  - instructions and permissions for each runtime
  - a runtime-neutral launcher script that both profiles and the minion launch lines call
  - pwsh 7 having no profile
- The extraction-minion launch line has not been exercised live. The analyst spawn validated the general form.
- This session's skill and doc edits are uncommitted on `migrate-isolated-env`.

## Open questions

- Merge and push `migrate-isolated-env`: now five commits plus the uncommitted edits.
- basic-* vs portable-* skill pairs.
- Confirm or redirect the I-011 drop and the I-019 annotation.
- The `~\.claude\settings.json` `additionalDirectories` grant, which is the user's to apply.
