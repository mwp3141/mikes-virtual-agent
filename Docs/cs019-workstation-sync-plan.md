# cs019 Session-bound workstation sync Implementation Plan

> **For the executing session:** this plan is executed by a spawned minion
(cs003 D12): the minion loads the plan and routes internally per its SDLC
table — `subagent-driven-development` (dispatch-per-task with two-stage
review) or `executing-plans` (batched with checkpoints) — inside its own
session. This plan's authoring minion executes it (`executing-plans`, one batch).

**Goal:** Bind the workstation sync to the master session's lifecycle and send a host-stamped session lock through the remote ([cs019](cs019-workstation-sync.md)).

**Architecture:** `sync-workstation.ps1` gains a non-interactive, non-refusing `-Session` mode and a `Claim` direction. The bootstrap calls In -Session before the lock step, Claim after writing the lock, and Out -Session after clearing it. `.gitignore` tracks only the lock in `.state\`.

**Tech Stack:** PowerShell 7, git.

---

### Task 1: Sandbox test first (TDD)

**Files:**
- Create: `build\migrations\cs019\test-sync-workstation.ps1`

**Step 1:** Write the test. It builds a bare remote plus clones A and B
under `$env:TEMP`. Each clone gets the real `.gitignore`, a stub
`Tools\scripts\setup-workstation.ps1` (`exit 0`, so the real setup never
runs), and `inbox\internal\`. The test runs the real script through
`pwsh -NoProfile -File <script> -RepoPath <clone>` with `COMPUTERNAME`
set to `HOST-A` or `HOST-B` for each call, and asserts on exit codes,
output, and git state. Cases (the CS Validation list, plus 6 below):

1. A `In -Session`, clean → exit 0, "In done".
2. A writes the lock (`host: HOST-A`) and an unrelated dirty file, then runs `Claim` → exit 0. HEAD touches only `.state/session-lock.json`, subject `sync: claim HOST-A …`, and the remote equals A.
   - `git check-ignore`: the lock is not ignored; `.state/recent-workspaces.json` is.
3. B manual `In` → exit 1, output has "held by HOST-A". The lock pulled into B is by design.
4. B `In -Session` (lock from a foreign host present locally) → exit 0 and a warning naming HOST-A.
5. A deletes the lock, then `Out -Session` → exit 0. Subject `sync: depart HOST-A …`, the lock is absent from HEAD, and the remote equals A.
6. B manual `In` while a foreign-host lock is present locally → it doesn't refuse before the pull (the lock isn't this host's), pulls the deletion → exit 0, lock gone.
7. B dirty, `In -Session` → exit 0, "skipping the pull", HEAD unchanged.
8. A's origin points to a missing path. `Claim` → exit 0, "not pushed"; `In -Session` → exit 0, "continuing on the local copy".
9. A deletes the lock, `Out -Session` → exit 1, "PUSH FAILED".

**Step 2:** Run `pwsh -NoProfile -File build\migrations\cs019\test-sync-workstation.ps1`.
Expected: FAIL. `Claim` and `-Session` don't exist yet, so the parameter
binding errors.

### Task 2: `.gitignore` (D1)

Replace `.state/` with `.state/*` and `!.state/session-lock.json`, keeping the comment.

### Task 3: `sync-workstation.ps1` (D3)

**Files:** Modify `Tools\scripts\sync-workstation.ps1` (rewrite in place).

- Param: `-Direction In|Out|Claim`, `[switch]$Session`, `-RepoPath` unchanged. `$hostName = $env:COMPUTERNAME` (never `$host`, which is a PowerShell automatic variable).
- `Get-Lock` returns `$null`, or `{ Host, Summary }` where the summary is
  "held by <host> since <started> (session <id>)". A missing host reads
  as "unknown host (pre-cs019 lock)"; an unreadable file counts as held.
- **In:**
  - A lock before the pull: manual mode refuses only when the lock's host
    is this host (or unknown). A lock from another host is reported and the
    pull goes ahead, which fixes case 6. Session mode always reports and
    continues.
  - Dirty tree: manual mode refuses; session mode warns, skips the pull,
    and exits 0.
  - Fetch, branch follow, and `pull --ff-only` share one `try`. Manual mode
    rethrows on failure; session mode warns "continuing on the local copy"
    and exits 0.
  - A lock after the pull: manual mode refuses with the host before setup;
    session mode warns.
  - Then setup. A setup failure is exit 1 in manual mode and a warning in
    session mode.
- **Claim:**
  - Refuses if there's no lock.
  - Runs `git add -- .state/session-lock.json` and, if anything was staged,
    `git commit -m "sync: claim <host> <utc>" -- .state/session-lock.json`.
  - Pushes inside a `try`. On failure it warns "committed locally but not
    pushed" and exits 0.
- **Out:**
  - Refuses on a lock present, naming its host.
  - Session mode warns about claude processes beyond the session itself
    (`count - 1`) and never prompts. Manual mode keeps the prompt.
  - Commit as today. A failed push in session mode warns "PUSH FAILED" and
    exits 1; manual mode rethrows.
- Update the header comment: the modes, the tracked lock, and cs019.

**Step:** Parse-check (`[System.Management.Automation.Language.Parser]::ParseFile`), then rerun the Task 1 test. Expected: all cases PASS.

### Task 4: Bootstrap skill (D2, D4, D5)

**Files:** Modify `.claude\skills\virtual-agent-bootstrap\SKILL.md` §2-§4.

- §2:
  - The lock shape gains `host`.
  - The refusal evidence names the host. When it's a different host, the
    transcript-age line reads "not visible from this host (held on
    <host>)".
  - Cross-host takeover is allowed; **What was lost** names the other
    host's unpushed work.
  - Staleness: replacing a lock from another host names that host and the
    possibly stranded work.
  - The write step is followed by `sync-workstation.ps1 -Direction Claim`.
    A push failure is a warning, not a refusal.
  - The lock is tracked (cs019); clearing it is a deletion that the depart
    commit records.
- §3: a new step 0 runs `sync-workstation.ps1 -Direction In -Session` before the lock (warn and continue). Pulled skill changes apply next session.
- §4: a new step after the lock clear runs `-Direction Out -Session`. A failed push is reported loudly in step 4's report and the shutdown completes; recovery is `pushagent`.

### Task 5: Profile comments (D8)

Update `Tools\user\shell\profile.ps1`: the comments above `pull-virtual-agent` and `push-virtual-agent` call them the manual fallback (startup and shutdown sync automatically, cs019). Code unchanged.

### Task 6: Verify and commit

- Rerun the test and the parse check (`verification-before-completion`).
- Tick the CS Implementation and Validation boxes.
- Commit on `main`, with no push: `cs019: session-bound workstation sync - tracked host-stamped lock, session-mode sync, bootstrap binding`. Don't stage `.state\session-lock.json` (the live master holds it) or the unrelated inbox item.

Docs (at merge) and the idea's Done marking wait for the acceptance receipt (stage 6, run by the master's pass).
