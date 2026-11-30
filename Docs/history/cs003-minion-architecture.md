# cs003 — the minion architecture

> **Status:** Closed 2026-11-18 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `minion-architecture` (all open questions
> resolved 2026-11-18; implementation began ahead of the Friday target, user
> direction).
>
> **Plan:** [Docs\cs003-minion-architecture-plan.md](cs003-minion-architecture-plan.md)

## Addresses

- [I-006](virtual-agent-ideas.md) — the profile-agnostic endgame; **this CS is
  its first implementation slice** (the top-layer focus: constitution and
  roster). The bundled I-002+I-006 endgame CS (opencode folder, full
  abandonment) remains a later, separate effort.
- Supersedes two mechanics of [cs002](history/cs002-subagent-bootstrap.md)
  (archived): its D7 (selection in the minion session) and D8's menu-in-minion
  flow are replaced by master-side selection with launch-argument injection.
  cs002's binding, close-out, and board-association decisions carry forward
  unchanged.
- Board tracking: EAT-2019 covered cs002; this CS gets its own task at
  creation (standing expectation: framework work is represented on the board).

## Overview

The minion architecture: one universal subagent bootstrap, a framework-owned
agent roster, and master-side selection. The user asks the master to "spawn a
minion on `<location>`"; the master presents a two-layer menu (category →
agent, single-agent categories collapsing to one selection) and asks for the
location if none was given; the master spawns the minion
session with the selection injected in the launch prompt; the session assumes
the named persona. The first framework-owned agent, `generic-developer`,
delivers the same basic experience the virtual developer provides today.

**In scope:** `virtual-minion-bootstrap` (new, universal); `generic-developer`
(new agent definition); retirement of `virtual-subagent-bootstrap` and
`virtual-developer-bootstrap` (delete + reference sweep, every section
re-homed); master-bootstrap dispatch section and launcher updates; roster
deployment; **migration of the SDLC execution stack (D14: nine profile
skills to framework ownership)**; **the profile abandonment act for this
change** — deleting the profile's `agents\` and `rules\` folders wholesale
(after a complete preserved copy), rewriting the profile `AGENTS.md`'s
rules/agent references, and wiring the constitution through the config's
`instructions` array.

**Out of scope:** the opencode folder and remaining-delta protection (the
bundled I-002+I-006 endgame CS); other agent definitions (future roster
growth); autonomy gate tiers (I-003); the second brain (I-005).

**Dependencies:** none blocking — everything is repo-owned and user-level
deployed; no I-002 work is needed for this slice.

## Design changes

| # | Decision | Choice | Rationale | Status |
|---|---|---|---|---|
| D1 | Bootstrap estate | Keep `virtual-agent-bootstrap` (master, unchanged in role); retire `virtual-subagent-bootstrap` and `virtual-developer-bootstrap` — deleted, references swept, every section re-homed | One universal bootstrap instead of two domain bootstraps; domain behavior moves to the agent layer, where it belongs | Decided |
| D2 | `virtual-minion-bootstrap` scope | Universal only: session binding (spawned per the §5 pattern, no lock, close-out via `virtual-session-collector`, admin boundary, board-task association) + assuming the persona of the agent **named in the launch prompt** + in-session roster menu **only as a fallback** when launched without a selection | The minion is persona-agnostic plumbing; selection logic belongs to the master | Decided |
| D3 | Master-side selection flow | User request → two-layer menu (category → agent; **a category with one agent collapses to a single selection**) → location (user-provided) → spawn with the selection injected in the launch prompt (`Load the virtual-minion-bootstrap skill and assume the <agent> persona.`) | Selection at the layer with context; no dead spawns; the docking point for I-003's autonomy gates. Pulls cs002's deferred OQ 5 forward and answers it | Decided |
| D4 | `generic-developer` agent | New definition in `Tools\user\agents\generic-developer.md`: developer persona; **the git launch verification** (repo root, branch, worktree state — the developer bootstrap's §2 probes); work routing and sequencing; the six-stage SDLC methodology table; specialist delegation boundaries; the standards-consultation contract | Developer-specific behavior lives in the agent definition, not the bootstrap | Decided |
| D5 | Roster deployment | Canonical `Tools\user\agents\`; deployed user-level to `~\.agents\agents\` (mirroring the skills pattern). The master menu reads canonical; minion sessions read the deployment (they may run in any repo) | Cross-repo minion sessions must reach definitions | Decided |
| D6 | Persona mechanism | In-session adoption (validated in the cs002 trial): the minion reads the selected definition from the deployment and becomes it. `permission:` and `model:` frontmatter are honored as **declared intent, not runtime enforcement** — stated in the definition template | Framework agents live outside opencode's registry, so native dispatch cannot see them; adoption keeps zero profile writes | Decided |
| D7 | Menu grouping | Agent definitions carry a `category:` frontmatter field; the master menu groups by category. `generic-developer` seeds category `Development` | The two-layer menu requirement; prevents the long-list roll-off | Decided |
| D8 | Location input | Two inputs per spawn: agent and location. When the user provides a location, it is used; when not, the master asks for it | The second user requirement | Decided |
| D9 | Frequent-locations memory | **Moved to I-005** (2026-11-18, user direction): a recent-folder-locations memory belongs to the second brain's capture-and-retrieve layer, not the selection flow — recorded as I-005's first concrete feed | The location input stays (D8); the memory was a feature riding on it | Moved to I-005 |
| D10 | Profile abandonment act | Delete the profile's `agents\` and `rules\` folders **wholesale** — all 16 definitions and all 27 rules, conditional corpus included — after replacements are deployed and verified; a **complete preserved copy** is created first and is the idea-source quarry for authoring future agents/rules | User direction 2026-11-17: one offline event instead of two; the corpus's live-dependency status ends with this change. Accepted loss: the language-standards corpus (~2,300 lines) has no substitute until language skills are authored (I-006's flagged risk, accepted here) | Decided — preserved-copy location open (OQ 4) |
| D11 | Rules loading after deletion | The constitution (`Tools\user\rules\` deployed to `~\.agents\rules\`) is wired through the config's **`instructions` array** — verified to exist (`opencode.jsonc`: `"instructions": ["AGENTS.md"]`); each constitution file listed explicitly | The config channel replaces the profile's rules mechanism; explicit listing makes every constitution addition a deliberate config act — scarcity enforced by wiring | Decided — glob support verified at implementation (OQ 5) |
| D12 | Profile `AGENTS.md` cleanup | After deletion: §2 core-rules table, §3 language-rules table (8 rows), §4 pattern/domain rules, and §7's specialist-agent list all dangle — rewrite those sections to the new reality (constitution via instructions; delegation via the framework's bootstraps) | Sweep doctrine — a deletion leaves no dangling references; the profile AGENTS.md is itself a ledgered delta | Decided |
| D13 | The user-level home | `~\.agents\` is the live runtime home of the framework's resources: `agents\`, `skills\`, and `rules\` are all **maintained there** — hash-verified deployment from canonical (`Tools\user\agents\`, `Tools\user\skills\`, `Tools\user\rules\`) at every change, and verified as a complete, current set at this CS's close. After the abandonment act the framework runs entirely from this home plus the config `instructions` wiring | One home, one maintenance pattern — the per-change redeploy discipline the skills already follow, extended to the rules and the roster; the profile's equivalents are gone after D10, so this home is the only one | Decided |
| D14 | Skill migration | The SDLC execution stack migrates to framework ownership: `brainstorming`, `multi-agent-brainstorming`, `writing-plans`, `test-driven-development`, `subagent-driven-development`, `executing-plans`, `verification-before-completion`, `finishing-a-development-branch`, `writing-skills` — copied to `Tools\user\skills\` as canonical, adjusted (writing-plans gains the `cs###-<branch>-plan.md` naming and the managed-with-the-CS lifecycle; `superpowers:` references normalized), deployed to `~\.agents\skills\` (D13), and **deleted from the profile** — one clean cut; the D13 home is the only home | The framework's runtime cannot depend on CI-generated skills it would otherwise patch — a rebuild reverts fixes (the plan-naming lesson, 2026-11-18); the profile-changes ledger records each deletion; `jira-updates` stays with I-006's Tools consolidation | Decided |

**Rationale notes.**

- **D1.** The retirement is the point: today two bootstraps split universal
  and domain content across different files. The minion architecture puts
  universal content in one bootstrap and domain content in the agent layer —
  the shape every future agent reuses without new bootstraps.
- **D3.** The in-session menu fallback preserves standalone use (a direct
  `wt` launch with no selection): the minion presents the deployed roster and
  asks. Normal flow is master-selected.
- **D4.** `generic-developer`'s body is composed from the two retired
  bootstraps' developer content; nothing is lost silently — the mapping is
  one-to-one and listed in the Implementation section.
- **D6.** If a future role needs hard enforcement (a read-only reviewer),
  the options (profile-registry deployment) are a formal-track decision then.

## Implementation

- [x] Create `Tools\user\skills\virtual-minion-bootstrap\SKILL.md`:
  - [x] Binding section (from the subagent bootstrap §1, unchanged in substance)
  - [x] Persona assumption from the launch prompt (D6, with the adoption caveat)
  - [x] Fallback roster menu reading `~\.agents\agents\` (D3 fallback)
  - [x] Close-out and delivery-back contract (cs002 D4, carried forward)
  - [x] Scope-boundaries table
- [x] Create `Tools\user\agents\generic-developer.md` (D4):
  - [x] Frontmatter: name, category `Development`, description, model, permission
  - [x] Persona + the git launch verification + routing/sequencing + SDLC table + delegation boundaries
  - [x] Standards-consultation contract (the profile-agent shape, honoring the no-citation reality)
- [x] Retire the two bootstraps:
  - [x] Delete `Tools\user\skills\virtual-subagent-bootstrap\` and
        `Tools\user\skills\virtual-developer-bootstrap\` (canonical) and their
        `~\.agents\skills\` deployments
  - [x] Reference sweep: `virtual-agent-bootstrap` §5 launcher patterns (rewrite
        for the minion form with injected selection) and scope table (replace
        the developer/subagent rows with the minion row), the SDLC skill's
        references, the attention-list/board-summary wording if any
- [x] Master dispatch section in `virtual-agent-bootstrap`:
  - [x] The two-layer menu over `Tools\user\agents\` (D3, D7)
  - [x] Launcher pattern: `wt -w new nt -d <location> pwsh -NoExit -Command
        "ashleycode auth exec -- opencode --prompt 'Load the virtual-minion-bootstrap skill and assume the <agent> persona.'"`
- [x] Deploy hash-verified (D13): the minion skill and every canonical user
      skill current at `~\.agents\skills\` (the post-retirement set); the
      roster → `~\.agents\agents\`; the constitution → `~\.agents\rules\`
      (the D11 `instructions` wiring reads from there)
- [x] Create the preserved copy (D10): complete archive of the profile's
      `agents\` (16) and `rules\` (27) trees — **done 2026-11-18, ahead of
      execution**: `C:\Users\mpennell\source\projects\ashleycode-resource-archive`
      holds the entire profile (344 files, `node_modules` excluded), verified
      against the live tree; OQ 4 resolved
- [x] Delete the profile's `agents\` and `rules\` folders **only after** the
      replacements are deployed and verified (D10 ordering)
- [x] Rewrite the profile `AGENTS.md` (D12): §2, §3, §4 rules sections and
      §7's agent list — zero dangling references (grep-verified)
- [x] Wire the constitution: profile `opencode.jsonc` `instructions` array
      gains the `~\.agents\rules\` constitution files (D11)
- [x] Profile-changes ledger rows: the deletions (rules ×27, agents ×16),
      the `AGENTS.md` rewrite, and the `opencode.jsonc` instructions edit
- [x] EAT task for this CS at creation (standing expectation)

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md` — the virtual developer loop section
      becomes the minion loop; decisions table updated (D12 revised)
- [ ] `README.md` — documentation list updated
- [ ] `Docs\virtual-agent-ideas.md` — I-006 stays In Progress (this is a
      slice); note cs003 against it
- [ ] `Tools\user\agents\README.md` — status: first definition landed

## Migration scripts

None required.

## Manual procedures

- [ ] Deployments (minion skill, roster) with SHA256 verification.
- [ ] Retire the two deployed bootstraps after the canonical deletion.
- [ ] End-to-end trial per Validation.

## Validation

- [ ] Master flow: "spawn a minion" → menu shows one collapsed category →
      `generic-developer` selected → location provided →
      session spawns with the injected selection.
- [ ] The minion session assumes the persona, runs the git verification, and
      reports exactly as the virtual developer did (repo root, branch,
      worktree state), then takes the user's first task.
- [ ] Fallback: launch a minion directly with no selection → in-session menu
      appears from `~\.agents\agents\`.
- [ ] Close-out: goodbye → collector summary → ingested by the next pass.
- [ ] No `.state\session-lock.json` claim anywhere in the flow.
- [ ] **Post-deletion session check:** a fresh session shows the constitution
      loaded via `instructions`, zero references to the deleted profile
      folders, and the framework's delegation/bootstraps governing launches.
- [ ] **The user-level home is complete and hash-current (D13):**
      `~\.agents\agents\`, `~\.agents\skills\`, and `~\.agents\rules\` all
      match canonical — the framework runs from this home alone.

## Open questions

1. **Frequent-locations storage.** **Resolved 2026-11-18 — moot:** the
   frequent-locations memory moved to I-005 (the second brain, user
   direction); no storage decision belongs to this CS. The original
   recommendation (`.state\frequent-locations.json`, machine-local) travels
   with the idea to I-005.
2. **`generic-developer` model line.** **Resolved 2026-11-18:** `model:
   ashley/standard` (user confirmation), matching the current developer
   experience — advisory under adoption.
3. **Master dispatch section size.** **Resolved 2026-11-18:** the compact
   section in `virtual-agent-bootstrap` (user confirmation) — the master
   already owns launches; a skill would re-fragment routing.
4. **Preserved-copy location.** **Resolved 2026-11-18 — the user created the
   copy:** `C:\Users\mpennell\source\projects\ashleycode-resource-archive`
   (the owner's own external location, superseding the `Tools\profile-archive\`
   recommendation). The archive mirrors the **entire profile** — all eleven
   directories plus the ten root files (fingerprint, `AGENTS.md`,
   `opencode.jsonc`), 344 files, `node_modules` excluded — a superset of this
   CS's agents (16) + rules (27) requirement, verified against the live
   profile by file count and corpus counts the day it was created. The
   preserve-before-delete ordering (D10) is satisfiable immediately: the
   copy already exists.
5. **`instructions` glob support.** **Resolved 2026-11-18:** verify at
   implementation (user confirmation); if globs are not supported, explicit
   file entries are the fallback and are acceptable — every constitution
   addition becomes a deliberate config act.
