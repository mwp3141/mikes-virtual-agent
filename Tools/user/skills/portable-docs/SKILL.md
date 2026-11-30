---
name: portable-docs
description: Use when creating or updating any document in a repo you own — the document standard of record: README, [project]-architecture, [project]-operations, [project]-design, and [project]-ideas docs, specialized [project]-[topic] docs, and the change-file family (cs###-<branch>.md change specs, cr###x-<branch>.md change requests, cs###-<branch>-plan.md plans) with their naming, locations, structures, and formats, in small and large project layouts. The process that changes these docs (ideas → CSs → merge) is the portable-sdlc skill, which depends on this one.
license: MIT
version: 1.1.0
metadata:
  triggers: document standard, README, architecture doc, operations doc, design doc, ideas doc, change spec, change request, CR, plan document, docs layout, project name, reorganize docs, bucket, buckets, sweep
---

# Standard Documents

The document standard: what each document in a project is, and its name,
location, structure, and formats. Apply these conventions whenever creating
or updating documents.

**Relationship to portable-sdlc.** This skill defines the documents. The
**portable-sdlc** skill defines the process that changes them: capturing and
refining ideas, the CS lifecycle, merging, and keeping current-state docs
accurate. portable-sdlc depends on this skill and is the one usually invoked
for project work. Use this skill on its own for questions about document
shape, and use portable-sdlc for questions about who changes what and when.

> **Applicability — owned repos.** The portable skills govern repositories
> you own: owned repos run this process end to end — capture through close —
> under `portable-sdlc` with this document standard. Repos you do not control
> are **read-only inputs**: their docs, code, and interfaces are read and
> verified against, and nothing in them is written or reformatted. Changes
> wanted in an unowned repo are asked through a standalone change request
> (`cr###x-<branch>.md`, the external path in `portable-sdlc`). Incremental
> adoption of individual practices by unowned teams happens in their own
> conventions; the CR is the recorded channel for anything more, and no
> adoption ledger is kept.

**Framework role:** the document standard of record in the `portable-sdlc`
methodology — every stage's artifact shape (ideas doc, CS, plan, CR) is
defined here.

## Terminology

- **Project**: a git repo. Project and repo mean the same thing here.
- **Project name**: the short, lowercase name used for the `[project]-`
  prefix on doc filenames. The user assigns it, typically as a contraction
  of the full repository name (e.g. `home-lab-kreature` → `kreature`), so
  its docs are `kreature-architecture.md`, `kreature-ideas.md`, and so on.
  Everywhere this doc says `[project]-`, substitute the project name, not the
  literal repo name.
  - **Finding it:** in an existing project, read it from the prefix of the
    existing project-wide docs (`docs/*-ideas.md` and the like).
  - **New project:** if no prefixed docs exist yet, ask the user for the
    name. Never invent one.
  - **Changing it:** once assigned, don't change it unless the user asks.
    Renaming means renaming every prefixed doc and fixing every link to
    them.
- **Large project**: a project with distinct, separable parts. Each of those
  parts lives in its own top-level folder and is treated as a **subproject**.
- **Small project**: a project without significant separable parts. It uses a
  condensed set of documents and has no subprojects.
- **Idea**: a candidate feature or change, recorded in `[project]-ideas.md`.
- **CS (Change Spec)**: the design and implementation plan for one
  development iteration. A CS covers one or more ideas or, in a secondary
  repo, the changes another repo's CS requests. The name is always
  **CS** (`cs###` in filenames) — a change spec is never named `cr###` or
  `cr###x`. A CS
  spanning repos uses the **same branch name in every repo it spans** —
  the branch name is the correlation key across repos; CS numbers stay
  per-repo sequential and will usually differ (process in portable-sdlc).
- **CR (Change Request)**: a standalone, self-contained request for changes
  in a repo or system the user does not control, addressed to the team that
  owns it. Used when the cross-repo handoff cannot run this process — the
  repo is not owned, or the work will be done by people outside it.   Named
  `cr###x-<branch>.md`: `###` is the associated CS's number, `x` a
  lowercase letter assigned per CS (`a` for the first CR drawn from it, then
  `b`, `c`, ...), and the branch name is that CS's branch (see
  the CR section below). The issued CR, not the CS, is
  the record of what was asked of the external team.
- **Owned / external dependency**: a cross-repo change needed from another
  repo is an **owned dependency** when that repo is under the user's control
  and its work runs under this process (secondary CS); otherwise it is an
  **external dependency** (standalone CR to the owning team).
- **Primary CS / secondary CS**: when a change spans repos, the primary CS
  is in the repo where the ideas were selected. A secondary CS is in another
  repo, and is generated from what the primary CS requests of that repo.

How large or complex a project is determines which layout applies. If you
can't tell, ask the user. When a small project grows distinct parts, convert it
to the large layout: move the single design doc into the new subproject(s) and
add the architecture and operations docs.

## Document layouts

**Small project**

```
README.md
docs/
  [project]-design.md
  [project]-ideas.md
  cs###-<branch>.md             # active CS, if any
  cr###x-<branch>.md            # open change requests, if any
  cs###-<branch>-plan.md        # the active plan, spawned at CS Final
```

**Large project**

```
README.md
docs/
  [project]-architecture.md
  [project]-operations.md
  [project]-ideas.md
  cs###-<branch>.md             # active CS, if any
  cr###x-<branch>.md            # open change requests, if any
  cs###-<branch>-plan.md        # the active plan, spawned at CS Final
[subproject]/
  README.md
  docs/
    [subproject]-design.md
```

| Document | Small project | Large project |
|---|---|---|
| `README.md` | Project root | Project root and each subproject root |
| `[project]-architecture.md` | — | Top-level `docs/` |
| `[project]-operations.md` | — | Top-level `docs/` |
| `[project/subproject]-design.md` | Top-level `docs/` (one per project) | Each subproject's `docs/` |
| `[project]-ideas.md` | Top-level `docs/` | Top-level `docs/` (one per project) |
| `cs###-<branch>.md` | `docs/`, then moved to `docs/history/` at close | `docs/`, then moved to `docs/history/` at close |
| `cr###x-<branch>.md` | `docs/`, then moved to `docs/history/` at close | `docs/`, then moved to `docs/history/` at close |
| `cs###-<branch>-plan.md` | `docs/`, then moved to `docs/history/` at close | `docs/`, then moved to `docs/history/` at close |

## General conventions

- **Naming.** Every doc type except `README.md`, CSs, and CRs has a
  `[project]-` or `[subproject]-` prefix, even when the file is already
  inside that project's folder. Use the lowercase project or subproject name,
  e.g. `myapp-design.md`, not `design.md`. Don't create new unprefixed docs.
  Flag any unprefixed docs you come across. Use the project's declared
  **project name** (see Terminology) for the prefix, not the literal repo
  name, when the two differ.
- **Location.** Every non-README doc lives in a `docs/` folder, never flat in
  the project or subproject root. `README.md` sits at the root, one level above
  `docs/`. Project-wide docs (architecture, operations, ideas, CSs, CRs) go
  in the top-level `docs/`. Subproject design docs go in `[subproject]/docs/`.
- **Cross-linking.** Link between docs with relative markdown links. Docs in
  the same `docs/` folder link by filename (`[myapp-ideas.md](myapp-ideas.md)`).
  A README links into its own `docs/` folder (`[myapp-design.md](docs/myapp-design.md)`).
  Links between a subproject and the top level need the full relative path
  (`[../docs/myapp-architecture.md](../docs/myapp-architecture.md)`). Link
  rather than duplicate content.
- **Current state vs. change.** README, architecture, operations, and design
  docs describe **what is built now**. Planned and in-progress change belongs
  in ideas and CSs.
- **History lives in CSs and CRs.** CSs are the project's memory of what
  changed and why; CRs are the memory of what was asked of teams outside the
  project and what came back. Keep version-history notes in other docs to a minimum, such as a single
  line like `Added in cs012`, and link to the CS rather than retelling it. Don't
  add changelog sections to current-state docs.
- **Status callouts.** When a project or subproject is partly built or
  mid-iteration, put a `> **Status:** ...` blockquote near the top of its
  README and design doc. A reader shouldn't have to work out the current state
  from the prose.
- **Task lists.** Anything actionable, such as CS implementation steps and
  validation checks, uses `- [ ]` / `- [x]` checkboxes rather than prose
  bullets. Check items off in place.

## README.md

The entry point for a project or subproject and the first thing a reader or
agent opens. It follows ordinary open-source README conventions, so it reads
the way people outside the project expect. It answers **What is it? How do I
install or deploy it? How do I use it?** at a basic level.

- **Required** in the project root. In large projects, also required in every
  subproject root. Always named `README.md`, with no prefix.
- **Standard shape** (leave out sections that don't apply):
  - **Title**: `# Name — short descriptor`.
  - **Description** (2–4 sentences): what it is, what problem it solves, and
    the key technology choices. For a subproject, also say what role it plays
    in the parent project.
  - **Status callout** if the build is incomplete.
  - **Prerequisites**: what has to be in place first.
  - **Installation / Deployment**: repeatable steps in fenced code blocks.
    Steps that only need to run once belong in a CS, not here.
  - **Usage**: basic operation and common commands.
  - **Configuration**: the key settings and where they live (brief, link out
    for detail).
  - **Documentation**: links to the docs in `docs/` (design, and for the
    top-level README of a large project: architecture, operations, ideas,
    subproject READMEs).
- Keep it short. Detailed rationale belongs in design and architecture docs,
  and detailed runbooks belong in operations.

## [project]-operations.md

- **Large projects only.** One per project, in the top-level `docs/`.
- The project's runbook. Covers day-to-day operation that the design docs
  don't: start/stop/restart, backup and restore, upgrades, monitoring, common
  failures and how to fix them, and what to check first when something breaks.
- Organize it by task or scenario, with sections for each subproject where
  their procedures differ.
- Describes current state.
- Holds procedures; keep policy and rationale in the architecture and design
  docs and link to them. A procedure for a component that isn't built yet
  doesn't belong here; it stays with the idea or CS.

## [project]-architecture.md

- **Large projects only.** One per project, in the top-level `docs/`.
- Written from a **solution architect's** perspective. It explains how the
  subprojects fit together into one system, rather than how any one of them
  works inside.
- Describes current state.
- **Standard sections** (adapt as needed):
  - **Overview**: the system's purpose, what's in scope, and the main
    constraints and drivers.
  - **System context**: users, external systems, and the boundaries between
    them.
  - **Component view**: each subproject, what it's responsible for, and links
    to its README and design doc.
  - **Interactions**: data and control flow between subprojects (a diagram is
    encouraged).
  - **Cross-cutting concerns**: networking, security, identity, storage,
    observability, deployment model. Covers policy and the threat model;
    procedures go in the operations doc.
  - **Architecture decisions**: `| Decision | Choice | Why |` table for
    decisions that affect more than one subproject.
  - **Risks / known gaps**.
- **Components owned by another repo** get a properly scoped summary only:
  where the component runs, its endpoints, auth model, the ownership boundary,
  and what this project provides to it. Link to the owning repo for the rest.

## [project/subproject]-design.md

- **Current-state technical design.** Answers **How does it work?** and
  **What would a coding agent need to reproduce every asset here?**
- **Location by project type:**
  - Small project: a single `[project]-design.md` in the top-level `docs/`.
  - Large project: each subproject has its own `[subproject]-design.md` in
    `[subproject]/docs/`. Decisions that span subprojects go in the
    architecture doc, and the design doc links to them.
- Describes **what is actually built now**, not the plan.
- **Standard sections** (adapt to the kind of component, such as a host or
  infrastructure build versus an application or service):
  - **Overview**: what it is and its role.
  - **Scope**: in-scope and out-of-scope lists.
  - **Architecture / internals**: how the components interact (a flow
    diagram is encouraged).
  - **Decisions and rationale**: a `| Decision | Choice | Why |` table that
    records *why*, not only *what*.
  - **Implementation structure**: the file and folder layout and what each
    part does, so an agent can reproduce it.
  - **Configuration**: key settings and where they live.
  - **Dependencies**: what has to exist before this can be built or deployed.
  - **Resource budget**: compute, memory, storage, and accelerators, where
    relevant.
  - **Risks / known gaps**.

## Specialized documents ([project]-[topic].md)

Projects will often add documents that cover a selected topic better than
the standard docs can. Create one when a topic would bloat the architecture
doc, or would be repeated across several design docs. Common cases:

- **Shared platform conventions:** several subprojects are variants of the
  same kind of thing (differing in capacity or specialization) built on a
  common core. The shared core and its conventions live in one doc, and each
  design doc covers only what is specific to that variant.
- **Shared foundations that a later subproject will own:** a capability that
  several subprojects lean on and that may become its own subproject later.
- **Registries:** centralized allocation lists that must not collide, such as
  ports, addresses, names, or IDs. A registry is the single source of truth.
  Other docs link to it rather than repeating its entries.

Rules:

- **Name and location:** `[project]-[topic].md` in the top-level `docs/`
  (e.g. `myapp-kubernetes.md`). A topic scoped to one subproject uses
  `[subproject]-[topic].md` in that subproject's `docs/`.
- **Same rules as the standard docs:** current state only, link rather than
  duplicate, and a status callout if the topic is partly built.
- **The standard docs stay primary.** The architecture doc keeps a short
  summary of the topic and links to the specialized doc. The README's
  documentation section lists it.
- **When a subproject takes ownership** of the topic, move its content into
  that subproject's design doc and retire the specialized doc, or narrow it
  to what's still shared.

## [project]-ideas.md

- **One per project**, whatever its size, in the top-level `docs/`.
- The user owns this doc. The rules for who may change it, and how ideas are
  refined, bundled, and moved between states, are in portable-sdlc.
- **Layout:** a **Buckets** section when the project runs the bucket
  mechanism (below), then a flat list of open ideas (no priority or phase
  hierarchy; ordering is expressed with **Depends on:** lines), then a
  **Candidates** section when the project runs minting-at-assignment
  (process in portable-sdlc) — named, unnumbered, scratch-grade entries
  awaiting the user's assignment; repos grandfathered under the old regime
  keep their numbered, CS-less ideas in the open list beside it (the two
  populations are shown side by side, not merged), then a **Done**
  section, then a **Dropped** section.
- **Item format** (scale to the size of the idea):
  - a heading `## I-### — Short title`, with a stable ID that is never reused;
  - a description in the originating author's own words — the user's or an
    agent's. What's gated is scope, not authorship: ideas carry design
    hints, not detailed design, whoever writes them (the rule enforcing
    this is in portable-sdlc);
  - agent-added guidance under labeled sub-bullets, such as **Affects:**,
    **Approach:**, **Depends on:**, **Constraints:**, **Security:**, and
    **Open questions:**.

  Ideas carry design hints, not detailed design.
- **State markers (five values):**
  - **Open:** the entry's first body line reads `**Open** — <capture or
    promotion note>`.
  - **In progress:** `> **In progress:** [csNNN](csNNN-branch.md)` under the
    heading.
  - **Done (through a CS):** the entry moves to the Done section with
    `**✅ Done <date>** (csNNN, <one-line disposition>)`.
  - **Implemented (extension, no CS):** the entry moves to the Done section
    with `**✅ Implemented <date>** — extension-class, no CS (<one-line
    disposition>)`.
  - **Dropped:** the entry moves to the Dropped section with a one-line
    reason.
  - **Section placement:** open ideas above; the Done and Dropped sections
    below. The `✅ Implemented in csNNN` shape is retired (it conflated
    Done with Implemented).
- **Cross-project references:** `[repo-name] I-###` for ideas,
  `[repo-name] cs###` for CSs, and `[repo-name] cr###x` for CRs, e.g.
  `kreature I-019`, `kreature cs004`, `kreature cr004a` (the `cr` number
  already names its parent CS).
- **Buckets** (when the project runs the bucket mechanism; process in
  portable-sdlc): a section after the doc's header callouts holding the
  standing buckets and the current **open bucket** — the capture target for
  small in-session changes. A bucket is a heading and a list of one-line
  items, one per line: `- <date> — **Title**: <change> — <target>` — the
  title is the bold lead immediately after the date and does not exceed
  five words (cs016). Buckets are working
  state, not idea records: no IDs, no rationale, no state markers; applied
  items simply leave the list. A `Last swept:` line under the section's
  intro records the most recent sweep.

## cs###-<branch>.md

- **Change Spec**: the design and implementation plan for one development
  iteration. A CS covers one or more ideas. A secondary CS covers the
  changes a primary CS requests, and needs no idea in its own repo.
- **Naming:** `cs` + a zero-padded, sequential three-digit number + `-` + the
  git branch name, e.g. `cs007-add-auth-proxy.md`. Numbers are sequential
  across the whole project and never reused. A change spec is never named
  `cr###` or `cr###x`. Files named `cr###-...` that hold a change *spec*
  predate the 2026-11 rename to Change Spec; only a few were ever created,
  so none are grandfathered: rename them to `cs###-...` with the same number
  and branch name, then fix every link and reference to them (filenames,
  markdown links, `Added in crNNN`-style notes, and `✅ Implemented in csNNN`
  idea markers). Files named `cr###-##-branch.md` are change requests under
  the pre-2026-11-18 naming — rename them to `cr###x-branch.md` (the first
  CR from a CS takes `a`) and fix every link and reference.
- **Location:** the top-level `docs/` while the CS is in progress. After it
  closes, move it to `docs/history/` (the archive's index README updated —
  cs016 D5 amends the cs006 D11 delete-at-close disposition) — git history
  retains every version, and the close records a traceability line in the
  activity log (portable-sdlc stage 6). There is one sequence per project,
  even in large projects.
- **Plan:** the CS's implementation plan is
  `cs###-<branch>-plan.md` (parent-CS number + branch name — one CS, one
  plan), spawned at CS Final by `writing-plans`, referenced from the CS both
   ways. It lives beside the CS in `docs/` while active and is moved to
   `docs/history/` beside the CS at close — the CS, CR, and plan share the
   same folder locations at every status: active in `docs/`, archived in
   `docs/history/` at close.
- **Purpose:** describe everything a coding agent needs to carry out the
  change. Closed CSs — archived in `docs/history/` and in git history — are
  the project's permanent record of what changed and why. How a CS is
  created, iterated, finalized, merged, and disposed of is in
  portable-sdlc.
- **Standard structure:**
  - **Status callout:** `> **Status:** Draft | Final | Implementing | Delivered — awaiting user acceptance | Closed`, plus
    the branch.
  - **Addresses:** links to the ideas this CS implements, by ID, and to any
    coordinated CSs in other repos. A secondary CS instead references the
    original idea and the primary CS, using the cross-project reference
    format.
  - **Sources:** the CS's intake entries — its `I-###` ideas and/or
    `T-###` board tasks (two intake streams, one CS sequence). The
    linkage is N:1 and 0:1, declared here on the CS side.
  - **Overview:** what's changing, in scope, out of scope, and dependencies
    (with their state, e.g. ✅ when already satisfied). When the grill
    deferred changes to **Followers** (below), the in-scope list is
    labeled **MVP** — the approved changes this CS delivers.
  - **Design changes:** architecture and design decisions with their
    rationale, written so they can be folded into the architecture and
    design docs at merge. While drafting, the decisions table has a
    **Status** column (Decided / Open). For client-disrupting or cross-repo
    changes, add a **Sequencing** subsection; for a cross-repo change, it
    names the shared branch and, once they exist, the real PR/merge
    references for each repo — not prose order alone. A primary CS that
    needs changes in other repos groups them under two headings:
    - **Owned dependencies** — one subsection per repo the user controls,
      holding only the requested changes: each requirement, its exact
      interface values, what depends on it, status, and merge order. It is
      not a design for that repo; the secondary CS designs it.
    - **External dependencies** — one subsection per repo or team the user
      does not control: a short statement of what is needed and its status,
      plus a link to the standalone CR (`cr###x-<branch>.md`) that carries the
      full request. Keep the content limited; the issued CR is the record
      of what was asked.
  - **Implementation:** code and config changes as checklists, grouped by
    affected subproject in large projects. Include a **Docs (at merge)**
    checklist naming the sections of each current-state doc that must
    change.
  - **Migration scripts:** scripts that only run once, kept under
    `build/migrations/cs###/` (or the equivalent in the project's build
    folder).
  - **Manual procedures:** step-by-step actions for a person to perform.
  - **Validation:** checklist for verifying the deployment.
  - **Acceptance:** when acceptance is user-side (the portable-sdlc
    acceptance hold), who tests, what test, and the receipt that closes
    stage 6; omit only when the minion's own verification closes the work
    — and a CS with no Acceptance section after the grill is a question to
    answer, not an omission to accept (portable-sdlc stage 2).
  - **Followers:** changes the user chose during the grill to defer out of
    this CS (portable-sdlc stage 2). One entry each: what the change is,
    why it was deferred, and any open questions or decisions it carries
    (cite them by number — the numbers stay in Open questions, marked
    `Deferred to Followers`). Nothing in Followers is implemented, planned,
    or gates Final or acceptance. At close each entry is minted as an open
    idea (portable-sdlc stage 6). Omit the section when nothing was deferred.
  - **Open questions:** numbered and never renumbered. Resolved ones are
    marked in place; deferred ones are marked `Deferred to Followers`.

## cs###-<branch>-plan.md

- **The plan**: the execution record for one CS — how, exactly: bite-sized
  tasks with exact file paths, complete content for new code and config,
  exact commands with expected outcomes, and a commit at each boundary.
  Spawned by the `writing-plans` skill once the CS is **Final** and the
  user has **accepted to proceed** (the gate in portable-sdlc stage 3); one
  CS, one plan.
- **Naming:** the parent CS's number and branch: `cs###-<branch>-plan.md`
  (e.g. `cs007-add-auth-proxy-plan.md`).
- **Location and lifecycle:** shared with the CS and CR at every status —
  active in `docs\` beside its CS, moved to `docs\history\` beside the CS
  at close (git history retains every version). Referenced from the CS both
  ways.
- **Structure:** a header stating the goal, architecture, and tech stack;
  numbered tasks with files, steps, and commit points; the execution handoff
  naming how the plan is executed (the minion dispatch model, `portable-sdlc`).

## cr###x-<branch>.md

- **Change Request**: a standalone, self-contained ask for changes in a repo
  or system the user does not control, addressed to the team that owns it.
  Unlike a secondary CS, its reader does not run this process and may have
  no access to the requesting repo — the CR must be actionable on its own.
- **When to use one:** the primary CS needs changes in a repo or system that
  is not under the user's control, or whose work will be done by people
  outside this process. When the target repo is owned, use the owned
  dependencies path instead (secondary CS; process in portable-sdlc). A CR is
  always created from a CS — external work identified while still only an
  idea stays an idea-level hint until the CS exists.
- **Naming:** `cr` + the associated CS's three-digit number + a lowercase
  letter + `-` + the CS's branch name, e.g. the requests of
  `cs007-add-auth-proxy.md` are `cr007a-add-auth-proxy.md`,
  `cr007b-add-auth-proxy.md`, and so on. The letter counter starts at `a`
  per CS and advances for each additional CR drawn from it; letters are
  never reused within a CS. The branch name is the parent CS's, carried so
  every file of one iteration sorts together — the CR is not tied to a
  branch in the external repo; its identity is the parent CS and its letter.
- **Location:** the top-level `docs/` while open. Once resolved, move it to
  `docs/history/` like a closed CS — git history retains every version and
  the traceability line records the disposition.
- **Standard structure:**
  - **Status callout:** `> **Status:** Draft | Issued | Resolved — <outcome>`
    (outcomes: implemented, rejected, deferred, superseded), plus the target
    system or team, its owner or contact, and the date issued once issued.
  - **Requested by:** the requesting repo, the primary CS and idea it comes
    from (cross-project reference format), and the requester.
  - **The ask:** what is being requested of the owning team, stated
    outcome-first in their terms — one short paragraph a team lead can read
    and route.
  - **Background:** the business and technical context behind the ask,
    written so someone outside the project understands why it matters.
    Self-contained: do not rely on the reader opening the requesting repo.
  - **Requested changes:** the precise requirements — exact interfaces,
    endpoints, schemas, config keys and values, and required behavior; what
    depends on each; and what is explicitly left to the owning team's
    design. Say what, not how — but completely, because the reader will not
    consult the primary CS.
  - **Sequencing and dependencies:** what must land on either side first,
    what the requesting repo is shipping and when, and any dates the owning
    team should plan around. State the requesting side's reliance honestly,
    including what stalls if the request is declined.
  - **Acceptance criteria:** the observable results that mean the request
    is satisfied, checkable by both sides.
  - **Open questions:** numbered and never renumbered, same convention as
    CSs.
  - **Status log:** dated entries recording the CR's life — drafted, issued
    (channel and date), each response or decision received, and the final
    outcome. This log, not anyone's memory, is how the request is tracked;
    the owning team does not update this document, the requesting side
    does.
- **Relationship to the primary CS:** the CS's external dependencies
  subsection summarizes the ask, links to the CR, and tracks status only.
  Once issued, the CR is the authoritative record of what was requested and
  what came back; when the outcome changes what the requesting repo can
  ship, the correction is made in the CS's design, with the CR as evidence.
  The lifecycle that moves a CR through Draft, Issued, and Resolved is in
  portable-sdlc.
