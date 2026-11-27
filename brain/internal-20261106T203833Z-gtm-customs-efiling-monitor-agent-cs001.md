---
tags:
  - session-record
project: gtm-customs-efiling-monitor-agent
session: cs001-drafting
captured: 2026-11-06T20:38:33.808Z
agent: opencode
board-keys:
  - EAT-1463
  - EAT-1989
  - EAT-1997
source: inbox/internal/processed/internal-20261106T203833Z-gtm-customs-efiling-monitor-agent-cs001.md
workspace: "[[gtm-customs-efiling-monitor-agent]]"
---


# Session summary — gtm-customs-efiling-monitor-agent

## Request

Run the virtual-collector and hand off this session, using the two newly
created documents as the work product: `Docs/efiling-agent-ideas.md` and
`Docs/cs001-isf-outbound-analysis.md`.

## Work performed

- Created `Docs/efiling-agent-ideas.md` — the ideas ledger for the monitor
  agent (open ideas only; current state stays in `efiling-agent-design.md`).
  Flat list, stable never-reused idea IDs, ordering expressed with
  **Depends on:** lines rather than priorities. Seeded with **I-001 — APIs to
  analyze outbound ISF send failures**, marked in progress against cs001.
- Created `Docs/cs001-isf-outbound-analysis.md` — Draft change spec on branch
  `isf-outbound-analysis`, addressing I-001. Adds read-only analysis endpoints
  to the monitor agent that detect ISF outbound send failures by correlating
  CustomsEfilingDb state with live QuestaWeb SFTP folder state.

Key insight driving the design (recorded in both docs): DB `Sent` means only
that NiFi uploaded the file to the SFTP `IN` folder. QuestaWeb then moves
processed files to `IN/Archive` or rejects them into `IN/Invalid` — neither
writes back to the DB — so two failure classes are invisible to the DB alone
and detection requires DB-vs-SFTP correlation. The CS defines a six-class
failure model with a DB-vs-SFTP signature table: stuck-`Pending` (NiFi died
mid-flow), uploaded-but-never-picked-up (`Sent` but still in `IN`),
rejected-after-upload (`Sent` but file in `Invalid`), file in `IN` with no
tracking record, detected upload failure (`Failed` with `ErrorMessage` /
`RetryCount`), and healthy (`Sent`, file archived).

Proposed endpoint surface (one endpoint per detection source, classification
logic isolated in the reconciliation endpoint):

- `GET /v1/analysis/{transactionType}/outbound/stuck-pending`
- `GET /v1/analysis/{transactionType}/outbound/failures` (listing + summary)
- `GET /v1/analysis/{transactionType}/outbound/sftp-state` (live listing +
  per-file classification: `matched-sent` / `stale-in-in` / `rejected` /
  `archived` / `unaccounted`)

This would make the app the **first consumer** of the
`questaweb-sftp-credentials` platform secret (declared in
`.platform/kubernetes/base/application.yaml` but never consumed). The CS also
supersedes the 2026-10-30 gtm-customs-efiling finding that DEV lacked the
`Invalid` folder: the user confirmed the DEV paths
`/ashleytest/ASHLEYTEST_temp/Nifi_Dev/ISF/IN/Archive` and
`/ashleytest/ASHLEYTEST_temp/Nifi_Dev/ISF/IN/Invalid` on 2026-11-06.
Absent-folder tolerance is kept as defensive behavior for STAGE/PROD, whose
paths are unconfirmed.

Related existing work for context (not touched this session): EAT-1989
(QuestaWeb invalid-file archive work in gtm-customs-efiling) and EAT-1997
(invalid outbound 7501 downloads) are the same domain; the CS references the
DocumentBinder schema notes and the NiFi design §4.3/§4.7 from the
gtm-customs-efiling repo.

## Decisions

From the cs001 decisions table:

- **Scope:** DB queries **and** live SFTP reconciliation — DB-only cannot
  detect the `Sent`-yet-rejected and stale-in-`IN` classes (decided by user,
  2026-11-06).
- **Flow shape:** as-is only (what runs today: tracking record created before
  upload, updated by `PUT` after). To-be retargeting deferred — open
  question 6.
- **Read-only:** no endpoint mutates tracking or XML status; remediation must
  not race NiFi's own status updates (separate idea if wanted).
- **Transaction-type parameterization:** `{transactionType}` path parameter;
  ISF validated and exercised first; 7501 falls out of the same queries.
- **SFTP access pattern (proposed):** host/port from app settings
  (non-secret; `sftpus.descartes.com:22`, identical across environments),
  user/password from the injected `questaweb-sftp-credentials` secret — keeps
  the existing secret's shape untouched.
- **Missing-folder tolerance (proposed):** an absent folder yields an empty
  listing with a `folderMissing` marker, not an error.
- **Response envelope:** standard `data`/`meta` envelope with ISO 8601 UTC
  timestamps per Ashley API standards.
- **Out of scope:** remediation endpoints; changes to ashley-gtm-customs-api,
  the NiFi flows, or Observe alerting; 7501-specific tuning. The CS makes no
  changes to another repo — no coordinated CS needed.

## Jira items

None created or updated this session. Related existing items for context:
EAT-1989 and EAT-1997 (see above), EAT-1463 (the reopened monitor-agent
parent).

## Follow-ups

Implementation checklist (from cs001, all unchecked):

- `settings.py`: SFTP settings (`APP_SFTP_HOST`, `APP_SFTP_PORT`,
  timeouts); mirror in `.env.example`.
- New `analysis.py` router (included from `router.py`): `stuck-pending`
  (aging `Pending` rows LEFT JOIN `SFTPFileTracking` on `TransactionID`),
  `failures` (`TransferStatus='Failed'`, `Direction='Outbound'`, listing plus
  counts-by-day summary with `ErrorMessage` samples), `sftp-state` (live
  listing of `#{IsfOutboundFolder}` + `Archive`/`Invalid` subfolders and
  per-file classification with folder-missing markers).
- SFTP client module: asyncssh (async-native) or paramiko fallback;
  credentials from the secret-injected environment variables only.
- Column-name handling follows manual procedure 1's confirmed schema.
- Response envelope helper; tests against fake listings/query results — no
  live SFTP or DB in CI.

Docs at merge: update `efiling-agent-design.md` (Overview — agent now
consumes SFTP credentials; new Analysis APIs section; Secrets — replace the
"not yet consumed" note for `questaweb-sftp-credentials`; decisions rows) and
`README.md` (Configuration table — new `APP_SFTP_*` variables).

Manual procedures before/after deploy:

1. Confirm the live schema — `SELECT TOP (1) * FROM [dbo].[SFTPFileTracking]`
   and the ISF outbound XML table per environment; the live sample shows
   `TransferEndDateTime` while the existing test query reads
   `TransferCompletedDateTime`.
2. Verify secret injection — check the deploy's env for the SFTP credential
   keys; if the dashed JSON keys were dropped (known gap), rename the vault
   JSON keys to `QUESTAWEB_SFTP_USER` / `QUESTAWEB_SFTP_PASSWORD` and align
   `settings.py`.
3. Confirm SFTP reachability — `sftpus.descartes.com:22` from the dev cluster
   (first-ever SFTP egress from this service) and the DEV folder tree.

## Open questions

From cs001 (unresolved):

1. **Access posture** — ingress is `oidc:false`; cluster-internal consumers
   only (defer auth as a documented gap) or enforce platform OIDC now? User
   deferred the decision at CS creation.
3. **Live schema confirmation** — actual column names and status values in
   `SFTPFileTracking` and the ISF outbound XML table (manual procedure 1).
4. **SFTP host/port source** — app settings (proposed) versus new keys in
   the vault secret.
5. **Aging threshold** — default value and representation for "stuck"
   (`olderThan` query parameter with a documented default, or
   per-environment configuration).
6. **To-be transition** — retarget queries in this CS when the
   gtm-customs-efiling to-be API changes land, or a follow-up CS.
7. **STAGE/PROD folder paths** — only DEV paths confirmed; confirm the
   presumed subfolder pattern at promotion.

(Question 2, Archive folder location, is resolved — see the DEV paths above.)
