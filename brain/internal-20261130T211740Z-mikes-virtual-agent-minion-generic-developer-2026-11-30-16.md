---
tags:
  - session-record
project: mikes-virtual-agent
session: minion-generic-developer-2026-11-30-16
captured: 2026-11-30T21:17:40.164Z
agent: claude-code
source: inbox/internal/processed/internal-20261130T211740Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-16.md
workspace: "[[mikes-virtual-agent]]"
---


# cs020 (I-026): tracking open work with its SDLC stage, from CS through delivery

## Request

Launched as the `generic-developer` minion on `mikes-virtual-agent` (`main`).
The task was to create the change spec for I-026 as cs020 and refine it with
the user to Final, then stop at the stage-3 gate. The user accepted it to
proceed ("accepted, proceed") and then directed execution in this same
session ("you are the developer minion").

## Work performed

**CS and plan:**
- `Docs\cs020-track-open-work.md`: created as a Draft and grilled to Final,
  with all 12 questions resolved and accepted to proceed on 2026-11-30.
- `Docs\cs020-track-open-work-plan.md`: written with `writing-plans`.
- I-026 gained its `> **In progress:** cs020` pointer.

**Execution:** done with `executing-plans`, as 10 commits on `main`
(`3e5323a`..`a7df00e`), none pushed:
- `Docs\virtual-agent-owned-repos.md`: the new owned-repos registry. It is
  seeded with three repos: kreature has 10 stage-1 ideas, hogwarts has 10,
  and this repo has I-019.
- `Tools\scripts\survey-open-work.ps1`: the guarded, read-only drift check.
  `Tools\scripts\test-survey-open-work.ps1` is its fixture harness, at 21/21
  PASS.
- **Skill edits:**
  - `virtual-session-collector`: the **Tracked work** section.
  - `board-manager`: the `Source:`/`Stage:` lines and the CS-task
    auto-create exception.
  - `virtual-administrator`: §2 step 5 (apply Tracked work), §2 step 6 (run
    the drift check in-process), and §5 (stage on attention lines).
  - `virtual-agent-bootstrap` §3 step 5: the tracked-work lines.
  - `portable-docs` and `portable-sdlc`: the Delivered status value and the
    stage-tracking entry.
- Deployed the changed skills. `verify-skills` is GREEN.
- CS status is now **Delivered — awaiting user acceptance**.

## Decisions

All decisions are the user's (2026-11-30); D1–D8 and Q1–Q12 in the CS hold
the full set.
- Scope is every owned repo.
- Stage-1 ideas appear as one summary line per repo, in the registry and
  the startup report, not on the attention list.
- Each open CS gets an automatic board task with `Source:` and `Stage:`
  lines.
- **The record is static and lives in this repo.** The user's concern was
  that clones on other workstations will be stale or inconsistent, so the
  record is the registry plus the board, updated from close-out Tracked
  work lines and the user's word. Stages only advance.
- Clones are read only by the guarded drift check. It reads a clone only
  when it is clean, on the default branch and equal to its upstream, and it
  reports differences without applying them.
- `portable-docs` gains a fixed `Delivered — awaiting user acceptance`
  status.
- Acceptance is user-side.
- The user rejected the agent's "clone sync" Follower: it isn't a
  requirement, and was removed.

## Board items

None touched. Minions don't write the board. The cs020 task comes from the
Tracked work line below.

## Tracked work

- mikes-virtual-agent cs020 — stage 5 Finish (Delivered, awaiting user acceptance; addresses I-026)

## Follow-ups

- **User acceptance test (stage-5 hold):** restart the master so the
  changed skills load. Its startup pass should:
  - ingest this post;
  - create the cs020 task in In Review, with `Source:` and `Stage:` lines;
  - add the "stage 5: Delivered, awaiting your acceptance" attention line;
  - run the drift check (`& .\Tools\scripts\survey-open-work.ps1`);
  - show the per-repo stage-1 lines in the report.

  The user's word closes cs020. Stage 6 belongs to the master
  (`virtual-administrator` §6): fold the Docs-at-merge items into the
  design doc and guide, mark I-026 Done, archive the CS and plan, and write
  the traceability line.
- Attention list: the "I-026 scope" Decide item is answered (all owned
  repos) and can be cleared.
- The master's uncommitted admin changes (board, brain, logs, inbox) were
  left untouched. Until they're committed, the drift check skips this repo
  as `dirty tree`, which is expected behavior.

## Open questions

None for cs020. Deviations from the plan, both recorded in the CS:
- The drift check must run in-process. A `pwsh -File` child returns text,
  not row objects. Fixed in the skill and the script header.
- This repo's stage-1 line was seeded from this working tree, because the
  guard skipped the dirty clone.
