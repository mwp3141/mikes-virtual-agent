---
tags:
  - session-record
project: gtm-customs-efiling
session: virtual-developer-bootstrap close-out
captured: 2026-11-17T18:25:20.355Z
agent: opencode
board-keys:
  - EAT-1780
source: inbox/internal/processed/internal-20261117T182520Z-gtm-customs-efiling-cr002-01-review.md
workspace: "[[gtm-customs-efiling]]"
---


# Session report — gtm-customs-efiling (virtual developer), 2026-11-17

## Request

User opened the virtual developer session to review cr002-01 (the sftp-tracking
API change request for the GTM developers) with help accumulating review notes
and answering questions; closed the session with "it's ready to share" + the
goodbye close-out keyword.

## Work performed

- Launch verification: repo `C:\Users\mpennell\source\repos\gtm-customs-efiling`,
  branch `nifi-reliability`, worktree clean at start.
- Opened a PowerShell tab for the user (virtual-session-tools §2).
- Read cr002-01 in full; created the companion review-notes file
  `Docs\cr002-01-review-notes.md` (Notes + Q&A, timestamped) and accumulated the
  review there; marked it folded at close.
- Answered the review questions: (a) the "A7" API the user wanted created is
  already in the ask as **A9** (the requeue endpoint) — A7 is the tracking-table
  `Ready`/`Cancelled` not-requested item; (b) **A5** clarified as server-side
  behavior embedded in A3/A4, not an endpoint and no extra NiFi call — the
  extra-call pattern the user was rejecting is today's dual-write PUT that A6
  deprecates.
- Verified the proposed supersede key against the actual schema
  (`environment-info.md` / `nifi-operations.md` sample records):
  `SFTPFileTracking` carries `TransactionType`, `Direction`, `TransactionID`,
  `TransferStatus`, `FileName`; `TransactionID` is `NULL` in practice today.
- Folded all review outcomes into **cs002** and **cr002-01** (~30 edits each
  doc): ask summary, state table, state diagram (four `Replaced` edges, notes),
  A3/A4/A5/A7/A8/A9 sections, error contract, left-to-design, sequencing,
  acceptance criteria, open questions, status logs, CS design-decision table,
  file-name conventions section, per-flow call sequences, dependency table rows,
  NiFi implementation bullets, and a new CS refile validation bullet.
- Consulted the `ashley-standards` server (`get_api_standards`) before editing:
  deprecation-header and response-envelope rules the docs cite are untouched;
  per the AGENTS.md §5.4 rule the response carried no standard id/source URL,
  so nothing citable was recorded.

## Decisions

1. **A8 redesigned (user direction):** supersede match is
   `TransactionType`/`Direction`/`TransactionID` (the XML-row linkage now
   carried in A3's body) instead of PO number — sweeping non-terminal records
   (`Pending`/`Sent`/`Failed`/`Rejected`) to `Replaced`, in **both directions**
   (inbound included); sweep scope decided as **non-terminal only** so
   `Processed`/`Received`/`Cancelled` success history survives a refile.
   Terminal states untouched.
2. **A4 switched to filename-keyed resolution (user direction):** NiFi parses
   the QuestaWeb stamp (`{8 digits}_{9 digits}_` prefix) off the observed name
   and passes the original outbound file name; the API matches the **existing**
   `FileName` column exactly — more precise than most-recent-PO (the name
   embeds the per-attempt 17-digit run) and no schema change.
3. **Net consequence:** the PO column, the `poNumber` body field and the
   PO-extraction rule leave the ask entirely — the CR now requires **zero
   schema changes** on the owning team's tables; CR open questions 2 and 3 are
   moot, open question 8 (stuck-record disposition) is resolved by the sweep.
4. **A3 body change:** drops `poNumber`, gains `transactionId` — the linkage
   the supersede match (A8) and the requeue endpoint (A9) both resolve through.
5. **Access principle affirmed (user direction):** the XML-table reset-to-
   `Ready` goes through GTM's API (A9) — a write to their tables goes through
   their API; the monitor agent never writes GTM tables directly.
6. Clarity fixes folded: A5 "not an endpoint" note; A7 ↔ A9 cross-reference;
   no-stale-attempt-cascade extended to A4's own write on `Replaced` records;
   `Replaced` excluded from the cascade mapping.

## Jira items

- **EAT-1780** — associated (not touched this session; no Jira writes made).
  This session's work completes the CR gap work previously recorded as not
  started (A3 association fields, A4 refile-race key, A5 cascade semantics).
- No issue keys created or transitioned this session.

## Follow-ups

- **Share the CR** with the GTM team (user: "ready to share"; prior session's
  note: send to the GTM team and Dennis Lam). The CR is the authoritative,
  self-contained ask.
- **Commit pending:** `Docs/cr002-01-nifi-reliability.md` and
  `Docs/cs002-nifi-reliability.md` modified, `Docs/cr002-01-review-notes.md`
  new — all uncommitted on `nifi-reliability` (commit not requested this
  session; the repo also still carries local-only commit 81b9320, not pushed).
- Monitor-agent secondary CS (same branch name: 7501 extension, interval
  scheduling, A9 client) — unchanged, carried from prior sessions.
- Prior session's A1/A3 two-row tension (upstream-created claim rows vs the
  end-only POST creating a second row) is now noted in the CR as an A8/open-
  question-4 interaction; resolves when the owning team answers OQ 4.

## Open questions

- CR open questions remaining for the owning team: **OQ 1** (v1 version status
  — validator reports v1 deprecated; new routes on v2?), **OQ 4** (`Ready`/
  `Cancelled` existence and which Kubernetes app sets them), **OQ 5**
  (standard `data`/`meta` envelope confirmation), **OQ 6** (XML-row resend
  mechanism and status vocabulary).
- CS open question 6 (final cutover strategy) stays open by direction.
