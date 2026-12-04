# cs021 — CS worktrees and required owning skills

> **Status:** Closed 2026-12-03 — accepted on the user's word ("agree, accepted - proceed with the close", 2026-12-03); merged `--no-ff` into `main` from the main checkout (the merge commit is in the close-out and the activity log) — branch `cs021-worktrees-and-owning-skills` (worktree
> `.worktrees\cs021-worktrees-and-owning-skills`; the first CS worked in a worktree,
> with the mechanics applied by hand)

**Addresses:** [I-027](../virtual-agent-ideas.md#i-027--portable-sdlc-first-test-frictions-shared-worktree-archive-index-close-wording-owning-skills), items 1 and 4.
Items 2 and 3 were fixed ad hoc under the urgent-or-broken clause (grill Q1;
`1a06dfd`).

**Sources:** I-027 (numbered on the user's request 2026-12-03). No board task.

**Plan:** [cs021-worktrees-and-owning-skills-plan.md](cs021-worktrees-and-owning-skills-plan.md)

## Overview

The first `portable-sdlc` test (cs017) found two frictions this CS fixes.

1. **Shared dirty worktree.** Minions launch into the repo's one working tree,
   which may already hold other sessions' uncommitted changes. "Commit only your
   files" then depends on care and judgment.
2. **Owning skills skipped.** The cs017 CS minion skipped `writing-plans`,
   `finishing-a-development-branch` and `verification-before-completion` because the
   work was receipt-sized.

The grill on 2026-12-03 (master session 88b2cfa1, Q2-Q9 recorded in I-027) decided
the design. Each CS runs on its own branch in its own git worktree, and the main
checkout stays on `main`. The CS minion closes its own CS with a `--no-ff` merge and
removes the worktree and the branch. Every stage loads its owning skill, and the
close-out names the skills it loaded so the master can check them.

- **In scope:**
  - The worktree method in `portable-sdlc` (D1, D4, D6).
  - The spawn mechanics in `virtual-agent-bootstrap` §5 (D2, D3).
  - The worktree check and the records rule in `virtual-minion-bootstrap` (D2, D8).
  - The full-path posting rule and the **Stages** line in `virtual-session-collector`
    (D7, D8).
  - The Stages check in `virtual-administrator` §2. The close moves from the master
    to a minion in §6 (D3, D7).
  - Main-checkout behavior in `Tools\scripts\sync-workstation.ps1`: always on `main`,
    plus the stale-worktree report (D5).
  - The `--no-ff` merge and cleanup in `finishing-a-development-branch` (D3, D6).
  - The startup-report line for stale worktrees in `virtual-agent-bootstrap` §3 (D5).
- **Out of scope:**
  - Servers. Worktrees exist only on the workstation, and servers deploy from `main`
    (Q5).
  - Items 2 and 3 of I-027, which are already fixed.
  - Branch-pinned CS naming, dropped 2026-12-03: one branch per CS from now on.
- **Dependencies:**
  - ✅ `.worktrees/` git-ignored in this repo (`530e245`).
  - ✅ The I-027 items 2-3 fixes (`1a06dfd`): the close's archive step works.
  - ✅ cs019 workstation sync and cs020 Tracked work lines.

## Design changes

| # | Decision | Status |
|---|---|---|
| D1 | CS work runs in a worktree per CS branch, and the main checkout stays on `main` | Decided (Q2) |
| D2 | The master creates the worktree at spawn, and the minion verifies it | Decided (Q3) |
| D3 | The CS minion closes the CS: `--no-ff` merge from the main checkout, then remove the worktree and branch | Decided (Q4) |
| D4 | The rule covers every owned repo, as method in `portable-sdlc` and mechanics in the framework skills | Decided (Q5) |
| D5 | The main checkout always follows `main`, and stale worktrees are reported | Decided (Q6) |
| D6 | Every stage of a CS loads its owning skill | Decided (Q7) |
| D7 | The close-out carries a **Stages** line, checked at ingestion | Decided (Q8) |
| D8 | Every framework record stays in the main checkout | Decided (Q9) |

### D1 — Worktree per CS branch (Q2)

CS work runs in a git worktree for its CS branch. The main checkout stays on `main`
for the master and admin minions. Short admin minions (the extraction run, ad hoc
fixes) run on `main`, and the master commits its pending writes before it launches
one. User: "ok, (c) worktree".

### D2 — The master creates the worktree at spawn (Q3)

At the CS-creation spawn (`virtual-agent-bootstrap` §5 standing routing), the master:

1. Names the branch `cs###-<name>`: the next CS number and a short name from the idea.
   In a repo other than this one, it first runs `git worktree list` and reports
   any stale worktrees there (D5).
2. Runs `git -C <repo> worktree add <repo>\.worktrees\<branch> -b <branch> main`. On
   a later spawn for a branch that already exists, it runs
   `git worktree add <path> <branch>` instead. If the branch exists only on the
   remote, it runs `git fetch` first (D5).
3. Launches the minion with `wt -d` set to the worktree path. The launch prompt
   carries the branch-pin clause (`Stay on branch <branch>. Never switch.`) and the
   brief's full path in the main checkout's `.state\` (D8).

The location `<repo>\.worktrees\<branch>` is the `using-git-worktrees` default. It is
git-ignored (D4).

The minion's launch verification (`virtual-minion-bootstrap` §4) checks two things.
The repo root must be a linked worktree, which means
`git rev-parse --git-dir` ≠ `--git-common-dir`. The current branch must equal the
pinned branch. A CS minion that finds itself in the main checkout, or on another
branch, reports this and stops before doing any work. A short admin minion expects
the main checkout on `main`. User: "agree".

### D3 — The close runs from the worktree, and the minion merges (Q4)

The stage-6 close runs on the CS branch in its worktree. The CS minion does it, or a
**completion minion** that the master launches into the same worktree when the
original window is gone. The close procedure:

1. Commit the close steps (fold docs, mark Done, archive) on the CS branch.
2. Last step, from the main checkout:
   - `git -C <main> merge --no-ff <branch>`, then push `main`.
   - `git worktree remove <path>`.
   - `git branch -d <branch>` and `git push origin --delete <branch>`.
3. Report the merge commit in the close-out.

The master only ingests the receipt and moves the board task. The master commits its
pending writes before it gives the go-ahead to close (D1).

This changes the master's role at close:

- `virtual-administrator` §6 no longer executes the close on the receipt. On the
  receipt it launches a completion minion into the worktree, or gives an open CS
  minion the go-ahead.
- `portable-sdlc` stage 6 drops "the master's admin pass executes this procedure".

User: "i agree".

### D4 — Every owned repo, method and mechanics split (Q5)

- **Scope.** The rule applies to every owned repo. The first time the master creates
  a worktree in a repo, it adds `.worktrees/` to that repo's `.gitignore` and commits
  the change on `main`.
- **Method.** `portable-sdlc` states the rule as method: CS work runs on its own
  branch in its own worktree, and the close merges with `--no-ff`, then removes the
  worktree and the branch. Its stage-4 map row for `using-git-worktrees` changes from
  "optional, only when isolation is actually needed" to the standing mechanics of
  every CS.
- **Mechanics.** The framework skills hold the mechanics (D2, D3, D5).
- **Servers** are unchanged.

User: "i agree".

### D5 — The main checkout follows `main`, and stale worktrees are reported (Q6)

- `sync-workstation.ps1 -Direction In` stops following the most recently pushed
  branch (lines 75-80). That behavior would move the main checkout onto a CS branch,
  and `git switch` fails on a branch that is already checked out in a worktree.
  -Direction In now fast-forwards `main` only. When it finds the main checkout on
  another branch (the tree is already known to be clean), it warns
  (`Main checkout was on <branch> - switching to main`), runs `git switch main`, then
  fast-forwards. A failed switch follows the script's never-refuse rule: warn and
  continue on the local copy (open question 2, resolved).
- **CS branches travel through the remote.** The CS minion pushes its branch at
  session end. On another workstation, the master runs `git worktree add` on the
  existing remote branch at the next spawn on that CS (D2 step 2).
- **Stale worktrees.** At startup the master reports stale worktrees: those whose
  branch is merged into `main`, or deleted. It cleans them up only on the user's
  word. For this repo, `sync-workstation.ps1 -Direction In` produces the report after
  the fast-forward, and it appears as a line in the `virtual-agent-bootstrap` §3
  startup report. For other owned repos, the master checks `git worktree list` at its
  next spawn there (D2), before it adds a worktree. `survey-open-work.ps1` is
  unchanged (open question 3, resolved).

User: "i agree".

### D6 — Owning skills always required (Q7)

Every stage of a CS loads its owning skill, even for a small CS. The owning skills
are `writing-plans`, `executing-plans` or `subagent-driven-development`,
`finishing-a-development-branch`, and `verification-before-completion`. Slack lives in
the skills themselves (for example, a short plan for small, fully known edits), never
in a skip. `portable-sdlc` states this next to the six-stage table.

After D3, `finishing-a-development-branch` is the stage that runs the `--no-ff` merge
and the worktree and branch cleanup. Its Option 1 gains the framework worktree form:

- Merge from the main checkout with `--no-ff`, never `git checkout <base>` inside the
  worktree, which fails because `main` is checked out elsewhere.
- Delete the remote branch as well as the local one.

User: "i agree".

### D7 — The Stages line (Q8)

A CS minion's close-out carries a **Stages** line. It names the owning skill loaded at
each stage the session ran, for example:
`Stages: 2 portable-sdlc+grill-me · 3 writing-plans · 4 executing-plans+verification-before-completion · 5 finishing-a-development-branch`.
The format lives in `virtual-session-collector` §2.

At ingestion (`virtual-administrator` §2), the master compares the line against the
stages the close-out says it covered. A missing skill gets an activity-log line and a
note on the CS's board task. It never becomes an attention-list item, because it is
agent hygiene and not the user's to clear. User: "i agree".

### D8 — Records live in the main checkout (Q9)

The main checkout of `mikes-virtual-agent` is the home of every framework record. A
minion in a worktree follows these rules:

- It posts its close-out to
  `C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal\` by full path, as
  minions on other repos already do.
- It reads its brief from the main checkout's `.state\`, and the launch prompt gives
  the full path.
- It never writes `inbox\`, `logs\`, `.state\` or `brain\` inside its worktree.

This rule goes in `virtual-minion-bootstrap` §1. The `virtual-session-collector`
posting path is always the full path. The collector's `<project-slug>` names the
repository, taken from the main checkout's folder (the parent of
`git rev-parse --git-common-dir`), never the worktree folder (open question 1,
resolved). User: "i agree".

## Implementation

Canonical copies are edited in this worktree. The user-level skills (`Tools\user\`)
are deployed byte-copied and verified from this worktree at stage 5, as the
Acceptance section describes. The repo-local skills (`.claude\skills\`) and the sync
script take effect at the merge. Skill changes take effect at the next session start.

- [x] `Tools\user\skills\portable-sdlc\SKILL.md`: the worktree method (D1, D4). The
      close-run-by-minion rule in stage 6 (D3). The owning-skill rule (D6). The
      `using-git-worktrees` map row (D4).
- [x] `.claude\skills\virtual-agent-bootstrap\SKILL.md` §5: the worktree-creating
      spawn step, the worktree launch line, and the completion-minion launch (D2,
      D3). The gitignore-on-first-use step (D4). §3 step 0 wording and the
      stale-worktree startup line (D5).
- [x] `Tools\user\skills\virtual-minion-bootstrap\SKILL.md`: the §4 worktree check
      (D2) and the §1 records rule (D8).
- [x] `Tools\user\skills\virtual-session-collector\SKILL.md`: the §2 Stages line
      (D7), the §3 full-path rule, and the repository slug (D8).
- [x] `.claude\skills\virtual-administrator\SKILL.md`: the §2 Stages check (D7). §6
      becomes "on the receipt, launch or green-light the close minion" (D3), with the
      master committing its pending writes first. The same pending-writes rule for
      admin-minion launches goes in `virtual-agent-bootstrap` §5 (D1).
- [x] `Tools\user\skills\finishing-a-development-branch\SKILL.md`: the Option 1
      framework worktree form (D6).
- [x] `Tools\user\skills\writing-plans\SKILL.md`: the Context line, where the CS
      worktree is standing, not optional (D4).
- [x] `Tools\scripts\sync-workstation.ps1`: In fast-forwards `main` only, and adds
      the stale-worktree report (D5). Update the header comments.
- [x] `Tools\scripts\test-sync-workstation.ps1`: a new fixture harness for In (D5,
      open questions 2 and 3).
- [x] Deploy the user-level skills from this worktree (`deploy-user.ps1`) and
      confirm with `verify-skills.ps1` (stage 5).
- [ ] After the merge, deploy again from the main checkout so the deployed copies
      trace to `main`.

### Docs (at merge)

- [x] `Docs\virtual-agent-design.md`: amend D2 (Isolation), where worktrees become
      standing per-CS mechanics and are no longer optional. Amend D3 (finish and
      close), where the minion runs the close and the `--no-ff` merge. Add a bracketed
      superseded-by-D30 note to D24's "executed by the master's admin pass" clause.
      Add a D30 row
      for cs021.
- [x] `Docs\virtual-agent-guide.md`: the `pullagent` row (line ~484), which no longer
      switches to the most recently pushed branch. Add a short worktree note wherever
      the guide describes spawning a CS minion.
- [x] `Docs\virtual-agent-ideas.md`: I-027 → Done (cs021).

## Migration scripts

None.

## Manual procedures

- [ ] The master commits its pending writes in the main checkout before the close's
      merge (D3). The minion asks the master through the user.

## Validation

- [x] `sync-workstation.ps1 -Direction In` on a clean main checkout with a newer
      remote CS branch stays on `main`.
- [x] The stale-worktree report lists a worktree whose branch is merged, and lists
      nothing when there is none.
- [x] Parse-check every edited script.
- [x] `verify-skills.ps1` passes after deploy.
- [ ] This CS's own close is the live test of D3. It merges `--no-ff` from the main
      checkout, removes `.worktrees\cs021-worktrees-and-owning-skills`, deletes the
      branch locally and on the remote, and reports the merge commit.

## Acceptance

Acceptance is split: part of it lives with the user, and the master-side pieces can
only run live after the merge.

- **Who tests:**
  - **The minion, at stage 5:** the Validation list. That includes testing
    `sync-workstation.ps1` against a scratch clone and deploying the user-level
    skills (`deploy-user.ps1`, `verify-skills.ps1`).
  - **The user:** the receipt.
- **Why not a fresh-session test before the merge:** `deploy-user.ps1` deploys only
  `Tools\user\`. The master reads `virtual-agent-bootstrap`, `virtual-administrator`
  (`.claude\skills\`) and `sync-workstation.ps1` from the main checkout, which stays
  on `main`. A fresh master session before the merge therefore sees only the
  minion-side changes.
- **Why not a test master session from this worktree:** it would claim the lock and
  write `.state\` inside the worktree, which D8 forbids.
- **Stage 5 hold:** the CS is `Delivered — awaiting user acceptance`. The branch and
  the worktree stay open.
- **Receipt:** the user's word on the delivered summary and the minion's test
  evidence.
- **Stage 6:** this CS's close is the live test of D3. The minion merges `--no-ff`
  from the main checkout, removes the worktree, deletes the branch locally and on the
  remote, and reports the merge commit.
- **After the merge:** the first master session is the live check of the master-side
  pieces:
  - the pull stays on `main`;
  - the stale-worktree line appears and is empty;
  - the close-out's Stages line is checked at ingestion.

  A fault found there is fixed ad hoc under the urgent-or-broken clause.

User, 2026-12-03: "agree, deploy at stage 5", then "agree, revised acceptance".

## Open questions

1. ~~**Collector slug from a worktree.**~~ Resolved (user, 2026-12-03: "agree,
   use the repository name"): `<project-slug>` names the repository, taken from
   the main checkout's folder (the parent of `git rev-parse --git-common-dir`),
   never the worktree folder. Folded into D8.
2. ~~**Main checkout found off `main`.**~~ Resolved (user, 2026-12-03: "agree,
   warn and switch to main"): `-Direction In` warns
   (`Main checkout was on <branch> - switching to main`), runs `git switch main`,
   then fast-forwards. A failed switch follows the never-refuse rule: warn and
   continue on the local copy (with `-Session`). Folded into D5.
3. ~~**Stale-worktree report: where, and for which repos?**~~ Resolved (user,
   2026-12-03: "agree, (a) this repo only"): `sync-workstation.ps1 -Direction In`
   reports this repo's stale worktrees, and the startup report carries them. Other
   owned repos are checked (`git worktree list`) at the master's next spawn in that
   repo. `survey-open-work.ps1` is unchanged. Folded into D2 and D5.
4. ~~**Acceptance.**~~ Resolved (user, 2026-12-03: "agree, deploy at stage 5",
   then "agree, revised acceptance"): see the Acceptance section.
