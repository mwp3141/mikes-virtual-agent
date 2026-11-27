# cs017 plan — admin-loop reliability

**Goal:** implement [cs017](cs017-migrate-isolated-env.md) D1–D4: evidence in
the master lock refusal, the reconstructed close-out on takeover, the
record-write rule, and the repo-analysis Follow-ups subsection.

**Architecture:** skill-text edits only — two repo-local skills
(`.claude\skills\`), one canonical user skill (`Tools\user\skills\`) re-deployed
to `~\.claude\skills\`, plus current-state docs. No code.

**Stack:** Markdown skills; PowerShell for deploy and SHA256 verification.

## Tasks

### Task 1 — virtual-agent-bootstrap §2 (D1, D2)

- File: `.claude\skills\virtual-agent-bootstrap\SKILL.md`
- [x] Replace the "On startup, before claiming the role" bullet: refuse a
      live lock, showing session id, start time, master close-out present
      since start (inbox root and `processed\`), and transcript last-write
      age; tell the user to say so in-session rather than delete the lock.
- [x] Add a "Takeover on the user's word" bullet: take the lock, post the
      reconstructed report (`reconstructed: true`, activity-log lines and
      commits in the window, What was lost); the startup pass ingests it;
      manual deletion skips recovery; the check is reusable by I-019.

### Task 2 — virtual-administrator §3 (D3)

- File: `.claude\skills\virtual-administrator\SKILL.md`
- [x] Add a "Write records safely" paragraph under §3: Edit/Write or
      PowerShell only for the activity log, board, attention list,
      profile-change log, and ideas doc; never bash; backslash paths.

### Task 3 — repo-analysis §2 (D4) and deploy

- File: `Tools\user\skills\repo-analysis\SKILL.md`
- [x] In "The artifact", add the optional Follow-ups subsection (target-repo
      actions, one per line, each naming its target; report-only, nothing
      routes them).
- [x] Copy to `~\.claude\skills\repo-analysis\SKILL.md`; verify SHA256 equal.
- [x] Append a `Docs\profile-change-log.md` row.

### Task 4 — validation

- [x] Dry-run D1 evidence for `28b8b5dd` (transcript age, inbox search).
- [x] Run `Tools\scripts\verify-skills.ps1` if present.

### Task 5 — close (stage 6)

- [x] Docs (at merge) checklist from the CS.
- [x] I-023 to Done; CS and plan to `Docs\history\`; regenerate the index
      (`Tools\scripts\materialize-history.ps1 -IndexOnly`).
- [x] Commit only cs017's files/hunks on `migrate-isolated-env`.

## Execution handoff

Executed inline by this minion (`executing-plans` shape, one batch): bounded,
known edits, the whole plan held in context. The traceability line is
reported in the close-out for the master's activity log (minions do not
write the log).
