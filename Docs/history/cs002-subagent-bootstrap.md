# cs002 — virtual-subagent-bootstrap

> **Status:** Closed 2026-11-17 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `subagent-bootstrap` (finalized 2026-11-17; all
> open questions resolved). **Revised 2026-11-17:** the invocation mechanism
> was corrected at user direction — the subagent bootstrap spawns a dedicated
> session (like the developer bootstrap), it does not dispatch in-session.
>
> **Plan:** [plans/2026-11-17-virtual-subagent-bootstrap.md](plans/2026-11-17-virtual-subagent-bootstrap.md)

## Addresses

- [I-004](virtual-agent-ideas.md) — virtual-subagent-bootstrap. Redefined by the
  user on 2026-11-17; replaces the earlier two-bootstrap reorganization, whose
  analysis remains available in
  [ashleycode-integration-synergy.md](ashleycode-integration-synergy.md) Parts 3-4.
- Board tracking: [EAT-2019](https://ashley-furniture-team.atlassian.net/browse/EAT-2019)
  — kept as this CS's tracking task (user direction 2026-11-17, open
  question 8).

## Overview

A new bootstrap skill, `virtual-subagent-bootstrap`, for the virtual
framework's subagent sessions. It is launched the way the sibling bootstraps
are — a dedicated opencode session spawned with the §5 pattern of
`virtual-agent-bootstrap` (own window for a project repo, tab for this repo),
bound to the repository the work targets, with the skill as the session's
first prompt. The session then:

1. presents the agent definitions in `C:\Users\mpennell\.config\opencode\agents\`
   as a selectable roster;
2. gathers the git context of the repository it is bound to (the developer
   bootstrap's launch verification, cloned);
3. operates under the virtual framework's session-lifecycle requirements;
4. after the user selects an agent, assumes that agent's persona for the
   remainder of the session.

The master virtual agent session stays running as itself; the subagent
session is a separate process the user works in directly.

**In scope:** the new skill; a scope-table row in `virtual-agent-bootstrap`
pointing subagent sessions at it; verification of the roster-to-persona
mechanism.

**Out of scope:** changes to `virtual-developer-bootstrap` (coexists
unchanged), authoring or editing agent definitions in the profile, the I-002
opencode-folder work, selection-by-argument (a later iteration — see OQ 5).

**Dependencies:** none blocking. The skill is framework-owned with its
canonical copy in this repo; it only *reads* the profile's `agents\` folder,
which needs nothing from I-002 — the unprotected-delta concern applies only
if the framework ever writes definitions there.

**Timing note:** I-004 was deferred to Friday 2026-11-20 (user direction
2026-11-16); the user redefined the idea and started this CS on 2026-11-17,
ahead of that deferral.

## Design changes

| # | Decision | Choice | Rationale | Status |
|---|---|---|---|---|
| D1 | Name and placement | `virtual-subagent-bootstrap`; canonical in `Tools\user-skills\virtual-subagent-bootstrap\`, deployed to `~\.agents\skills\` per the sibling-bootstrap pattern | Same lifecycle as `virtual-developer-bootstrap` (its §5 Maintenance pattern); user-level availability, since any session may spawn a subagent session | Decided |
| D2 | Agent roster source | The agent definitions in `C:\Users\mpennell\.config\opencode\agents\` | User direction; that folder is the profile's agent roster (16 definitions as of 2026-11-16; verified 16/16 frontmatter names map to the roster 2026-11-17 — `software-engineer.md` carries no `description` field, report-only finding) | Decided |
| D3 | Environment check | Clone the developer bootstrap's §2 verification: `git rev-parse --show-toplevel`, `git branch --show-current`, `git status --short --branch`, run in the bound repository (the session's working directory); report repo root, branch, and worktree state | User direction: "clone the way virtual developer does it" | Decided |
| D4 | Framework requirements | The session-lifecycle contract, adapted from `virtual-developer-bootstrap` §1: binding (loaded as the first prompt of a dedicated session; not the virtual agent; claims no `.state\session-lock.json`), delivery back through `virtual-session-collector` (session summary to `inbox\internal\`, ingested by `virtual-administrator`), the close-out keyword policy, the admin-workflow boundary, and board-task association — when the work serves an EAT task, the launching session names it and outcomes reach the board through the invoking session's admin workflow (the subagent session never writes the board directly) | User direction: "closing a session, virtual collector, etc." | Decided |
| D5 | Persona | After the user selects, the session assumes the selected agent's persona. The definitions are opencode agent definitions (frontmatter: name, description, model, permission; persona body). Use the mechanism opencode intends for these definitions — verify the native path (agent selection at spawn or in-session adoption) during implementation; never hand-roll by pasting the definition body into a prompt | User direction: "load them as appropriate so I can try them as they are intended to be used" | Decided — exact native mechanism verified during implementation |
| D6 | Role vs `virtual-developer-bootstrap` | Coexist. Both spawn dedicated sessions; the difference is what the session becomes: the developer bootstrap is a development-coordination session with SDLC routing; the subagent bootstrap presents the roster and becomes whichever agent the user selects, for any task type | User direction; boundary corrected with the invocation fix 2026-11-17 | Decided |
| D7 | Agent selection | The user selects from the roster presented in the subagent session | User direction; a later iteration may inject the selection as a launch-prompt argument (out of scope here) | Decided |
| D8 | Invocation mechanism | A dedicated spawned session per the §5 pattern — `wt -w new nt -d <repo> pwsh -NoExit -Command "ashleycode auth exec -- opencode --prompt 'Load the virtual-subagent-bootstrap skill.'"` — bound to the target repository | **Corrected 2026-11-17 at user direction** ("you didn't launch the virtual subagent in a new window; keep yourself running as you"): the earlier in-session Task-dispatch reading of the OQ 2 answer was wrong; the master session continues as the virtual agent | Decided |

**Rationale notes.**

- **D1.** Placement follows the sibling: like the developer bootstrap, this
  skill serves launches from any framework session, and the
  `Tools\user-skills\` → `~\.agents\skills\` deploy-and-hash pattern is the
  established home for that family.
- **D3.** The probes run in the session's own working directory — the bound
  repo — which is simpler than the in-session design needed: the context is
  always the repo the session will work in. Not a repository: report the
  absence; whether that stops work depends on what the user asks the session
  to do (the developer's stop rule exists because it edits code).
- **D5.** Hand-rolling persona adoption (pasting the definition body into the
  prompt) would bypass the definition's `permission` frontmatter (e.g.
  `code-reviewer` denies edits). The native mechanism honors it; which native
  path exists for a spawned session is verified during implementation, and
  the skill records the verified procedure.
- **D6.** The boundary is now what the session *becomes*, not how it starts —
  both bootstraps spawn. Recorded so both skills' scope tables can point at
  it.

## Implementation

- [x] Create `Tools\user-skills\virtual-subagent-bootstrap\SKILL.md` with:
  - [x] Trigger and role statement (subagent session bootstrap; coexistence
        boundary with the developer bootstrap)
  - [x] Binding section: loaded as the first prompt of a dedicated opencode
        session spawned per `virtual-agent-bootstrap` §5, bound to the target
        repo; no session-lock claim; close-out keyword policy
  - [x] Roster presentation: read the `~\.config\opencode\agents\*.md`
        frontmatter and present name + description; graceful report when the
        folder is absent or empty
  - [x] Git context: the three probes (D3) run in the bound repo, reported
        at start
  - [x] Framework-requirements wrap (D4): delivery back via
        `virtual-session-collector`, no-lock rule, admin-workflow boundary,
        board-task association
  - [x] Persona-assumption procedure for the selected agent (D5, with the
        verified native mechanism recorded)
  - [x] Scope-boundaries table, per the house style of the sibling skills
- [ ] Redeploy to `~\.agents\skills\virtual-subagent-bootstrap\`
      SHA256-verified identical (after the D8 correction rewrite)
- [ ] `virtual-agent-bootstrap` scope-boundaries table: add the subagent-
      sessions row pointing at the new skill
- [x] Verify the roster↔persona mapping holds for all 16 definitions
      (frontmatter name = the roster identity; done 2026-11-17)
- [ ] Reference sweep: any doc or skill references affected by the
      coexistence wording
- [ ] Launch trial on a project repo (see Validation)

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md` — add the subagent bootstrap to the
      current-state design and the decisions table
- [ ] `README.md` — documentation list entry for the new skill
- [ ] `Docs\virtual-agent-ideas.md` — mark I-004 Done, linking this CS

## Migration scripts

None required.

## Manual procedures

- [ ] Deploy the skill to `~\.agents\skills\` and hash-verify (established
      procedure).
- [ ] Launch trial per Validation.

## Validation

- [ ] Spawn the session per the D8 command against a project repo; confirm:
      the roster renders (16 definitions as of 2026-11-16), the git context
      reports the bound repo, and after selection the session operates as
      the chosen agent (persona and permissions take effect).
- [ ] In a directory without git, confirm the probes report the absence and
      the session continues or asks, rather than failing.
- [ ] Confirm the subagent session does **not** claim
      `.state\session-lock.json` — that lock guards the master virtual agent
      only.
- [ ] Confirm close-out: the session's summary reaches
      `inbox\internal\` via `virtual-session-collector` and is ingested by
      the next admin pass.

## Open questions

1. ~~**Replace or coexist?**~~ Resolved: coexist — `virtual-developer-bootstrap`
   stays unchanged; the boundary is what the session becomes (D6).
2. ~~**Invocation mechanism.**~~ Resolved, **corrected 2026-11-17**: a
   dedicated spawned session per the §5 pattern (own window for project
   repos, tab for this repo); the master virtual agent session stays running
   as itself. The earlier in-session dispatch resolution was a misreading of
   the user's answer and is superseded.
3. ~~**Git statistics.**~~ Resolved: clone the developer bootstrap's §2 probes
   (repo root, branch, worktree state), run in the bound repo; context, not a
   gate.
4. ~~**Framework-requirements scope.**~~ Resolved: the session-lifecycle
   contract — close-out and delivery back via `virtual-session-collector`,
   no session-lock claim, admin workflows belong to `virtual-administrator`,
   board-task association through the invoking session.
5. ~~**Who selects the agent.**~~ Resolved: the user selects, in the subagent
   session (roster presented there). A later iteration may inject the
   selection as a launch-prompt argument; out of scope here.
6. ~~**Persona mechanism.**~~ Resolved in principle: use the mechanism opencode
   intends for its agent definitions — never paste the definition body into a
   prompt. The exact native path for a spawned session (agent selection at
   spawn vs in-session adoption) is verified during implementation and the
   verified procedure is recorded in the skill.
7. ~~**Board tracking.**~~ Resolved (corrected 2026-11-17 after user
   clarification): the answer addressed **work executed in subagent
   sessions**, which attaches to board tasks like any other work. Folded
   into D4: the launching session names the associated EAT task when one
   applies, and outcomes reach the board through the invoking session's
   admin workflow.
8. ~~**EAT-2019 disposition.**~~ Resolved: keep — EAT-2019 stays as this
   CS's tracking task (user direction 2026-11-17).
