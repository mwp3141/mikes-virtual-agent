---
tags:
  - session-record
project: mikes-virtual-agent
session: minion-generic-developer-2026-11-28-7
captured: 2026-11-29T00:06:54.639Z
agent: claude-code
source: inbox/internal/processed/internal-20261129T000654Z-mikes-virtual-agent-cs019.md
workspace: "[[mikes-virtual-agent]]"
---


# cs019: session-bound workstation sync (I-025). Delivered, awaiting user acceptance

## Request

Take I-025 (session-bound workstation sync with a host-stamped lock that
every machine can see) through the standing routing in
`virtual-agent-bootstrap` §5: create the CS from the idea, grill it to
Final with the user, write the plan, and implement per portable-sdlc. Don't
modify `.state\session-lock.json`.

## Work performed

- **cs019 created and grilled to Final.** It's in
  `Docs\cs019-workstation-sync.md`. The grill had 10 questions, all
  answered, and the CS was accepted to proceed on 2026-11-28. I-025 is
  marked **In progress**.
- **Plan:** `Docs\cs019-workstation-sync-plan.md`.
- **Implementation:** commit `0321bba` on `main`, not pushed.
  - `.gitignore`: `.state/*` plus `!.state/session-lock.json`. The lock is
    the only tracked file in `.state\`.
  - `Tools\scripts\sync-workstation.ps1`:
    - New `-Session` mode: never prompts, and warns and continues instead
      of refusing.
    - New `-Direction Claim`: commits only the lock as
      `sync: claim <host> <utc>` and pushes it.
    - The lock guard now names the host.
    - Manual In no longer refuses on a lock pulled from another host,
      which would otherwise have blocked that machine from ever pulling
      the lock's deletion.
  - `.claude\skills\virtual-agent-bootstrap\SKILL.md`:
    - §3 gains step 0, the pull (`In -Session`).
    - §2: the lock shape gains `host`. Writing the lock is followed by
      `Claim`. The refusal evidence names the host, and on another host
      the transcript age reads "not visible from this host". Cross-host
      takeover is allowed and states what was lost. A stale lock from
      another host names that host.
    - §4 gains step 4, the push (`Out -Session`). A failed push is
      reported loudly and the shutdown still completes. The old step 4 is
      now step 5, and the board-review reminder reference was updated.
  - `Tools\user\shell\profile.ps1`: alias comments only.
    `pullagent`/`pushagent` are now the manual fallback.
- **Validation:** `build\migrations\cs019\test-sync-workstation.ps1` uses a
  bare remote and two clones, with `COMPUTERNAME` overridden to fake two
  hosts. All 12 cases pass, and the script parse-checks clean.

## Decisions (grill, 2026-11-28)

- Q1: track `.state\session-lock.json` alone. `recent-workspaces.json`
  stays per machine.
- Q2: session-mode Out warns about other claude processes, then pushes
  anyway.
- Q3: if the remote can't be reached, claim locally with a warning.
- Q4: on a dirty tree at startup, warn, skip the pull, and continue to §2
  on the local copy.
- Q5: accept one `sync: claim` commit per session. The clear rides
  `sync: depart`.
- Q6: stranded work is an accepted limit. The cross-host refusal is the
  detection, and takeover across hosts is allowed with the loss stated.
- Q7: work goes direct to `main`.
- Q8: the same 24-hour staleness rule applies to any host, and replacing a
  lock names its host.
- Q9: the aliases stay as the manual fallback.
- Q10: acceptance is user-side: one real master startup and `goodbye`
  cycle.

## Board items

None. I-025 has no board task.

## Follow-ups

- **Awaiting user acceptance (stage 5 hold).** Add "cs019: awaiting your
  acceptance" to the attention list.
  - Receipt: one real master cycle on a workstation. Startup pulls and
    pushes the claim; `goodbye` pushes the depart commit and clears the
    lock. A cross-host refusal seen on a second machine is welcome but not
    required.
  - On the receipt, the master's pass runs stage 6:
    - Docs at merge: the README workstations lines, guide §10 and the §8
      one-workstation note, the design doc's workstation lines.
    - Mark I-025 Done.
    - Delete `build\migrations\cs019\`.
    - Move the CS and plan to `Docs\history\` and regenerate the index.
    - Write the traceability line.
- **Cutover (CS D9).**
  - This running master session loaded the old bootstrap. Its `goodbye`
    clears the lock without pushing, so run `pushagent` afterwards as
    today.
  - The new behavior starts with the next master session.
  - Since the `.gitignore` change, the live lock shows as untracked
    (`?? .state/`). If an admin `git add -A` sweeps it into a commit,
    that's harmless: the depart commit records its deletion.
  - The `setup-workstation` profile refresh applies the alias comment
    change at the next sync.

## Open questions

None for the design. Docs at merge are held for close per the
direct-to-main hold posture, so guide §10 and the README describe the
manual flow until the receipt.
