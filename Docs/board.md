# Board

Last updated: 2026-12-30T00:29:49Z (UTC) · next key: T-006

## In Progress

## Up Next

### T-004 Back up OPNsense
- Created: 2026-12-04 · Last activity: 2026-12-30
- Inbox: internal-20261204T004000Z-mikes-virtual-agent-master-cs021-worktrees-closes.md
- Notes:
  - 2026-12-04 - Created on your request. Keep the backup out of every repo: off-repo, encrypted, or under L:\Computers\k8s-secrets (the hogwarts bucket line "OPNsense config backup", was I-010). Related: T-001 removes the old committed backup.
  - 2026-12-30 - Acknowledged as neglected: no activity for 26 days. Disposition: needs attention. To move it: export the config from the OPNsense GUI and store it off-repo, or park the task until a date you name. Status unchanged.

## Blocked

## In Review

## Done

### T-001 Find and delete the committed OPNsense config backup file
- Created: 2026-11-27 · Last activity: 2026-12-04
- Inbox: analysis-20261127T173937Z-home-lab-operations-standard-baseline.md, internal-20261127T173937Z-home-lab-operations-minion-generic-analyst.md, internal-20261130T030236Z-home-lab-operations-minion-generic-developer-2026-11-29-8.md, internal-20261130T030334Z-mikes-virtual-agent-master-mvp-followers-cs001-cs002.md, internal-20261130T154000Z-mikes-virtual-agent-master-startup-skills-traefik.md, internal-20261130T165631Z-home-lab-operations-minion-generic-developer-2026-11-30-5.md, internal-20261130T170400Z-mikes-virtual-agent-master-reconstructed-e457e133.md, internal-20261130T175316Z-mikes-virtual-agent-master-takeover-profile-opencode.md, internal-20261130T190921Z-mikes-virtual-agent-master-transcripts-closes.md, internal-20261130T221434Z-mikes-virtual-agent-master-cs020-second-rejection.md, internal-20261204T004000Z-mikes-virtual-agent-master-cs021-worktrees-closes.md
- Notes:
  - 2026-11-27 - Created on the user's confirmation from the home-lab-operations baseline analysis. `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`, repo home-lab-operations) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. Work: (1) decide history rewrite vs accept the exposure, (2) rotate the root password and regenerate the GUI certificates (the urgent step; done on the router), (3) store future backups per I-010 (off-repo, encrypted, or `L:\Computers\k8s-secrets`), (4) run a full-history secrets scan (e.g. gitleaks). Open: run as a CS in home-lab-operations or as an immediate operational fix.
  - 2026-11-30 - Related, no state change: hogwarts cs001's OPNsense `config.xml` export (an open cs001 item) was deferred by the user until after the MVP window and must stay out of the repo per I-010, which matches step (3) here (internal-20261130T030236Z-home-lab-operations-minion-generic-developer-2026-11-29-8.md). The 2026-11-29 master report noted the same link and took no action. The remediation decision is still open.
  - 2026-11-30 - Related, no state change: hogwarts cs001 reached delivered (awaiting acceptance) and the tracked export `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` is still on `next-gen`, untouched. Purge vs accept is still this task's open question (internal-20261130T165631Z-home-lab-operations-minion-generic-developer-2026-11-30-5.md).
  - 2026-11-30 - Rescoped on the user's word ("change to find and delete backup file", Decide walk-through, internal-20261130T221434Z-mikes-virtual-agent-master-cs020-second-rejection.md): the task is now to find and delete the committed backup file; was "Remediate the committed OPNsense config backup credentials". The CS-vs-operational-fix decision is resolved by this rescope.
  - 2026-12-04 - Checked at startup: `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` is still tracked on home-lab-operations `origin/main` (only commit `4b67494`). The master's delete was denied last session and you were given the command. Moves to Done without asking once the file is off `main` (internal-20261204T004000Z-mikes-virtual-agent-master-cs021-worktrees-closes.md).
  - 2026-12-04 - Moved Up Next → Done on your word ("i told you it was done 2 hours ago"). You had already said it was done in the previous session. Holding it open on the repo check was wrong. For the record: the file still shows on home-lab-operations `origin/main`.

### T-005 cs022 — Session handshaking: the three-case minion lifecycle and the completion contract
- Created: 2026-12-04 · Last activity: 2026-12-04
- Inbox: internal-20261204T011316Z-mikes-virtual-agent-cs022-final-hold.md, internal-20261204T011858Z-mikes-virtual-agent-cs022-delivered-hold.md, internal-20261204T012016Z-mikes-virtual-agent-second-brain-extraction-30.md, internal-20261204T012303Z-mikes-virtual-agent-cs022-closed.md
- Source: mikes-virtual-agent cs022
- Stage: 6 Close
- Notes:
  - 2026-12-04 - Created from the Tracked work lines (cs022 addresses I-019). Final at stage 2 (01:13Z), accepted to proceed, delivered at stage 5 (01:18Z), live print-mode extraction test accepted ("window closed, accepted"), closed at stage 6: merged --no-ff as `bc43751`, pushed, redeployed, verify-skills GREEN, I-019 Done, CS and plan in Docs\history\. Stages line checked: an owning skill at every stage 2-6. Placed in Done directly: a CS task closes itself at stage 6.

### T-003 cs021 — CS worktrees and required owning skills
- Created: 2026-12-03 · Last activity: 2026-12-04
- Inbox: internal-20261204T000341Z-mikes-virtual-agent-minion-generic-developer-2026-12-03-3.md
- Source: mikes-virtual-agent cs021
- Stage: 6 Close
- Notes:
  - 2026-12-03 - Created from the Tracked work line in internal-20261204T000341Z-mikes-virtual-agent-minion-generic-developer-2026-12-03-3.md: cs021 (addresses I-027 items 1 and 4) closed at stage 6 on your acceptance in the minion session; merged --no-ff as `37c6fd5` and pushed; CS and plan in Docs\history\; I-027 Done. Stages line checked: an owning skill at every stage 2-6. Placed In Review by stage 6; awaiting your Done.
  - 2026-12-04 - Moved In Review → Done: a CS task closes itself at stage 6, because the close already carries your acceptance (source: user, "so explain how anything can possibly be open on any cs?")

### T-002 cs020 — Track open ideas and change specs with their SDLC stage
- Created: 2026-11-30 · Last activity: 2026-12-01
- Inbox: internal-20261130T211740Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-16.md, internal-20261130T211816Z-mikes-virtual-agent-master-ideas-conformity-i026.md, internal-20261130T213706Z-mikes-virtual-agent-master-migration-cleanup.md, internal-20261130T214626Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-18.md, internal-20261130T214846Z-mikes-virtual-agent-master-post-close-addendum.md, internal-20261130T221340Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-20.md, internal-20261130T221434Z-mikes-virtual-agent-master-cs020-second-rejection.md, internal-20261130T222858Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-22.md, internal-20261130T223043Z-mikes-virtual-agent-master-cs020-third-rejection.md, internal-20261130T223756Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-24.md, internal-20261130T224001Z-mikes-virtual-agent-master-cs020-accepted.md
- Source: mikes-virtual-agent cs020
- Stage: 6 Close
- Notes:
  - 2026-11-30 - Created from the Tracked work line in internal-20261130T211740Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-16.md (cs020 D3 auto-create): cs020 (addresses I-026) Delivered — awaiting user acceptance, 10 commits `3e5323a`..`a7df00e` on `main`; placed In Review by stage 5. The user's acceptance closes it; stage 6 is the master's (`virtual-administrator` §6). The spawning master report internal-20261130T211816Z is associated for context.
  - 2026-11-30 - Rejected by the user at the stage-5 hold (source: user): the startup report shows counts and bare ID lists, and the user wants one row per open item (repo, number, short description, status). Stage moved back 5 → 4 on the user's word; moved In Review → In Progress. Rework minion minion-generic-developer-2026-11-30-18 launched with the brief .state\cs020-rework-brief.md.
  - 2026-11-30 - Rework per D9 delivered (Tracked work line, internal-20261130T214626Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-18.md): Open work table, one row per item, strict stage-1 parse, registry/board check; commits `bd169bd`..`829db72` (pushed with the claim sync). Stage 4 → 5; moved In Progress → In Review. Awaiting your acceptance; stage 6 is the master's.
  - 2026-11-30 - Rejected a second time by the user at the stage-5 hold (source: user): "it is the virtual agents responsibility to keep track of work status in all owned repos. it is portable-sdlc's responsibility to maintain the repo in a consistent, reliable state." Buckets and candidates in hogwarts and kreature are untracked and never swept, the hogwarts F1 Followers disposition disagrees with portable-sdlc, and a user direction given to minion -30-18 was lost. Stage 5 → 4 on the user's word; moved In Review → In Progress. Rework minion minion-generic-developer-2026-11-30-20 launched with the brief .state\cs020-rework-brief-2.md.
  - 2026-11-30 - Rework 2 per D10, D11 delivered (Tracked work line, internal-20261130T221340Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-20.md): every open item in every owned repo is a registry row (Bucket and Candidate included), one bucket line per repo with Last swept; commits `abd7ac0`..`cbc6c8b`. The user narrowed the rework to tracking all owned repos (Q15); brief items 2-4 not pursued. Stage 4 → 5 (highest stage wins over the master report's stage-4 line, which predates it); moved In Progress → In Review. Awaiting your acceptance; stage 6 is the master's.
  - 2026-11-30 - User direction on the rework-2 delivery, at the startup report (source: user, verbatim): "i don't want the bucket items. that's the point of the bucket." Bucket lines are not to be tracked as Open work rows (reverses that part of D11). Recorded before any action; stage unchanged pending the user's word.
  - 2026-11-30 - Follow-on user direction (source: user, verbatim): "i will explicitly pull from the bucket when i want to start getting nagged about it." Bucket content is not tracked and not nagged about (no rows, no sweep-overdue flag) until the user pulls an item out of the bucket.
  - 2026-11-30 - Rejected a third time (source: user, verbatim): "normalize to bucket the bucket if in doubt. just finish for god sake." Candidates are bucket content too: no bucket or Candidate rows, no per-repo bucket line or sweep nag, until the user pulls an item. Stage 5 → 4 on the user's word; moved In Review → In Progress. Rework minion minion-generic-developer-2026-11-30-22 launched with the brief .state\cs020-rework-brief-3.md (no grilling).
  - 2026-11-30 - Rework 3 per D12 delivered (Tracked work line, internal-20261130T222858Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-22.md): bucket and Candidate rows, Last swept and the bucket line removed; leftover Bucket/Candidate rows now report as malformed; harness 30/30 PASS, verify-skills GREEN; commit `295d04c`. Stage 4 → 5 (highest stage wins over the master report's stage-4 line, internal-20261130T223043Z); moved In Progress → In Review. Awaiting your acceptance; stage 6 is the master's.
  - 2026-11-30 - Accepted by the user (source: user, verbatim: "open a minion to complete cs-020"). Completion minion minion-generic-developer-2026-11-30-24 launched with the brief .state\cs020-complete-brief.md: Docs-at-merge items, stage-6 close, I-026 Done.
  - 2026-11-30 - Closed at stage 6 (Tracked work line, internal-20261130T223756Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-24.md): design folded into the guide and design docs, I-026 Done, CS and plan moved to `Docs\history\`, commit `996dc9f` (pushed with the 22:40Z depart sync). Stage 5 → 6; stays In Review. Awaiting your Done. The master report internal-20261130T224001Z is associated for context.
  - 2026-12-01 - Moved In Review → Done on the user's word ("move T-002 to Done").
