# virtual-agent — the virtual agent framework

## Description

The virtual agent is a dedicated AshleyCode (opencode) session that serves as
the user's primary interaction point for work management: it keeps the EA
Kanban (Jira project EAT, board 5280) current, ingests session summaries from
an inbox, maintains an activity log, and spawns minion sessions from a
framework-owned agent roster for development work in project repositories. The
framework is authored as skills: the session lifecycle in
`virtual-agent-bootstrap`, admin workflows in `virtual-administrator`, board
mechanics in `jira-kanban-manager`, minion binding in
`virtual-minion-bootstrap` (personas from the framework roster in
`Tools\user\agents\`), and the unified six-stage SDLC methodology in
`portable-sdlc`. All skills are framework-owned: the managed profile's
skills folder is empty by design (cs004, 2026-11-19) and skills load from
this repository or the user-level home. Process documents follow the
portable-docs standard
(README, design, ideas, and change specs).

## Prerequisites

- opencode reached through the `ashleycode auth exec` wrapper
- `jira` CLI configured for the EAT project (`JIRA_API_TOKEN` in the
  environment)
- Windows Terminal (`wt`) for the window/tab placement pattern
- The user-level framework home at `~/.agents/` (the constitution rules,
  the agent roster, and the deployed skills) plus the managed profile at
  `~/.config/opencode/` (the permission block that lets other projects
  write to this repo's inbox and read its logs)

## Installation / Deployment

The session runs only in this repository. Launch it with the standard
pattern:

```powershell
function Virtual-Agent-Bootstrap {
    cd "C:\Users\mpennell\source\repos\mpennell-virtual-agent"
    ashleycode auth exec -- opencode --prompt "Load the virtual-agent-bootstrap skill."
}
```

Skills with user-level deployments (`portable-docs`, `portable-sdlc`,
`virtual-minion-bootstrap`, `virtual-session-collector`,
`virtual-session-tools`, and the migrated SDLC execution stack) have
canonical copies in `Tools\user\skills\`.
Edit the canonical copy, then redeploy it (copy plus content-normalized
SHA256 verify) to
`~\.agents\skills\`, and run the standing verification instrument:

```powershell
pwsh Tools\scripts\verify-skills.ps1
```

(content-normalized canonical↔home hashes plus the reference-integrity
gate — cs004 D12/D4; expected result `GREEN`.) Framework-owned skills
migrated out of the managed profile the same way; the profile's `skills\`
folder is now empty by design (cs004 D11) and the eliminated corpus is
retained in the `ashleycode-resource-archive`.

## Usage

- **Start:** the first prompt loads `virtual-agent-bootstrap`, which claims
  the session lock, states the role, and runs the startup admin pass —
  ingest any new inbox items and bring the EA Kanban current.
- **Work:** the user's request is the task; admin maintenance runs alongside
  under `virtual-administrator`.
- **Development work:** the session spawns a minion bound to the project
  repository under development — always in its own terminal window
  (one agent per window) — assuming the selected agent's persona
  (`generic-developer` seeds the roster) with the selection injected in the
  launch prompt; work routes per the six-stage SDLC methodology, and the
  minion delivers outcomes back through `virtual-session-collector`.
- **Shutdown:** pending writes are confirmed, the session submits its own
  session report to `inbox\internal\` (ingested by the next session), the
  lock is cleared, and what remains is reported.

## Configuration

- `.state\session-lock.json` — single-instance lock (24-hour staleness
  default)
- `opencode.jsonc` (repo root) — project opencode configuration
- Board facts (project EAT, board 5280, assignee defaults) live in the
  `jira-kanban-manager` skill

## Documentation

- [virtual-agent-guide.md](Docs/virtual-agent-guide.md) — the user's guide:
  the detailed, help-style companion to this README, organized around
  experience — the virtual agent, minions, the SDLC and docs, shortcuts and
  keywords, the second brain, and where everything lives
- [ashleycode-integration.md](Docs/ashleycode-integration.md) —
  integration knowledge and analysis: the layering doctrine, the profile
  resource map, the agent-layer analysis, and the reorganization direction
- [virtual-agent-design.md](Docs/virtual-agent-design.md) — how the
  framework works: the skills, the six-stage methodology they execute, the
  deployment model, and the decision record
- [virtual-agent-ideas.md](Docs/virtual-agent-ideas.md) — the owner's
  backlog of improvements to this agent (I-001 done in cs001, I-004 done in
  cs002, I-002 superseded and I-006 done 2026-11-18, I-008 done in cs004
  2026-11-19, I-003 deleted 2026-11-19; I-005 done in cs006 2026-11-20 —
  the second brain; I-007 done in cs005 2026-11-19; I-009 implemented ad
  hoc 2026-11-20 — the bucket mechanism, whose Buckets section lives in the
  ideas doc; I-010's current items done in cs007 2026-11-20 — the
  second-brain repairs, the standing idea stays open; I-013 done in cs008
  2026-11-21 — the first sweep's five items: the second-brain link fix, the
  transition path, the static agent registry, generic-analyst, the CRLF
  cleanup)
- cs001-agents-framework-2 —
  the change spec that unified the SDLC (merged 2026-11-16; text in git
  history)
- cs002-subagent-bootstrap.md —
  the change spec that added the virtual-subagent-bootstrap session variant
  (merged 2026-11-17; text in git history)
- cs003-minion-architecture.md —
  the change spec that established the minion architecture (merged 2026-11-18;
  text in git history)
- cs004-unify-and-reorg-skills.md —
  the change spec that completed the profile skills abandonment — 8
  translations, 20 eliminations, the normalization of the migrated
  corpus, and the zero end state (merged 2026-11-19; text in git history)
- cs005-portable-docs-and-sdlc.md —
  the change spec that recreated the document standard and the SDLC
  methodology as the portable pair, integrated the change-file story, and
  retired the old skills (merged 2026-11-19; text in git history)
- cs006-second-brain —
  the change spec that built the second brain — the in-repo Obsidian vault,
  the `second-brain` extractor skill, and the flat dual-duty tag taxonomy
  (merged 2026-11-20; text in git history)
- cs007-second-brain-fixes —
  the change spec that repaired the second brain — the workspace/repo
  entity-model split (identity view), the cross-reference convention, the
  vault defect fixes, and the vault-wide repair
  (merged 2026-11-20; text in git history)
- cs008-first-sweep —
  the change spec that executed the first bucket sweep — the second-brain
  link fix (quoted link emission, plus the blank-line-growth defect the
  harness surfaced), the Jira transition path in jira-kanban-manager, the
  static agent registry with gate pairwise-check, the generic-analyst
  persona, and the CRLF drift cleanup with the byte-copy deploy rule
  (merged 2026-11-21; text in git history)
- cs011-repo-analysis —
  the change spec that added the repo-analysis skill — one home-deployed
  contract carrying the master-side clone-then-spawn flow and the
  analyst-side three-area standardized baseline, composed into the cs010
  analysis-report artifact (merged 2026-11-23; text in git history)
- cs012-dot-name-fix —
  the change spec that fixed the dot-name edge — the converter normalizes
  dot-prefixed workspace/project names at the parse boundary, the
  `-MigrateDotNames` mode reconciled the live `.platform` family in the
  vault, and the store contract plus a collector pointer carry the doctrine
  (merged 2026-11-23; text in git history)
- [kanban-summary.md](Docs/kanban-summary.md) — standing EA Kanban summary
  (derived state, regenerated from the board)
- [activity-log.md](logs/activity-log.md) — append-only activity log,
  rotated monthly to `logs\archive\`
- `inbox\README.md` — the inbox contract; session summaries under
  `inbox\internal\`, ingested items archived to `inbox\internal\processed\`
- Change specs live in `Docs\` as `cs###-<branch>.md` and are deleted at
  close — git history retains the text, and the close records a
  traceability line in the activity log (cs006 D11)

Product documents — this README, the design doc, the ideas doc, and change
specs — describe the framework. `kanban-summary.md` is derived operational
state: regenerated from the board and never hand-edited. The activity log,
inbox, and session lock are transport, audit, and runtime records; they share
the repository without being part of the product doc set.

---

Copyright © 2026 Ashley Furniture Industries, Inc. All rights reserved. This
software is proprietary and confidential. Unauthorized copying, distribution,
or use of this software, via any medium, is strictly prohibited.
