---
tags:
  - session-record
project: gtm-customs-efiling
session: gtm-customs-efiling-ai-code-and-deploy-2026-11-10
captured: 2026-11-10T21:05:27.408Z
agent: opencode
board-keys:
  - EAT-1681
  - EAT-1989
  - EAT-2002
source: inbox/internal/processed/internal-20261110T210527Z-gtm-customs-efiling-cs001-rollout.md
workspace: "[[gtm-customs-efiling]]"
---


# Session hand-off — gtm-customs-efiling (cs001 rollout)

## Request

User reported that access request RITM0184297 (DFS share write access for the
invalid-files folder) completed with no details returned, and asked that the
docs record the `OutboundInvalidPollingInterval` change to 5 minutes. During
testing they then reported a PutSmbFile `UnknownHostException` on the DFS
referral target, asked for an info-level log message after
`Put 7501 Invalid File to DFS` success plus a DEV redeploy, deployed manually
to STAGE and PROD (both succeeded), asked for the interval to be changed
globally in the docs, asked for the SMB configurations to be documented in the
design doc, and finally asked to check in the code and run the virtual
collector to close out the session.

## Work performed

- `Docs/cs001-ai-code-and-deploy.md` — running record across the day: RITM0184297
  completion (access assumed then confirmed by the successful write),
  `OutboundInvalidPollingInterval` 15→5 min (DEV, then raised to the base value
  for all environments), DFS referral-target diagnosis and bypass decision,
  `Log Archive Success` addition, DEV redeploy ids, STAGE/PROD rollout, and the
  PROD first-start queue-emptying. Status now "Implemented and running in DEV,
  STAGE and PROD".
- `Docs/nifi-design.md` — `OutboundInvalidPollingInterval` to `5 min`
  (§2.1 base, §4.7 trigger + both ListSFTP rows); new "Invalid File Archive
  Configuration (SMB)" subsections in §2.2/§2.3/§2.4 documenting the three
  `InvalidArchiveSmb*` parameters per environment, the DFS-bypass note, and the
  shared SMB client settings (OnBase credential reuse, `Enable DFS false`,
  dialect AUTO, replace); §2.4 verify-placeholders resolved to the
  STAGE-confirmed target.
- `Docs/nifi-ideas.md` — I-001 description updated to the 5-minute schedule.
- `src/Customs-Efiling-Tests/QuestaWeb-Outbound-Invalid.json` — added
  `Log Archive Success` (LogMessage, `info`, same message shape as the other
  alerts, filename last) fed by PutSmbFile `success` (auto-termination
  removed); `enable-dfs` set to `false` in source so the bypass survives
  redeploys.
- Root-caused the DFS error: namespace connection and referral succeeded; the
  referral target `AARCWIVPFS22492` is a single-label name the NiFi host cannot
  resolve (DNS holds it only as `aarcwivpfs22492.ashleyfurniture.com`, which
  bare-name lookups reach only via a DNS suffix search list the NiFi host
  lacks — the user's workstation has it, hence only NiFi failed).
- DEV redeploy via `build/migrations/cs001/move_invalid_to_tests.py`
  (delete+recreate; new sub-PG `c6ec04f7-01a1-1000-6cdf-3d17e7623d65`), started
  via the REST API; all 9 processors RUNNING/VALID; live property checks
  confirmed `enable-dfs false` and the new info processor.
- Committed `125ec5c` on branch `ai-code-and-deploy` (flow JSON, three docs,
  the migration script; local commit, not pushed).

## Decisions

- Bypass the DFS namespace with the direct referral target
  (`aarcwivpfs22492.ashleyfurniture.com` / `Public` / target-relative
  directory, `Enable DFS false`) rather than waiting on a host DNS-suffix fix;
  the suffix fix remains the long-term path (cs001 Open question 4) and the
  namespace parameter values return once it lands.
- 5-minute polling interval is permanent (not a test-time value), later raised
  to the base context value for all environments by user direction.
- PROD reuses the same DFS folder target as DEV and STAGE — one target for the
  `Arcadia\Vaults\Public` folder link (confirmed working by the STAGE test).
- PROD first start: the recreated flow's fresh ListSFTP state re-emitted the
  existing PROD invalid-folder backlog; the user manually emptied all queues
  rather than replaying/archiving the historical rejects.
- Log semantics: WARN for reject detection, INFO for successful archive,
  ERROR reserved for archive malfunctions.

## Jira items

- EAT-1989 (sub-task of EAT-1681, QuestaWeb invalid-file archive work in
  gtm-customs-efiling) — this session's work stream; the administrator should
  confirm the association (a prior cs001 session summary was associated with
  EAT-2002). No issue keys were created or commented during the session itself.
- RITM0184297 is a ServiceNow access request (not Jira); recorded in cs001 as
  the DFS write-access evidence.

## Follow-ups

- DNS suffix fix on the NiFi hosts (all environments), then revert the
  `InvalidArchiveSmb*` parameters to the namespace form and `Enable DFS true`
  (cs001 Open question 4).
- cs001 merge prep, deferred by the user until after rollout: §4.7 rewrite
  (doc text still describes the pre-cs001 topology), `nifi-operations.md` §4
  updates, mark I-001 Done in `nifi-ideas.md`, prettify/verify round-trip.
- Push branch `ai-code-and-deploy` / open a PR when the user is ready.
- Confirm the STAGE/PROD parameter contexts match the documented values.

## Open questions

- SMB conflict strategy `replace` (cs001 Open question 6) still unconfirmed.
- Exact values provisioned in the STAGE/PROD contexts were not reported back;
  the design doc documents the assumed values (STAGE testing succeeded with
  them).
