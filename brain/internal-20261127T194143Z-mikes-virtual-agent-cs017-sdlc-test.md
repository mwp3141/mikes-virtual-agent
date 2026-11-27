---
tags:
  - session-record
project: mikes-virtual-agent
session: minion-generic-developer-2026-11-27-3
captured: 2026-11-27T19:41:43.532Z
agent: claude-code
source: inbox/internal/processed/internal-20261127T194143Z-mikes-virtual-agent-cs017-sdlc-test.md
workspace: "[[mikes-virtual-agent]]"
---


# cs017 addendum — the first portable-sdlc test run, findings

Second post from this session. It adds to
`internal-20261127T192939Z-mikes-virtual-agent-cs017.md` (the cs017
close-out, commit `4493df4`). The user said cs017 was **the first test of
portable-sdlc** and asked for the closing ceremonies. Since then, this
session only opened a PowerShell tab for the user (virtual-session-tools
section 2).

## How the six stages ran

| Stage | Result |
|---|---|
| 1 Capture | I-023 already existed (minted by the master). The standing routing handed it to this minion at CS creation, as designed. |
| 2 Design | CS created as Draft, with my proposals marked Open. Grilled in two rounds of the question tool (4 + 4 questions, including one follow-on and one clarification). The user overrode two recommendations (Q1 refusal kept, Q4 report only). Acceptance was settled as the last checkpoint. Reached Final in about 10 minutes of user time. |
| Gate | The acceptance-to-proceed gate worked. One question, and the dated line was recorded in the status callout. |
| 3 Plan | A lean plan doc was written inline. **Deviation:** the `writing-plans` skill was not loaded. The edits were small and fully known, but the stage's owning skill was skipped. |
| 4 Execute | Inline, in the `executing-plans` shape. **The in-flight rule earned its keep:** the validation dry run found a design flaw (the D1 close-out match by text search). The CS design was corrected first, then the skill. |
| 5 Finish | `finishing-a-development-branch` was not invoked. The pinned branch and the launch's commit instruction already decided the outcome. Q6 meant no acceptance hold. |
| 6 Close | The minion ran the close itself: docs folded, idea marked Done, CS and plan archived. As the procedure expects, the traceability line was **handed to the master** in the close-out, because minions do not write the log. |

## Friction worth an idea (offered, not written)

1. **Branch-pinned CS naming.** The CS filename takes the branch name.
   Pinning to `migrate-isolated-env` gave `cs017-migrate-isolated-env.md`,
   which doesn't say what the change is. A second CS on the same branch
   would get the same suffix. The methodology assumes one branch per CS.
2. **Shared dirty worktree.** Four of the files I edited already held
   other sessions' uncommitted changes, so "commit only your files" took
   hunk-level staging built from HEAD. That worked but is fragile: an
   adjacent context line made `git apply --cached` fail twice. Possible
   fixes: commit or stash the master's work before launching, or run
   minions in a worktree.
3. **`materialize-history.ps1 -IndexOnly` is broken after the migration.**
   It rewrote every Departed date. Bypassed by hand-adding the index rows.
   Stage 6 depends on this script.
4. **Skill drift.** `virtual-administrator` section 6 still says "delete
   the CS and plan". portable-sdlc says to move them to `Docs\history\`.
5. **Standards consultation was skipped silently.** The persona requires
   `ashley-standards` before and after the task, with a warning if it is
   unreachable. This session neither consulted it nor warned. The server
   doesn't exist here, and its retirement is already in the open bucket.
6. **Skipped owning skills** (`writing-plans`, `finishing-a-development-branch`,
   `verification-before-completion` were not loaded). Verification was
   still done with evidence. Is "route to the owning skill" required even
   for receipt-sized work? This is an open question for the user.

## Remaining open

- Master: write the cs017 traceability line and ingest both posts. These
  issues are surfaced in the first close-out: the broken ledger row
  (`~.claudeskillsirtual-session-tools`), the index script, and the
  section 6 drift.
- Other sessions' edits are still uncommitted in the working tree (not
  this session's).
- Nothing on the board. No task was named.
