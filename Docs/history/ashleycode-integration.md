# AshleyCode integration

> **Record:** analysis and integration knowledge captured 2026-11-16 by the
> virtual agent session. Analysis findings are dated records: they are
> superseded by later analysis, not edited in place.

## Purpose

This doc consolidates what the virtual framework has learned about combining
with AshleyCode and the managed opencode profile: the layering doctrine that
divides ownership between the two, the observed profile resource map, a
dependency and readiness analysis of the profile's agent layer, the framework
reorganization direction those findings feed, and the integration mechanics
learned in operation. It was input to I-002 (patching and dependency
management for the opencode configuration) and to the framework
reorganization — I-002 was superseded 2026-11-18 when cs003 moved the
framework's live dependencies out of the profile, and I-006 (which absorbed
its residue) completed the same day: the profile no longer carries any
framework skill, and the remaining config-edit exposure is
accepted-with-ledger.

Evidence sources: `logs\activity-log.md` (dated entries), the ingested inbox
reports in `inbox\internal\processed\`, `Docs\cs001-agents-framework-2.md`
(archived), the live profile tree (counts below observed 2026-11-16), and
this session's direct analysis of the agent files.

## Part 1 — The layering doctrine

Established by the layering analysis of 2026-11-13 and adopted by cs001
(decisions D8-D9):

- **The runtime (opencode) enforces actions** — permissions, tool gating,
  approval prompts.
- **The managed profile provisions capability and disciplines** — skills,
  rules, agents, prompts, the `ashley-standards` MCP server. CI-generated;
  a rebuild reverts local deltas.
- **The virtual skills own identity, workflow, and experience** — session
  lifecycle, admin workflows, board mechanics, the SDLC methodology, the
  doc standard as applied to owned repos.

The boundary rule that followed (D8): unversioned or CI-reverted resources
are inventoried before the framework edits them — the inventory was
satisfied 2026-11-18 by the preserved profile archive (I-002 superseded);
repository state is git-reversible and converts first. cs001's first pass
deliberately touched nothing under `~\.config\opencode\` or the basic-*
user skills.

## Part 2 — Profile resource map (observed 2026-11-16, pre-inventory)

| Resource tree | Count | Notes |
|---|---|---|
| `skills\` | **0 directories** (roster 45 originally; removed across the 2026-11-13 pruning, cs003's 2026-11-18 migration/deletion of ten, the same-day migration of `mermaid-expert`/`systematic-debugging`/`using-git-worktrees`, the 2026-11-19 `opencode-session-export` migration, and cs004's 2026-11-19 abandonment — 8 translated to framework canonicals, 20 eliminated with basis recorded) | compiled from `ci\policy\skill-tiers.yaml` by `scripts\build_payload_skills.py`; a rebuild now generates zero skills by design (cs004 D11) — the framework's skills load from `~\.agents\skills\`, not here; the archive retains the eliminated corpus; deltas ledgered (`Docs\profile-change-log.md`) |
| `agents\` | 16 agent definitions | analyzed in Part 3 |
| `prompts\` | 6 top-level + 9 `repo-skills\` defaults | includes `context-loader.md` and the repo-skill defaults agents reference; `capture-session-history.md` retired 2026-11-19 (cs004 D10 — the capability lives in the framework's repo-local `second-brain` skill since cs006) |
| `rules\` | 27 rule files | language rules (8), domain patterns, review-checklist, delegation/conventions |
| `AGENTS.md` | profile root | global engineering rules; §5 carries the standards-citation contract the agents embed |

These counts are observations. The inventory they anticipated was satisfied
2026-11-18 by the preserved profile archive (344 files) plus the ledger
(I-002 superseded; residue in I-006).

## Part 3 — Agent-layer analysis (2026-11-16)

Evidence base: all 16 agent files inventoried (frontmatter); three read in
full (`software-engineer`, `code-reviewer`, `business-systems-analyst`); all
16 swept by dependency-pattern grep; every referenced profile asset
existence-checked.

### Explicit dependencies

| Dependency | Agents | Status |
|---|---|---|
| `session-history-obsidian` skill | 8 (the software-engineer family) | left the roster 2026-11-19 (cs004) — framework-side as `engineering-knowledge-capture`, which cs006 deleted 2026-11-20 (the brain is the repo-local `second-brain` skill) |
| `.opencode/prompts/context-loader.md` | 8 (CONTEXT REQUIRED banner) | resolves via profile fallback |
| `.opencode/prompts/repo-skills/*` | devops-engineer (`sync-keyvault-secrets`); context-builder creates them | profile ships 10 default repo-skills |
| `rules/20-language/*.md` | ~9 agents (language-rule tables) | all 8 language rule files exist |
| `ashley-standards` MCP + `AGENTS.md` §5 contract | all 16 (full contract text embedded) | env-dependent (`ASHLEY_STANDARDS_MCP_URL`, `ASHLEY_STANDARDS_TOKEN`); EAT-1607 surface mismatch flagged in-place; no citation envelope as of 2026-09-04 — the agents' text already matches that reality |
| Inter-agent delegation graphs | software-engineer → 6 specialists; code-reviewer → 5; BSA ↔ 4; PM → specialists | closed — every named agent exists |

### The structural finding: the behavior-skill cluster is orphaned

Zero agents reference `brainstorming`, `writing-plans`, `executing-plans`,
`subagent-driven-development`, `finishing-a-development-branch`,
`verification-before-completion`, `test-driven-development`,
`requesting-code-review`, `receiving-code-review`, `code-review-excellence`,
`systematic-debugging`, `database-design`, `error-handling-patterns`,
`performance-profiling` — 30+ of 42 skills have no agent touchpoint. Agents
reimplement methodology inline as prose instead: software-engineer carries
its own 4-phase workflow and TDD/AAA descriptions; code-reviewer carries an
inline review checklist parallel to (and unlinked from) the profile's
`rules\review-checklist.md`; devops-engineer hardcodes platform knowledge.
Topic skills (`mermaid-expert`, `k8s-manifest-generator`, `terraform-skill`,
`github-actions-templates`) have soft, unlinked affinities from the agents
whose outputs use them.

Confidence: high on existence checks and the family template structure
(identical blocks at consistent offsets across the software-engineer family);
medium-high on the zero-references finding (pattern sweep, not exhaustive
reading).

### Readiness assessment

- **In-session Task dispatch, as they stand today: ready.** Coherent roster,
  all references resolve, standards contract embedded and honest about the
  envelope gap, delegation graphs closed, read-only postures correct
  (`permission: edit: deny` on code-reviewer and security-engineer). Minor
  defect: base `software-engineer.md` lacks a frontmatter `description`
  (the other 15 have one).
- **For the two-bootstrap reorganization (Part 4): structurally ready,
  mechanism-incomplete.** Three gaps:
  1. **No affinity surface.** Agents declare `name`/`model` (and
     `permission` on two) only — no skill-affinity field or section exists.
     The affinity mechanism must be added as an explicit convention (an
     affinity block per agent: methodology skill, doc family, tool skills)
     with a validation step at redeploy.
  2. **Methodology duplication is the consolidation work.** The inline
     workflow prose vs. the orphaned behavior-skill cluster is exactly
     pass three's "consolidate the profile's duplicate stage owners." Moving
     each agent's process prose into its domain skill, loaded by affinity,
     makes the agent layer thin and the domain skills authoritative.
  3. **Protection boundary.** `agents\` sits inside the CI-generated
      profile; framework-owned agent definitions there would be unprotected
      deltas. The opencode-folder mandate (I-002) covered this — executed
      2026-11-18 as the `Tools\user\` consolidation, and mooted when cs003
      moved the framework's live dependencies out of the profile (I-002
      superseded; see Part 6 and the ideas doc).

### Roster gap for the analysis stack

There is no pure EA/architectural-analysis agent. `business-systems-analyst`
translates business requirements into testable specifications for
AshleyCloud deployments (FRDs, API-first templates) — it is not an
enterprise-architecture analysis capability. The future analyst subordinate
(Part 4) would be a new agent definition: read-mostly posture, affinity for
the analysis methodology and the analysis doc family.

## Part 4 — The reorganization direction (2026-11-16, user direction)

The control hierarchy of the virtual framework is being reorganized around
two decisions made this session:

1. **Task-type stacks are strictly different disciplines.** Development and
   analysis differ by methodology (SDLC: idea → CS → plan → execute →
   merge → close; analysis: frame question → gather evidence → form
   findings → validate → report) and by doc doctrine (current-state docs +
   change records vs. dated analysis records whose claims decay). They
   couple only at defined handoffs (analysis conclusions seed ideas/CS
   inputs).
2. **Exactly two bootstraps.** A master bootstrap (the virtual agent: work
   management, routing table, singleton lock, admin pass, shutdown) and one
   parameterized subordinate bootstrap (bind repo, verify state, load
   persona and affinity, hand-off report) that knows nothing about task
   types. Task-type specialization moves down into the profile's agent
   layer: each agent carries persona, task type, and skill affinity.

Layer model: user → master bootstrap → subordinate bootstrap → agents
(persona + affinity) → domain skills (methodologies, doc families, board
mechanics). Adding a task type touches one agent definition plus its
methodology/doc category — no bootstrap changes.

Consequences already recorded: the `virtual-agent-sdlc` naming debate
resolved to a domain-named methodology — realized by cs005 (2026-11-19) as
`portable-sdlc` (future `virtual-analysis` unchanged); the affinity
convention and validation step are the first framework-side change; the
methodology consolidation (pass three) was mooted by cs003/cs004.

## Part 5 — Integration mechanics learned in operation

- **Session approvals do not persist** (observed 1.18.23, 2026-11-13):
  always-allow grants live only in the running session's memory; the
  `permission` table in `~\.local\share\opencode\opencode.db` exists but is
  unused (zero rows). The promotion procedure in `virtual-session-tools` §4
  merges grants into the central `opencode.jsonc` (merge, never weaken;
  write-command gates stay `ask`; the credential tree stays excluded).
  Config is read once at startup — syncs apply at next start.
- **Bash permissions evaluate per pipeline/compound segment**, not per
  command (observed in opencode.log, 2026-11-13) — plumbing segments
  (Select-Object, Where-Object, …) prompt independently of the leading
  cmdlet; the sync procedure captures per segment.
- **Skills resolve from three trees**: repo `.agents\skills\` (repo-bound:
  the virtual framework's admin/kanban skills), user `~\.agents\skills\`
  (framework-owned skills deployed from `Tools\user\skills\`, plus the
  user-maintained basic family), and the profile `~\.config\opencode\skills\`
  (empty since 2026-11-19 — cs004 D11; a rebuild generates zero skills). A
  repo-relative doc reference
  (`.opencode/...`) resolves repo-first, then profile.
- **The user-skill deploy model**: canonical copy in the git-tracked repo,
  edit there, redeploy by copy plus content-normalized SHA256 verification
  to `~\.agents\skills\` (cs004 D12 — CRLF→LF normalized before hashing;
  `Tools\scripts\verify-skills.ps1` is the standing instrument: normalized
  canonical↔home hashes plus the reference-integrity gate). Every profile
  delta is ledgered (`Docs\profile-change-log.md`); the profile's `skills\`
  tree reached zero 2026-11-19 (cs004) — the framework canonicals are the
  only skill homes (the `Tools\patched-skills\` restore-master staging
  retired 2026-11-18 — git history and the archive hold its records).
- **The capture stack is dissolved (cs006, 2026-11-20)**:
  `engineering-knowledge-capture` (cs004 D10 rename of
  `session-history-obsidian`) and `opencode-session-export` were deleted
  outright; the knowledge brain is the repo-local `second-brain` skill over
  the in-repo Obsidian vault (`brain\`) — the store contract, the extractor
  stream, and the retrieval convention live there. The profile's
  near-verbatim `capture-session-history` prompt duplicate was retired
  (cs004 batch 5) and the profile `AGENTS.md` §6 line removed with it.
- **The standards server contract** (PR-23/25/26, TR-53-55): call
  `ashley-standards` before starting and before declaring complete; discover
  tools via `tools/list` (EAT-1607: documented and deployed surfaces
  disagree); cite only standards retrieved this session, copying
  `standard_id`/`version`/`source_url` out of responses — none are emitted
  yet; on failure, warn and continue, never fail the session; local
  snapshots are read only after a live-call failure, and an expired
  snapshot is not served at all.
- **The basic-family is dissolved (cs005, 2026-11-19).** 2026-11-16:
  `basic-sdlc` was removed from `~\.agents\skills\` at user direction (copy
  retained by the user). cs005 recreated the pair as framework canonicals —
  `portable-docs` (the document standard) and `portable-sdlc` (the
  methodology of record) — leaving `grill-me` the only user-personal skill;
  `basic-docs` and `virtual-agent-sdlc` were deleted outright at user
  direction (2026-11-19; neither came from the opencode profile corpus, so
  the eliminated-corpus archive posture does not apply — `virtual-agent-sdlc`
  remains via git history). Correction: the "11 dangling
  references" recorded here on 2026-11-16 was stale the same day —
  basic-docs' retarget fix landed 2026-11-16.

## Part 6 — Open questions and next steps

1. **I-002 inventory** — resolved 2026-11-18: the inventory capability was
   satisfied by the preserved profile archive plus the ledger, and I-002
   itself was superseded when cs003 moved the framework's live dependencies
   out of the profile; the management-model choice became moot, and the
   residual config-edit exposure was accepted-with-ledger when I-006
   completed the same day.
2. **Affinity convention**: design the per-agent affinity block and its
   validation at redeploy; adopt it on the three stacks (developer →
   `portable-sdlc` + dev docs; analyst → `virtual-analysis` + analysis docs;
   PM/BSA → routing).
3. **Pass three consolidation**: move agents' inline methodology prose into
   the domain skills they affinity-load.
4. **Analyst agent definition**: new read-mostly agent for EA-style
   analysis (the building-block-review class of work), which no existing
   agent covers.
5. **Rename backlog**: the `virtual-agent-sdlc` rename is resolved
   (2026-11-19, cs005/I-007) — it became `portable-sdlc`, not `virtual-sdlc`.
   Remaining: `software-engineer.md` description frontmatter; the
   synergy-doc naming question was settled 2026-11-18 — the doc is now
   `ashleycode-integration.md`.
