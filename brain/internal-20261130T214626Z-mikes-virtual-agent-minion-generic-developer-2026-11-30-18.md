---
tags:
  - session-record
project: mikes-virtual-agent
session: minion-generic-developer-2026-11-30-18
captured: 2026-11-30T21:46:26.532Z
agent: claude-code
board-keys:
  - T-002
source: inbox/internal/processed/internal-20261130T214626Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-18.md
workspace: "[[mikes-virtual-agent]]"
---


# cs020 rework (D9): open work reported one row per item, delivered again

## Request

Launched as the `generic-developer` minion on `mikes-virtual-agent`
(`main`, clean) to rework cs020 after the user rejected it at the stage-5
acceptance hold. The brief was `.state\cs020-rework-brief.md`. The startup
report showed open work as counts and bare id lists. The user wants one row
per open item (Repo | Number | Short description | Status), and asked for
the survey's loose stage-1 parse to be fixed too.

## Work performed

Six commits on `main`, `bd169bd`..`829db72`, **not pushed**: `main` is
ahead of origin by 6. They go up with the next cs019 sync.

- `Docs\cs020-track-open-work.md` (`bd169bd`, `829db72`): records the
  rejection, adds the new decision D9 and open questions Q13–Q14, and adds
  a Rework checklist and an updated Acceptance test. Status went to
  Implementing, then back to `Delivered — awaiting user acceptance`.
- `Tools\scripts\test-survey-open-work.ps1` (`42b8876`, red): new fixtures
  for the Open work table, the strict Number cell, the demotion-note
  regression, and registry/board consistency.
- `Tools\scripts\survey-open-work.ps1` (`c522236`, green):
  - reads both registry tables;
  - takes the recorded stage-1 set only from Open work rows whose Number
    is exactly `I-###` and whose Status is exactly `Open, stage 1`;
  - reports malformed rows as Item `malformed` and never counts them;
  - the stage-1 drift row shows ids, not counts;
  - new `registry/board` rows compare each CS's Open work row with its
    board task, with no clone needed;
  - still read-only.
- `Docs\virtual-agent-owned-repos.md` (`bd23b9e`): the Stage 1 column is
  gone. A new **Open work** table is seeded with I-019, I-026 and cs020,
  with the format rules stated above the table.
- Skills (`b9f2728`):
  - `virtual-administrator` §2: Tracked work updates the Open work table.
    Open work is always reported as the full table, including on demand
    ("how many ideas and CSs are open"), and a count never replaces it.
    Explains how to handle `malformed` and `registry/board` drift rows.
  - `virtual-agent-bootstrap` §3 step 5: the tracked-work lines become the
    open-work table, full and never compressed.
  - `board-manager` §1: names the Open work row that pairs with a CS task.
  - `portable-sdlc`: the stage-tracking paragraph.
  - `virtual-session-collector`: Tracked work lines now carry a short
    description.
- Verification:
  - harness 26/26 PASS;
  - `deploy-user.ps1`, then `verify-skills.ps1`: `Result: GREEN`;
  - live drift check: kreature and hogwarts `stage-1` read `none` /
    `none` with `Differs` False, so the "(I-001…I-019 demoted)" miscount
    is gone;
  - the cs020 row agrees with board T-002;
  - this repo was skipped as "4 ahead" (the unpushed commits);
  - both clones were unchanged.

## Decisions

- **D9:** every open-work report is one row per open numbered idea or CS,
  with columns Repo | Number | Short description | Status. It replaces
  D2's per-repo summary line and D1's Stage 1 column.
- **Q13 (user):** open-bucket lines are not rows. Only numbered ideas and
  CSs appear, and the bucket keeps its I-009 line.
- **Q14 (left to me):** the titles are **recorded in the registry's Open
  work table**, not read from the clones at report time. Reading the clones
  would bring back the clone dependency that D1 and Q12 removed, and a
  skipped clone would leave its rows untitled.
- **The stage-1 parse is strict** (the bug fix): the Number cell is exactly
  `I-###` or `cs###`, and anything else is reported as malformed.
- **A CS has two records** (its Open work row and its board `Stage:`
  line), so the drift check now compares them.

## Board items

- **T-002** (cs020): the board was not touched by this session. It now
  needs to go from stage 4 to stage 5 and from In Progress to In Review,
  per the Tracked work line below.

## Tracked work

- `mikes-virtual-agent cs020 Track open ideas and change specs with their SDLC stage — stage 5 Finish (rework per D9 delivered, awaiting user acceptance; 829db72)`

The Open work row for cs020 still says `Stage 4, Implementing`. Applying
the line above should change it to `Stage 5, Delivered, awaiting
acceptance`, together with T-002's `Stage:`. Until both change, the drift
check shows no mismatch, because they agree at stage 4.

## Follow-ups

- Run the next master pass with the redeployed skills. The startup report
  should show the open-work table: I-019, I-026 and cs020, one row each.
- The user's acceptance test is in the CS's Acceptance section. If the user
  accepts, run stage 6 for cs020: the Docs (at merge) items, I-026 to Done,
  and its Open work row removed.
- Push the six commits (the cs019 sync).

## Open questions

- None.
