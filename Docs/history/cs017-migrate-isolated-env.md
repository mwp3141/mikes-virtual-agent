# cs017 — Admin-loop reliability: abandoned-session recovery, backslash-safe records, analysis follow-up capture

> **Status:** Closed 2026-11-27 (implemented and verified; minion verification is the acceptance receipt) — accepted to proceed 2026-11-27 — branch
> `migrate-isolated-env` (the launch pinned the branch; the filename carries
> it per the CS naming rule). Grilled to Final 2026-11-27 by
> minion-generic-developer-2026-11-27-3. Plan:
> [cs017-migrate-isolated-env-plan.md](cs017-migrate-isolated-env-plan.md).

## Addresses

- [I-023](../virtual-agent-ideas.md) — Admin-loop reliability: abandoned-session
  recovery, backslash-safe records, and analysis follow-up routing

## Sources

- I-023 (three bucket items consolidated 2026-11-27)

## Overview

Three behavior fixes to the master's admin loop, found on 2026-11-27:

1. **Abandoned master sessions.** Session `28b8b5dd` (started 14:04:31Z)
   ended without `goodbye`; its lock stayed live-looking and no shutdown
   report was posted. The successor (`4076f63d`, 14:22:50Z) refused, then
   took over on the user's word — the predecessor's close-out was simply
   lost.
2. **Backslash loss in records.** An activity-log line written through bash
   lost its backslashes (`inboxinternalinternal-20261127T174130Z-…`).
3. **Analysis follow-ups with no home.** Analysis reports name follow-ups
   that belong to the target repo (pin LiteLLM; fix home-lab-operations
   `README.md:115`) in free-form findings; there is no standard place for
   them.

**In scope:** `virtual-agent-bootstrap` §2 (repo-local, `.claude\skills\`),
`virtual-administrator` §3 (repo-local), `repo-analysis` §2 (canonical
`Tools\user\skills\`, deployed copy refreshed), and the current-state docs
that describe the lock.

**Out of scope:** I-019's three-case minion lifecycle and reconciliation
(D5); routing follow-ups anywhere beyond the report (D4); the layout batch
still in the open bucket.

**Dependencies:** none blocking. ✅ I-023's "land after the layout batch if
both are scheduled" — the layout batch is unscheduled, so this lands first.

## Design changes

| # | Decision | Choice | Why | Status |
|---|---|---|---|---|
| D1 | Abandoned-session detection | Startup **keeps refusing** a lock that is live by the 24 h rule, but the refusal now shows **evidence**: the predecessor's session id and start time; whether a master session report exists in `inbox\internal\` (root or `processed\`) for it — matched on frontmatter, never a text search (a later report may merely mention the id): `kind: session-summary` with `session:` equal to the lock's session id, or with a `virtual-agent-master-*` session label and `captured:` after the lock's start (master reports carry labels, not ids — found in the validation dry run); and the age of its last transcript write (`~\.claude\projects\<project-key>\<session-id>.jsonl` modified time, reported as an age — no threshold; `28b8b5dd` was idle only 13 min). The refusal tells the user: if that session is gone, say so here rather than deleting the lock, so its close-out can be rebuilt. | The user remains the only witness of whether a window is really gone; the agent supplies evidence instead of a bare refusal. No threshold because the real case would have slipped under any sensible one. | Decided |
| D2 | The rebuilt close-out | On the user's in-session word that the predecessor is gone, the session takes over the lock and posts a **reconstructed session report** to `inbox\internal\` per the `virtual-session-collector` contract with `reconstructed: true` in its frontmatter, built from the activity-log lines and commits between the predecessor's start and the takeover, plus a **What was lost** section (anything decided in conversation but never logged is unrecoverable — say so). The startup pass that follows ingests it. Deleting the lock by hand still works but skips recovery. | Keeps one close-out per master session; the brain and board see it like any other report. | Decided |
| D3 | Record writes | A rule in `virtual-administrator` §3: framework records (activity log, board, attention list, profile-change log, ideas doc) are written only with the Edit/Write tools or PowerShell — never through bash (`echo`, `printf`, heredoc, `sed`). Paths stay Windows-native with backslashes. No normalization, no post-write check. | The loss is a bash escape artifact; banning the vector fixes the cause without changing the records' convention. | Decided |
| D4 | Follow-up capture | `repo-analysis` §2's artifact composition gains an optional **Follow-ups** subsection — actions that belong to the target repo, one per line, each naming its target (file:line or component). Captured in the report only: nothing routes them at ingestion; the report and its vault note are the record. | User direction ("capture in the report only"); keeps the master out of cross-repo writes and adds no admin duty. | Decided |
| D5 | Relationship to I-019 | Separate. D1's evidence check ("master close-out present for session X since T?") is stated so I-019's reconciliation can adopt it later; I-019 stays its own idea. | I-019 is a larger lifecycle redesign; coupling would stall this batch. | Decided |

## Implementation

- [x] `.claude\skills\virtual-agent-bootstrap\SKILL.md` §2 — the refusal
      with evidence (D1) and the in-session takeover with the reconstructed
      report (D2)
- [x] `.claude\skills\virtual-administrator\SKILL.md` §3 — the record-write
      rule (D3)
- [x] `Tools\user\skills\repo-analysis\SKILL.md` §2 "The artifact" — the
      optional Follow-ups subsection (D4); re-deploy to
      `~\.claude\skills\repo-analysis\` SHA256-verified; profile-change-log
      row for the deployment

### Docs (at merge)

- [x] `Docs\virtual-agent-guide.md` "It is a singleton" bullet — refusal shows
      evidence; tell the new session the old one is gone instead of deleting
      the lock
- [x] `Docs\virtual-agent-design.md` "Session model" — one sentence on the
      evidence refusal and reconstructed close-out
- [x] `README.md` — check the lock line (line ~87); change only if it
      describes the takeover
- [x] `Docs\virtual-agent-ideas.md` — I-023 to Done (cs017)

## Validation

- [x] Dry-run the D1 evidence against the `28b8b5dd` case: transcript
      last-write age and inbox search produce the evidence the refusal would
      show
- [x] Deployed `repo-analysis` SHA256 matches canonical
- [x] `verify-skills.ps1` (if present) passes

## Acceptance

Minion verification closes the work (Q6): the Validation checks above are the
receipt. No user-side hold.

## Open questions

1. ~~**Abandoned-session detection**~~ Resolved: keep refusing, show evidence
   (D1).
2. ~~**The rebuilt close-out**~~ Resolved: inbox report marked
   `reconstructed: true`, built on the user's in-session word (D2).
3. ~~**Record writes**~~ Resolved: rule only (D3).
4. ~~**Follow-up routing**~~ Resolved: captured in the repo-analysis report
   only (D4).
5. ~~**I-019 relationship**~~ Resolved: separate (D5).
6. ~~**Acceptance**~~ Resolved: minion verification closes.
