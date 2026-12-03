---
name: portable-sdlc
description: Use when starting or running development work in any repo you own — the six-stage SDLC methodology of record (capture, design, plan, execute, finish, close) with the change-file lifecycle, the formal-or-extension test, exactly two cross-repo variations (a companion CS authored by the owned peer's own agent; a formal standalone CR when an external owner is involved), the stage cross-reference map, and the current-practice doctrine. The document standard for every artifact it produces is the portable-docs skill, which this one depends on.
license: MIT
version: 1.1.0
metadata:
  triggers: SDLC, six stages, methodology, change spec, CS, plan, implement, execute, finish, close, ideas, capture, design, cross-repo, secondary CS, companion CS, change request, CR, owned repo, bucket, buckets, sweep, batch
---

# portable SDLC methodology

The unified software development lifecycle for every repository the user owns.
One process, six stages, one owning skill per stage — the profile's skills
supply the execution disciplines; this skill supplies capture, coordination,
and closure, and is the process record for the whole lifecycle.

> **Status:** Created by cs001 (merged to `main` 2026-11-16). `basic-sdlc`
> was removed 2026-11-16 (user direction; the user retains a copy) and its
> process rules are folded into this skill. Recreated as `portable-sdlc` by
> cs005.

> **Current practice, not aspiration.** This methodology describes the
> user's practices as they are today — mostly POC-type apps and small
> codebases — and grows as the user's scope and experience grow. Thin
> coverage is scope, not gap. Migrated skills never drive the creation of
> processes the user does not perform: alignment runs skills → methodology,
> never the reverse; a skill that teaches more than the practice is
> available-but-optional here, never promoted into the flow.

> **Applicability — owned repos.** The portable skills govern repositories
> you own: owned repos run this process end to end — capture through close —
> under this methodology with the document standard in `portable-docs`. Repos
> you do not control are **read-only inputs**: their docs, code, and
> interfaces are read and verified against, and nothing in them is written
> or reformatted. Changes wanted in an unowned repo are asked through a
> standalone change request (`cr###x-<branch>.md`, the external path in
> `portable-sdlc`). Incremental adoption of individual practices by unowned
> teams happens in their own conventions; the CR is the recorded channel for
> anything more, and no adoption ledger is kept.

**Framework role:** the six-stage methodology of record — the process every
owned repo runs from capture to close; the stage map below names every skill
each stage uses.

## The six stages

| # | Stage | Owning skill | Artifact |
|---|---|---|---|
| 1 | Capture | the ideas doc (formats in portable-docs; no profile analog) | `Docs\[project]-ideas.md` |
| 2 | Design | the change spec, `cs###-<branch>.md` (Draft → Final); `brainstorming` and grill-me sessions facilitate; `multi-agent-brainstorming` for high-stakes and cross-repo designs | the CS |
| 3 | Plan | `writing-plans` — spawns the plan once the CS is Final and the user has accepted to proceed (the gate below), referenced from the CS; written for minion execution | `Docs\cs###-<branch>-plan.md`, beside the CS |
| 4 | Execute | `test-driven-development`; `subagent-driven-development` (dispatch-per-task with two-stage review) or `executing-plans` (batched with checkpoints); `verification-before-completion` discipline throughout; execution hosted in a spawned minion session (cs003 D12); in-session subagent dispatch reserved for bounded, receipt-sized work | code and tests; the CS checkboxes track the summary |
| 5 | Finish | `finishing-a-development-branch` — verification and the merge/PR/cleanup options; the acceptance hold when acceptance is user-side (§ Stage 5) | the decision — or the hold |
| 6 | Close | gated on the acceptance receipt (Stage 5) — the CS merge — fold decisions into current-state docs, mark the idea Done, move the CS and plan to `Docs\history\` with the archive index updated (cs016 D5; git history retains every version) and record the traceability line in the activity log | the traceability line |

**The acceptance-to-proceed gate (between Final and plan).** At Final the
minion pauses: the CS is ready, and the user's **acceptance to proceed**
must be given in the session before any plan is generated. If the user
disengages, the stage-5 hold machinery applies by analogy — "awaiting your
acceptance to proceed" surfaces on the attention list until the word
arrives. The record is light: a dated accepted-to-proceed line in the CS's
status callout (`> **Status:** Final — accepted to proceed <date>`); no new
status value. The design statement: **no spend begins (plan) or ends
(close) without the user's word** — the stage-5/6 hold and this gate are
one pattern at two positions.

Stages 3 and 5 carry their substance by delegation: stage 3's is the
`writing-plans` skill (its document standard lives in `portable-docs`);
stage 5's is the `finishing-a-development-branch` skill plus the acceptance
hold below (2026-11-24).

**Owning skills are always loaded (cs021 D6).** Every stage of a CS
loads its owning skill — `writing-plans`, `executing-plans` or
`subagent-driven-development`, `finishing-a-development-branch`,
`verification-before-completion` — even for a small CS. Slack lives in the
skills themselves (a short plan for small, fully known edits), never in a
skip. A CS minion's close-out names the skill loaded at each stage it ran
(the **Stages** line, `virtual-session-collector`).

**Each CS runs in its own worktree (cs021 D1, D4).** CS work runs on its own
branch in its own git worktree (`<repo>\.worktrees\<branch>`, git-ignored);
the repo's main checkout stays on `main`. The close merges the branch into
`main` with `--no-ff` from the main checkout, then removes the worktree and
deletes the branch locally and on the remote. The framework skills hold the
mechanics (`virtual-agent-bootstrap` §5 creates the worktree at spawn,
`virtual-minion-bootstrap` verifies it, `finishing-a-development-branch`
merges and cleans up).

## The stage cross-reference map

| Stage | Owning skill(s) | Serving skills (role) |
|---|---|---|
| 1 — Capture | the ideas doc (format: `portable-docs`) | `board-manager` (board intake and task lifecycle); the intake reports are also what the `second-brain` extractor consumes (out-of-band, cs006 D5) |
| 2 — Design | `brainstorming` (facilitate); `grill-me` (iterate the CS to Final) | `multi-agent-brainstorming` (optional formal review for high-stakes/cross-repo designs, user opt-in); the CS structure itself is `portable-docs` |
| 3 — Plan | `writing-plans` (the writing discipline) | the plan document standard lives in `portable-docs` |
| 4 — Execute | `test-driven-development`; `subagent-driven-development` or `executing-plans` (the two dispatch shapes); `verification-before-completion` (throughout) | `requesting-code-review` / `receiving-code-review` (the two-stage review's code-quality leg); `systematic-debugging` (the bug discipline inside execution); `using-git-worktrees` (the per-CS worktree mechanics, cs021 D1) |
| 5 — Finish | `finishing-a-development-branch` (also runs the close's last step: the `--no-ff` merge and the worktree and branch cleanup, cs021 D3) | — |
| 6 — Close | this skill's merge procedure | `board-manager` (the board disposition of the work); the close writes the traceability line to the activity log (cs006 D11) |

**Stage tracking (cs020)** serves every stage in the framework's owned
repos: the master tracks each open CS as a `board-manager` task with
`Source:` and `Stage:` lines, and every open numbered idea and CS in
every owned repo (cs020 D12; bucket lines and Candidates are not tracked) as a row
(repo, number, short description, status) in the owned-repos registry's
Open work table (`Docs\virtual-agent-owned-repos.md` in
`mikes-virtual-agent`); a close-out's **Tracked work** lines
(`virtual-session-collector`) carry each stage change to it.

Out of the map by design: the capture stack is dissolved (cs006) — the
`second-brain` extractor serves session variants rather than owning a stage
(its stream runs off the stage-1 intake, out of band); `virtual-session-collector`
serves session variants; domain skills (`dotnet-backend-patterns`,
`k8s-manifest-generator`, `github-actions-templates`, `mermaid-expert`,
`powershell-windows`, `python-testing-patterns`, `enterprise-architect`,
`writing-skills`) are used *within* stages but own no stage activity; the
bootstraps connect through the agent roster, not the map.

## Core principles

- **Current state vs. change** (a portable-docs convention, enforced here):
  never describe a plan as if it were built, and don't leave built things
  described as plans.
- **The user owns the ideas doc and its priorities.** Agents refine,
  bundle, sequence, and migrate ideas when asked. They don't add, remove, or
  reprioritize on their own initiative. When an agent spots a useful
  follow-up, it offers it; it doesn't write it.
- **Design before code.** A CS is developed with the user, through analysis
  and grill-me sessions, and finalized before implementation starts.
- **Nothing is lost silently.** When content moves or is removed, it either
  has a new home or a recorded recovery path.
- **Shrink the user's role over time.** The direction every handoff should
  move in is toward the user approving a concise summary of a proposed
  change, not authoring or deeply reviewing it. Make each handoff — idea →
  CS, CS → cross-repo CS, draft → final, implementation → merge — efficient
  enough that this stays possible without sacrificing correctness.
- **Report what changed, where, and why.** List anything left unresolved:
  open questions, discrepancies found, and stale content outside the task's
  scope. Commit only when the user asks; execution under an approved plan is
  the exception — the plan's stated commit boundaries govern.

## The artifact model

- **The CS is the design, coordination, and closure record** — what changes
  and why: ideas addressed, decisions with rationale, dependencies, sequencing,
  docs-at-merge, open questions, closure. It is what a reviewer approves.
- **The plan is the execution record** — how, exactly: bite-sized steps, exact
  paths, expected test outcomes. Spawned at CS Final, referenced from the CS,
  archived with it at close.
- **Implementation review is two-stage** (stage 4): spec compliance against
  the CS requirements and the plan task first, then code quality.
- **External asks** (unowned repos and teams): the CS's External dependencies
  group seeds a standalone change request, `cr###x-<branch>.md` — Draft →
  Issued → Resolved with its own dated status log. The CR carries the
  self-contained ask and is the issued record; the CS subsection tracks status
  and the link only. Unowned repos are read-only: verified against, never
  written.
- **Decision records**: decisions live in CS design sections and, at merge, in
  the design/architecture decision tables. The ADR skill is not used in
  converted repos, and wholesale doc generation (docs-architect) is out of
  process — current-state docs are maintained incrementally through merges.
- **History**: CSs and their plans are the history; changelog files are not
  maintained in converted repos.

## Stage 1 — Capture: ideas management

Document formats and state markers are defined in portable-docs. The process
rules:

### Capturing and refining

- **Ideas are unnumbered candidates until assignment.** A new idea enters
  the `## Candidates` section of the ideas doc: named, unnumbered,
  scratch-grade (format in `portable-docs`). `I-###` numbers are minted
  only when the user assigns ideas to a CS — the assignment act mints each
  number (one higher than the highest ID anywhere in the doc, including
  **Done** and **Dropped**; IDs are never reused) as its receipt, and the
  idea graduates to `## I-###`. Grandfathered: I-001…I-020 in repos that
  used the old regime keep their numbers and their history.
- **Either the user or an agent may write an idea's description.** What's
  gated isn't who writes it; it's scope, enforced below.
- Keep ideas at the level of **intent plus design hints**: what and why,
  affected subprojects, likely approach, constraints, and open questions.
  Detailed design (port maps, step lists, config values) belongs in the CS.
  If an idea is created from a source that has that detail, point to where it
  can be recovered (a doc, or `git show <commit>:<path>`) rather than
  copying it in.
- When referring to ideas in another project (format in portable-docs), keep
  both sides' references consistent.

### Bucket items and the sweep

Small changes ride in **buckets** so that expressing one in a live session
costs a line, not a paragraph (format in portable-docs):

- **The bucket is the scratch pad.** The open bucket is scratch-grade by
  design; mix, match, and removal is its nature. Everything past the bucket
  — the ideas doc proper, the attention list, board writes — is promotion,
  and promotion is the user's word.
- **Capture is user-initiated (the idea-authority rule, cs016).** The agent
  adds an idea only when the user explicitly asks — no agent-side judgment
  about whether an utterance was an idea request; coding requests,
  discussion, and exploration are not captured. When the user asks for an
  idea, it lands as one line in the current open bucket of the owning
  repo's ideas doc — date, bold title, change, target (format in
  portable-docs) — and that is the default destination. A user-asked
  numbered idea (I-###) or CS-ready idea bypasses the bucket and generally
  correlates to high priority. The capturing agent adds no rationale,
  classification, or discussion; the activity log carries the context.
- **Urgent or broken bypasses the bucket.** Something the user wants now, or
  something broken, is handled ad hoc in the session under the normal rules
  and never enters a bucket.
- **The sweep applies a bucket as one batch.** At the user's idea-management
  cadence (default weekly), the open bucket is read with the user: items are
  sorted to their buckets, dropped when stale, and the survivors are applied
  in one pass — one branch, one commit series, one gate run. Items do not
  pass stage 2 individually; the batch is the unit of work.
- **Promotion is the formal-or-extension test** (stage 2): an item that needs
  decisions, spans resources with interdependencies, or outgrows its line is
  pulled out and becomes a full idea. The user can pull any item at any time;
  promotion and immediate application are both always available.

### Bundling, deduplication, and conflicts

- Before adding an idea, check whether an existing one already covers it.
  If it does, fold the new material into that idea, and note what it
  absorbed, rather than creating a near-duplicate.
- Group items that only make sense together into one idea. Flatten
  priority/phase hierarchies into a single list of ideas. Express ordering as
  **Depends on:** lines.
- Resolve conflicts between ideas by eliminating the redundant one, or by
  refactoring so each idea states its constraints on the other (e.g. "must
  keep I-011's DNS isolation working").

### Status changes

- **CS started:** add the **In progress** marker.
- **CS merged:** move the idea to **Done**.
- **Extension applied:** mark the idea **Implemented** (extension-class,
  no CS).
- **Abandoned:** move it to **Dropped**, saying what supersedes it.
- **A Done item turns out incomplete:** add a short note to the Done entry
  and open a new idea for the remainder. Don't reopen the old one.
- The marker shapes and section placement are `portable-docs`' (five
  values — Open / In progress / Done / Implemented / Dropped); the
  transitions are these.

### Folding legacy trackers into ideas

When a project has non-standard planning docs (todos, blueprints, phase
plans), and the user asks to consolidate them:

1. Remove items that are already completed. The current state belongs in the
   design and operations docs, so check it's captured there first.
2. Migrate the remaining items as ideas, following the rules above
   (simplify, flatten, dedupe, resolve conflicts).
3. Delete the legacy doc. Ask first if it holds unique detailed design the
   user may want kept.
4. Fix every link that pointed at it.

## Stage 2 — Design: creating and iterating the CS

### Formal or extension: is a CS required at all?

Before creating a CS, classify the change. The test is not size — it is
whether anything that already works needs to change:

- **Extension** — purely additive: new folders, files, skills, or sections;
  nothing existing changes behavior; reversal is deletion. Extension is safe
  to carry out live under direct user direction — do it, log it, and bundle
  related small extensions into a larger CS when the user's cadence calls
  for one. Examples: adding a bootstrap skill, adding a section to a
  standing skill, establishing a new Tools collection.
- **Formal** — the change takes the working setup offline, or rewrites,
  moves, or retires something that already works, or spans multiple
  resources with interdependencies. These get the full idea → CS → plan
  approach: the ceremony exists to de-risk changes the work depends on
  mid-flight. Examples: a second brain (changes capture and retrieval across
  every session variant), the profile-agnostic endgame (a management-model
  change), an autonomous task-pull flow (changes standing admin-pass
  behavior).
- **User-directed hot fix** — behavior-changing, user-commanded, and
  self-validating the same day. The three conditions are conjunctive and
  complete: anything failing one goes back through the test above. The
  change executes ad hoc in the session on the user's word (the
  2026-11-24 acceptance-hold hot fix is the exhibit).

Gray zone: a coexistence decision keeps a change extension; the moment
retiring or rewriting a working thing enters the design, it crosses into
formal. When the classification is unclear, ask — one question — before
choosing the ceremony level.

### Creating a CS

- **Branch name:** the user picks it. Ask if it hasn't been given. If the
  user wants to proceed without naming one, use the current branch and list
  that assumption as an open question. For a change spanning owned repos,
  use the same branch name in every repo it spans — see Work spanning repos.
- **Number:** the next number after the highest in `Docs\` (retired CSs
  survive only in git history; their numbers are spent - cs006 D11).
  Strictly sequential by initiation order: a CS's number is spent when the
  CS is initiated, not when it merges.
- Pull in the addressed candidates — **the assignment act mints each
  candidate's `I-###`** (one higher than the highest ID anywhere in the
  doc) as its receipt, graduates it from `## Candidates` to `## I-###` —
  with their refinement notes, and add the **In progress** pointer to each
  idea. A secondary CS starts from the primary CS instead, and has no
  local idea to pull in or mark.
- Add the **Sources:** section listing the CS's `I-###` and/or `T-###`
  entries — two intake streams (the ideas doc and board tasks), one CS
  sequence; the linkage is N:1 and 0:1, declared on the CS side.
- Use the CS structure from portable-docs, starting in **Draft** status. Record
  what the user has already decided as Decided, and leave genuine unknowns
  open. Don't invent answers to fill gaps.

### Reading a CS to execute it

A CS's sections already separate *what* changes from *who or where carries
it out*. Before executing one, or asking an agent to, read it this way
rather than treating it as one undifferentiated checklist:

- **Order, including cross-repo handoffs:** Design changes → Sequencing
  (when present).
- **What needs a human:** Manual procedures — anything not listed there is
  fair game for an agent to carry out from the repo's checklists and
  scripts.
- **What's owned by another repo:** isolated under the CS's **Owned
  dependencies**; track it as a dependency, don't absorb it into this CS's
  own checklists. **External dependencies** are not executable from this
  repo at all — they point at CRs; track them through the CR's status log,
  not here.
- **What's actually built vs. deployed vs. validated:** Implementation
  (code/config landed), Manual procedures (deployed), and Validation
  (confirmed working) are three different checkmarks for the same change,
  and a single checklist item can be true in one and not the others.

Point an executing agent at Manual procedures and Depends on first — that's
the fastest way to see what's out of its hands.

### Iterating to final

- Mark a resolved open question in place by striking through its title and
  adding `Resolved: <decision>` (e.g.
  `14. ~~**Operations doc.**~~ Resolved: ...`). Don't renumber, because
  other parts of the CS refer to questions by number. Then fold the decision
  into the design section.
- Use grill-me sessions to drive open questions to decisions. A CS is
  **final** when it has no open questions that affect design or
  implementation. Change its status to Final before coding starts.
- **Deferral during the grill — MVP and Followers.** When the user chooses
  to defer a change (a feature, a phase, a requirement) rather than decide
  it now, move it to the CS's **Followers** section, carrying its open
  questions with it (mark them `Deferred to Followers` in place, never
  renumbered). The approved changes that remain are labeled **MVP** in the
  Overview. Deferral is the user's word, never the agent's reading: offer
  it when a question cluster belongs to a later increment, and record it
  only on the user's choice. Deferred questions don't block Final;
  Validation and Acceptance cover the MVP only.
- **The grill's last checkpoint is the Acceptance section.** A CS with no
  Acceptance section after the grill is a question to answer, not an
  omission to accept: confirm the section exists, or record why it is
  omitted (who verifies, what receipt), before calling the CS final.
- For client-disrupting or cross-repo changes, add a **Sequencing** section
  that orders the cutover so that users reconfigure only once.
- List dependencies with their state (e.g. `✅` for already satisfied).

### Preparing docs ahead of a CS

When restructuring docs before a CS lands, put content the CS will retire in
**one clearly marked section** (with a `Retiring in csNNN` callout). The
merge step then becomes a clean deletion. Update the CS's merge checklist to
point at the new locations.

## Stage 4 — Execute: in-flight rules

The execution disciplines belong to their owning skills (`writing-plans`,
`test-driven-development`, `subagent-driven-development` or
`executing-plans`, `verification-before-completion`); execution hosted in a
spawned minion session (cs003 D12); in-session subagent dispatch reserved for
bounded, receipt-sized work. Three rules live here because they bind the
execution back to the CS:

- Keep the CS in sync with what's actually being built. Check items off in
  place.
- One-time scripts go under `build/migrations/cs###/`. Repeatable steps go
  in the relevant README.
- If implementation shows the design was wrong, update the CS's design
  section first, then the code.

## Stage 5 — Finish: verification and the acceptance hold

Stage 5's substance is the `finishing-a-development-branch` skill:
verification and the merge/PR/cleanup decision. One gate sits on top of it
(user direction, 2026-11-24 — the cs013 lesson: the minion closed a
vault-facing feature on its own green verification while the user's
acceptance test was still pending, and the resulting bug fix needed a fresh
idea, CS, and grill):

- **The CS records its acceptance criteria** — who tests, what test, and the
  receipt that closes them — settled at the grill like any other question
  (the CS structure's **Acceptance** section). The standing grill question:
  *can the minion verify this itself, or does acceptance live with the
  user?*
- **When any acceptance criterion is user-side** — UI behavior, Obsidian,
  the editor, attachments, anything outside the minion's reach — stage 5
  ends at **delivered — awaiting user acceptance**, not at close, recorded in
  the CS status callout as `> **Status:** Delivered — awaiting user
  acceptance` (the fixed spelling the tracking drift check reads, cs020 D6):
  - Feature-branch posture: the branch stays open; no merge until the
    receipt.
  - Direct-to-main posture (the cs009 D8 precedent): commits land as they
    do, and stage 6 does not execute until the receipt.
- The hold is state on the CS and the attention list, not a live process:
  the originating session may end normally (the close-out contract's
  endings still apply), the close-out reports the hold, and the master's
  pass surfaces "awaiting your acceptance" until the receipt lands.

## Stage 6 — Close: the merge procedure

**Gate — the acceptance receipt.** Close executes only when the CS's
acceptance criteria are met: the user's receipt, given in-session or
reported later and ingested through the master's pass. The close runs on
the CS branch in its worktree, done by the CS minion — or, when stage 5
ended in the acceptance hold and the originating window is gone, by a
**completion minion** the master launches into the same worktree on the
receipt (cs021 D3). The master ingests the close-out and moves the board
task; it commits its own pending writes before it gives the go-ahead to
close.

**Bugs found during the acceptance window ride the open CS:** a bug-fix
section appended and implemented in place, the grill context still alive —
not a fresh idea, CS, and grill. The idea's Done marking (step 3) waits
for the accepted state, not the implemented state.

1. Fold the CS's design changes into the architecture, design, and operations
   docs, so they describe the new current state.
2. Move repeatable build and deploy steps into the relevant README.
3. Mark the addressed ideas as Done, linking the CS. The ideas doc's Done
   marking is this procedure's procedural act; the board's Done
   assignment remains the user's (board policy). A secondary CS has no
   local idea to mark. Then re-examine every other open idea whose substance
   the CS's outcome touched — implemented, superseded, or made moot — and
   update its status and claims (Done, Superseded, or refreshed): the ideas
   doc is a current-state doc, and the sweep rule below governs. Then mint
   each **Followers** entry as an open idea (or fold it into an existing
   open idea it matches), linking back to the CS, so no deferred change
   lives only in the archived CS.
4. Delete the migration scripts.
5. Move the CS and plan to `Docs\history\` and regenerate the archive's
   index README (`Tools\scripts\materialize-history.ps1 -IndexOnly`; cs016
   D5 amends the cs006 D11 delete-at-close posture - the archive is the
   browsing surface, not a backup; git history retains every version).
   Write the **traceability line** in the activity log: source (CS/plan id
   and branch), timing (merge/close date), disposition ("moved to
   Docs\history\; text also in git history"). The ideas doc's Done callout
   keeps naming the CS and merge date as the durable human-readable pointer.
6. **Merge and clean up (cs021 D3)** — the last step, per
   `finishing-a-development-branch` Option 1's worktree form: from the main
   checkout, `git merge --no-ff <branch>` and push `main`; remove the
   worktree; delete the branch locally and on the remote. Report the merge
   commit in the close-out.

The CS should carry a **Docs (at merge)** checklist naming the specific
sections each current-state doc needs changed. Merging is then just working
through that list.

## Keeping current-state docs true

- **Sweep, don't patch.** When the user reports a fact ("X is built", "Y
  doesn't exist yet", "Z moved to another repo"), search the whole repo for
  every current-state claim it affects, including READMEs, design,
  architecture, and operations docs, and comments and messages in scripts.
  Fix them all.
- **Something isn't built:** remove it from the current-state docs. Mark
  reserved resources (DNS names, IPs, folders) as reserved, not active. Make
  sure an idea exists to carry the plan. Point to any recoverable procedures
  rather than deleting them silently.
- **Something is built:** update its status everywhere. Remove "future" and
  "planned" wording, and remove risks that no longer apply.
- **Partially built:** use a status callout that says what exists, what
  doesn't, and that the docs describe the intended state until cleanup.
- **The user's statements override the docs.** When docs disagree with each
  other and the user hasn't settled it, ask, or record the discrepancy as a
  known gap. Don't guess.
- **Leave historical and planning records alone** (archived CSs, original
  build notes, old checklists). Flag their stale content instead of
  rewriting it.

## Moving and dissolving docs

- Before dissolving a doc, map each section to its destination. Policy and
  decisions go to architecture, procedures go to operations, and mechanics
  sit with the code they describe. Afterward, confirm nothing was lost and
  report the mapping to the user.
- Ask before deleting a doc that holds unique content with no obvious home.
  Offer a recommended option.
- After any move, rename, or delete:
  - search for references to the old paths and anchors (docs, script
    comments, user-facing script messages) and fix them;
  - parse-check any edited scripts;
  - don't change script behavior when only docs were asked for.

## Work spanning repos

- When another repo owns a component, that repo is the source of truth.
  Verify facts against it.
- Keep only a properly scoped summary here: where the component runs, its
  endpoints, auth model, an ownership boundary, and what this repo
  provides. Link to the other repo for everything else.
- Report stale content in the other repo to the user rather than editing it,
  unless asked.

Exactly two cross-repo variations exist: when both repos are owned, no
standalone CR is created — the request is minimalized and embedded in the
primary CS's owned-dependencies subsection, and the peer repo's own agent
reads the primary CS and authors its companion CS from inside that repo;
when an external owner is involved, the formal, thorough standalone CR
establishes the contract.

### Coordinating a cross-repo change

A change spanning repos starts in one repo and cascades to the others. What
happens on the far side depends on control of the target repo. When the user
owns the repo **and** the work there will be done under this process — by
its own agent or session — use the **owned path** (secondary CS). When
either fails — the repo belongs to another team, or its work is done by
people outside this process — use the **external path** (standalone CR).
Steps 1–3 are common to both:

1. **Select the ideas.** One or more ideas are selected for implementation
   in the current repo, which becomes the primary repo.
2. **Create the primary CS** in that repo (see Creating a CS).
3. **Isolate what other repos must change.** The primary CS groups the
   cross-repo needs under **Owned dependencies** and **External
   dependencies** (format in portable-docs). Each subsection holds the
   request, not a complete design; the rest of the primary CS links to it
   rather than restating it.

#### Owned path: secondary CS

4. **Generate the secondary CS** in the owned repo, based on the primary
   CS. No idea is required in the secondary repo. Its **Addresses** section
   references the original idea and the primary CS by ID (e.g.
   `kreature I-019`, `kreature cs004`).

Each CS states the other as a dependency. Beyond that:

- **The owned dependencies subsection says what, not how, and is explicit
  about it.** State every requirement precisely — exact config values,
  ports, env vars, interfaces, behavior — and what depends on it. Leave the
  design inside that repo to the secondary CS. The goal: two agents, each
  working only inside their own repo, can implement independently and still
  end up interoperable.
- **Use the same branch name in every repo the change spans.** The branch
  name is the correlation key across repos — a coordinated CS in another
  repo is found by that branch name, with no separate field needed for it.
  CS numbers stay per-repo sequential and will usually differ.
- **The secondary CS is a separate unit of work, authored from inside its
  repo**, not by the primary session reaching across. The primary session
  doesn't write the secondary CS, add ideas to that repo, or touch its
  code.
- **Whoever authors the secondary CS takes a defensive posture**: verify
  the request against that repo's actual current state rather than
  implementing it at face value because the primary CS said so. If a
  requirement doesn't fit, raise it with the user and correct the primary
  CS's owned dependencies subsection, which stays the record of what was
  requested.
- **Track source-control sequencing concretely, not in prose**: which
  repo's branch merges first, and what has to have actually landed — not
  just been designed — before the dependent side proceeds. Record this in
  both CSs' Sequencing / Depends on sections, with real branch or PR
  references once they exist.
- **Each handoff should still shrink to an approval, not a review.** The
  point of this process is making the cross-repo handoff efficient enough
  that the user's part is approving a concise summary of what's being asked
  and what's being proposed back, not reading both repos' full CS text.

#### External path: standalone CR

4. **Draft a standalone CR** (`cr###x-<branch>.md`, structure in
   portable-docs) from the external dependency. The owners do not run this
   process and cannot be expected to, so the CR is the handoff —
   self-contained, readable, and actionable by someone with no access to
   this repo and no knowledge of this document standard:

   1. **Verify before writing.** Write against the external system's
      actual current state — its docs, its published interfaces, or the
      owning team's own words — never from this repo's assumptions. The
      defensive posture now belongs to the CR's author.
   2. **Get the user's approval of the draft before it leaves.** The same
      shrink-to-approval handoff: the user approves a concise, exact
      statement of what will be asked, not a review of their process.
   3. **Issue it** through the channel agreed with the owning team —
      meeting, email, their ticketing system — record the channel and date
      in the CR's status log, and set its status to **Issued**.
   4. **Track responses in the CR's status log** as dated entries, and
      keep the CS's external dependency subsection in sync — status and
      link only, never a restatement of the request.
   5. **Record the outcome** — implemented, rejected, deferred, or
      superseded — in the CR's status log and status callout. Update the
      CS: mark the external dependency's status, and if the outcome
      changes what this repo can ship, correct the CS's design. Nothing is
      lost silently: a rejected or deferred request feeds back into the
      idea or the CS's open questions, not into silence.
   6. **Dispose of the resolved CR** like a closed CS: move it to
      `Docs\history\` and record the traceability line (its text survives
      in the archive and in git history).

Beyond that:

- **The issued CR is the authoritative record of what was asked of that
  team and what came back.** The CS's external dependencies subsection
  summarizes and links; it never grows into a second copy of the request.
- **Sequencing with an external team is a plan, not a schedule.** The
  primary CS's Sequencing section must not assume the external change
  lands on this repo's timeline: state the dependency as gated on the CR's
  outcome, and treat only the CR's own dates as committed.
- **The branch-name correlation key does not apply to the external side.**
  The CR carries its parent CS's branch name in its filename, so every file
  of one iteration sorts together, but the external team never uses that
  branch. A CR's identity is its parent CS and its letter (`cr007a`);
  cross-references use the `[repo-name] cr###x` format.
- **Teams are domains; intake is theirs.** Different teams are free to run their own
  work intake - there is no universal issuance channel, and process-interaction details
  by team and situation are tracked outside the board (user policy, 2026-11-18). Agree
  the channel with each owning team before issuing and record it in the CR's status log.
- **Track the requesting side's activity, not the owning team's
  implementation.** The owning team manages its own work; what belongs to
  the requesting side is the alignment and follow-up activity, tracked in
  the user's work-management system as architecture alignment — not as the
  external implementation. (User policy, 2026-11-13.)

## Conversion and read-only policy

- **Owned repos convert process-forward.** New work follows this methodology;
  existing change specs remain readable history exactly as they are (2–3
  repos exist, none with more than two CSs — no reformatting is required).
- **Unowned repos are read-only inputs** for CR verification — their docs,
  code, and interfaces are read; nothing there is written or reformatted.

## What lives where

- **Ideas are improvements to the product that owns the repo.** Actionable
  work — anything that happens to the user's work, including rollouts of these
  ideas — is seeded as tasks on the board; a task references the idea or
  its change spec. A work item written in an ideas doc is
  misplaced: move it to the board.
- **Folder classification in the framework repository**
  (`mikes-virtual-agent`): product documents (README, ideas, change specs)
  live in `Docs\`; operational state (`board.md`, the board itself, and
  `attention-list.md`, derived from it) also lives there; transport, audit, and
  runtime records live in `inbox\`, `logs\`, and `.state\`. This skill is the
  process record; the canonical copy lives at
  `Tools\user\skills\portable-sdlc\` and is deployed to `~\.agents\skills\` (junctioned into `~\.claude\skills\`, cs018).

Pass two (the basic-docs conversion) was absorbed by cs005 — this recreation
is that conversion; pass three (the profile's duplicate stage owners) is
moot — its subject was deleted with cs003 and cs004.
