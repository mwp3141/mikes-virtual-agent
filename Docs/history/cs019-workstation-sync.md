# cs019 — Session-bound workstation sync

> **Status:** Closed 2026-11-30 — accepted on the user's close direction (2026-11-30) — branch `main` (direct-to-main, the cs009 D8 precedent)

**Addresses:** [I-025](../virtual-agent-ideas.md#i-025--session-bound-workstation-sync-git-pull-at-startup-push-at-shutdown-a-host-stamped-lock-visible-across-machines)

**Sources:** I-025 (minted 2026-11-28 on the user's direction). No board task.

**Plan:** [cs019-workstation-sync-plan.md](cs019-workstation-sync-plan.md)

## Overview

Today the workstation move is manual: `pullagent` before the first start on a
machine, `pushagent` after the last shutdown. The session lock lives in the
gitignored `.state\`, so it never leaves the machine, and keeping to one
machine at a time is up to the user. This CS ties the sync to the master
session's startup and shutdown and sends the lock through the remote. A
second workstation then sees "held by <host> since <time>" and refuses.

- **In scope:**
  - Startup pull (`virtual-agent-bootstrap` §3) before the lock step.
  - Shutdown push (§4) after the session report and the lock clear.
  - A `host` field in the lock, named in refusal evidence and in
    `sync-workstation.ps1`'s lock guard.
  - The lock committed and pushed after the claim; cleared in the final push.
- **Out of scope:**
  - Minion sessions: they claim no lock and run no sync.
  - Concurrent use of two workstations: still not supported. This CS makes a
    violation visible; it doesn't make it safe.
  - `.state\recent-workspaces.json` stays per machine.

## Design changes

- **D1 — The lock file is tracked alone (Q1).** `.gitignore` changes
  `.state/` to `.state/*` plus `!.state/session-lock.json`. The path doesn't
  change, so no skill or script reference moves.
  `.state\recent-workspaces.json` stays ignored and per machine.
- **D2 — The lock records `host` (the idea).** Lock shape:
  `{ session_id, started, host }` (`host` = `$env:COMPUTERNAME`). The live
  master already writes `host`, so §2 now requires it. A lock without `host`
  is read as "unknown host (pre-cs019 lock)" and is otherwise valid.
- **D3 — `sync-workstation.ps1` gains a session mode and a `Claim`
  direction.**
  - `-Direction In|Out|Claim` and a `-Session` switch. Without `-Session`,
    manual use (`pullagent`/`pushagent`) keeps today's interactive,
    refusing behavior, but it names the lock's host.
  - **In, manual:** refuses on a local lock, naming its host and start time,
    and refuses on a dirty tree. Otherwise it fetches, follows the branch,
    and pulls. If the pull brings in a lock, it refuses ("held by <host>
    since <time>") before running setup.
  - **In -Session** (bootstrap §3, before the lock step): never refuses,
    because §2 owns the lock decision. A local lock is reported, not refused.
    A **dirty tree** produces a warning: the pull is skipped and the session
    continues on the local copy, leaving the stranded work alone (Q4). If
    the **remote can't be reached** or the fast-forward fails, the script
    warns and continues on the local copy. After the pull it runs
    `setup-workstation.ps1 -FromSync`, and setup problems are warnings. It
    reports any lock present after the pull. Exit 0 except when there's no
    repository. Skills changed by the pull take effect from the next session,
    not this one.
  - **Claim** (bootstrap §2, right after the lock is written): stages the
    lock and commits only that path (`git commit -- .state/session-lock.json`)
    as `sync: claim <host> <utc>`, then pushes the branch. If the push fails,
    it warns that the claim was committed locally but other machines can't
    see it, and still exits 0 (Q3). The shutdown push carries the claim
    later. The pathspec commit leaves other dirty files out of the claim.
  - **Out -Session** (bootstrap §4, after the report is posted and the lock
    cleared): no prompt. Any `claude` processes beyond the session itself
    (count minus one) produce a warning, then the script commits everything
    as `sync: depart <host> <utc>`, which includes the lock deletion, and
    pushes (Q2). A minion that's still writing gets its files into the next
    push. If the push fails, it warns loudly and exits 1. The shutdown has
    already completed by then.
- **D4 — Bootstrap §2: cross-host lock evidence (the idea, Q6, Q8).**
  - The refusal evidence names the lock's host.
  - When the host differs from this machine, the transcript-age line reads
    "not visible from this host (held on <host>)" and doesn't report an age.
    The close-out check still runs, because master reports travel through
    the remote.
  - Takeover on the user's word is still allowed across hosts. The
    reconstructed report's **What was lost** section states that <host>'s
    unpushed work isn't visible from here.
  - Staleness keeps the 24-hour default for any host. Replacing a lock from
    another host says which host it was and that its unpushed work may be
    stranded there.
- **D5 — Bootstrap §3 and §4 bind the sync.**
  - §3 gains step 0: `sync-workstation.ps1 -Direction In -Session`, before
    step 1 (the lock).
  - §2's write step is followed by `-Direction Claim`.
  - §4 gains a step after the lock clear: `-Direction Out -Session`. A
    failed push is reported loudly in the close-out report (step 4), and the
    shutdown still completes. Recovery is a manual `pushagent`.
- **D6 — One extra commit per session (Q5).** `sync: claim` at startup. The
  clear rides the existing `sync: depart`.
- **D7 — Stranded work is an accepted limit (Q6).** A crashed session's
  uncommitted work stays on its machine until the user goes back there. The
  cross-host refusal (D4) is the detection: a pushed lock with no matching
  close-out.
- **D8 — The aliases become the manual fallback (Q9).** `pullagent` and
  `pushagent` stay, still interactive and now host-aware. The normal move
  becomes `goodbye` on one machine and `runagent` on the next. The aliases
  are for recovery: a failed shutdown push, or a sync without starting the
  agent.
- **D9 — Cutover.** The running master loaded the old skill. Until its
  `goodbye`, the old shutdown applies: lock cleared, no automatic push, and
  the user runs `pushagent` as today. If the live lock is swept into an
  admin commit before then, that's harmless, because the depart commit
  records its deletion. The new behavior starts with the next master
  session. This CS doesn't touch the live lock.

## Implementation

Executed per the [plan](cs019-workstation-sync-plan.md).

- [x] `.gitignore` — D1.
- [x] `Tools\scripts\sync-workstation.ps1` — D3, plus the host-named lock guard.
- [x] `.claude\skills\virtual-agent-bootstrap\SKILL.md` §2-§4 — D2, D4, D5.
- [x] `Tools\user\shell\profile.ps1` — alias comments only (D8).

> **Delivered — awaiting user acceptance** (2026-11-28): implementation and sandbox
> validation done on `main`; stage 6 (Docs at merge, I-025 Done, archive) waits for the
> receipt in Acceptance.

## Validation

- [x] Sandbox test (`build\migrations\cs019\test-sync-workstation.ps1`): a
  bare remote and two clones, with `COMPUTERNAME` overridden per clone to
  fake two hosts. Cases:
  1. In -Session on a clean tree pulls.
  2. Claim commits only the lock and pushes.
  3. Manual In on clone B refuses with "held by HOST-A".
  4. In -Session on clone B reports the lock and exits 0.
  5. Out -Session on A pushes the depart commit and the lock deletion.
  6. B's In then pulls a lock-free tree.
  7. In -Session on a dirty tree warns, skips the pull, and exits 0.
  8. Claim and In -Session against an unreachable remote warn and exit 0.
  9. Out -Session with an unreachable remote exits 1 loudly.
- [x] Parse check of the edited script.
- [x] `git check-ignore` confirms the lock is tracked and recent-workspaces is ignored.

## Acceptance

**Receipt (2026-11-30):** met on MIKES-WIN11. Every master cycle on 2026-11-30 pulled at startup (`In -Session`), pushed its claim (for example `8411ddb`), and at `goodbye` pushed the depart commit with the lock cleared (for example `5fbffbd`). The user accepted on that evidence and directed the close. No cross-host refusal was observed; the other workstations are not set up yet.

User-side (Q10). Stage 5 ends at **delivered — awaiting user acceptance**.
**Receipt:** one real master cycle on a workstation: startup pulls and
pushes the claim, and `goodbye` pushes the depart commit and clears the
lock. The user reports it in a session, or the master's pass ingests it.
A cross-host refusal seen on a second machine is welcome but not required,
because the other workstations aren't set up yet.

## Docs (at merge)

- [x] README — the workstations paragraph and the `pullagent` / `pushagent` lines.
- [x] `Docs\virtual-agent-guide.md` §10 (and the §8 one-workstation note) — automatic sync, the lock that travels between machines, the aliases as fallback.
- [x] `Docs\virtual-agent-design.md` — the workstation-move lines (startup/shutdown sync, tracked lock).
- [x] `Docs\virtual-agent-ideas.md` — I-025 Done.

## Open questions

1. ~~**Lock location.**~~ Resolved: track `.state\session-lock.json` alone; recent-workspaces stays ignored (D1).
2. ~~**Running minions at shutdown.**~~ Resolved: session-mode Out reports and pushes anyway; manual keeps the prompt (D3).
3. ~~**Offline claim.**~~ Resolved: claim locally, warn (D3).
4. ~~**Dirty tree at startup.**~~ Resolved: warn, skip the pull, continue to §2 on the local copy (D3).
5. ~~**Commit noise.**~~ Resolved: accept one `sync: claim` commit per session (D6).
6. ~~**Stranded work.**~~ Resolved: accepted limit; the cross-host refusal is the detection; takeover across hosts allowed with a stated loss (D4, D7).
7. ~~**Branch name.**~~ Resolved: direct to `main` (status line).
8. ~~**Foreign-host staleness.**~~ Resolved: same 24-hour rule; name the host on replacement (D4).
9. ~~**Aliases.**~~ Resolved: kept as manual fallback (D8).
10. ~~**Acceptance.**~~ Resolved: the user's receipt after a real cycle (Acceptance).
