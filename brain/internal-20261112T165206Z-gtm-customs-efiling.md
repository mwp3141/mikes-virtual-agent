---
tags:
  - session-record
project: gtm-customs-efiling
captured: 2026-11-12T16:52:06.100Z
agent: opencode
board-keys:
  - EAT-1681
source: inbox/internal/processed/internal-20261112T165206Z-gtm-customs-efiling.md
workspace: "[[gtm-customs-efiling]]"
---


# Virtual developer session — gtm-customs-efiling — cs002 finalized

## Request

User directed the virtual developer session (bound to gtm-customs-efiling) to: analyze the
ideas doc, open change specs and the tobe- planning docs; then refine a new idea through
several decision rounds; generate and finalize the next change spec in sequence (cs002);
rewrite the to-be API document as a review record for the GTM (Kubernetes API) developers;
commit the work; and hand off this session.

## Work performed

- Verified repo state on launch (master, clean) and read all planning artifacts:
  `Docs/nifi-ideas.md`, `Docs/history/cs001-ai-code-and-deploy.md`,
  `Docs/tobe-nifi-api-changes.md`, `Docs/tobe-nifi-design-changes.md`.
- Verified the as-is API call inventory directly from the flow JSONs
  (`src/Customs-Efiling-Integration/*.json`) rather than trusting the tobe docs — found the
  tobe used-by list for `PUT /api/v1/sftp-tracking/{id}` was incomplete (the inbound flows
  also call it) and that `check?filename=` is a dedupe gate (`Check File Processed` →
  `isProcessed` → `Route on Result`), not an outbound-record correlation.
- Added idea **I-007** to `Docs/nifi-ideas.md` and refined it across four user-decision
  rounds (status-marking requirements, state model, PO matching, archive folder, 7501-only
  scope, branch name).
- Created **`Docs/cs002-nifi-reliability.md`** and drove it Draft → Final via a grill-me
  pass (8 numbered open questions; 7 resolved, OQ 6 cutover strategy left open by user
  direction). Includes the `[ashley-gtm-customs-api] dependencies` table (A1–A7), the
  outbound state model, cross-repo sequencing with per-environment windows, NiFi
  implementation checklists, manual procedures, and validation.
- Rewrote **`Docs/tobe-nifi-api-changes.md`** as the review record for the GTM developers
  (who own the API repo): 10-endpoint table, per-endpoint requirements with corrected
  used-by lists, schema change (new queryable PO column on `SFTPFileTracking`),
  server-side XML-table cascade, deprecations with header requirements, deployment
  coordination, and a 5-item review checklist for the GTM devs.
- Committed on new branch **`nifi-reliability`** (commit `2f0ef69`, 3 files +541/−34;
  local, not pushed) — branch-per-CS precedent from cs001 (`ai-code-and-deploy`).

## Decisions

- **State model** (outbound): Ready and Cancelled set by Kubernetes apps, if used;
  Pending by `GET next` (only on 200); Sent/Failed by the outbound flows' end-only POST;
  Processed by a new archive observer; Rejected by the outbound-invalid observer. The
  invalid folder keeps its name but the state value is `Rejected`.
- **Status-marking contract**: `PUT /api/v1/sftp-tracking/outbound/{transactionType}/status?filename={urlEncoded}`
  — most-recent tracking record matched by the PO number embedded in the observed file
  name (QuestaWeb prefixes filenames, so raw compare is out); idempotent; 404 when
  unmatched; type-agnostic (7501 + ISF, one call).
- **Schema**: a queryable PO column must be **added** to `SFTPFileTracking` (PO lives only
  in `documentMetadata` JSON today); populated by the end-only POST's `poNumber` field.
- **Capacity gate abandoned**: `Check Processing Count` is removed from the outbound loop
  (user decision — override of my keep-it recommendation); the loop polls `next` directly
  (404 → trigger dies). `processing-count` stays on the deprecation list;
  `QuestaWeb-Integration-Tests`' API test must be rewired (new cs002 checklist item).
- **Container placement**: both observers (invalid + new `QuestaWeb-Outbound-Archive`)
  live in `Customs-Efiling-Integration` — the invalid observer moves back from
  `Customs-Efiling-Tests`, which is retired (source dir + deployed PG).
- **API evolution working assumption**: in-place changes with matching signatures (no v2);
  cutover strategy itself stays open (cs002 OQ 6). The Ashley API-standards validator
  reports **v1 as deprecated (sunset 2026-01-01, already passed)** — recorded as evidence
  under OQ 6 and as GTM review item 1; the secondary CS must verify the API repo's actual
  version state defensively.
- Consulted `ashley-standards` (api standards 2.0.0, error handling 1.0.0,
  validate_api_versioning); responses carried versions but no standard id/source_url, so
  citations were recorded with that caveat.

## Jira items

- **EAT-1681** (QuestaWeb Integration Enhancements - Reliability) — context only; no Jira
  write this session. cs002 is the design work under this epic; recommend associating the
  cs002 branch (or a new sub-task) with it.

## Follow-ups

- Generate the **secondary CS in `ashley-gtm-customs-api`** from cs002 against branch
  `nifi-reliability` (defensive review of A1–A7 against that repo's actual state).
- **GTM developer review** of `Docs/tobe-nifi-api-changes.md` (5-item checklist, esp. the
  v1-deprecation question).
- Implement cs002's NiFi side on `nifi-reliability` (outbound split-fetch, observers,
  container moves, Integration-Tests rewire).
- Two cs001 follow-ups remain untracked as ideas: DFS namespace restore after the
  NiFi-host DNS-suffix fix, and the ISF branch return (blocked on DEV ISF folder
  identification).

## Open questions

- cs002 OQ 6 — final cutover strategy (in-place vs additive-first vs v2), open by user
  direction; v1-deprecation evidence recorded.
- GTM developers to confirm: PO extraction rule from QuestaWeb filenames, field naming,
  Ready/Cancelled ownership, response-envelope conformance.
