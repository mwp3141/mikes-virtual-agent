# Agent registry

The framework's static roster declaration - one row per agent. This file
replaces filesystem discovery: the spawn menus present from this table, the
master reads the canonical copy, minion sessions read the home deployment
(`~\.agents\agents\registry.md`, the D13 discipline), and the gate
(`Tools\scripts\verify-skills.ps1`) pairwise-checks every row against the
agent file beside it (existence, frontmatter `name` and `category`) and flags
any agent file with no row (cs008 D5-D7).

A new agent is a row here plus its definition file - nothing else. Keep table
cells free of `|` characters; the gate parses rows by splitting on pipes.

| Agent | Category | Profile | Exclusions | Description |
|---|---|---|---|---|
| virtual-agent | Master | master | never a minion selection; never offered on a spawn menu; a minion launch prompt naming it is refused | The virtual framework's master persona - the singleton session that holds command and control for the user's standing context, with execution delegated to minions and every downstream concern owned by its own skill. |
| generic-developer | Development | work | none | Development coordination for a bound repository - git launch verification, work routing and sequencing across the six-stage SDLC, specialist delegation boundaries, the standards-consultation contract. |
| generic-analyst | Analysis | research | none | The out-of-band discussion and analysis agent - nothing changed (two authorized exceptions: the analysis-report artifact post at close and its own temp scratch), minimal input context, context builds from the discussion; findings are the deliverable, and a bounded decision-relevant analysis earns the analysis-report artifact at close. |

The Profile column forward-declares the design thread's session-profile
selections (work, research, master); the names are reserved by this
declaration and stay dormant until session-profiles exist as a mechanism.

---
Copyright © 2026 Ashley Furniture Industries, Inc. All rights reserved. This software is proprietary and confidential. Unauthorized copying, distribution, or use of this software, via any medium, is strictly prohibited.
