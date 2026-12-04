# Virtual Agent — Ideas

Candidate features and changes for the virtual agent framework, managed under the
`portable-sdlc` process. New ideas enter [Candidates](#candidates) unnumbered;
an `I-###` is minted when the user assigns an idea to a change spec. The
last grandfathered idea, I-019, kept its number and closed with cs022. Small
changes ride in the [Buckets](#buckets). Finished ideas move to [Done](#done),
abandoned ones to [Dropped](#dropped).

## Buckets

One-line capture for small framework changes (I-009, implemented 2026-11-20;
the idea-authority rule, cs016): **ideas enter the open bucket only when you
explicitly ask** — the agent adds nothing on its own reading of the
conversation; when you ask, the open bucket is the default destination, and
a numbered (I-###) or CS-ready idea you ask for generally means high
priority. At each sweep (default weekly) the open bucket is read with the
user: items are sorted to their buckets, promoted (the formal-or-extension
test), dropped, or applied in one batched pass — one branch, one commit
series, one gate run. Urgent or broken work bypasses the bucket and is
handled ad hoc. The startup dashboard reports the open bucket's item count
and oldest item's age, flagging the sweep overdue past 7 days (the weekly
default). Bucket lines carry a bold title (five words or fewer) after the
date — the format in `portable-docs`.

Last swept: 2026-11-27 (the third sweep — user direction: "create a new idea
for the remaining bucket items"; the three layout-batch items consolidated
into I-024. Earlier 2026-11-27 the behavior batch became I-023. The second
sweep, 2026-11-26, consolidated eight items into I-022; the first, 2026-11-21,
five items into I-013)

### Open bucket

- 2026-11-29 — **Grill deferrals to Followers** ✅ *Applied ad hoc 2026-11-29 (user direction: needed for hogwarts cs001). Close disposition chosen by the agent: Followers minted as open ideas at stage 6 — confirm at the sweep, then remove this line*: during the CS grill, changes the user chooses to defer move to a new **Followers** section of the CS, and the approved changes that stay in scope are labeled **MVP**. This gives the CS a first-class MVP/deferred split, which `portable-docs` and `portable-sdlc` lacked (the precursor's MVP/phase language survives in hogwarts cs001 and kreature cs002) (user direction, 2026-11-29) — framework skills (`portable-sdlc` grill, `portable-docs` CS structure)
- 2026-11-30 — **Clear inherited Claude environment** ✅ *Applied ad hoc 2026-11-30 (user direction: no more unrecorded minion work). Remove this line at the next sweep*: `wt` hands a minion window the master's environment, and a `claude.exe` started with the master's `CLAUDE*` variables never writes its session transcript, so no master-launched minion on MIKES-WIN11 left one. Diagnosed by test: a user-launched minion (-30-8) saved its transcript; a master `wt` launch (-30-9) wrote none, even after exit; the same launch with `Get-ChildItem env:CLAUDE* | Remove-Item \;` first (-30-10) saved it. Applied to the three launch lines and the hazard notes in `virtual-agent-bootstrap` §5 and to `virtual-session-tools` §3 (redeployed). Open: why the other workstation was not affected (Claude Code or Windows Terminal version) (user direction, 2026-11-30 master session) — framework skills (`virtual-agent-bootstrap`, `virtual-session-tools`)
- 2026-11-30 — **Host, Cluster, Namespace entities**: add three EA entities, Host, Cluster and Namespace, to the brain schema (user direction, 2026-11-30 master session) — framework skills (`second-brain` schema; the `enterprise-architect` metamodel likely follows)
- 2026-12-01 — **Bucket holds any size**: redefine the bucket as condensed, unnumbered descriptions of changes of any size, captured quietly outside change-control numbering and attention. Size never routes an item, and the user promotes from it by appetite and priority. Drop the "small changes" wording and recast the promotion test as the user's sweep guidance, not grounds for an agent to propose promotion (user direction, 2026-12-01 master session) — framework skills (`portable-sdlc` Bucket items and the sweep, `portable-docs` Buckets), and the Buckets intros in owned repos' ideas docs

### Framework skills & configuration

*(empty)*

### This repo

*(empty)*

## Candidates

*(Empty — candidates land here named and unnumbered, scratch-grade; a
candidate graduates to `## I-###` when the user assigns it to a CS.
Grandfathered numbered ideas without a CS stayed in the open list under
the old regime, side by side with candidates by design (cs015). The last of
them, I-019, closed with cs022.)*

## Done

## I-019 — Session handshaking: the three-case minion lifecycle and the completion contract

**✅ Done 2026-12-04** (cs022, accepted on the user's word after the live test — a print-mode extraction run whose window closed itself, whose close-out carried its `session-id:`, and which `survey-launches.ps1` showed as matched: D1 one close-out contract, three endings; D2/D6 the background run in print mode with `auto` permissions; D3 the brief's `## Deliverables` checklist, audited in the close-out, never blocking, posted at completion and at holds; D4 the terminal line; D5 the plain summary; D7 the `launch:` token and the read-only launch check, report only; D8 a UUID `--session-id` on every launch, stamped as `session-id:` — [cs022](history/cs022-session-handshaking.md))

*Recorded at promotion:* promoted from the open bucket 2026-11-24 (the line was captured
2026-11-23 after the extraction loop's first missing close-out; the design
settled in conversation 2026-11-24 on the user's three-case frame, agreed
in session: "agreed").

**The problem** (three faces, one hole):

1. The close-out posts at session-end (the goodbye) and is unenforced — two
   consecutive extraction runs (18:17Z, 19:38Z on 2026-11-23) completed their
   work but never posted close-outs; detection exists for work-backlog, none
   for reporting-backlog.
2. The user cannot tell by looking at a minion window whether it is done — a
   finished session and an awaiting-input session look identical (the felt
   version: the user asked why the windows don't say "close me now").
3. The extraction loop as written is self-feeding — each run's close-out
   becomes the next run's input (the user's direction: during test and
   development this loop is wanted; the design question is the lifecycle,
   not the loop).

**The design** (the mission is the axis; the mode determines the ending) —
three cases, one close-out contract:

- **Case 1 — background minion (task-injected), zero intervention:**
  checklist complete → close-out posted → the session exits itself. The
  window closing IS the completion cue (a closed window = done; an open
  window = still working), and the close-out in the inbox is the trust
  artifact proving the exit was clean. Mechanism: the background launcher
  becomes a wrapper that runs the session, watches for the close-out
  filename appearing in `inbox\internal\` (the sentinel — one artifact,
  two jobs), then exits (background launches drop `-NoExit`); a timeout
  closes and flags stuck runs rather than hanging forever.
- **Case 2 — interactive minion with a mission** (CS-to-implementation,
  repo analysis, ...): goodbye expected, and the mission carries an
  explicit **Deliverables checklist**. The launch prompt carries the list
  (the master composes it at spawn — it knows the mission it is issuing);
  for missions posed in-window, the minion drafts the checklist and
  confirms it with the user before starting. Goodbye triggers the close-out
  as today, but audited against the checklist — every deliverable marked
  delivered or not-delivered-with-why. The checklist-complete state earns
  the terminal line: "Mission complete. Close-out posted. This window may
  be closed" — the "close me now" signal, said by the session itself.
- **Case 3 — no overarching mission, ends with goodbye:** closest to
  today's behavior: goodbye triggers the close-out as a plain session
  summary; no checklist owed; the master-side reconciliation catches any
  window that closed silently.

**Unifying rule:** one close-out contract, three endings — background
self-exits after posting; interactive+mission posts a checklist-audited
close-out at goodbye; interactive-unmissioned posts a summary close-out at
goodbye. The master's runs-fired vs close-outs-received reconciliation (the
launch records already live in the activity log) stays the safety net for
all three.

**The id-stamping upgrade (added 2026-11-24):** the wrapper machinery also
captures the launched session's id and stamps it into the launch prompt,
upgrading the session label with the true id when it exists (the label
discipline in `virtual-session-collector` is the baseline; the true id is
the upgrade). As written this captured the opencode `ses_*` file; after the
migration the Claude Code equivalent is the session's transcript under
`~\.claude\projects\<project>\` or a launch with an explicit `--session-id`.

**Migration note (2026-11-27, design D27):** the design is runtime-neutral
and stands, but its mechanisms were written for opencode. Case 1's subject —
the extraction run — remains a minion in its own window (a same-day
background-Agent form was corrected 2026-11-27), so its self-exit and
missing-close-out detection are still open. Cases 2 and 3 carry over
unchanged. Open
question 3 is re-framed accordingly; the grill should re-test the whole
design against Claude Code before a CS.

**Open questions** (the grill agenda):

1. Where the checklist lives — prompt-carried (proposed default) vs a
   minion-maintained scratch file updated live.
2. Does the checklist gate the close-out — block until every deliverable
   resolves (strict) vs close-out with exceptions listed (proposed default:
   permissive-with-exceptions — a blocked close-out recreates the
   missing-close-out failure in new clothing).
3. Case 1's self-exit — how the extraction minion's window ends when its
   task does (an interactive `claude.exe` session stays open), and how the
   master notices a run that ended without posting its close-out (the
   wrapper-sentinel was the opencode-era answer).
4. The reconciliation's exact shape — how the master's pass compares
   runs-fired against close-outs-received and where the result surfaces.

**Relationships:** subsumes the completion-cue extension the bucket line
gained 2026-11-24 (Case 1's self-exit and Case 2's terminal line resolve
it). Spans `virtual-minion-bootstrap` (session modes, the checklist
requirement, termination rules), `virtual-agent-bootstrap` §5 (the launcher
patterns — the background wrapper vs interactive `-NoExit`), `second-brain`'s
execution contract (the run's delivery and self-termination), and
`virtual-session-collector` (the close-out contract gains the checklist
audit).

**Note (cs021, 2026-12-03):** §5 now has a CS-worktree launch line and a
**completion minion** launched into an existing worktree (cs021 D2, D3);
any launcher-pattern change here keeps the worktree `-d` path.

## I-027 — portable-sdlc first-test frictions: shared worktree, archive index, close wording, owning skills

**✅ Done 2026-12-03** (cs021, closed 2026-12-03 on the user's acceptance receipt: items 2-3 fixed ad hoc (`1a06dfd`); items 1 and 4 delivered by cs021 — each CS runs in its own git worktree with the main checkout on `main`, the minion closes with a `--no-ff` merge and worktree and branch cleanup, `sync-workstation.ps1` keeps the main checkout on `main` and reports stale worktrees, owning skills load at every stage with a **Stages** close-out line checked at ingestion — [cs021](history/cs021-worktrees-and-owning-skills.md))

Numbered on the user's request 2026-12-03 (master session
88b2cfa1). It bundles the portable-sdlc first-test findings the attention
list carried as a Decide item since 2026-11-27 (cs017 test report
internal-20261127T194143Z, follow-up internal-20261129T004954Z). A fifth
finding, branch-pinned CS naming, was dropped the same day on the user's
word: one branch per CS from now on, no long-lived overlapping branches.

**Split 2026-12-03 (grill Q1, user: "fine, do what you recommend"):** items
2 and 3 are broken or wrong, not design, so they are fixed ad hoc under the
urgent-or-broken clause (minion minion-generic-developer-2026-12-03-2, brief
`.state\i027-fixes-brief.md`). The CS covers items 1 and 4 only.

**Grill decisions (2026-12-03, master session 88b2cfa1):**

- Q2 (item 1, where a minion works): **(c)** — CS work runs in a git
  worktree per CS branch, and the main checkout stays on `main` for the
  master and admin minions. Short admin minions (extraction, ad hoc fixes)
  run on `main`, and the master commits its pending writes before launching
  one. (User: "ok, (c) worktree".)
- Q3 (who creates the worktree, where): **the master, at spawn.** It
  names the branch (`cs###-<name>`: the next CS number and a short name
  from the idea), runs `git worktree add`, and launches the minion with
  `-d` set to the worktree. The minion's git verification checks the
  worktree and branch. Location: `<repo>\.worktrees\<branch>`, the
  `using-git-worktrees` default (git-ignored). (User: "agree".)
- Q4 (how a worktree ends): the stage-6 close runs on the CS branch in its
  worktree, done by the CS minion, or by a completion minion launched into
  the same worktree when the original window is gone. The minion's last close
  step merges the branch into `main` with `--no-ff` from the main checkout,
  removes the worktree, deletes the branch locally and on the remote, and
  reports the merge commit in its close-out. The master only ingests the
  receipt and moves the board task. The master commits its pending writes
  before it gives the go-ahead to close (the Q2 rule). (User: "i agree".)
- Q5 (where the rules live, which repos): every owned repo. The master adds
  `.worktrees/` to a repo's `.gitignore` the first time it creates a
  worktree there. `portable-sdlc` states the rule as method: CS work runs on
  its own branch in its own worktree, and the close merges with `--no-ff`,
  then removes the worktree and branch. The framework skills hold the
  mechanics: `virtual-agent-bootstrap` §5 (the spawn step creates the
  worktree, the `-d` launch path, launching a completion minion into an
  existing worktree) and `virtual-minion-bootstrap` (the worktree check).
  Servers are unchanged: worktrees exist only on the workstation, and the
  servers deploy from `main`. (User: "i agree".)
- Q6 (workstation sync): the main checkout always follows `main`.
  `sync-workstation.ps1` stops following the most recently pushed branch
  (lines 75-80). That behavior would move the main checkout onto a CS
  branch, and `git switch` fails on a branch that is already checked out in
  a worktree. CS branches travel through the remote: the minion pushes at
  session end, and on another workstation the master runs `git worktree add`
  on the existing remote branch at the next spawn on that CS (the Q3 step,
  starting from a branch that already exists). At startup the master
  reports stale worktrees (merged or deleted branch) and cleans them up
  only on the user's word. (User: "i agree".)
- Q7 (item 4, owning skills): **(a) always required.** Every stage of a CS
  loads its owning skill (`writing-plans`, `executing-plans` or
  `subagent-driven-development`, `finishing-a-development-branch`,
  `verification-before-completion`), even for a small CS. Slack lives in
  the skills themselves, for example a short plan for small, fully known
  edits, never in a skip. After Q4, `finishing-a-development-branch` is the
  stage that runs the `--no-ff` merge and the worktree and branch cleanup.
  (User: "i agree".)
- Q8 (checking Q7): a CS minion's close-out carries a **Stages** line that
  names the owning skill loaded at each stage it ran (format in
  `virtual-session-collector`). At ingestion (`virtual-administrator` §2)
  the master compares it against the stages the close-out says it covered.
  A missing skill gets an activity-log line and a note on the CS's board
  task, never an attention-list item (agent hygiene, not the user's to
  clear). (User: "i agree".)
- Q9 (records from a worktree): the main checkout of mikes-virtual-agent is
  the home of every framework record. A minion in a worktree posts its
  close-out to `C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal\`
  by full path, as minions on other repos already do. It reads briefs from the
  main checkout's `.state\`, and the launch prompt gives the full path. It
  never writes `inbox\`, `logs\`, `.state\` or `brain\` inside its worktree.
  This goes in `virtual-minion-bootstrap`, and the `virtual-session-collector`
  posting path is always the full path. (User: "i agree".)

1. **Shared dirty worktree.** Minions launch into the repo's one worktree,
   which can already hold other sessions' uncommitted changes, so "commit
   only your files" takes care and judgment. Options: commit or stash before
   launch, or give each minion its own git worktree on its CS branch. One
   branch per CS makes per-minion worktrees the natural fit.
2. **`materialize-history.ps1 -IndexOnly` is broken.** It rewrites every
   Departed date, `$files.Count` throws under StrictMode on an empty or
   single-file archive, and the case-sensitive `Docs/` pathspec misses
   `docs/`.
3. **`virtual-administrator` §6 says "delete".** The stage-6 close there
   still says delete the CS and plan, but `portable-sdlc` moves them to
   `Docs\history\` (cs016 D5).
4. **Owning skills skipped for receipt-sized work.** The cs017 CS minion
   skipped each stage's owning skill: `writing-plans` at stage 3 (it wrote a
   short plan inline), `finishing-a-development-branch` at stage 5, and
   `verification-before-completion`. It still verified with evidence. It
   asked whether "route to the owning skill" applies even to receipt-sized
   work (internal-20261127T194143Z, finding 6).

- **Affects:** `virtual-agent-bootstrap` §5 (launch lines, if per-minion
  worktrees), `virtual-minion-bootstrap` (worktree verification),
  `Tools\scripts\materialize-history.ps1`, `virtual-administrator` §6, and
  the rules or skill text that decides when an owning skill must load.

## I-026 — Track open numbered ideas and change specs on the board or attention list, with their portable-sdlc stage

**✅ Done 2026-11-30** (cs020, closed 2026-11-30 on the user's word as the acceptance receipt: the owned-repos registry `Docs\virtual-agent-owned-repos.md` with its Open work table, a board task per open CS with `Source:` and `Stage:` lines, Tracked work close-out lines applied at ingestion, the guarded read-only drift check `Tools\scripts\survey-open-work.ps1`, and the `Delivered — awaiting user acceptance` status; after three reworks the table is one row per open numbered idea and CS in every owned repo, and the bucket is not tracked — [cs020](history/cs020-track-open-work.md))

Numbered on the user's request 2026-11-30 (master session
a72b69d6). It absorbs the 2026-11-28 open-bucket line "Track open ideas
and CSs", which is now removed from the bucket.

Every non-closed numbered idea (I-###) and change spec (cs###) in an owned
repo is visible on the board or the attention list, whichever fits.
User-owed decisions and acceptances go on the attention list, and active
work goes on the board as a task. Nothing open lives only in an ideas doc
or a CS file. Each tracked item shows its current `portable-sdlc` stage:
1 Capture, 2 Design, 3 Plan, 4 Execute, 5 Finish or 6 Close.

- **Affects:** `board-manager` (task fields for the idea/CS reference and
  stage), `virtual-administrator` §5 (attention-list items carry the
  stage), the startup report (`virtual-agent-bootstrap` §3 step 5), and
  possibly `portable-sdlc` (stage transitions as the trigger to update the
  tracked item).
- **Approach:** add a `Stage:` line to board tasks and the stage to
  attention-list lines. Stage changes come from the transitions
  `portable-sdlc` already defines (CS started, Final, plan, delivered,
  accepted, closed). The admin pass reconciles the owned repos' ideas docs
  and CS files against the board and attention list.
- **Context:** the 2026-11-30 survey found 21 open numbered ideas across
  the three owned repos (kreature 10, hogwarts 10, this repo 1) and no open
  CS. Only hogwarts I-010 is tracked, indirectly through T-001.
- **Open questions** (all resolved in cs020):
  - Scope: all owned repos or this repo only? The bucket line said "this
    repo", and the attention list asks whether it should be framework-wide.
  - Does a grandfathered open idea with no CS (stage 1) get a board task,
    an attention item, or a summary line?
  - Where does the stage live for an idea versus a CS (idea = stage 1 until
    assigned to a CS)?
  - Is the reconciliation a startup-pass duty, or does it run only on
    request?

## I-025 — Session-bound workstation sync: git pull at startup, push at shutdown, a host-stamped lock visible across machines

**✅ Done 2026-11-30** ([cs019](history/cs019-workstation-sync.md), closed 2026-11-30 on the user's close direction; receipt: the 2026-11-30 master cycles on MIKES-WIN11)

Minted 2026-11-28 on the user's direction ("create a numbered idea for this
automation then launch a minion to complete"). It comes from a discussion
weighing a shared drive (the repo on a `V:` share served from JUPITER, with a
local mapping as the fallback) against git sync. The user chose git sync
(user, 2026-11-28: "fine"). The share's one real advantage, a lock that every
machine can see, is kept here by pushing the lock instead.

- **Pull at startup:** `virtual-agent-bootstrap` §3 runs
  `Tools\scripts\sync-workstation.ps1 -Direction In` before the lock step
  (§2). If the remote can't be reached, warn and continue on the local copy
  rather than refuse.
- **Push at shutdown:** §4 runs `-Direction Out` after the session report is
  posted and the lock is cleared, so the report travels with the push. If the
  push fails, say so loudly and still complete the shutdown.
- **Host-stamped lock** (user, 2026-11-28: "the lock file should include the
  host name"): the lock records `host` next to the session id and start time.
  The refusal evidence names the host. On a different host, the
  transcript-age check can't see that machine's files, so the refusal says so
  rather than report a misleading age. `sync-workstation.ps1`'s lock guard
  names the host too.
- **A lock every machine can see:** the claim is committed and pushed right
  after the startup pull, and the lock is cleared as part of the final push.
  A second workstation's pull then sees "held by <host> since <time>" and
  refuses. Today `.state\` is gitignored and the lock is per machine.

**Open questions** (the grill agenda):

1. Lock location: move the lock out of the gitignored `.state\` into a
   tracked path, or track `.state\session-lock.json` alone? What happens to
   `.state\recent-workspaces.json`?
2. Running minions: `-Direction Out` asks when `claude` processes are
   running, and minions trigger it. Should the master ask, skip the check, or
   report the minions and push anyway?
3. Offline claim: if the remote can't be reached at startup, the claim can't
   be pushed. Claim locally with a warning, or refuse?
4. Dirty tree at startup: `-Direction In` refuses on a dirty tree, for
   example after a session ended without `goodbye`. How does that fit with
   the abandoned-session takeover (§2, cs017 D2)?
5. Commit noise: two extra commits per session (the claim and the
   depart/clear). Accept them, or fold the claim into an existing commit?
6. Stranded work: a crashed session's uncommitted work stays on its machine
   until you're back there. Record it as an accepted limit, or detect it
   (for example, the lock pushed with no matching close-out)?

**Relationships:** builds on the 2026-11-28 workstation work
(`sync-workstation.ps1`, `setup-workstation.ps1`, the `pullagent` and
`pushagent` aliases) and on cs017 D1-D2 (refusal evidence, takeover). It
touches `virtual-agent-bootstrap` §2-§4, `Tools\scripts\sync-workstation.ps1`,
`.gitignore`, the README and the user guide §10. Per the standing routing
(`virtual-agent-bootstrap` §5), CS creation onward goes to a minion.

## I-024 — Framework layout cleanup: skills to `.agents\`, ashley-standards retired, Obsidian UI state untracked

**✅ Done 2026-11-27** (cs018, closed 2026-11-27 on the user's close direction as the acceptance receipt: D1-D3 deployed skills in `~\.agents\skills\`, each junctioned into `~\.claude\skills\` and gated by `verify-skills.ps1`, D4 the ashley-standards consultation removed, D5 root `.obsidian\` ignored; the `brain\.obsidian\` untrack item **dropped** (user ruling); the dual-runtime idea kept separate — [cs018](history/cs018-migrate-isolated-env.md))

Minted 2026-11-27 on the user's direction ("create a new idea for
the remaining bucket items"). This is the layout batch left behind when the
open bucket was split for I-023: each item moves or removes files rather than
changing how a skill behaves. It empties the open bucket. Three bucket items
consolidated below, verbatim as captured.

- 2026-11-27 — **Retire ashley-standards references**: the `ashley-standards` MCP server does not exist in this environment (minions warn on every launch); remove it from the persona/minion contracts or point at repo conventions — `Tools\user\agents\`, `virtual-minion-bootstrap`
- 2026-11-27 — **Untrack Obsidian UI state**: `git rm --cached` the five `brain\.obsidian\` files, add `brain\.gitignore`, and align the D14 vault-commit step — `brain\`, `virtual-administrator` §2 step 0
- 2026-11-27 — **Migrate skills to .agents**: skills cleanup — move skills out of the runtime-specific `.claude\skills\` (repo) and `~\.claude\skills\` (user) into platform-neutral `.agents\` folders (repo `.agents\skills\`, user `~\.agents\skills\`), with each runtime pointed at them; overlaps the pending dual-runtime idea — `.claude\skills\`, `Tools\scripts\deploy-user.ps1`, `verify-skills.ps1`

**Open questions** (the grill agenda):

1. Skills move — can Claude Code load skills from `.agents\skills\` directly,
   or does each runtime need a pointer (a junction, a deploy copy, a config
   path)? Is the move all at once or per skill, and how do `deploy-user.ps1`
   and `verify-skills.ps1` follow?
2. Dual-runtime idea — fold the pending dual-runtime proposal (shared
   `~\.agents\` deploy, per-runtime instructions and permissions,
   runtime-neutral launcher, the pwsh 7 profile gap) into this idea, or keep
   it separate and let this one land first?
3. ashley-standards — remove the consultation step entirely, or replace it
   with a pointer to repo conventions (`portable-docs`, the repo's own docs)?
   cs017 observed that minions skip it silently today.
4. Obsidian state — untrack only `brain\.obsidian\`, or also ignore the stray
   root `.obsidian\` (untracked UI state from opening the repo root as a
   vault)? Does D14's commit step then become plain `git add brain`?
5. Order — the skills move relocates files the other two items edit. Run it
   last, or first so the other edits land in the new paths?

**Relationships:** follows I-023 (the behavior batch, Done) — the two halves
of the 2026-11-27 open bucket. Overlaps the pending dual-runtime idea (not
captured; on the attention list). Touches `Tools\user\agents\`,
`virtual-minion-bootstrap`, `virtual-administrator` §2, `brain\`,
`.claude\skills\`, and the deploy and verify scripts. Per the standing
routing (`virtual-agent-bootstrap` §5), CS creation onward goes to a minion.

## I-023 — Admin-loop reliability: abandoned-session recovery, backslash-safe records, and analysis follow-up routing

**✅ Done 2026-11-27** (cs017, closed 2026-11-27 on the minion's own verification — no user-side hold: D1 the master lock refusal shows evidence (close-out received by frontmatter match, transcript idle age, no threshold), D2 a reconstructed close-out posted on takeover at the user's in-session word, D3 framework records written only via Edit/Write or PowerShell, never bash, D4 an optional `Follow-ups` subsection in repo-analysis reports, captured in the report only, D5 I-019 kept separate — [cs017](history/cs017-migrate-isolated-env.md))

Minted 2026-11-27 on the user's direction ("pick the least risky
batch and make a numbered idea"). The open bucket was split into two batches
by what each item changes: layout (the skills move to `.agents\`, the
ashley-standards retirement, the Obsidian untrack — left in the bucket) and
behavior (this bundle). This batch is the lower-risk one: it changes how
three skills behave and moves nothing. It should land after the layout batch
if both are scheduled, since the layout batch moves the files these edits
touch. Three bucket items consolidated below, verbatim as captured.

- 2026-11-27 — **Recover abandoned master sessions**: at startup, detect a predecessor that ended without `goodbye` (live-looking lock, no close-out), rebuild its close-out from the activity log, and flag what was lost instead of only refusing — today's `28b8b5dd` case — `virtual-agent-bootstrap` §2–§3
- 2026-11-27 — **Backslash-safe log writes**: log lines lost their backslashes when written through bash (`inboxinternalinternal-20261127T174130Z-…`); require Edit/PowerShell for record writes or normalize paths — `virtual-administrator` §3
- 2026-11-27 — **Route analysis follow-ups**: analysis-report follow-ups that belong to the target repo (e.g. pin LiteLLM, fix home-lab-operations `README.md:115`) have no path off `processed\`; define one (target repo ideas doc, or a standing ask) — `repo-analysis`, `virtual-administrator` §2

**Open questions** (the grill agenda):

1. Abandoned-session detection — what marks a predecessor abandoned (lock
   present with no close-out posted since its start time?) and whether the
   takeover still needs the user's word or becomes automatic with a flag.
2. The rebuilt close-out — posted to the inbox as a normal session summary
   (marked reconstructed) or recorded only in the activity log.
3. Record writes — a rule (Edit/PowerShell only for log, board, and
   attention-list writes) or path normalization (forward slashes) or both.
4. Follow-up routing — where target-repo follow-ups go: a companion note in
   the target repo's ideas doc (a cross-repo write the master does not make
   today), a standing ask at ingestion, or a board task per report.

**Relationships:** overlaps I-019's reconciliation (runs fired vs close-outs
received) — abandoned-session recovery is the master-side twin of the
minion's missing close-out; the grill should decide whether one mechanism
serves both. Spans `virtual-agent-bootstrap` §2–§3, `virtual-administrator`
§2–§3, and `repo-analysis`.

## I-022 — The 2026-11-26 sweep bundle: the framework's open items consolidated

**✅ Done 2026-11-26** (cs016, merged to `main` 2026-11-26 on the user's
acceptance receipt — the bundle delivered: D1 the bucket-line format rule
(the bold title of five words or fewer immediately after the date, the spec
in portable-docs), D2 the idea-authority rule (ask-first capture in
portable-sdlc stage 1, the ideas-doc bucket header, and the guide §4),
D3 the editorial-layer rule (the analyst persona after ship-the-set + the
guide §6), D4 the milestone verdict recorded (one sentence in the design
doc's brain section), D5 the document-history move-and-index (this CS's
own close is the first live self-application — the CS and plan moved to
`Docs\history\`, the archive index regenerated via
`Tools\scripts\materialize-history.ps1 -IndexOnly`; the archive was
established in implementation with 28 retired CS/plan files recovered
byte-faithfully from git history), D6 the I-019 disposition recorded (I-019
stays standing, awaiting its spawn word), D7 the vault-curation policy (the
same-question collision surfaced to the user before converting —
keep-both/supersede/skip — and the four-element per-workspace set written
doctrine in the store contract), D8 the informal-item-linking item
discharged (no residual scope — cs013's routing plus D23/D24's link
configuration, verified by direct reads 2026-11-26)). Minted 2026-11-26 on
the user's direction ("please bundle all remaining bucket items into one
numbered idea then launch a minion to complete work") — the second bucket
sweep (the first, 2026-11-21, consolidated five items into I-013). All
eight open-bucket items consolidated below, newest first, verbatim as
captured.

- 2026-11-26 — **Bucket-line format rule**: the format of every bucket line is enhanced to insert a title in bold immediately after the date, not exceeding 5 words (codifies the bold-lead format the 2026-11-26 minion bucket edit introduced, now with the 5-word cap; the existing lines' leads already comply) — framework
- 2026-11-26 — **Idea-authority rule** (user direction, three parts): (1) the agent should not add ideas unless explicitly requested — the error rate is too high with respect to distinguishing coding requests from discussion and exploration through questioning (this amends the bucket header's catch-everything default — the sweep reconciles the header text); (2) when the user asks for an idea to be added, the default is for it to go in the bucket — and only if the user asks; (3) the user may ask from time to time to create a numbered idea (I-###) or a CS-ready idea or something like that to work with — that generally correlates to high priority — framework
- 2026-11-25 — **Uncoded editorial layer** of the artifact set (surfaced by the user's question "is that layering codified?"): the set-shipment STRUCTURE is codified (one report per question, supplements-ship-as-artifacts, the analysis → reference → seam chain — second-brain L156/L175, the analyst persona's cs013 duty), but the AUDIENCE posture is not — that the analysis report is the shared output and its artifacts are the internal evidence layer handed over on challenge exists only as the analyst's authorial choice (the digest's self-description) plus the user's stated intent; candidate one-line rule for the analyst persona or the guide; the user's nuance: internal ≠ lesser — the digest's referential detail (per-CS mechanics, the mapping table) is worth preserving regardless of audience; the preserved class IS the evidence-grade tier, and digest-style evidence layers compound across the progressive-report series as the citation bank — framework skills
- 2026-11-24 — **Milestone verdict** — the user's milestone verdict at the attachments test's success: "the basic relationships and entities are locked in for baseline knowledge capture" — the brain's record classes and link configurations proven end-to-end live this day (session→workspace, analysis→reference→seam, the label join key, the identity gate, the set-member anchor); catches the phase transition from structure-building to knowledge-capture as what lies ahead — framework
- 2026-11-23 — **Document history handling** — portable-sdlc: how CS/plans are preserved at close — D11's delete-at-close (text lives in git history; retrieval needs the ai) vs the archived `Docs\history\` folder with README hyperlinks (the user's need — not git-savvy, browsable in the editor); includes the stale plan-section line in `portable-docs` (canonical+deployed L406 still says archive-at-close); the sweep decides the disposition and the line's fate — framework (2026-11-26 sweep note: the embedded stale plan-line clause is DISCHARGED — the fix executed ad-hoc this day, canonical L427-429 rewritten, home redeployed, verify-skills GREEN; the remaining subject is the history-handling design decision itself)
- 2026-11-23 — **Session handshaking lifecycle** *(promoted to **I-019** 2026-11-24 — the design settled in conversation; the record above carries it)* (the extraction loop's first missing close-out — the 18:17Z run): the close-out currently posts at session-end (the goodbye) and is unenforced — work completed unreported and the backlog check passed anyway (the detection hole: detection exists for work-backlog, none for reporting-backlog); fix directions: the close-out posts unconditionally at work-complete (decoupled from goodbye), the master's pass reconciles runs-fired vs close-outs-received (the launch records already live in the activity log), and the minion lifecycle gains a background mode (task-injected, autonomous completion check, self-terminating after posting) vs the interactive minion — a session mode, not a different agent; spans virtual-minion-bootstrap + second-brain's execution contract + the master's pass; extended 2026-11-24 — the completion cue (the user's felt version of the same hole): nothing in a minion's window says the work is done — two completed extraction runs sat idle in open windows and the user asked why they don't say "close me now" or how to tell by looking; fix direction added: the minion contract's final act gains a terminal completion announcement — one last output line stating the work is complete and the window may be closed; the stopgap meanwhile is the inbox as source of truth (ask the master which windows are closable) — framework (2026-11-26 sweep note: this item is the I-019 promoted-record line carried along — I-019 remains its own open idea; the bundle's disposition for it is to leave I-019 standing, awaiting its spawn word)
- 2026-11-23 — **Vault-curation posture** (user preference, expressed in the .platform cleanup): the user prefers minimal per-workspace record sets — exactly the four elements an initial repo-analysis run yields; same-question re-runs will recur and each currently *adds* a report (the r1→r2 pair was pruned by hand this day, processed posts included, to keep the set at four) — the doctrine's designated supersession trigger fired and was resolved ad hoc; a supersession-or-prune mechanism or a standing curation policy is the open design question — second brain
- 2026-11-22 — **Informal-item linking logic** (follow-on to cs010's drop zone) — second brain

## I-021 — The portable-pair bundle: status vocabulary, the scratch-pad boundary, minting at assignment, and the acceptance gate pair

**✅ Done 2026-11-25** (cs015, merged to `main` 2026-11-25 on the user's
acceptance receipt — the bundle delivered: the five-value status vocabulary,
the bucket-as-scratch-pad promotion boundary, minting at assignment with
CS-side Sources sections, the acceptance-to-proceed gate between Final and
plan, the three rides-alongs (the hot-fix lane, the master-pass close duty,
the grill-skip hardening), and this doc's normalization pass. The formal
test pass is excepted as impractical — the branch would stay open too long;
the self-application is the test: this CS ran its own design live and the
next CS cycle runs the new mechanisms live). Captured 2026-11-25 from the
day's design exploration (the user's
direction: create under the old system — the minting rule this idea proposes
is what makes "(old system)" necessary). A bundle of portable-sdlc and
portable-docs enhancements from one converged thread; every element arrived
at with the user in the loop. Absorbs the talk/command-boundary bucket line
(2026-11-25). Self-application candidate: when this reaches a CS, that CS
should pilot the acceptance gate this idea describes.

**1. The status vocabulary (portable-docs format; portable-sdlc transitions).**
Five values — **Open / In progress (cs link) / Done (cs ref) / Implemented
(extension, date) / Dropped**. The marker shapes and the section-placement
rule (open ideas above; Done and Dropped below) live in portable-docs, which
governs the ideas doc's format; the transitions live in portable-sdlc (stage
6 marks Done; the sweep's dispositions map to status changes). One
normalization pass over the live ideas doc: the stale I-020 "In progress"
pointer, the `?` prefixes on I-005/I-007/I-008/I-009, and moving the
implemented-but-unmoved sections (I-009, I-005, I-007, I-008) below Done.

**2. The bucket is the scratch pad — the promotion boundary (portable-sdlc
stage 1, amending I-009's text).** The agent may capture freely INTO the open
bucket — scratch-grade by design, mix/match/remove is its nature; everything
past the bucket (ideas doc proper, attention list, board writes) is
promotion, and promotion is the user's word. The ambiguity move: when
capture-vs-talk is unclear, ask ONE question — never guess toward
artifact-promotion. The scratchpad third-door concept from the 2026-11-25
discussion is retired: the bucket already is the third door.

**3. Minting at assignment (both skills).** The CS sequence is the only
execution ledger — cs### strictly sequential by initiation order (codifying
the existing de facto practice). I-### numbers are NOT minted at idea capture
or promotion: they are minted when the user assigns ideas to a CS (the
sequence's step 2 — the assignment act mints the number as its receipt).
Pre-mint ideas are **candidates**: named, unnumbered, scratch-grade. The
linkage is N:1 and 0:1, declared on the CS side — the CS gains a **Sources:**
section listing its I-### and/or EAT-#### entries (two intake streams — the
ideas doc and Jira tasks — one CS sequence). Grandfathered: I-001…I-020 keep
their numbers and their history.

**4. The acceptance gate pair (portable-sdlc + portable-docs).** The
lifecycle gains the user's **acceptance to proceed** as an explicit gate
between CS-Final and plan (the 2026-11-25 sequence, step 4): an in-window
checkpoint — the minion pauses at Final, the user accepts to proceed in the
session; if the user disengages, the stage-5 hold machinery applies by
analogy ("awaiting your acceptance to proceed" surfaces on the attention
list). The record is light: a dated accepted-to-proceed line in the CS status
or the activity log — no new status value required. The design statement: no
spend begins (plan) or ends (close) without the user's word — the 2026-11-24
stage-5/6 hold and this gate are one pattern at two positions.

**Rides-along candidates for the same CS** (smaller, same pair-anchored
shape): the formal-or-extension test gains the **user-directed-hot-fix lane**
(the 2026-11-24 acceptance-hold hot fix as the exhibit — behavior-changing,
user-commanded, self-validating same-day); the master-pass close-execution
duty (stage 6 assigns it) mirrored into `virtual-administrator`'s own text;
the **grill-skip hardening** — a CS with no Acceptance section after the
grill is a question to answer, not an omission to accept.

**Migration (the user's assessment, 2026-11-25: agreed with refinements).**
Because CS creation and execution have been disciplined, the only conversion
a previously-used repo needs is the **ideas-doc reorganization** — marker
standardization, section placement, and the coexistence representation:
repos grandfathered under the old regime hold **numbered ideas with no CS**
(this repo's I-019 and I-011 — minted at promotion), which the new system
says should be unnumbered candidates, so the reorganized doc must show
legacy numbered ideas and new-regime candidates side by side without
pretending they are the same thing. Two boundary rules complete it: an
**in-flight CS at drop time completes under the regime it started with**
(no mid-CS conversion), and a **repo without an ideas doc needs no
conversion at all** — the new behavior is its first behavior. Everything
else is forward-looking: the bucket/board/vault/`.state\` artifacts are
untouched, and historical I-### references in logs, session records, and
vault notes stay valid under the grandfathering.

**Deliberately not in this bundle:** the history-handling design question and
its L406 defect (open bucket lines — the design is still open); the
roadmap/themes layer (explored 2026-11-25, shape undecided — a Themes section
vs a separate roadmap doc).

## I-020 — Artifact-path session linkage: the transport post and reference note carry no session

**✅ Done 2026-11-24** (cs014, closed on the user's Obsidian receipt — the
artifact-session link resolved **automatically** on the clean test vehicle,
`test-hello-world-2026-11-24`, from the stamped session label; the
session-label hot fix rides the close). Captured 2026-11-24 on the user's
direction ("we need to open a bug fixes idea") after their test-prep
observation: "[[artifact-20261124T150710Z-
locationless-ashleydirect-repo-inventory]] doesn't have a link to a session."
A **bug fix** against the cs013 mechanism, which closed 2026-11-24 with the
gap intact — the implementation matches the contract as written; the contract
is what dropped the leg.

**The problem:** the artifact path has no session linkage anywhere, while the
analysis-report path does. The analysis-report post carries
`session: <the producing session's id>` and its note resolves it to a
`session:` wikilink against the vault's session records (omitted when
unresolvable). The cs013 artifact transport post's envelope carries no
`session:` field, and the reference-note property mapping lists only
`workspace:` / `artifact:` / `source:` / `captured:` — so nothing ties a
preserved artifact or its reference note to the session that produced the
material; in the graph the artifact hangs off its workspace link and the seam
file only (the seam carries no frontmatter by design, so the reference note
is the only possible link home). The AshleyDirect import — the artifact
path's first live use — compounds it: the original analysis-report note was
removed at the user's direction during the import, so the analyst session
record (`internal-20261123T193733Z-locationless-generic-analyst`) now has no
living link to the inventory material it produced.

**The fix direction:**

- The `kind: artifact` transport post gains `session: <the producing
  session's id>` (`virtual-session-collector`, the artifact-transport
  section).
- The reference note gains `session:` — a wikilink to the producing session
  record, resolved by matching the post's session id against the vault's
  session records, omitted when unresolvable (the analysis-report rule,
  unchanged).
- The converter's reference-note writer, the harness, the store contract's
  property mapping and cross-reference convention, and the collector
  contract follow. The seam stays frontmatter-free.

**Open questions** (the grill agenda):

1. The resolution rule for lineage-carrying artifacts: the shipping
   session's own id (for the AshleyDirect post this resolves to nothing —
   the cs013 minion's session id is unrecorded) vs through-lineage
   (`source:` → the referenced processed post's `session:` — resolves this
   existing case to the analyst session automatically) vs
   own-session-first-with-lineage-fallback.
2. The stopgap for the one existing reference note: hand-patch
   `brain\ashleydirect-repo-inventory.md` with
   `session: "[[internal-20261123T193733Z-locationless-generic-analyst]]"`
   now, vs leave it to the fix's own migration (the `-MigrateTaxonomy`
   precedent: DryRun-first, idempotent, frontmatter-only), vs both.
3. Disposition: rides the weekly sweep default, or jumps the queue as a bug
   fix (I-009's urgent-or-broken clause allows ad hoc handling).

**Relationships:** completes cs013's chain (analysis → reference → seam)
with the session leg the analysis path already has; the resolution rule
should match the analysis-report `session:` semantics exactly; spans
`virtual-session-collector` (the transport-post envelope), `second-brain`
(store contract, converter, harness), and the cs012 migration-mode precedent
for any existing-note repair.

## I-009 — Bucket ideas: batched cadence for small framework changes

**✅ Implemented 2026-11-20** — ad hoc (user direction; extension-class, no
CS): the bucket process is in `portable-sdlc` stage 1 (§ Bucket items and the
sweep; version 1.1.0), the bucket format in `portable-docs` (version 1.1.0),
both canonical edits deployed hash-verified to the home (SHA256 AB745572 and
98273956, gate GREEN); the **Buckets** section above is live in this doc
(open bucket seeded with the CRLF-drift item moved off the attention list);
the startup report carries the bucket line in `virtual-agent-bootstrap` §3
step 5. No Jira task (framework-internal work).

Add a **bucket mechanism** to idea management: small framework changes
accumulate as one-line bucket items and are applied in a weekly batched pass,
so expressing an idea in a live session costs one line — not a paragraph,
and not a CS.

- **Two idea classes.** **Full ideas** (as today — each merits its own record
  and likely a CS; the brain test: it needs decisions of its own, spans
  resources, or outgrows a line) and **buckets** — standing ideas whose body
  is a list.
- **Capture rule (user direction, 2026-11-20):** every idea the user expresses
  in a session lands as one line in the **current open bucket** — date,
  change, target. The agent catches, never triages: no in-session
  classification, no rationale paragraphs (rationale stays in the activity
  log where the direction was given). Applied items leave the bucket at the
  sweep; the log and the commit are the record.
- **Idea management = the sweep (weekly).** The reorganization point: sort
  items into their buckets, promote, drop stale, and apply the survivors in
  one batched pass — one branch, one commit series, one gate run. The sweep
  is the implementation stage for the batch; items do not individually pass
  stage 2.
- **Ad-hoc override (user direction, 2026-11-20):** anything urgent (wanted
  now) or broken is handled ad-hoc in the session under the normal rules and
  never enters the bucket.
- **Promotion (the escape valve).** Any item, any time, on the user's word:
  it applies immediately (trivial) or promotes to a full idea — the brain
  test is the promotion test. I-005 is the canonical promoted case.
- **Initial buckets:** **framework skills & profile** (canonical/deployed
  skills, persona, rules); **this repo** (repo-local skills and docs). Split
  a bucket when one earns it.
- **Affects:** the ideas doc (the buckets section and the capture
  convention); `portable-sdlc` stage 1 (the bucket class — one-line capture,
  batch entry via the sweep, the stage-2 formal-or-extension test as the
  promotion path; a canonical skill change, gated deployment); the
  `virtual-agent-bootstrap` startup report (§3 step 5 gains the bucket line);
  no board task — the dashboard line is the standing surface (user direction,
  2026-11-20).
- **Startup dashboard reporting with aging (user direction, 2026-11-20):**
  the opening session-state report carries the bucket's state — open item
  count and the oldest open item's age (each line already carries its date) —
  and flags the incremental update **overdue** when that age passes the
  cadence threshold (7 days, the weekly default, user-adjustable). Aging is
  the reminder mechanism: no fixed weekday, no board task.
- **Open questions:** whether the two initial buckets are the right split or
  one catch-all serves first. *(The sweep anchor and board-tracking questions
  were resolved 2026-11-20 — dashboard-reported with aging, no fixed day.)*

## I-005 — A second brain for the virtual framework

**✅ Done 2026-11-20.** Executed and closed in
cs006 (merged to `main`
2026-11-20): the second brain is live at `brain\` — the standalone in-repo
Obsidian vault (flat layout, the dual-duty tag taxonomy, the generated
index, the `.obsidian\` two-list contract), fed by the repo-local
`second-brain` skill as the sole mechanism-writer, fired fire-and-forget at
the ingestion pass's tail and retrievable by the documented search
convention; the workspace entity (one note, `#workspace` + `#ea/repo`) and
the recent-workspaces memory are live in the spawn flow; the backfill
converted the processed corpus (42 session records + 4 workspace notes at
implementation; 44 after the first streamed extraction run); the capture
stack (`engineering-knowledge-capture`, `opencode-session-export`) was
deleted outright and `Docs\history\` retired with the stage-6 disposition
retargeted to delete-plus-traceability-line (D11 — cs006 is the first CS to
close that way). Per the user's direction to close now (2026-11-20), two
runtime receipts remain open at close: the recent-workspaces spawn-offer
test (the memory is written master-side at the next spawn) and the
fresh-session retrieval receipt (the in-session half passed during
implementation — index-alone orientation, workspace and tag scoping).
*(Restructured by cs007, merged 2026-11-20: workspace and repo records are
now separate notes under the identity view — the one-note dual-tag shape
described above is historical.)*

**→ [EAT-2023](https://ashley-furniture-team.atlassian.net/browse/EAT-2023)** —
assigned to the EA Kanban 2026-11-19 (user direction): Task, Up Next, the
board's tracker for this idea's work.

Add a second brain to the virtual framework: a persistent, retrievable
knowledge layer that sessions write to and read from, so that what the work
produces and learns survives session boundaries.

- **Why (design hint):** the framework already generates the raw material —
  the activity log, session reports (`inbox\internal\processed\`), CSs and
  plans, the board summary — but it is scattered narrative, rotated into
  archives, not queryable knowledge. And the first constitution rule
  (`Tools\user\rules\scale-shifting.md`) *assumes* this layer exists: "any detail
  you cannot currently hold is something to retrieve on demand." The second
  brain is what you retrieve from.
- **First concrete feed (moved from cs003, 2026-11-18, user direction —
  "it sits more naturally there"):** the **recent-folder-locations memory** —
  a persisted list updated at every minion/developer launch (path, last-used,
  count), offered most-recent/frequent first when a spawn needs a location —
  pointing at repo cards once they exist. The first small-scale instance of
  the capture-and-retrieve loop, and a concrete case for the store question
  below (machine-local `.state\` was the leaning when the idea lived in
  cs003).
- **First-class artifact (user direction, 2026-11-18): the repo card.** Every
  repo a minion interacts with gets a **standalone card** in the second brain
  — created at first interaction and persisted across sessions. The card
  serves twice over:
  - it is the **starting point for frequent locations** — the
    recent-folder-locations offer points at repo cards, not bare paths, so
    the spawn flow says "which repo" in knowledge terms;
  - it is the unit that serves the owner's **EA role**: as cards accumulate,
    they map the enterprise — each card a system node carrying what the EA
    role needs to know about that repo.
- **User direction (2026-11-19): plan the Obsidian tags; convert the existing
  reports.** Two scope additions: (1) the **tag taxonomy for the Obsidian
  store** is a planned design item, not an afterthought — the tags are what
  retrieval organizes by, so the plan comes with the store design; (2) the
  **existing material is in conversion scope** — the archived session reports
  (`inbox\internal\processed\`) predate the second brain and must be converted
  into it, not left behind as narrative.
  - **Tag decisions (2026-11-19, user direction):**
    - the virtual collector reports carry **`#session-record`** (renamed
      from `#minion-export` by cs006, 2026-11-20 — the tag says what the
      note is);
    - repo cards carry two tags: **`#ea-entity`** — the card is an element
      from the enterprise architecture metamodel (the ecosystem metamodel the
      `enterprise-architect` skill works from) — and **`#ea-repo`** — which
      element it is (the repo element).
  - **Ad-hoc ingestion (2026-11-19, user direction):** the second brain can
    also ingest random informational documents from time to time —
    miscellaneous reference material outside the structured feeds (session
    reports, repo cards); the ingestion path and how such documents are
    treated (tagging, curation) are part of the design.
  - **History-folder disposition (2026-11-19, user direction — not an open
    question):** `Docs\history\` becomes redundant when the brain is
    implemented. The archived CSs and plans convert into the store like the
    session reports; the stage-6 archive-to-history step retargets to the
    brain conversion; git history remains the versioned record (the cs005
    no-preservation-copies posture). Sequencing: the conversion lands before
    the folder retires, and the ideas doc's history links retarget to the
    store.
  - **Activity-log disposition (2026-11-19, user direction):** the activity
    log and the vault are distinct and both needed — the log stays the
    in-repo record of virtual-agent actions, the vault is the knowledge
    repository; neither feeds, indexes, or replaces the other.
- **Affects:** a new skill or skill family (capture, retrieve); a **new
  extractor stream** — separate from the `virtual-administrator` pass, whose
  activity log stays its own output (2026-11-19 direction: the administrator
  is not burdened with knowledge extraction or formatting); the **capture
  stack replaced** — both capture skills (`opencode-session-export`,
  `engineering-knowledge-capture`) are deleted by cs006 and one repo-local
  `second-brain` is authored in their place; the
  minion spawn flow
  (the location offer reads from repo cards); the **existing-corpus
  conversion** — a one-time backfill that converts the archived session
  reports into the store (2026-11-19 direction).
- **Constraints:** capture must not become a second unqueryable dump — the
  activity log's lesson; retrieval is the point, not storage.
- **Open questions:** what store and where (an Obsidian vault? — the
  2026-11-19 direction has the tag taxonomy planned for the Obsidian store,
  so the design works from Obsidian); what gets
  captured — everything, or curated knowledge (decisions, lessons, findings,
  answers); how retrieval works in-session (search, a query skill, an MCP
  surface); relationship to the existing records — the activity log, the
  processed session reports, `Docs\history\`'s archived CSs and plans (feed,
  index, or replace each — history and the activity log settled below); write discipline (which session
  variants capture, and at what moments); **the repo card's shape** — what a
  card holds (identity, domain, owning team, key docs, board associations,
  launch history?), where cards live relative to the locations list (the card
  is the node, the locations memory the recency index?), the creation trigger
  (first minion interaction, first EA touch?), and how the EA map reads the
  cards (a view over the card store?).

## I-007 — Portable docs and SDLC: `portable-docs` and `portable-sdlc`

**✅ Done 2026-11-19.** Executed and closed in
cs005 (merged to `main`
2026-11-19): the portable pair is the methodology of record — `portable-docs`
(the document standard; the change-file story integrated as one narrative,
ideas → CS → plan → CR, the plan-document standard moved in from
`writing-plans`) and `portable-sdlc` (the six-stage methodology with the
stage cross-reference map and the current-practice doctrine); the ownership
boundary is the applicability block in both skills; the 16 mapped skills
carry reverse framework-role lines; `basic-docs` and `virtual-agent-sdlc`
were deleted at merge with no preservation copies (user direction).

Recreate `basic-docs` and `virtual-agent-sdlc` as **`portable-docs`** and
**`portable-sdlc`** — the methodology-of-record skills rebuilt under a name
that says what they are. Two objectives:

1. **Fully integrate plans and enhancements into the change-file management.**
   The plan documents and the accumulated enhancements (the `cr###x` naming,
   the external-CR path, the formal-or-extension doctrine) become one coherent
   change-file story carried by the recreated skills — not conventions
   scattered across a docs skill, an SDLC skill, and a plan skill.
2. **Make the ownership boundary explicit.** The portable-* skills are meant
   to be used for the owner's **owned repos**; they are not expected or
   enforced in a repo the owner does not control. Incremental adoption of
   external SDLC practices is expected to occur over time, so now is a good
   time to get the pattern right.

- **Benefit (user direction):** this enables rapid improvement of the SDLC
  and docs while not complicating interaction with unowned repos — the
  boundary makes the fast lane safe.
- **Why now:** the 2026-11-18 naming fix (`cr###x`) showed the change-file
  conventions are already evolving quickly; the ownership-scoping question
  surfaced the same day in the Discovery Idea work (teams are domains, intake
  is theirs); and the 2026-11-16 deferred "docs-skill rename/rewrite"
  (deferred with I-004) materializes here.
- **Affects:** `basic-docs` and `virtual-agent-sdlc` (recreated and renamed);
  the cross-reference sweep across the framework (the SDLC skill is referenced
  by the bootstraps, the design doc, and basic-docs itself); the
  plan-document standard (currently carried by `writing-plans`); the
  unowned-repo posture — restated from a conversion rule into an ownership
  boundary.
- **Open questions:** canonical home for the portable-* skills
  (`Tools\user\skills\`, the framework roster, or user-level only); sequencing
  against cs003's reference sweep (Friday's work already rewrites SDLC
  references — rename before, with, or after); what "fully integrate plans"
  means concretely (the plan standard moves into portable-docs, or
  portable-sdlc references `writing-plans` as-is); how the not-enforced
  boundary is expressed in the skills (an applicability statement, a trigger
  contract) and where incremental external adoption gets recorded as it
  happens.

## I-008 — Complete abandonment of the opencode skills: translation, normalization, elimination

**✅ Done 2026-11-19.** Executed and closed in
cs004 (merged to `main`
2026-11-19): the profile skills folder is at zero — 8 skills translated to
normalized framework canonicals (including the `engineering-knowledge-capture`
rename), 20 eliminated with recorded basis (the `ashleycode-resource-archive`
retains the abandoned corpus), the 14 already-migrated canonicals normalized
under the contract now codified in `writing-skills`, the verification
instrument made line-ending-stable (`Tools\scripts\verify-skills.ps1`),
and the capture-stack duplicate retired. The home carries 29 skill folders;
the post-restart session advertises zero profile-sourced skills.

Original idea:

Complete abandonment of the opencode profile skills. Create a more
streamlined, coherent translation in the virtual frame that optimizes
placement, encapsulation, and cohesion, and identify candidates for
elimination due to lack of likelihood of use or as victims of the
optimization process. (User direction, 2026-11-19.)

- **Why (user's framing):** build on single, deliberate layers rather than
  multiple layers of inherited ideas that amplify nondeterministic variance
  in the agent; the framework's key concerns are correct placement,
  encapsulation, and cohesion of function.
- **Affects:** the 28 remaining profile skills (`~\.config\opencode\skills\`);
  the 14 already-migrated framework canonicals (a normalization pass — the
  2026-11-19 audit found inherited variance concentrated in encapsulation:
  dangling references, origin-host residue, frontmatter-shape drift, a stale
  CI marker the prior record claimed removed, and a line-ending channel
  asymmetry that silently breaks raw-hash verification); `writing-skills`
  (the migration checklist and normalization contract land there); the
  profile `capture-session-history` prompt duplicate and `AGENTS.md` §6;
  the ledger, design doc, and integration doc.
- **Approach:** disposition every profile skill — **translate** (framework
  canonical, normalized), **user-personal** (domain-specific, home only), or
  **eliminate** (low likelihood of use, or victim of optimization: substance
  superseded by the `ashley-standards` corpus channels, or process-decided
  exclusions) — grounded in the 2026-11-19 stack scan of the user's source
  trees and the corpus tool surface; apply the normalization contract to
  everything that lands; record every disposition in the ledger.
- **Constraints:** nothing is lost silently — eliminations are recorded and
  the preserved archive retains the abandoned corpus; profile config edits
  stay ledger-recorded; the re-skill-load needs an opencode restart to
  observe.
- **Depends on:** nothing open — the I-002 inventory protection is
  satisfied (superseded 2026-11-18), the archive exists, the corpus server
  is reachable.


## I-017 — Preserve-first artifact ingestion: the source seam, reference notes, and the taxonomy resolution

**✅ Done 2026-11-24.** Executed and closed in
cs013 (merged to `main`
2026-11-24): the vault gained the **source-material seam** (`brain\artifacts\` — raw text preserved byte-identical, taxonomy-free by construction, graph-excluded via the committed filter, full-text searchable; created lazily) and the **reference note** record class (`#artifact-summary`, one per artifact, flat at the root — the knowledge record completing the chain analysis → reference → seam, the set relationship on the analysis note's `artifacts:` list, backlinks covering the reverse). The **`kind: artifact` transport post** is any-session transport — the analyst's set-shipment at close (report plus artifacts; the temp scratch the staging-and-polishing space) and any session's standalone grab are the same post; the converter writes the seam + reference note before the analysis note, the seam filename is the identity binding, a slug collision reports loudly and never overwrites. **Size policy: no gate, no threshold** (user-ruled) — the ship decision is the judgment; the documented escape is a reference note alone + `source:` pointer for secrets/enormous material. **The taxonomy resolution landed:** `#reference/unfiled` retired, `#list` retired, `#analysis-report` stands alone (the `#reference` family dissolved — form-words and function-words evicted, kinds remain), `#artifact-summary` added; the drop zone routes preserve-first (artifact path or analysis session) — never pooled. The **`-MigrateTaxonomy`** mode (the cs012 pattern, DryRun-first, idempotent, re-runnable, harness-covered) executed the migration on the real vault: 5 notes retagged, the `list` tag dropped, the committed `graph.json` updated (seam exclusion, retarget, new color group), the index regenerated (new count rows + the seam-count `Artifacts` line). **The first live use (user-directed):** the AshleyDirect inventory imported as the standalone test — the receipt validated (seam byte-identical to the 348-entry list), the superseded analysis-report note removed (one record of the material, not two). Harness 91 → 133 assertions.

## I-016 — The dot-name fix: vault note normalization for dot-prefixed workspaces

**✅ Done 2026-11-23.** Executed and closed in
cs012 (merged to `main`
2026-11-23): the converter normalizes dot-prefixed workspace/project names
by one rule at the parse boundary — the leading dot strips from every
derived surface (note names, `workspace:` wikilinks, `project:` properties,
the path probe), while disk paths, remote URLs, and body text keep their
true dotted forms, and the probe falls back to the dot-restored folder
(exact match first; a distinct-folders collision merges under the
normalized name, an accepted recorded limitation). The `-MigrateDotNames`
migration mode — generic over any dot-name family, re-runnable, idempotent,
DryRun-supported — relinks mechanism-authored frontmatter property lines
only (bodies untouched; the authored-once bend user-ruled in the grill),
renames-or-merges the repo note, and retires dot-named workspace notes;
parse-time normalization is the no-regeneration guarantee. The live
`.platform` family reconciled same-day: `platform.md` (kind repo, the real
dotted path, the `repo-platform` link, sessions 2, both records in the
launch history and Recent sessions), `repo-platform.md` (the true remote
`https://github.com/a1p-apps/.platform`), the dot-named pair retired, the
hidden side's session record relinked, the analysis artifact untouched (it
already pointed at the normalized side). The doctrine landed in the store
contract (the naming, property-mapping, and migration-mode clauses) and as
a pointer line in the collector's slug guidance — retiring the 2026-11-23
dot-drop ruling at its source; the analyst persona untouched. The harness
carries the normalization, collision-probe, and migration coverage
(red→green; the fixture faithfully mirrors the live split state). The
Obsidian receipt — the workspace note visible in the graph, joined to its
repo note and both session records — is the user's, at the next vault open.
No board task (idea-stage).

## I-015 — The `repo-analysis` skill

**✅ Done 2026-11-23.** Executed and closed in
cs011 (merged to `main`
2026-11-23): the skill delivered — one home-deployed contract
(`Tools\user\skills\repo-analysis\SKILL.md`, canonical + hash-verified home
deploy, gate GREEN) carrying both sides of the flow: the master-side
locate-or-clone (reuse-as-is, never mutate; clone-then-bind overriding the
§5 location ask) and the analyst-side standardized baseline — the condensed
GitHub profile via the API (env token, then the credential-manager
fallback, graceful degradation without one), the deployment environment,
the external dependencies — composed with the run's investigative questions
into one analysis-report artifact (the `Baseline` subsection opens
`findings`; the cs010 class contract unamended; the repo note untouched).
Seven open questions grilled to Final in-window; the implementation session
does not initiate the process (user direction) — the first live run
executed master-side the same day (`afi-internal/gtm-customs-api`, cloned
HEAD `e082722`, the analyst's baseline+cr002a artifact, the four record
classes verified in the vault with resolved graph joins — the user's
Obsidian receipt); the reference repos repointed from the idea's two
example names to the afi-internal pair. The permission delta (the new-path
`inbox\**`/`logs\**`/`temp\**` allows, ledger-recorded) remains the user's
manual procedure. No board task (idea-stage).

## I-014 — The analysis-report: an optional refined-analysis artifact in the reference family

**✅ Done 2026-11-22.** Executed and closed in
cs010 (merged to `main`
2026-11-22): the analysis-report record class (`#reference/analysis-report`,
plus `#list` when list-form) with its authored-once lifecycle — authored at
the analysis close under the optionality criterion, live-reviewed in the
analyst's window, posted as an artifact post, converted write-once by the
extraction run, immutable thereafter — the artifact-post kind (`kind:` the
router of record in the one `internal` producer lane), the informal inbox-root
drop zone (`#reference/unfiled`), the `#reference` family with the
`#ea-entity` rename applied by the converter at the next extraction run (the
vault stayed out of CS commits throughout), the locationless workspace
(`locationless.md`, the relevance binding rule, the no-location option on
every spawn decoupled from the artifact duty), the analyst's artifact-at-close
duty with its two posture carve-outs (artifact post; `temp\` scratch), and the
repeatable converter harness (`Tools\scripts\test-convert-to-brain.ps1`, 47
assertions, TDD). The first live use — the EAD entity catalog — remains a
user-initiated analyst session away; the scratch permission config edit
(`temp\**` allow, ledger-recorded) is the user's manual procedure. No board
task (idea-stage).


## I-012 — Host the virtual agent repo on GitHub: afi-sandbox/mpennell-virtual-agent, moved to source\repos

**✅ Done 2026-11-21.** Executed and closed in
cs009 (merged to `main`
2026-11-21): the repository is hosted at
`https://github.com/afi-sandbox/mpennell-virtual-agent` (private,
confirmed by evidence — the anonymous GitHub API 404); the reference
sweep repointed the four live in-repo surfaces (the README launcher,
`virtual-agent-bootstrap` §1 binding + §5 launchers, the home-deployed
`virtual-minion-bootstrap` vault location, `virtual-session-collector`
paths including the two escaped permission forms) plus the user's
shell-profile launcher function (`myagent`, now pointing at the new
path), with home deploys byte-copied and hash-verified; the converter
gained the path rule — `Update-WorkspaceComputed` refreshes the
workspace note's `path:` frontmatter property and body Path line for
locally-present workspaces (empty-path case preserved),
harness-verified. Direct-to-main stays (cs009 D8); the `second-brain`
branch deletes before the push (D9). What stays open as manual
procedures: the physical move of the working copy from `source\projects\`
to `source\repos\` — the user's, after both sessions end (the profile
launcher already points at the new path, so `myagent` must not run
before the move); the post-move vault receipts at the next extraction
run (the workspace note's path self-heals via the new rule and
`repo-mpennell-virtual-agent.md` is created from the new origin, closing
the I-010 analysis's standing local-only example); and one stale spawn
offer before the recent-workspaces memory self-heals (D11). No board
task (idea-stage).

## I-013 — The first bucket sweep: second-brain link fix, transition path, static agent registry, generic-analyst, CRLF drift

**✅ Done 2026-11-21.** Executed and closed in
cs008 (merged to `main`
2026-11-21): all five sweep items delivered as one batch — the second-brain
update-path serializer now quotes link-valued frontmatter values and
normalizes leading blank lines (the harness surfaced a second serializer
defect — unbounded blank-line growth per update pass — fixed in the same
change; the live repair ran at user direction and the three remoted workspace
notes carry quoted `repo:` links again, PyYAML-verified), the observed Jira
transition path is recorded in `jira-kanban-manager` §4, the static agent
registry (`registry.md`) replaced roster filesystem discovery in both spawn
menus with the gate pairwise-checking rows against the agent files, the
generic-analyst persona landed (category `Analysis`, forward-declared
`research` profile), and the CRLF cleanup covered seven home copies (the idea
listed five; the live audit found two more) byte-copied from LF canonical
with the byte-copy deploy rule added to the deployment disciplines. The
registry's Profile column forward-declares the design thread's
session-profiles (work/research/master) without building the mechanism — the
design thread's remaining components stay with the session record until
captured as a full idea on the user's word. No board task
(framework-internal work, the cs001–cs007 posture). The user-side Obsidian
graph confirmation was not explicitly recorded at close — the repair verified
programmatically (quoted values, YAML strings).

## I-006 — The profile-agnostic endgame

**✅ Done 2026-11-18.** The goal — abandon the profile's agentic resources as
live dependencies — is complete. The profile abandonment act in
cs003 (merged 2026-11-18) removed
`agents\` (16), `rules\` (27), and the nine migrated skills; `writing-skills`
and `jira-updates` became framework-owned canonical deployed to the home
(hash-verified); and the final residual — the profile `jira-updates` copy,
the last live dependency — was deleted 2026-11-18 as a user-directed
extension-class change (the formal endgame CS was overtaken by events and
never needed). The framework runs entirely from `~\.agents\` plus the config
`instructions` wiring. The two remaining profile config edits (the AGENTS.md
rewrite, the opencode.jsonc `instructions` array) are **accepted-with-ledger**
(user direction, 2026-11-18) — the profile-changes ledger and the preserved
archive are the protection. Fingerprint-mechanism work: none in scope.

Original idea:

Abandon the managed profile's agentic resources — the `agents\` and `rules\`
folders — as live dependencies, and rely entirely on the framework's own
tooling. The corpus is retained as an **idea source**: when authoring a new
framework-owned agent or rule, the old resources are consulted for ideas, then
the artifact is authored fresh against the framework's doctrine.

- **Evidence (2026-11-17 assessment):** agents carry near-zero historical
  usage — every substantive result was produced by master and developer
  sessions, framework skills, and the standards server. The always-apply
  rules are mostly duplicated or superseded by framework doctrine, with
  direct conflicts (changelog ritual vs D7, the `augment_ai:` prefix,
  `00_delegation`'s ambient-spawning license). The rules corpus's thinking
  tier survives in the constitution (`Tools\user\rules\`); its application tier
  ages fast and belongs in skills.
- **Target shape:** rules = the owner's transcendent constitution
  (`Tools\user\rules\`, always-apply, scarcity-disciplined); skills = all
  procedural and language-specific knowledge; agents = the framework-owned
  roster (`Tools\user\agents\`) selected by the master's spawn section and bound
  by `virtual-minion-bootstrap`.
- **Transition risk:** the language-standards corpus (~2,300 lines) is the
  one content set with no current substitute — development sessions lose
  stack standards until language skills are authored. Abandonment is a
  posture until the deletion/deployment step, which is formal-track (it
  takes sessions offline while the corpus is replaced).
- **Depends on:** the inventory dependency is satisfied — the preserved
  profile archive plus the ledger measure and protect the profile state
  (I-002 superseded 2026-11-18; see the Done section); strengthened by the
  second brain (I-005) — the retrieve-on-demand layer that makes the corpus
  safe to abandon.
- **CS bundling (updated 2026-11-18):** originally bundled with I-002 (user
  direction 2026-11-17); with I-002 superseded the endgame CS is I-006's
  alone.
- **Tools consolidation (user direction, 2026-11-18)** — lands with the
  bundled endgame CS, not cs003 (whose out-of-scope already excludes it).
  With the profile archive existing
  (`C:\Users\mpennell\source\projects\ashleycode-resource-archive`), the
  endgame will:
  1. **deprecate `Tools\patched-skills\`** — the restore-after-rebuild
      workflow dies with the profile-dependency posture; the archive holds the
      captured tree, and the deleted-skills history lives in the archive and
      the ledger. ✅ Executed 2026-11-18 (user direction, ahead of the
      endgame CS): the folder is deleted; its README records live in git
      history, the archive, and the ledger row of the same date.
  2. **rename `Tools\user\skills\` to `Tools\skills\`** — the framework's one
     skills folder. ✅ Executed differently 2026-11-18 (user rearrangement):
     all three Tools collections consolidated under one parent,
     `Tools\user\` — `user\skills\`, `user\agents\`, `user\rules\` —
     mirroring the deployed home `~\.agents\`; the exact `Tools\skills\`
     name was not used, the one-parent grouping achieved;
  3. **move `jira-updates` and `writing-skills` to `Tools\skills\`** — from
      patched copies of profile skills to framework-owned skills in their own
      right (the Discovery Idea standard and the snippets-vs-scripts policy
      travel with them). ✅ Executed 2026-11-18 — writing-skills in cs003 D14
      (from the patched master), jira-updates by user direction; both now at
      `Tools\user\skills\` after the same-day rearrangement;
  4. **delete the residual framework skills from the opencode profile
      location** (`~\.config\opencode\skills\`) — the framework's copies are
      canonical. Partially executed: `writing-skills`' profile copy went
      with cs003's nine-folder deletion (2026-11-18); `jira-updates`'
      profile copy remains (verified 2026-11-18) and currently resolves
      ahead of its home copy (profile precedence observed in the live
      session's skill list) — deleting it hands loading to the home copy,
      the mechanism `writing-skills` already runs on. The original open
      question (loading mechanics after deletion) is answered by that
      observation.
- **Sequencing (user direction 2026-11-17):** focus on the top layers first —
  the constitution (`Tools\user\rules\`) and the roster (`Tools\user\agents\`) — and
  defer the skills-reconciliation deep dive (language-skills absorption, the
  pass-two/pass-three consolidations) until the top layers are settled.
- **Open questions:** whether the language corpus is absorbed as skills or
  left behind (deferred with the skills work); how the idea-source
  consultation is recorded when authoring new artifacts; absorbed from
  I-002 — whether the two remaining profile config edits (the AGENTS.md
  rewrite, the opencode.jsonc `instructions` array) are protected or
  accepted-with-ledger, and whether any fingerprint-mechanism work remains
  in scope.

## I-004 — virtual-subagent-bootstrap

**✅ Done 2026-11-17** (cs002, the subagent bootstrap delivered) —
the subagent bootstrap spawns a dedicated session that presents the profile
agent roster, verifies the bound repository, and assumes the user-selected
agent's persona; validated live on `enterprise-architecture-documentation`.
The two-bootstrap reorganization this idea replaced remains analyzed in
[ashleycode-integration.md](ashleycode-integration.md)
Parts 3-4. Redefined by the user 2026-11-17 from the original definition.

## I-001 — Adopt the managed profile's rules and skills where they overlap with basic-docs and basic-sdlc

**✅ Done 2026-11-16** (cs001, the SDLC adopted as `virtual-agent-sdlc`) — the unified
six-stage SDLC methodology was adopted as the `virtual-agent-sdlc` skill and
the developer variant was rewritten to route by its stages (2026-11-16). The
full methodology adoption (pass two: rewriting basic-sdlc and basic-docs) is
carried by the methodology skill's gated follow-ups — their inventory gate is
satisfied (I-002 superseded 2026-11-18).

Original idea:

It's very likely that I should embrace the embedded rules and skills when it
comes to overlap with basic-sdlc and basic-docs. Those are very effective in my
home lab, but I want to align with my work environment if the design is sound.

- **Affects:** basic-docs and basic-sdlc (user-level skills); the managed
  profile resources they overlap with — the planning/execution set
  (brainstorming, writing-plans, executing-plans, subagent-driven-development,
  finishing-a-development-branch), the review cluster (review-checklist rule,
  code-reviewer agent, requesting/receiving-code-review), the architecture
  decision records and docs-architect skills, the changelog conventions, and
  the delegation rule.
- **Approach:** evaluate each overlap against the 2026-11-13 layering analysis
  (runtime enforces actions; the managed profile provisions capability and
  disciplines; the virtual skills own identity, workflow, and experience —
  recoverable from this date's session record) and adopt the profile resource
  where that design is sound, writing the resulting precedence explicitly into
  the basic skills rather than leaving it implicit.
- **Depends on:** I-002 — profile surgery should wait until the current delta
  to the opencode configuration is protected.

## I-010 — Second brain bug fixes

**✅ Done 2026-11-20** (user direction: "i-010 is complete") — the
standing-collector posture ends with this close; future second-brain
defects start as new ideas or bucket lines. The items applied through the
routing's first live use rather than a sweep: the minion created cs007
from this record, grilled it to Final, planned, and implemented.
Closed out of the open-ideas area 2026-11-25 (user direction: "i-010 is
done enough. close it out") — the Done callout already stood; the
close-out's only further act was the structural placement.

> **Current items implemented in cs007** (merged to `main` 2026-11-20):
> the entity-model split (identity view — repo notes are remote-anchored EA
> entity records; workspace notes stay generic-folder), the cross-reference
> convention (frontmatter wikilink properties), the vault defect repairs
> (engine-pair commit — landed 2026-11-20: the first Obsidian open
> regenerated the pair and the startup pass committed it, `e11c555` +
> `38f388a` including `graph.json` per the contract's commit list;
> body/frontmatter single-sourcing, master-owned vault commits on main,
> board-key mining, the `status` property dropped), and
> the vault-wide wipe-and-regenerate repair.

- 2026-11-20: **the entity model.** The vault was expected to carry separate
  workspace and repo records — every visited folder a workspace record, and
  every git-repo workspace also a separate repo record, because a repo
  evolves a more specific schema than the generalized workspace concept.
  The implemented design is one dual-tagged note per folder (`#workspace` +
  `#ea/repo`). Fix direction: split the classes — workspace primary, repo
  the specialized entity. Complication to resolve: local git repos vs ones
  backed by a remote.
  - **Analysis (2026-11-20):**
    - The one-note collapse traces to a cs006 review refinement ("these are
      tags not cards" / "assign both tags to 1 card" — D3 as implemented);
      the expectation of separate records matches this idea's original
      shape, where the repo card was the first-class artifact.
    - Grain: the workspace is the machine-local operational footprint
      (path-bound, per-clone); the repo is the remote-anchored entity. The
      mapping is 1:1 today, but a second clone of a known repo would
      fragment the EA element across two notes and defeat the
      remote-anchored identity chosen as the mapping anchor.
    - The repo-specific schema slots already exist but sit empty on the
      workspace notes today (EAT board keys, key docs — "none recorded");
      under the split they move to the repo record, where the schema grows.
    - Priority consequence (user: workspace matters more if forced to one):
      the workspace record must stay fully functional standalone — launch
      history, sessions, the spawn-offer resolution — so the repo link is
      additive enrichment; a missing or stale repo link never breaks a
      workspace's operational duties.
    - Local vs remote, analyzed: the repo test today is git-ness
      (`Test-Path .git`; `remote:` omitted when absent — the host repo
      mpennell-virtual-agent is the live local-only case). The split must
      decide whether repo-record-ness requires the remote anchor (identity
      view) or git-ness suffices (mechanism view, name-anchored until a
      remote arrives) — the identity view would leave the framework's own
      host repo without a repo record until it gains a remote. Either way
      the anchor needs a change story: origin URLs move (migration, rename,
      host change), and one clone can carry several remotes while the
      converter reads `origin` only.
- 2026-11-20: **cross-reference links.** The user's observation: "are there
  any cross reference links in records now? i don't see any. weren't
  relationships specifically called out in the spec?" Analysis: the vault
  holds exactly one record-to-record link class — each of the 44 session
  records carries a single frontmatter wikilink (`workspace: "[[...]]"`,
  non-null per D17); the index adds hub links (the workspace directory, the
  twelve most recent records); the workspace notes themselves carry zero
  outgoing links, and nothing else links anything — no session-to-session
  lineage, no board-key links, no links into the ecosystem knowledge base.
  Why they are invisible: the links are frontmatter properties (Obsidian
  properties pane and graph, one-directional edges into the workspace
  hubs), not body text — and the store contract's self-containment rule
  ("every note is self-contained: readable without dragging in other
  notes") deliberately pointed the design away from body-level
  cross-references. Spec vs implementation: the workspace binding was
  specified and implemented; the richer ambitions from the idea's card
  concept — "board associations", "key docs", the Enterprise mapping anchor
  "to any credible ecosystem model" — landed only as empty text slots
  ("none recorded", the anchor as prose), the ecosystem-KB relationship
  deliberately decoupled ("describes ecosystem things without coupling to
  its data"), and the `#ea/*` reservation implies future entity types with
  no link convention defined. Statement: the gap is between the idea's
  relationship ambition and the implemented contract's minimal link
  reality; candidate fixes (board keys and key docs as links, mapping
  anchors as links, a cross-reference convention that respects
  self-containment — e.g., links in frontmatter properties rather than
  bodies) belong with the entity-model fix above, not a separate design.
- 2026-11-20: **additional high-priority defects identified on review** (the
  user's question: "have you identified any other high priority defects?";
  each verified against the live vault):
  - **The vault's engine config is created but uncommitted.** `brain\.obsidian\`
    holds `app.json` and `core-plugins.json` (engine files — the two-list
    contract commits them by default) plus `workspace.json` and
    `appearance.json` (correctly gitignored); the engine pair sits
    untracked, so the contract's goal — identical vault behavior on every
    machine — is unmet for any other clone, and `?? brain/.obsidian/`
    shows in every git status. Fix: commit the engine pair (the pre-seeded
    content itself verifies only at the first Obsidian open).
  - **Workspace-note body/frontmatter drift.** The converter updates the
    frontmatter (`last-used`, `sessions`) but not the body's Launch-history
    line — `mpennell-virtual-agent` reads `sessions: 23` / last-used
    2026-11-20 in frontmatter against "21 session record(s)" / 2026-11-19
    in the body; dual sources of truth in one note. Fix: derive the body
    line in the same update, or drop it in favor of frontmatter.
  - **No commit owner for the vault.** The execution contract leaves the
    run's record as "the vault's git diff" but names no committer — the
    first run's changes sat uncommitted until the closing-ceremony minion's
    `14b74e5` committed them as a side effect. The versioned-record posture
    ("git history retains the text") needs a defined commit step (the run's
    end, or the next pass) or vault history degrades into ad-hoc hygiene.
  - **The empty-slot population gap** (sharpening the cross-reference item):
    the converter could mine `EAT-####` keys from reports mechanically —
    the first retrieval questions any test asks ("what work happened in
    this repo?") hit the "none recorded" slots today.
  - Minor, not blocking: the source report's inbox lifecycle state
    (`status: ingested`) maps into the knowledge record's frontmatter —
    lifecycle leaking into knowledge; low priority.
- 2026-11-20: **correct the existing records** (user direction: "add
  correct existing records"): the repairs are not forward-only — the 44
  session records and 4 workspace notes were created under the defective
  contract, so the fix pass must correct the existing vault, not just the
  converter going forward. The entity-model split restructures the four
  dual-tagged notes (the wipe-and-regenerate precedent from the backfill is
  the natural mechanism), the stale body lines refresh with the
  frontmatter fix, and the new link conventions apply to the records that
  already exist. The brain the user tests must be the corrected one.

## Dropped

## I-011 — AshleyCode 0.3.7 upgrade: opt-in PAT tokens and resource reconciliation

**Dropped 2026-11-27** — AshleyCode does not exist in the migrated
environment (design D27); the upgrade and its credential reconciliation have
nothing to act on. The original capture follows.

**Originally open** — AshleyCode 0.3.7 ships opt-in PAT token support (very
beta); the upgrade may create a situation where the framework's AshleyCode resources
need reconciliation or deletion (user direction, 2026-11-20).

**The release** (user-provided notes, 2026-11-20):

- **Upgrade path:** close all AshleyCode instances, then run `ashleycode
  upgrade`. No visible changes out of the gate — PAT support is **opt-in**;
  skip it if not wanted on the bleeding edge.
- **The feature:** mint a PAT that can be **stored as the machine default**
  (everything on the machine uses it, up to the TTL, max 720 days) or
  **not stored** (prints once — save it yourself, carry it in
  `ASHLEY_PAT=[token]` as needed for automation).
- **Commands:**
  `ashleycode key create --label my-laptop --scopes gateway:alias/fast,mcp:tools --ttl-days 720`
  (add `--store` to store and make default on the current machine);
  `ashleycode key list`; `ashleycode key revoke [keyid]`.
- **Revocation:** a revoked key loses access within ~1 hour (internal
  gateway cache).

**The reconciliation question** (the user's stated concern):

- The framework holds scattered AshleyCode resources the PAT model may
  touch: the auth posture (`ashleycode auth exec` wrapping every session
  launch), the env-carried credentials (`ASHLEY_AI_KEY`,
  `ASHLEY_GATEWAY_URL`, `ASHLEY_STANDARDS_TOKEN` for the standards MCP
  server's `mcp:tools` scope, `JIRA_API_TOKEN`), and the config surfaces
  that carry them (opencode.jsonc, the launcher functions, the skills'
  documentation of those variables).
- Notable alignment: the release's example scopes
  (`gateway:alias/fast,mcp:tools`) are exactly the framework's two live
  credential uses — one PAT may subsume both the AI gateway key and the
  standards-server token.
- **Open questions:** what reconciliation/deletion the opt-in implies for
  each resource (replace the env vars, keep them as fallback, revoke and
  re-mint?); whether and when to opt in at all (beta); whether the upgrade
  itself disturbs the profile or home resources beyond auth — I-002/I-006
  history says assume a rebuild/upgrade can revert local deltas, so the
  ledger check rides the upgrade.

- **Affects:** the auth posture in every launcher (`ashleycode auth exec`),
  the environment contract (the variables above), the standards-MCP
  connection (AGENTS.md §5), possibly the profile/home resources if the
  upgrade reshapes them; no board task (idea-stage work, seeded to Jira
  when actioned).

## I-002 — Patching and dependency management for the opencode configuration

**Dropped 2026-11-18** — superseded by cs003 (user direction). Overtaken by
cs003, which solved this idea's
problem structurally instead of managerially — the framework's live
dependencies moved out of the CI-generated profile to the hash-verified
user-level home (`~\.agents\`), leaving almost no profile delta to protect.

- **The mandate** (one opencode folder) was executed 2026-11-18 as the
  `Tools\user\{agents,skills,rules}` consolidation.
- **The gating inventory** is satisfied by the preserved profile archive
  (`C:\Users\mpennell\source\projects\ashleycode-resource-archive`, 344
  files) plus the profile-changes ledger.
- **Residue absorbed into I-006** (the profile-agnostic endgame): the
  profile `jira-updates` copy deletion (the `writing-skills` half was
  already removed with cs003's nine-folder deletion), the two remaining
  profile config edits (the AGENTS.md rewrite, the opencode.jsonc
  `instructions` array — revertible by a rebuild), and the
  fingerprint-mechanism question.

Original idea:

Patch and dependency management in the opencode configuration. If these
resources are affected by subsequent software updates it could create issues.
This chat session currently has complete knowledge of our changes to the
opencode resources.

- **Affects:** `~/.config/opencode/` — opencode.jsonc, rules/, agents/,
  skills/, prompts/ — plus the `.ashleycode-profile-fingerprint` mechanism and
  the CI skill-tier policy (`ci/policy/skill-tiers.yaml`) that owns some skill
  frontmatter.
- **Approach:** the key initial capability is a complete **inventory** of the
  opencode configuration resources — current state plus the delta of hand
  changes — taken from this session's record: the activity log entries dated
  2026-11-13 (`logs\activity-log.md`) and this session's self-report in
  `inbox\internal\`. With the inventory in place, choose a management model
  that survives updates: a reapplyable patch set, a source-of-truth repository
  for the profile, or alignment with the provisioning pipeline, whichever the
  fingerprint mechanism turns out to support.
- **Mandate — one opencode folder (user direction 2026-11-16, elevated from a
  "maybe" candidate):** aggregate the scattered pieces — the profile-changes
  ledger (`Docs\profile-change-log.md`), the user-skill canonicals
  (`Tools\user\skills\`), and framework-owned agent definitions — into one
  dedicated opencode folder. (The patched-skill restore masters item left
  this list 2026-11-18: `Tools\patched-skills\` was retired when its two
  skills became framework-owned.) Driver: the framework reorganization now on the
  table — two bootstraps (the master virtual agent and one parameterized
  subordinate bootstrap) with task-type specialization moved down into
  profile-level agents that carry skill affinity (methodology, doc family,
  write posture) — puts more framework-owned resources into the profile's
  orbit, and the increasing interdependency makes scattered, unprotected
  deltas untenable. The folder is the durable home for everything the
  framework deploys into or preserves from the profile; the management-model
  choice (patch set vs. source of truth vs. pipeline alignment) stays open
  and is designed from the inventory, which remains the gating first
  capability.
- **Constraints:** the profile is not a git repository; several skills are
  CI-generated, so hand edits to their frontmatter can be reverted by
  regeneration (demonstrated 2026-11-13: `jira-updates` `requires: mcp: [jira]`
  would return on regeneration).
- **Open questions:** where the profile's source of truth lives and whether
  the provisioning pipeline accepts local deltas or only full replacement;
  what consumes the fingerprint and what triggers re-provisioning; how opencode
  version upgrades interact with the config schema and `node_modules`.
- **CS bundling (user direction 2026-11-17):** when this idea's CS is created,
  it **combines I-002 and I-006 into one effort** — the opencode folder is the
  durable home the endgame deploys into, so one design covers the protection
  mechanism and the abandonment of the agentic resources together.


## I-018 — The CS history materialized view

**Dropped 2026-11-23** — redirected to the sweep bucket on the user's direction ("simplify the description of this to portable-sdlc document history handling with/without git. and add it to the sweep bucket"). The record predates this repository's history; the redirect is recorded in `464910f`'s activity-log lines.

## I-003 — Autonomy gate tiers: process board tasks from Up Next

**Dropped 2026-11-19** — deleted (README note "I-003 deleted 2026-11-19" in `b8a61ac`). Gate tiers for autonomous initiation remain a future formal-track decision (the `delegation` rule). The record predates this repository's history.

