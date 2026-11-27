# Agents

The framework's own collection of agent definitions — the home of the
roster the master's spawn menu presents (the CI-generated profile's
`agents\` folder was abandoned as a live dependency and deleted 2026-11-18;
the profile-agnostic endgame's first slice).

## What belongs here

Agent definitions with frontmatter (`name`, `category`, `description`,
`model`, `permission`) plus a persona body. Definitions here are
framework-owned, git-protected, and versioned with the repo. They are
personas a session adopts, not Claude Code subagents: they deploy to
`~\.agents\agents\`, never `~\.claude\agents\`, and `model`/`permission`
are declared intent (`model: inherit` = the session's own model).

- The `name` frontmatter is the roster identity — it is what the registry row
  declares (the spawn menus present from `registry.md`, not the folder) and
  what the minion bootstrap binds by.
- The master persona (`virtual-agent`) lives here as the framework's identity
  definition but is never a minion selection: both spawn menus exclude it and
  a minion launch prompt naming it is refused — the master is selected
  statically by `virtual-agent-bootstrap` §3.
- Personas carry identity and tooling posture; methodology and judgment stay
  in the rules (thinking) and skills (work) layers.

## Status

First definition landed 2026-11-18 (cs003): `generic-developer`
(category `Development`) — the roster is live. generic-analyst (category
`Analysis`) landed 2026-11-21 (cs008), and the registry (`registry.md`)
became the roster's declared surface — the spawn menus present from it and
the gate pairwise-checks it. User decision 2026-11-17
stands: the profile's 16 definitions are abandoned as a live dependency
(the profile's `agents\` folder was deleted 2026-11-18) and retained as an
idea source. The preserved corpus (`ashleycode-resource-archive`) stayed
in the prior environment and is not available here (2026-11-27 migration);
author fresh against the framework's doctrine.

## Deployment

The canonical copies live here and deploy hash-verified to
`~\.agents\agents\` at every change (the D13 home discipline — cs003).
The master menu reads the canonical folder; minion sessions read the
deployment. Deployment copies bytes — never rewrite a deployed file at deploy
time (`Set-Content` and friends write CRLF on Windows and silently re-drift
the home copy; observed 2026-11-21, cs008).

---
Copyright © 2026 Ashley Furniture Industries, Inc. All rights reserved. This software is proprietary and confidential. Unauthorized copying, distribution, or use of this software, via any medium, is strictly prohibited.
