# cs020 — Track open ideas and change specs with their SDLC stage

> **Status:** Closed 2026-11-30 — accepted on the user's word ("open a minion to complete cs-020", master session, 2026-11-30); the rework-3 delivery (`295d04c`) stands as built — branch `main` (direct-to-main, the cs009 D8 precedent)

**Addresses:** [I-026](../virtual-agent-ideas.md#i-026--track-open-numbered-ideas-and-change-specs-on-the-board-or-attention-list-with-their-portable-sdlc-stage)

**Sources:** I-026 (numbered on the user's request 2026-11-30). No board task.

**Plan:** [cs020-track-open-work-plan.md](cs020-track-open-work-plan.md)

## Overview

Today an open numbered idea or an open CS in an owned repo is visible only in
that repo's ideas doc or CS file. The board and the attention list don't show
it unless someone created a task by hand: of 21 open numbered ideas across
the three owned repos on 2026-11-30, only hogwarts I-010 was reachable, and
only indirectly through T-001.

This CS makes every open idea and CS visible, along with its
`portable-sdlc` stage. The record lives **in this repo**: board tasks for
open CSs, and a static owned-repos registry for the repo list and each
repo's stage-1 ideas. cs019 syncs this repo with every master session, so
the record is the same on every workstation. Updates arrive through
minion close-outs, which also travel through this repo. The other repos'
clones are never the source of the record, because they aren't synced and
may be behind, on another branch, or dirty on any given workstation (user
concern, 2026-11-30). A guarded drift check compares the record against
clones it can confirm are current, and only reports what it finds.

- **In scope:**
  - The owned-repos registry (D1).
  - Per-repo stage-1 summary lines (D2).
  - A board task for each open CS, carrying its source and stage (D3).
  - Updates applied at ingestion from a close-out **Tracked work** section
    (D4).
  - Defined stages and their evidence (D5).
  - A fixed status spelling for Delivered (D6).
  - The guarded drift check (D7).
  - A one-time seed of the record (D8).
- **Out of scope:**
  - Unowned repos. They are read-only inputs, and nothing about them is
    tracked.
  - Candidates (unnumbered, scratch-grade) and bucket lines. The bucket
    already has its own startup line (I-009).
  - Writing to the owned repos. Neither the master nor the drift check
    writes there.
  - Syncing the other repos' clones. The record doesn't depend on them
    (D1, D4), so every owned repo is tracked without it.
- **Dependencies:**
  - ✅ The cs019 workstation sync, which carries `Docs\`, the board and the
    inbox across machines.
  - ✅ The `portable-docs` state markers (`**Open**`, `> **In progress:**`, the CS
    status callout).
  - ✅ The cs015 acceptance-to-proceed gate and the stage-5 hold.

## Design changes

| # | Decision | Status |
|---|---|---|
| D1 | A static owned-repos registry, `Docs\virtual-agent-owned-repos.md` | Decided |
| D2 | Stage-1 ideas get one summary line per repo, in the registry, the startup report and the board summary, not on the attention list | Decided |
| D3 | Each open CS gets a board task with `Source:` and `Stage:` lines, created without asking | Decided |
| D4 | Updates come from close-outs and the user's word, applied on every admin pass | Decided |
| D5 | Stages and their evidence | Decided |
| D6 | `portable-docs` gains the `Delivered — awaiting user acceptance` status value | Decided |
| D7 | `Tools\scripts\survey-open-work.ps1` is a guarded drift check: current clones only, reports and never applies | Decided |
| D8 | One-time seed from verified-current clones at implementation | Decided |
| D9 | Rework: open work is reported as one row per item (Repo, Number, Short description, Status), from an **Open work** table recorded in the registry; supersedes D2's summary line and D1's Stage 1 column | Decided |
| D10 | Second rework: the virtual agent tracks all open work in every owned repo; narrowed on the user's direction (Q15) to that alone | Decided |
| D11 | Every open item in every owned repo is a row: bucket lines and Candidates join numbered ideas and CSs; each repo gets a bucket sweep line; supersedes Q13 and D9's numbered-only rule | Decided; bucket and Candidate parts superseded by D12 |
| D12 | Third rework: bucket lines and Candidates are bucket content, not tracked or reported until the user pulls one out as a numbered idea; numbered ideas and CSs in every owned repo only | Decided |

- **D1 — The owned-repos registry (Q1, Q5, Q12).**
  `Docs\virtual-agent-owned-repos.md` is a `portable-docs` registry. It is
  the single source of truth for which repos are owned and tracked, with one
  row per repo:
  - repo name;
  - project prefix (`virtual-agent`, `kreature`, `hogwarts`);
  - local path;
  - remote;
  - default branch;
  - the stage-1 line (D2);
  - `Last confirmed` (date and source: close-out file, drift check, or
    user).

  The master writes it as an admin record (`virtual-administrator`,
  Edit/Write or PowerShell only, cs017 D3). A repo is added or removed only
  on the user's word. The derived-list and brain options are dropped: the
  user worried that a workstation's clones would be inconsistent
  (2026-11-30), and a static record in this repo doesn't depend on them.
- **D2 — Stage-1 summary lines (Q2, Q7).** Each registry row carries its
  repo's open numbered ideas that no CS addresses, e.g.:

  `10 open ideas at stage 1 — I-001, I-004, …`

  The startup report (`virtual-agent-bootstrap` §3 step 5) and the board
  summary repeat these lines. They don't go on the attention list, because
  stage-1 ideas aren't decisions the user owes. An idea gets individual
  tracking once a CS addresses it: the CS's task carries the stage, and the
  idea leaves its repo's stage-1 line.
- **D3 — A board task for each open CS (Q3, Q8).**
  - The master creates the task when a Tracked work entry first names the
    CS. This is a recorded `board-manager` §5 policy exception: an open CS
    is already the user's own decision.
  - The entry format (`board-manager` §1) gains two optional lines:
    - `- Source: <repo> cs###` (cross-project reference format)
    - `- Stage: <n> <name>`
  - Each stage change adds a dated note citing its source.
  - **Placement by stage:**
    - Stages 2–4: In Progress.
    - Stages 5–6: In Review.
    - Done stays the user's (board policy).
  - **Attention list:** two stages also get an attention line with the
    stage in the text:
    - "stage 2 → 3: Final, awaiting your acceptance to proceed"
    - "stage 5: Delivered, awaiting your acceptance"

    These are the existing `virtual-administrator` §5/§6 surfaces, now
    driven by the stored stage.
- **D4 — Updates come from close-outs and run on every admin pass (Q4,
  Q12).**
  - **The contract change:** the `virtual-session-collector` close-out
    contract gains an optional **Tracked work** section. Each line names an
    owned repo, an item (`cs###` or `I-###`) and what changed. Examples:
    - `home-lab-kreature cs003 — stage 2 Design (Draft created; addresses I-010)`
    - `home-lab-operations I-015 — opened at stage 1`
    - `home-lab-kreature I-008 — Done (cs003 closed)`
  - **Who writes it:** a minion that creates, advances or closes a CS, or
    opens, numbers or closes an idea, in an owned repo, writes the section.
    It's working in that repo's current clone, so the facts are first-hand.
  - **How the master applies it:** at ingestion (`virtual-administrator`
    §2), on every admin pass, the startup pass included:
    - it updates the board task (D3) and the registry row (D1, D2);
    - it stamps `Last confirmed` with the close-out's file name.
  - **The user's word** ("kreature cs003 is closed") is applied the same
    way, with source `user`.
  - **Two rules guard the record:**
    - **Stages only advance.** An update that would move a stage backward is
      flagged to the user, not applied.
    - **Out-of-order updates for the same item resolve by the stage they
      record,** not by arrival order.
- **D5 — Stages and their evidence (Q3).** Stages are what close-outs
  report and what the drift check reads:

  | Evidence | Stage | Surface |
  |---|---|---|
  | Idea `**Open**`, no `> **In progress:**` pointer | 1 Capture | registry stage-1 line (D2) |
  | CS status `Draft` | 2 Design | task, In Progress |
  | CS status `Final` with no `accepted to proceed` | 2 Design | task, In Progress, plus attention: acceptance to proceed |
  | CS `Final — accepted to proceed`, or a plan file with no checkbox checked | 3 Plan | task, In Progress |
  | CS status `Implementing`, or any plan checkbox checked | 4 Execute | task, In Progress |
  | CS status `Delivered — awaiting user acceptance` (D6) | 5 Finish | task, In Review, plus attention: acceptance |
  | CS in `docs\history\` (status `Closed`) | 6 Close | task, In Review; Done is the user's |

  `portable-sdlc` gains no new transition rules. Its cross-reference map
  names `board-manager` as the serving skill for stage tracking and
  `virtual-session-collector` as the source of Tracked work.
- **D6 — A fixed Delivered status (Q10).** `portable-docs`' CS status
  callout list becomes `Draft | Final | Implementing | Delivered — awaiting
  user acceptance | Closed`. `portable-sdlc` stage 5 says the hold is
  recorded with that status. CSs already in flight aren't re-spelled.
- **D7 — The guarded drift check (Q6, Q9, Q12).**
  `Tools\scripts\survey-open-work.ps1` reads the registry and checks each
  repo's clone before reading it:
  - the path exists;
  - `git fetch` succeeds;
  - the working tree is clean;
  - the checked-out branch is the registry's default branch;
  - HEAD equals the branch's upstream.

  A clone that fails any check is **skipped** and reported as a row with
  the reason, e.g. `kreature: skipped — 3 commits behind origin/main`.

  For clones that pass, the script applies the D5 rules to the files and
  prints a compact table: repo, item, recorded stage, observed stage, and
  differs flag. It **never writes**. It reports differences, and the master
  passes them to the user as drift ("the board says cs003 is at stage 4; the
  current kreature clone says stage 5"). They're applied only on the user's
  word, and never backward. It runs on every admin pass, after ingestion. A
  pass with no network skips every clone and says so. The master reads only
  the table (command-altitude). A CS on a feature branch is outside the
  check, because it only looks at the default branch. Close-outs cover that
  case.
- **D8 — The one-time seed.** At implementation the executing minion:
  - writes the registry's three rows;
  - fills each stage-1 line from that repo's clone, but only after the D7
    guard passes for it (a repo that fails the guard is seeded on the
    user's word instead);
  - writes cs020's own board task (stage 4, then 5 at delivery) as the
    first Tracked work entry, which tests the path on itself.
- **D9 — Rework: one row per open item (Q13, Q14).**
  - **Why:** the user rejected cs020 at the stage-5 hold (2026-11-30). The
    startup report showed counts and bare ID lists ("10 open — I-001,
    I-004, …"), which say nothing about the work. The user wants to see
    each open item. The rejection moved the board task back from stage 5
    to stage 4 on the user's word.
  - **The table.** Wherever open ideas and CSs are reported, the report is
    one row per item:

    | Repo | Number | Short description | Status |
    |---|---|---|---|

    - **Repo:** the owned repo, as named in the registry.
    - **Number:** exactly `I-###` or `cs###`, nothing else in the cell.
    - **Short description:** the idea or CS title, abbreviated.
    - **Status:** for an idea, `Open, stage 1` or `In progress, cs###`. For
      a CS, `Stage <n>, <status>`, e.g. `Stage 2, Draft`, `Stage 2, Final,
      awaiting acceptance to proceed`, `Stage 4, Implementing`, `Stage 5,
      Delivered, awaiting acceptance`.

    Only numbered ideas and CSs get rows. Open-bucket lines don't, and the
    bucket keeps its own startup line (I-009) (Q13).
  - **Where the titles come from: recorded in the registry (Q14).** The
    registry gains an **Open work** table in exactly this shape, and it is
    the source every report copies. Titles are not read from the clones at
    report time. That would bring back the clone dependency that D1 and
    Q12 removed, and a skipped clone would leave its rows untitled. The
    rows are kept current the same way as the rest of the record (D4).
    Close-out **Tracked work** lines now carry the item's short
    description, the master adds or updates the row at ingestion, and the
    row is removed when an idea is Done or Dropped or a CS closes at stage
    6. The board task stays until the user moves it to Done.
  - **Supersedes:** D2's per-repo summary line and D1's Stage 1 column.
    The repo table keeps one row per repo (identity, path, remote, default
    branch, `Last confirmed`). It no longer carries a Stage 1 cell, so a
    count can't stand in for the items.
  - **Surfaces:**
    - the startup report (`virtual-agent-bootstrap` §3 step 5), in full and
      never compressed, under the same policy as the board listing;
    - any on-demand question about what's open ("how many ideas and CSs are
      open"), answered with the table and not a count;
    - the board summary.

    Drift and skip rows from D7 follow the table as before.
  - **Fix: the stage-1 parse is strict.** The old drift check counted any
    `I-###` text in the Stage 1 cell, so a note such as "(I-001…I-019
    demoted)" read as two open ideas. The recorded stage-1 set is now only
    the Open work rows whose Number cell is exactly `I-###` and whose Status
    is exactly `Open, stage 1`. A row whose Number cell is anything else is
    reported as a malformed row and never counted.
  - **Registry and board consistency:** a CS has two records, its Open work
    row and its board task's `Stage:` line. The drift check compares them
    without reading any clone, so it runs even when every clone is skipped.
    It also reports a CS row with no board task, and a tracked board task
    with no row.

- **D10 — Second rework: track all open work, keep repos consistent, lose
  no decisions.**
  - **Why:** the user rejected cs020 a second time at the stage-5 hold
    (2026-11-30, master session 55805d1f). The user's words: "it is the
    virtual agents responsibility to keep track of work status in all owned
    repos. it is portable-sdlc's responsibility to maintain the repo in a
    consistent, reliable state." And: "fixing it so i don't need to ask
    again". The master found untracked work accumulating:
    - `home-lab-operations\Docs\hogwarts-ideas.md`: 11 open-bucket lines,
      "Last swept: never". `home-lab-kreature\docs\kreature-ideas.md`:
      about 10, also never swept. Most came from the 2026-11-30 demotion
      of the grandfathered ideas.
    - The I-009 bucket line watches only this repo's ideas doc; nothing
      prompts a sweep in the other owned repos.
    - hogwarts cs001's Follower F1 became an unnumbered Candidates entry
      ("Public edge: expose cybertotem.net") at close, though
      `portable-sdlc` stage 6 mints Followers as open ideas. Nothing
      noticed the disagreement.
    - A user direction given to the first rework minion (-30-18), to "take
      it out of Followers", appears in neither this CS nor that minion's
      close-out. A user decision was lost.
  - **Required:** (1) the virtual agent tracks every kind of open work in
    every owned repo (bucket lines, Candidates, deferred Followers, as well
    as numbered ideas and CSs), at minimum each repo's bucket and
    candidates visible at startup with age and sweep status; (2)
    `portable-sdlc` keeps each repo's records true (sweep cadence, the
    stage-6 Followers disposition, a conformant ideas doc at every close);
    (3) every user answer in a minion session is written into the CS when
    given, and the close-out lists every user direction; (4) the lost
    direction is recovered.
  - The board task moves back from stage 5 to stage 4 on the user's word.
  - The grill's answers are recorded below as they are given (Q15 on).
  - **Scope, on the user's direction (Q15):** only item 1. "don't think
    about anything except tracking all owned repos, not just this repo.
    fix it." Items 2 to 4 are out of this rework.

- **D11 — Every open item in every owned repo (Q15, revisits Q13).**
  - **Why:** under D9 the Open work table carried only numbered ideas and
    CSs. After the 2026-11-30 demotion, every open item in kreature and
    hogwarts was a bucket line or a Candidate, so both repos showed no
    rows and only this repo's work was visible. That broke the user's
    standing requirement to "track all owned repos, not just this repo"
    (Q15). The I-009 bucket line only ever watched this repo's ideas doc.
  - **Rows:** the Open work table gets one row for every open item in
    every owned repo:
    - numbered ideas and CSs, as in D9;
    - each Candidate (`### <title>` under `## Candidates`): Number
      `Candidate`, Status `Candidate, stage 1`;
    - each bucket line (`- <date> — **<title>**` under `## Buckets`, every
      sub-bucket): Number `Bucket`, Status `Bucket, captured <date>`, or
      `Bucket, applied, awaiting sweep` when the line carries ✅.

    The Short description is the Candidate heading or the bucket line's
    bold title. Q13's exclusion is superseded.
  - **Sweep status:** the repo table gains a `Last swept` column (the date
    from each ideas doc's `Last swept:` line, or `never`). The startup
    report's single-repo I-009 bucket line becomes **one bucket line per
    owned repo**: open bucket lines, the oldest one's age in days, and Last
    swept. The sweep is flagged overdue when Last swept is `never` or more
    than 7 days old and the bucket has lines.
  - **Updates:** Tracked work lines also cover these items, for example:
    - `home-lab-operations Candidate Public edge: expose cybertotem.net — added`
    - `home-lab-kreature Bucket Helm lint in CI — dropped`
    - `home-lab-kreature bucket — swept 2026-12-07`

    A minion writes a line whenever it adds, removes or applies a bucket
    line or Candidate, or sweeps, in an owned repo. Promoting a Candidate
    or bucket line to `I-###` removes its row and adds the idea's row.
  - **Drift check:** for each current clone, the script also compares the
    ideas doc's bucket titles, Candidate titles and `Last swept` value
    against the recorded rows and column (items `bucket`, `candidates`,
    `swept`). As before, it only reports differences.
  - **Seed:** at implementation, the table is filled from all three ideas
    docs, read from current clones (guarded) or from this working tree.

- **D12 — Third rework: the bucket is not tracked (supersedes the bucket
  and Candidate parts of D11).**
  - **Why:** the user rejected cs020 a third time at the stage-5 hold
    (2026-11-30, master session 7fe8fe52). The user's directions, verbatim
    and in order:
    1. "i don't want the bucket items. that's the point of the bucket."
    2. "i will explicitly pull from the bucket when i want to start getting
       nagged about it."
    3. "normalize to bucket the bucket if in doubt. just finish for god
       sake."
  - **Rule:** bucket lines and Candidates are both bucket content
    (direction 3 normalizes Candidates to the bucket). Neither is tracked
    or reported until the user pulls an item out of the bucket; it then
    becomes a numbered idea and gets a row.
  - **Registry:** the Open work table holds only numbered ideas and CSs;
    Number is exactly `I-###` or `cs###`. The repo table's `Last swept`
    column is removed.
  - **Drift check:** the `bucket`, `candidates` and `swept` items are
    removed. A `Bucket` or `Candidate` row is reported as malformed.
  - **Startup report:** no per-repo bucket line and no sweep-overdue flag;
    the open-work table covers numbered ideas and CSs in every owned repo.
  - **Stands:** every owned repo is still tracked (D10).
  - **Grill:** none, on the user's direction.

## Implementation

*(The plan, spawned after acceptance to proceed, carries the exact steps.)*

- [x] `Docs\virtual-agent-owned-repos.md`: the registry (D1, D2) and the
      seed (D8). `3463490`. kreature and hogwarts were seeded from the
      guarded survey (both passed the guard). This repo was skipped as a
      dirty tree because of the master's uncommitted admin changes, so its
      line (I-019) was seeded from this working tree, which is the live
      copy, and that source is recorded in the row.
- [x] `Tools\scripts\survey-open-work.ps1`: the D7 guard, the D5 rules and
      the drift table, with a fixture test covering every D5 row and every
      guard-skip reason. `2e95793` (red), `0c810da` (green).
- [x] `virtual-session-collector`: the optional **Tracked work** section,
      who writes it, and its line format (D4). `2b9a021`.
- [x] `board-manager` §1: the optional `Source:` and `Stage:` lines.
      §5: the CS-task exception (D3). `12fda11`.
- [x] `virtual-administrator` §2: apply Tracked work at ingestion, apply
      the stages-only-advance rule, run the drift check after ingestion
      (D4, D7). §5: attention lines carry the stage (D3). `1614473`.
      Corrected in validation: the drift check runs **in-process**
      (`& .\Tools\scripts\survey-open-work.ps1`), because a `pwsh -File`
      child returns text, not row objects.
- [x] `virtual-agent-bootstrap` §3 step 5: the per-repo stage-1 lines and
      any drift or skip rows (D2, D7). `33c5037`.
- [x] `portable-docs`: the Delivered status value (D6). `4d8a617`.
- [x] `portable-sdlc`: stage 5 names the Delivered status (D6); the
      cross-reference map gains the two serving entries (D5). `4d8a617`.
- [x] Redeploy the changed skills and run `verify-skills.ps1`. Deployed,
      and `Result: GREEN`.

### Rework (D9)

- [x] `Tools\scripts\test-survey-open-work.ps1`: fixtures for the Open
      work table, the strict Number cell, the demotion-note regression, and
      registry/board consistency (red first). `42b8876`.
- [x] `Tools\scripts\survey-open-work.ps1`: read both registry tables;
      recorded stage 1 comes from the strict Open work rows; malformed rows
      are reported; registry/board consistency rows are emitted (green).
      `c522236`; 26/26 PASS.
- [x] `Docs\virtual-agent-owned-repos.md`: drop the Stage 1 column and add
      the Open work table, seeded with I-019, I-026 and cs020. `bd23b9e`.
- [x] `virtual-session-collector`: Tracked work lines carry the short
      description. `b9f2728`.
- [x] `virtual-administrator` §2: apply Tracked work to the Open work table;
      report open work as the table, on demand too; drift-row faults.
      `b9f2728`.
- [x] `virtual-agent-bootstrap` §3 step 5: the tracked-work lines become
      the table, full and never compressed. `b9f2728`.
- [x] `board-manager` §1 and `portable-sdlc` stage tracking: name the Open
      work table. `b9f2728`.
- [x] Re-run the fixture harness, redeploy, `verify-skills.ps1`, and a
      live drift check. Harness 26/26 PASS, deployed, `Result: GREEN`.
      Live: kreature and hogwarts `stage-1` rows read `none` / `none`,
      `Differs` False (the demotion-note miscount is gone), the cs020
      row agrees with board T-002, and this repo was skipped as ahead of
      upstream (unpushed rework commits). Both clones were unchanged.

### Rework 2 (D10, D11)

- [x] `Tools\scripts\test-survey-open-work.ps1`: fixtures for bucket lines
      (including an applied ✅ line and a standing sub-bucket), Candidates,
      `Last swept`, and a malformed Bucket row. Red first: 3 failures.
- [x] `Tools\scripts\survey-open-work.ps1`: reads the `Last swept` column
      and the `Candidate`/`Bucket` rows; emits `bucket`, `candidates` and
      `swept` rows for current clones (green, 31/31 PASS). `ba22770`.
- [x] `Docs\virtual-agent-owned-repos.md`: `Last swept` column; the Open work
      table seeded with every bucket line and Candidate in all three repos
      (3 + 12 + 12 rows). `af86c76`.
- [x] `virtual-agent-bootstrap` §3 step 5 (one bucket line per owned repo;
      the table covers every repo and item kind), `virtual-administrator` §2
      (apply Candidate/Bucket/swept lines; drift items), `virtual-session-collector`
      (Tracked work lines for Candidates, bucket lines, sweeps), `portable-sdlc`
      stage tracking. `05a6e1b`.
- [x] Redeploy and `verify-skills.ps1`: `Result: GREEN`. Live drift check:
      kreature and hogwarts `stage-1`, `bucket`, `candidates`, `swept` all
      `Differs` False; this repo skipped as a dirty tree (the master's
      uncommitted `brain\` changes). Neither clone was written.

### Rework 3 (D12)

- [x] `Tools\scripts\test-survey-open-work.ps1`: assert no `bucket`,
      `candidates` or `swept` rows, and that `Bucket` and `Candidate` rows
      are malformed; the fixture registry drops `Last swept`. Red first: 3
      failures.
- [x] `Tools\scripts\survey-open-work.ps1`: drop the Bucket/Candidate row
      handling, `Last swept`, and the backlog comparison (green, 30/30
      PASS).
- [x] `Docs\virtual-agent-owned-repos.md`: every Bucket and Candidate row
      and the `Last swept` column and prose removed; Number is `I-###` or
      `cs###`.
- [x] `virtual-agent-bootstrap` §3 step 5, `virtual-administrator` §2,
      `virtual-session-collector`, `portable-sdlc` stage tracking: bucket
      and Candidate handling removed.
- [x] Redeploy and `verify-skills.ps1`.

### Docs (at merge)

- [x] `Docs\virtual-agent-design.md`: the tracking record (registry plus
      board), the close-out update path, the drift check and its guard.
      Admin loop **Open-work tracking**, decision **D29**, and the scripts
      and `Docs\` entries in Implementation structure.
- [x] `Docs\virtual-agent-guide.md`: how open work shows up, how to tell
      the master about work done outside a minion, and what a drift or skip
      row means. §1 startup report (the stale bucket line replaced by the
      open-work table), §2 **Open work**, §7 the registry row.
- [x] `Docs\virtual-agent-ideas.md`: I-026 to Done (moved to the Done
      section).

## Validation

- [x] The registry lists exactly the three owned repos. Its stage-1 lines
      match the seeded clones' `**Open**` entries: kreature 10/10 and
      hogwarts 10/10, both `Differs` False.
- [x] The fixture test passes for every D5 row and for every guard-skip
      reason (missing path, fetch failure, dirty tree, wrong branch, behind
      or ahead of upstream): 21/21 PASS.
- [x] A synthetic Tracked work close-out advances a fixture CS task's stage
      and moves it to In Review at stage 5. A backward update is flagged,
      not applied. This was walked through by hand on a scratch copy of the
      board, and the real board was untouched: `fixture cs001 — stage 5`
      created the task in In Review, and `fixture cs001 — stage 3` was
      flagged ("recorded stage 5, close-out says 3") and not applied.
- [x] A live drift-check run on MIKES-WIN11 reports each repo as checked or
      skipped with a reason, and writes nothing. This repo was skipped as
      dirty, and kreature and hogwarts were checked. `git status` in the
      other two repos was unchanged.
- [x] `verify-skills.ps1` is green after redeploy.

## Acceptance

User-side, so the stage-5 hold applies (Q11).

- **Who:** the user.
- **Test:** after the first live master pass with the deployed skills:
  - the startup report carries the open-work table from the registry, one
    row per open numbered idea and CS in **every** owned repo (Repo,
    Number, Short description, Status), with no counts in its place (D9,
    D12);
  - the startup report carries no bucket items, no bucket line, and no
    sweep flag (D12);
  - asking "how many ideas and CSs are open" gets the same table;
  - the board has the cs020 task at its true stage, with `Source:` and
    `Stage:` lines;
  - the drift check's rows (checked or skipped) read sensibly for the
    workstation the user is on.
- **Receipt:** the user's word, given in session or reported to the master.

The executing minion's validation (above) precedes this but doesn't close
it.

## Open questions

1. ~~**Scope.**~~ Resolved: all owned repos (user, 2026-11-30) → D1.
2. ~~**Stage-1 representation.**~~ Resolved: one summary line per repo
   (user, 2026-11-30) → D2.
3. ~~**Where the stage lives for an idea versus a CS.**~~ Resolved: an idea
   is stage 1 on its repo's registry line until a CS addresses it; then the
   CS's board task carries the stage (user, 2026-11-30) → D2, D3, D5.
4. ~~**Reconciliation trigger.**~~ Resolved: every admin pass (user,
   2026-11-30) → D4, D7.
5. ~~**The owned-repo list.**~~ Resolved: first answered as derived from
   recent-workspaces, then replaced by the static registry (user,
   2026-11-30) → D1.
6. ~~**Which branch is read.**~~ Resolved: first answered as the local
   working tree, then replaced. The drift check reads only clones that are
   clean, on the default branch, and equal to upstream (user, 2026-11-30)
   → D7.
7. ~~**Where the stage-1 summary lines go.**~~ Resolved: the registry, the
   startup report and the board summary, not the attention list (user,
   2026-11-30) → D2.
8. ~~**CS task placement and creation.**~~ Resolved: created without
   asking (a §5 exception); In Progress for stages 2–4, In Review for 5–6
   (user, 2026-11-30) → D3.
9. ~~**Mechanism.**~~ Resolved: a script that returns a compact table,
   reduced to a guarded drift check (user, 2026-11-30) → D7.
10. ~~**The delivered marker.**~~ Resolved: `portable-docs` gains
    `Delivered — awaiting user acceptance` (user, 2026-11-30) → D6.
11. ~~**Acceptance.**~~ Resolved: user-side after the first live pass, with
    the stage-5 hold (user, 2026-11-30) → Acceptance.
12. ~~**Stale clones across workstations.**~~ Resolved: the record is
    static in this repo (registry plus board), updated from close-outs and
    the user's word; clones serve only the guarded drift check (user,
    2026-11-30) → D1, D4, D7.
13. ~~**Open-bucket lines in the table.**~~ Resolved: numbered ideas and
    CSs only; the bucket keeps its I-009 line (user, 2026-11-30, rework) →
    D9. **Superseded by D11** (user, 2026-11-30, rework 2: "track all
    owned repos, not just this repo"): bucket lines and Candidates are rows.
14. ~~**Where the titles come from.**~~ Resolved (the user left this one to
    the executing minion): recorded in the registry's Open work table, not
    read from the clones → D9.
15. ~~**The lost direction (D10 item 4).**~~ Answered (user, 2026-11-30,
    rework 2): "i told the master agent that sdlc is wonky today and now
    even in a new session. I'm positive that i explicitly specified to
    track all owned repos. and differently each time. don't think about
    anything except tracking all owned repos, not just this repo. fix it."
    The user's direction narrows this rework to D10 item 1: every owned
    repo's open work is tracked, not just this repo's. Items 2 to 4 (the
    `portable-sdlc` consistency duties, the decision-capture rule, and the
    hogwarts F1 disposition) are not pursued in this rework → D10.