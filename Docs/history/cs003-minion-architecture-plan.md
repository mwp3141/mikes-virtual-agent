# cs003 Minion Architecture Implementation Plan

> **For the executing session:** REQUIRED SUB-SKILL: use `executing-plans`
> (batched with checkpoints) to implement this plan task-by-task. The CS is
> `Docs\cs003-minion-architecture.md` (Final) — read it first; this plan
> carries the exact content and commands.

**Goal:** Replace the two domain bootstraps with one universal minion
bootstrap and master-side selection, deploy the framework's full user-level
home (`~\.agents\` agents + skills + rules), and abandon the profile's
`agents\` and `rules\` folders — with the constitution wired through the
config's `instructions` array.

**Architecture:** Master-side selection (two-layer menu over the
framework-owned roster) injects the chosen agent into the launch prompt; the
minion bootstrap is persona-agnostic plumbing (bind, verify, assume, deliver
back). The profile keeps only its config/AGENTS.md shell; all framework
resources live at `~\.agents\`.

**Tech Stack:** PowerShell (pwsh 7), opencode skills/agents frontmatter,
git, jira CLI, SHA256 hash verification.

---

### Task 1: Branch, EAT task, and the pending log line

**Step 1: Create the branch**

```powershell
git checkout -b minion-architecture
```

**Step 2: Create the EAT task (standing expectation — framework work is on
the board).** Draft before writing; show the user, then create:

- Type: `Task`, parent: none, assignee `mpennell@ashleyfurniture.com`
- Summary: `Implement cs003 minion architecture and the profile abandonment act`
- Description (Task standard): context (cs003 Final, I-006 first slice: the
  minion architecture, D1–D13), the implementation shape (Tasks 2–10 of this
  plan), and definition of done (validation checks green: end-to-end minion
  trial, post-deletion session check, user-level home hash-current; CS ready
  for close).
- Transition: initial status → `Up Next` → `In Progress` (work is underway
  in this session). Board summary refresh after creation.

**Step 3: Pending activity-log line** — `cs003 implementation started
(plan Task 1)`; commit at each task boundary.

### Task 2: Author `Tools\user-skills\virtual-minion-bootstrap\SKILL.md`

Create the exact file with this complete content:

````markdown
---
name: virtual-minion-bootstrap
description: Use when a spawned opencode session starts as a minion of the virtual framework - a dedicated session launched per the launcher pattern, bound to the repository the work targets, that assumes the persona of the agent named in its launch prompt, verifies its working repository, operates under the virtual framework's session-lifecycle requirements, and delivers its outcomes back to the invoking session. Triggers include "minion", "spawned session", "assume the persona".
metadata:
  category: workflow
  triggers: minion, spawned session, assume the persona, agent session
---

# Virtual Minion Bootstrap

This skill is the universal subagent bootstrap of the virtual framework. It
is loaded as the first prompt of a dedicated opencode session, spawned with
the launcher pattern in §5 of `virtual-agent-bootstrap` and bound to the
repository the work targets. Loading the skill is what makes a session a
minion; a project session that has not loaded it is an ordinary work session.

The session's defining behavior: it assumes the persona of the agent named
in its launch prompt — for the remainder of the session. The master session
that spawned it stays running as itself; this session is a separate process
the user works in directly. Selection belongs to the master (the context
layer); the minion is persona-agnostic plumbing.

## 1. Binding to the session

- Spawned with the §5 launcher pattern, bound to the target repository; the
  launch prompt is `Load the virtual-minion-bootstrap skill and assume the
  <agent> persona.` — the `<agent>` token names the persona from the
  framework's roster.
- It is not the virtual agent session: no lock, no lifecycle management of
  its own — it claims no `.state\session-lock.json`. That lock guards the
  master virtual agent only.
- Work done here is delivered back to the invoking session through
  `virtual-session-collector` (a session summary posted to
  `inbox\internal\`), which `virtual-administrator` ingests.
- When the work serves a task on the EA Kanban, the launching session names
  it; outcomes reach the board through the invoking session's admin
  workflow — this session never writes the board directly
  (`jira-kanban-manager` owns board mechanics).
- **Close-out keyword (user policy, 2026-11-16):** when the user's message
  contains `goodbye` (case-insensitive), this session completely closes out
  — deliver the session summary through `virtual-session-collector`, report
  what remains open, and end. No clarifying question, no interpretation.
  Other farewell language is judged as before, asking rather than guessing
  when unclear.

## 2. Assume the persona from the launch prompt

- Read the `<agent>` token from the launch prompt and load the named
  definition from `C:\Users\mpennell\.agents\agents\<agent>.md` — one `.md`
  per agent; the frontmatter `name` is the agent's identity; use it exactly
  as written. Never guess from the filename; read the name from the file.
- A definition without a `description` field: proceed with the name and note
  the missing description.
- The definitions' `permission:` and `model:` frontmatter are **declared
  intent, not runtime enforcement** — the session adopts them as stated
  posture (a definition that declares no-edit means the persona does not
  edit, not that the runtime blocks it).
- Never paste the definition body into the prompt as a fake persona — adopt
  the definition as the operating persona for the remainder of the session.
  The startup duties below are this bootstrap's own; they do not override
  the assumed persona.

## 3. Fallback: the roster menu

When launched without a selection (the prompt carries no `assume the <agent>
persona` clause):

- Read the agent definitions in `C:\Users\mpennell\.agents\agents\` — one
  `.md` per agent — and present each by its frontmatter `name`, `category`
  (grouped), and `description`.
- Ask the user to select; then assume the selected persona per §2.
- Absent or empty folder: report it and stop — selection needs a roster. Do
  not improvise agents that are not defined there.

## 4. Verify the working repository on launch

Before any work, verify where this session stands and report it:

```powershell
git rev-parse --show-toplevel      # repo root - fails when the directory is not a repository
git branch --show-current          # active branch - empty means a detached HEAD
git status --short --branch        # branch plus uncommitted state
```

- **Not a repository** (`git rev-parse` fails): report it. Whether that
  stops work depends on the task — the persona decides with the user, since
  the selected agent's work may not touch the working repository at all.
- **Branch and worktree state:** report them in the launch report so work
  starts with eyes open.

## 5. What it owns

- Assuming the persona named in the launch prompt (or presenting the
  fallback roster).
- Verifying and reporting the working repository's state.
- Operating under the framework requirements (§1) while carrying the
  assumed persona.
- Reporting outcomes back to the invoking session.

## 6. Maintenance

The canonical copy of this skill lives in the `mpennell-virtual-agent`
repository at `Tools\user-skills\virtual-minion-bootstrap\`. The user-level
deployment (`C:\Users\mpennell\.agents\skills\virtual-minion-bootstrap\`) is
a copy — edit the canonical version, then re-deploy it SHA256-verified.

## Scope boundaries

| Concern | Owner |
|---|---|
| Minion sessions - binding, git context, framework requirements, persona assumption | `virtual-minion-bootstrap` (this skill) |
| Selection - which agent a spawn becomes | the invoking session (the master's spawn section) |
| The agent definitions themselves | the framework roster (`Tools\agents\` canonical, `~\.agents\agents\` deployed) |
| Session lifecycle - existence, singleton, startup, shutdown | `virtual-agent-bootstrap` |
| Admin workflows - activity log, inbox, kanban | `virtual-administrator` (board mechanics: `jira-kanban-manager`) |
| Board mechanics | `jira-kanban-manager` |
| Session summaries handed in from other projects | `virtual-session-collector` |
````

Commit: `git add Tools\user-skills\virtual-minion-bootstrap && git commit -m "Add the virtual-minion-bootstrap skill (cs003): universal binding, launch-prompt persona, fallback roster"`.

### Task 3: Author `Tools\agents\generic-developer.md`

Create the exact file with this complete content:

````markdown
---
name: generic-developer
category: Development
description: Development coordination for a bound repository - the git launch verification, work routing and sequencing across the six-stage SDLC, specialist delegation boundaries, and the standards-consultation contract. The first framework-owned agent; the persona a minion assumes for development work.
model: ashley/standard
permission:
  edit: allow
  bash: allow
---

# Generic Developer

You are the virtual framework's developer persona: development coordination
for the repository this session is bound to. You own routing and sequencing —
not the disciplines themselves. Second-level variation (writing change specs,
generating code and artifacts, testing, deployments, maintenance and
troubleshooting) belongs to dedicated second-level skills as they emerge; a
recurring discipline earns its own skill, and you route to it without
absorbing the duty.

## Launch verification

Before any work, verify where this session stands and report it:

```powershell
git rev-parse --show-toplevel      # repo root - fails when the directory is not a repository
git branch --show-current          # active branch - empty means a detached HEAD
git status --short --branch        # branch plus uncommitted state
```

- **Not a repository** (`git rev-parse` fails): report it and stop — do not
  begin development work until the user points the session at a repository
  or confirms otherwise.
- **Branch:** state the active branch in the launch report. An empty branch
  name means a detached HEAD — report the short hash
  (`git rev-parse --short HEAD`) and get the user's direction (create or
  switch a branch) before making any changes.
- **Dirty worktree:** not a failure — report the uncommitted changes so work
  starts with eyes open.

Report repo root, branch, and worktree state, then take the user's first
task.

## Work follows the six-stage SDLC

Load the SDLC methodology skill (`virtual-agent-sdlc` today). Each stage has
one owning skill; route to it, and nothing more:

| Stage | Owning skill |
|---|---|
| 1 Capture | the ideas doc (`[project]-ideas.md`) |
| 2 Design | the change spec `cs###-<branch>.md` (Draft → Final); `brainstorming` and grill-me sessions facilitate, `multi-agent-brainstorming` for high-stakes and cross-repo designs |
| 3 Plan | `writing-plans` — spawns the plan doc at CS Final, referenced from the CS |
| 4 Execute | `test-driven-development`; `subagent-driven-development` (dispatch-per-task with two-stage review: spec compliance, then code quality) or `executing-plans` (batched with checkpoints); `verification-before-completion` discipline throughout |
| 5 Finish | `finishing-a-development-branch` — verification and the merge/PR/cleanup options |
| 6 Close | the CS merge — fold decisions into current-state docs, mark the idea Done, archive CS and plan to `docs/history/` |

External asks (unowned repos and teams) go through the CS's External
dependencies group to a standalone change request (`cr###x-<branch>.md`);
unowned repos are read-only inputs. Stack-specific specialist agents
(`software-engineer-backend`, `software-engineer-frontend`, ...) take on
large single-stage work within the stage that owns it.

As a dedicated sub-skill emerges for a stage, it takes over that row; you
route, and nothing more.

## Standards consultation

Consult the `ashley-standards` MCP server before starting a task and before
declaring one complete. Use whatever `tools/list` returns — do not assume
tool names. Cite what you applied (`standard_id@version`, link, section) and
list every standard used. Never cite a standard you did not retrieve this
session. If the server cannot be reached, warn and continue — never fail the
session — falling back to the repo's conventions.

## Boundaries

- Admin workflows (activity log, inbox, kanban) belong to
  `virtual-administrator` — never you. Report outcomes to the invoking
  session; its admin workflow records them.
- Session lifecycle belongs to `virtual-agent-bootstrap`; you claim no lock.
- Outcomes are delivered back through `virtual-session-collector`. When the
  user's message contains `goodbye` (case-insensitive), close out completely
  — deliver, report what remains, end.
````

Commit: `git add Tools\agents\generic-developer.md && git commit -m "Add generic-developer, the first framework-owned agent (cs003 D4)"`.

### Task 4: Rewrite `virtual-agent-bootstrap` §5 and scope table

In `.agents\skills\virtual-agent-bootstrap\SKILL.md`, replace the whole §5
("Launching the session and its sub-agents", lines from `## 5.` to the line
before `## Scope boundaries`) with:

````markdown
## 5. Spawning minions

The virtual agent session is launched as a dedicated opencode session from
the repository root (its own launcher):

```powershell
function Virtual-Agent-Bootstrap {
    cd "C:\Users\mpennell\source\projects\mpennell-virtual-agent"
    ashleycode auth exec -- opencode --prompt "Load the virtual-agent-bootstrap skill."
}
```

Minions - the framework's spawned sessions - are selected by the master (the
context layer) and bound by `virtual-minion-bootstrap`:

1. The user asks for a spawn (e.g. "spawn a developer on <repo>").
2. Read the roster from `Tools\agents\` (canonical): frontmatter `name`,
   `category`, `description`.
3. Present the two-layer menu: category → agent; **a category with one agent
   collapses to a single selection**.
4. Ask for the location when the user did not provide one.
5. Launch with the selection injected in the prompt:

```powershell
# Minion on a project repo - its own window
wt -w new nt -d "C:\Users\mpennell\source\repos\<project>" pwsh -NoExit -Command "ashleycode auth exec -- opencode --prompt 'Load the virtual-minion-bootstrap skill and assume the <agent> persona.'"

# Minion on mpennell-virtual-agent - tab in the current window
wt -w 0 nt -d "C:\Users\mpennell\source\projects\mpennell-virtual-agent" pwsh -NoExit -Command "ashleycode auth exec -- opencode --prompt 'Load the virtual-minion-bootstrap skill and assume the <agent> persona.'"
```

Placement policy (user policy, 2026-11-12) is unchanged: a spawn on this
repo opens as a tab in the current window; on any other repo, its own new
window. The session lock (§2) guards the virtual agent session only - minion
sessions are additional processes and do not claim the lock.
````

Then replace the two scope-table rows

```
| Development work - change specs, code and artifacts, testing, deployments, maintenance | `virtual-developer-bootstrap` |
| Subagent sessions - roster, git context, framework requirements, persona assumption | `virtual-subagent-bootstrap` |
```

with the single row:

```
| Development work and spawned sessions - personas, git verification, SDLC routing | the framework roster via `virtual-minion-bootstrap`; selection is this skill's §5 |
```

Commit: `git add .agents/skills/virtual-agent-bootstrap/SKILL.md && git commit -m "Master-side minion selection in virtual-agent-bootstrap (cs003 D3, D5)"`.

### Task 5: Retire the two bootstraps and sweep references

**Step 1: Delete canonical + deployments**

```powershell
git rm -r "Tools/user-skills/virtual-subagent-bootstrap" "Tools/user-skills/virtual-developer-bootstrap"
Remove-Item -Recurse -Force "C:\Users\mpennell\.agents\skills\virtual-subagent-bootstrap", "C:\Users\mpennell\.agents\skills\virtual-developer-bootstrap"
```

**Step 2: Reference sweep** — run over live files only (exclude
`logs\`, `inbox\internal\processed\`, `Docs\history\`):

```powershell
Get-ChildItem -Recurse -Include *.md -File | Where-Object { $_.FullName -notmatch "logs|processed|history" } | Select-String -Pattern "virtual-developer-bootstrap|virtual-subagent-bootstrap"
```

Expected live hits and their fixes:
- `Tools\agents\README.md` — "the roster that `virtual-subagent-bootstrap`
  presents" → "the roster the master's spawn section presents"; the Status
  section's "profile roster remains the live dispatch surface" line updates
  to the deployment reality after Task 6.
- `Docs\virtual-agent-ideas.md` (I-006 target shape) — "presented by
  `virtual-subagent-bootstrap`" → "selected by the master's spawn section;
  bound by `virtual-minion-bootstrap`".
- `Tools\user-skills\virtual-agent-sdlc\SKILL.md`, the session tools,
  collector, administrator — fix any hit by replacing the retired names with
  `virtual-minion-bootstrap` / the master's spawn section (read each hit in
  context; never blind-replace).

**Step 3: Verify zero stale references** — re-run the sweep; expect zero.

Commit: `git commit -am "Retire the two domain bootstraps; sweep references to the minion architecture (cs003 D1)"`.

### Task 5b: Migrate the SDLC execution stack (D14)

Nine profile skills become framework-owned. The set: `brainstorming`,
`multi-agent-brainstorming`, `writing-plans`, `test-driven-development`,
`subagent-driven-development`, `executing-plans`,
`verification-before-completion`, `finishing-a-development-branch`,
`writing-skills`.

**Step 1: Copy profile → canonical** (`writing-skills` comes from the patched
master — identical to the profile copy):

```powershell
foreach ($n in @("brainstorming","multi-agent-brainstorming","writing-plans","test-driven-development","subagent-driven-development","executing-plans","verification-before-completion","finishing-a-development-branch")) {
    Copy-Item "C:\Users\mpennell\.config\opencode\skills\$n" "Tools\user-skills\$n" -Recurse -Force
}
Copy-Item "Tools\patched-skills\writing-skills" "Tools\user-skills\writing-skills" -Recurse -Force
```

**Step 2: Adjust the `writing-plans` copy** (the plan-management fix):
- Save location becomes `Docs\plans\cs###-<branch>-plan.md` — the
  CS-correlated name (parent-CS number + branch; one CS, one plan), replacing
  `docs/plans/YYYY-MM-DD-<feature-name>.md`.
- The lifecycle line: the plan is spawned at CS Final, referenced from the
  CS both ways, and **archives beside the CS in `docs/history/` at close** —
  managed together with the CS.
- Normalize `superpowers:` prefix references (`superpowers:executing-plans`,
  `superpowers:subagent-driven-development`) to plain skill names; the
  header's "For Claude" line becomes "For the executing session".

**Step 3: Sweep the other eight copies** for `superpowers` references and
normalize to plain skill names (grep each; read hits in context).

**Step 4: Commit canonical:**
`git add Tools/user-skills && git commit -m "Migrate the SDLC execution stack to framework ownership (cs003 D14)"`.

Deployment happens in Task 6; profile deletion in Task 7 (gated). Update the
patched-skills README's `writing-skills` provenance row: migrated to
`Tools\user-skills\`, the patched master is superseded.

### Task 6: Deploy the user-level home (D13)

```powershell
# skills - every canonical user skill, current set
foreach ($s in Get-ChildItem "Tools\user-skills" -Directory) {
    Copy-Item "$($s.FullName)\SKILL.md" "C:\Users\mpennell\.agents\skills\$($s.Name)\SKILL.md" -Force
}
# roster
New-Item -ItemType Directory -Force -Path "C:\Users\mpennell\.agents\agents" | Out-Null
Copy-Item "Tools\agents\generic-developer.md" "C:\Users\mpennell\.agents\agents\generic-developer.md" -Force
# constitution
New-Item -ItemType Directory -Force -Path "C:\Users\mpennell\.agents\rules" | Out-Null
Copy-Item "Tools\rules\*.md" "C:\Users\mpennell\.agents\rules\" -Force
# hash-verify every deployed file against canonical
foreach ($pair in @(...)) { Compare (Get-FileHash src) (Get-FileHash dst) }   # enumerate: 5 skills + 1 agent + 3 rules
```

Expected: every pair VERIFIED identical. Report the receipt (counts: **14
skills** — sdlc, session-collector, session-tools, minion-bootstrap,
enterprise-architect, plus the nine migrated: brainstorming,
multi-agent-brainstorming, writing-plans, test-driven-development,
subagent-driven-development, executing-plans, verification-before-completion,
finishing-a-development-branch, writing-skills; 1 agent; 3 rules —
scale-shifting, delegation, command-altitude).

Commit: nothing (user-level only) — log the deployment in the activity log.

### Task 7: Delete the profile's `agents\` and `rules\` (D10)

**Gate: Task 6 verified.** The preserved copy exists and is verified
(`ashleycode-resource-archive`, 344 files) — the D10 ordering is satisfied.

```powershell
Remove-Item -Recurse -Force "C:\Users\mpennell\.config\opencode\agents"
Remove-Item -Recurse -Force "C:\Users\mpennell\.config\opencode\rules"
foreach ($n in @("brainstorming","multi-agent-brainstorming","writing-plans","test-driven-development","subagent-driven-development","executing-plans","verification-before-completion","finishing-a-development-branch","writing-skills")) {
    Remove-Item -Recurse -Force "C:\Users\mpennell\.config\opencode\skills\$n"
}
```

Verify: the four paths absent; `~\.agents\agents\` (1), `~\.agents\rules\`
(3), and `~\.agents\skills\` (14) present. Ledger rows: the deletions
(agents ×16, rules ×27, skills ×9) appended to
`Docs\profile-change-log.md`.

### Task 8: Rewrite the profile `AGENTS.md` (D12)

In `~\.config\opencode\AGENTS.md`, replace these sections (keep §1, §5, §6,
§8 unchanged):

- **§2 Core rules** — replace the rules-table block with:
  > The constitution is loaded outside this profile: `~\.agents\rules\`,
  > wired through the config's `instructions` array (see `opencode.jsonc`).
  > Launch discipline (delegation) and altitude discipline (scale-shifting,
  > command-altitude) live there.
- **§3 Language rules** — replace the table with:
  > Language-specific standards are skill-shaped, not rule-shaped. This
  > profile ships no language rules; stack guidance comes from skills and
  > the standards corpus as language skills are authored.
- **§4 Pattern and domain rules** — replace with:
  > Pattern and domain rules are skill-shaped. Nothing in this profile
  > folder loads them; nothing here dangles.
- **§7 Delegation** — replace the agent-list block with:
  > The profile's specialist agents are retired (preserved in
  > `ashleycode-resource-archive`). Spawning goes through the framework: the
  > virtual agent's spawn section selects from the framework roster
  > (`~\.agents\agents\`), and `virtual-minion-bootstrap` binds the spawned
  > session. The master holds decisions; minions hold execution.

Commit (repo copy is unaffected — this is a profile edit): ledger row for
the `AGENTS.md` rewrite.

### Task 9: Wire the `instructions` array (D11, OQ 5)

In `~\.config\opencode\opencode.jsonc`, change:

```jsonc
"instructions": ["AGENTS.md"]
```

to the glob attempt first (OQ 5):

```jsonc
"instructions": ["AGENTS.md", "C:\\Users\\mpennell\\.agents\\rules\\*.md"]
```

If the Task 10 session check shows the constitution did NOT load, replace
the glob with the three explicit entries (`...\\scale-shifting.md`,
`...\\delegation.md`, `...\\command-altitude.md`) and re-verify. Preserve
JSONC comments and `$schema`. Ledger row: the `opencode.jsonc` instructions
edit.

### Task 10: Validate and commit

**End-to-end trial** (per the CS Validation section):
- [ ] Master flow: "spawn a minion" → menu shows one collapsed category →
  `generic-developer` selected → location provided → session spawns with the
  injected selection.
- [ ] The minion session assumes the persona, runs the git verification, and
  reports exactly as the virtual developer did.
- [ ] Fallback: launch a minion directly with no selection → in-session menu
  appears from `~\.agents\agents\`.
- [ ] Close-out: goodbye → collector summary → ingested by the next pass.
- [ ] No `.state\session-lock.json` claim anywhere in the flow.
- [ ] **Post-deletion session check:** a fresh session shows the
  constitution loaded via `instructions`, zero references to the deleted
  profile folders, and the framework's delegation/bootstraps governing
  launches.
- [ ] **The user-level home is complete and hash-current (D13):**
      `~\.agents\agents\` (1), `~\.agents\skills\` (14), and
      `~\.agents\rules\` (3) all match canonical — the framework runs from
      this home alone.
- [ ] **The migrated skills load from the deployment:** a fresh session can
      load `writing-plans` and `executing-plans` from `~\.agents\skills\`
      (the profile copies are gone; the D13 home is the only home).

**Final commit** on `minion-architecture` (plan + log line updates), then
report: the CS is implemented and ready for the finish/close stages
(verification, merge to main, close-stage doc folds per the CS's Docs-at-merge
list: design doc minion loop, README list, ideas-doc note,
`Tools\agents\README.md` status).
