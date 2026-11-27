---
tags:
  - session-record
project: mpennell-virtual-agent
session: opencode session (id not recorded)
captured: 2026-11-16T14:53:03.669Z
agent: opencode
board-keys:
  - EAT-1262
  - EAT-1463
  - EAT-1653
  - EAT-1681
  - EAT-1780
  - EAT-1997
  - EAT-2002
  - EAT-5
source: inbox/internal/processed/internal-20261116T145303Z-mpennell-virtual-agent-restart-shutdown.md
workspace: "[[mpennell-virtual-agent]]"
---


# Session summary — mpennell-virtual-agent (virtual agent, restart shutdown)

## Request

1. Start the virtual agent session (bootstrap; startup admin pass).
2. Confirm the 2026-11-15 session's disposition after its unclean late-night ending.
3. Add a `goodbye` close-out keyword to the bootstrap skills; then relax it to any
   appearance in the message and make it case-insensitive.
4. Comment on EAT-2002 (Teams chat / RITM0185466) and handle the task's disposition.
5. Adopt an In-Review handoff policy: the agent never assigns Done; the user does, in
   their own board review (ideally end of day).
6. Analyze three approaches to recurring mechanical tasks (improvise / codify in skill /
   standalone script) → adopt a snippets-vs-scripts authoring policy in writing-skills.
7. Create a preserved ledger of opencode profile changes; fix the dangling AGENTS.md
   rule references left by the 2026-11-13 pruning.
8. Rename `Tools\skills` → `Tools\user-skills`; create `Tools\patched-skills`; enhance
   writing-skills through the new patch workflow.
9. Add "open a folder in VS Code" to virtual-session-tools.
10. Commit everything, then shut down so the session can restart (permission sync from
    the developer session and today's skill updates both apply at next start).

## Work performed

- **Startup admin pass**: lock claimed 2026-11-16T12:07:39Z (replaced the
  user-confirmed prior lock of 2026-11-15T13:13:58Z); no new inbox items; live board
  (8 open) matched the summary; derived timestamps refreshed.
- **goodbye keyword** (user policy 2026-11-16): added to `virtual-agent-bootstrap` §4
  and `virtual-developer-bootstrap` §1; relaxed per user direction to any appearance in
  the message (false-positive guard removed); made explicitly case-insensitive per the
  user's example farewell. Developer skill redeployed hash-verified at each step.
- **EAT-2002**: user-directed comment posted (Teams contact to verify the db name;
  RITM0185466-related work completed per the Teams chat); disposition resolved with the
  user (stays In Progress pending the user's deployment testing); the virtual developer
  session was launched on `gtm-customs-efiling-monitor-agent` (own window, placement
  policy 2026-11-12); its hand-off was ingested (deploy validation passed - RITM0185466
  grants confirmed, no corrective action; cs001 closed at stage 6, CS archived, commit
  `8aff9e6` merged via PR #20, main at v0.1.22); ingestion-association comment posted
  and EAT-2002 moved to Done per user direction (In Progress → In Review → review to
  done; direct Done refused); verified by read-back - 7 open issues remain.
- **In-Review policy** (user policy 2026-11-16): `jira-kanban-manager` §4 rewritten -
  canonical flow To Do → In Progress → In Review → Done; verified outcomes promote to
  In Review, never Done; parents included; verified-outcome items in In Review are
  expected state; refreshes surface them; only an explicit in-the-moment user direction
  overrides.
- **Snippets-vs-scripts analysis and policy**: compared improvise / skill-codified /
  script on permission-safety and token cost; threshold codified in writing-skills as
  the "Executable content: snippets vs scripts" section (inline = single segment +
  fixed shape + no quoting gymnastics; offload on fallback/branching, hand-transcribed
  nested quoting, shape-varying invocations, or a prior retry; offloaded-script rules:
  `scripts\` folder, 2-3 line parameter contract, no Invoke-Expression, script rides
  the redeploy hash check), plus a decision-tree route, a Common Mistakes row, and a
  Pre-Deploy Checklist item.
- **Profile-changes ledger**: created
  `Docs\virtual-agent-opencode-profile-changes.md` (append-only delta ledger for the
  CI-generated profile at `~\.config\opencode\`, backfilled from the activity log:
  skills deletions, jira-updates frontmatter change, rules deletions, three
  opencode.jsonc permission syncs); `virtual-administrator` §4 added making the ledger
  a standing duty at the moment of change; fixed the dangling `AGENTS.md` §2 rows for
  the deleted rules files (grep-verified zero remaining references); ledger row added
  with the rebuild caveat.
- **Tools restructure**: renamed `Tools\skills` → `Tools\user-skills`; updated all live
  references (Tools README, three skills' maintenance sections, inbox README ×2,
  README-2 ×2); all four skills redeployed hash-verified; residual case-insensitive
  sweep confirmed only historical records still carry the old path.
- **Patched-skills staging**: created `Tools\patched-skills` (parallel to user-skills)
  preserving modified profile skills for restoration; copied `jira-updates` (the
  2026-11-13 mcp-reference removal) and `writing-skills`; README carries the patch
  workflow, restore procedure, provenance, and the deleted-skills list
  (skill-creator, conversation-memory, memory-systems - no local copies exist).
- **writing-skills patch** (first through the new workflow): snippets-vs-scripts policy
  edited in the staged copy, deployed to the profile (SHA256
  E8CF81EF0D0EF019B59692783F4AD6FCE8506B0F8F1E62B443F29A7CAD1FD562), ledgered.
- **virtual-session-tools §5** "Open a folder in VS Code": inline snippet per the new
  policy; CLI verified on PATH; `code .` launched on the session folder; explicit
  no-fallback rule; description/triggers/scope updated; redeployed hash-verified.
- **Commits**: `e5b5d78` on `agents-framework-2` (44 files, +5497/−109) carrying all
  session work; a second shutdown commit carries this report and the final log lines.

## Decisions

- `goodbye` is a contains-match, case-insensitive, no clarifying question - the user
  judged the false-positive risk negligible (they have effectively never typed or
  pasted the word).
- Done moves now require an explicit in-the-moment user direction; everything else
  tops out at In Review.
- The profile ledger lives in the git-tracked repo, not inside the CI-generated
  profile (a file there would be reverted by the very rebuild it documents).
- Historical records (cs001 spec, processed inbox, past log entries) were left
  carrying the old `Tools\skills` path - history is not rewritten.
- writing-skills body edit is a local delta on a CI-generated skill; the patched
  master in `Tools\patched-skills\` is the restore point if a rebuild lands.

## Jira items

- **EAT-2002** - two comments posted (user-directed Teams/RITM0185466 note; ingestion
  association with validation results and cs001 close-out); moved to Done per user
  direction; verified by read-back.
- **EAT-1463** - no status change; kept open per user direction; summary notes updated
  (subtask EAT-2002 Done 2026-11-16).
- **EAT-1997, EAT-1780, EAT-1681, EAT-1653, EAT-1262, EAT-5** - untouched; cadence
  dates unchanged (EAT-1997 progress comment next due 2026-11-19; EAT-1262/EAT-1653
  re-trigger 2026-11-26; EAT-5 threshold 2026-11-27).

## Follow-ups

- **ForEach-Object promotion**: the developer session clicked always-allow on
  `ForEach-Object *` but left it ask per the standing write-gate policy - awaiting the
  user's word (offered in its report; carried here).
- **Restart opencode** - this shutdown's purpose: the developer session's synced
  permission rules (328 bash keys) and all of today's skill updates apply at next
  start.
- **Candidate first script under the new policy**: `open-agent-window.ps1` for
  virtual-session-tools §3 (the §2 tab one-liner stays inline).
- **User board review habit** (new policy): In Review items now await the user's
  end-of-day Done assignments; the refresh surfaces them.
- Design-doc watch items recorded on EAT-2002 (correlation spot-checks when DEV has
  live traffic; pre-promotion items before stg/prd).

## Open questions

- Whether to promote `ForEach-Object *` to allow (standing policy says keep ask;
  promotion offered on the user's word).
- None other.
