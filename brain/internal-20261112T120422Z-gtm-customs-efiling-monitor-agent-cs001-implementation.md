---
tags:
  - session-record
project: gtm-customs-efiling-monitor-agent
session: unknown
captured: 2026-11-12T12:04:21.904Z
agent: opencode
board-keys:
  - EAT-2002
source: inbox/internal/processed/internal-20261112T120422Z-gtm-customs-efiling-monitor-agent-cs001-implementation.md
workspace: "[[gtm-customs-efiling-monitor-agent]]"
---


# Session hand-off — gtm-customs-efiling-monitor-agent — cs001 implementation

## Request

Analyze cs001 (Docs/cs001-isf-outbound-analysis.md, branch isf-outbound-analysis) for
readiness; finalize and implement it; carry the deploy through validation; then close
the session until a ServiceNow work request (RITM0185466, DB grants) is fulfilled.

## Work performed

- **CS finalization**: readiness verdict was "not ready" (Draft, open questions touching
  design). Drafted proposed resolutions; user approved three real decisions and two
  one-line dispositions; resolutions folded in place, status flipped to Final
  (commit 45b9647).
- **Implementation** (delegated to backend specialist, then code-reviewer + fix batch):
  - `src/gtm_customs_efiling_monitor_agent/analysis.py` — `/v1/analysis/{type}/outbound/`
    `stuck-pending`, `failures`, `sftp-state`; ISO 8601 duration parsing (`olderThan`,
    default `PT24H`); folder-missing tolerance; bounded queries with truthful totals.
  - `sftp_client.py` (asyncssh listing client), `envelope.py` (Ashley data/meta,
    ISO 8601 UTC), `schema.py` (centralized column constants — the one-line-fix design),
    `settings.py` + `.env.example` (`SFTP_*` settings), `asyncssh` dependency via uv.
  - `tests/test_analysis.py` + `tests/test_db_assembly.py`; suite 27 passing.
- **Deploy validation uncovered a chain of five latent blockers, each fixed and
  deployed** (all commits on isf-outbound-analysis, merged to main by the user with
  merge-commit PRs #15 and later):
  1. `envFrom` silently drops dashed vault JSON keys → no secret env vars in the pod at
     all (DB and SFTP). User renamed vault keys to `CUSTOMS_EFILING_DB_USER/PASSWORD`,
     `QUESTAWEB_SFTP_USER/PASSWORD`; rollout restart.
  2. DB connection-string assembly added (`db.py` assembles ODBC string from the
     credential pair + `DB_SERVER`/`DB_DATABASE` when `DB_CONNECTION_STRING` unset;
     commit 4cebfb8).
  3. `libgssapi-krb5-2` (ODBC driver Kerberos dep) dropped by `apt-get autoremove` —
     unixODBC "file not found"; the DB had never been reachable from the container
     (Dockerfile fix, 15dd6e1).
  4. `Encrypt=true` rejected by ODBC Driver 18.7 → `Encrypt=yes`/`no` (a953da4).
  5. In-pod connect matrix proved `User ID=`/`Password=` transmit **empty** values
     through unixODBC+18.7; `Uid=`/`Pwd=` connect (3fd6f6f).
- **Live schema confirmed** (manual procedure 1, via catalog metadata from the pod,
  b53bc20): `SFTPFileTracking` ends with `TransferCompletedDateTime` — the sibling
  repo's environment-info.md sample row was wrong; `ISFOutboundXML` columns confirmed
  and the stuck-pending join re-keyed to its `TransactionID` (not `ID`); stuck-pending
  records now carry `fileName`.
- **Remaining blocker**: SELECT permission denied (error 229) for the service login —
  user submitted **RITM0185466** requesting `GRANT SELECT` on `SFTPFileTracking` and all
  five XML tables; recorded in the design doc known gaps (d66202d, pushed, awaiting user
  merge).
- **Live validation so far**: `sftp-state` 200 (first-ever SFTP egress from this
  service; all three DEV folders listed at documented paths, envelope to standard);
  400 validation paths live; management port/readiness green; 27/27 tests.

## Decisions

- cs001 open questions resolved (user, 2026-11-11): auth deferred (cluster-internal
  only, recorded as a deviation from Ashley auth standards); SFTP host/port from app
  settings with defaults; `olderThan` ISO 8601 duration default `PT24H`; to-be
  retarget → follow-up CS; STAGE/PROD folder paths confirmed at promotion.
- SSH host keys are NOT pinned (`known_hosts=None`) — flagged as a PROD-promotion gate;
  proposed `SFTP_KNOWN_HOSTS` setting awaiting user approval.
- Branch workflow: merge-commit PRs for this long-lived branch (squash caused the
  conflict round-trip).

## Jira items

- EAT-2002 — cs001 implementation branch (per the 2026-11-06 hand-off association):
  implementation complete and deployed to DEV; validation blocked only on the DB
  grants (RITM0185466). No new issues created this session.

## Follow-ups

1. When RITM0185466 is fulfilled (no redeploy needed): run final live validation
   (`stuck-pending`, `failures`, correlation spot-checks), finish the CS validation
   checklist, archive cs001 to `Docs/history/`, fix links, and comment/close EAT-2002.
2. Merge `d66202d` (RITM note) with the next main merge.
3. Sibling repo stale doc: `gtm-customs-efiling/Docs/environment-info.md` sample row
   lists a nonexistent `TransferEndDateTime` column (reported to user; not edited
   per cross-repo rule).
4. Offered, not written: single-connection SFTP listing (3 connects per sftp-state
   call), app-level error-envelope handler, requestId→structlog context binding,
   async DB engine.
5. Before PROD promotion: pin the SFTP host key (`SFTP_KNOWN_HOSTS` proposal) and
   confirm STAGE/PROD folder paths + schema (per CS open questions 3/7 dispositions).

## Open questions

- None blocking. Session paused awaiting RITM0185466 fulfillment.
