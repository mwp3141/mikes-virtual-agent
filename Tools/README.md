# Tools

This folder curates project-level tooling: scripts, skills, and similar assets whose
scope is broader than a single skill.

## Placement rule

- **Scoped to one skill** — keep it inside that skill's own folder.
  Example: a script used only by one skill lives in
  `.claude\skills\<skill>\scripts\` because only that skill uses it.
- **Scoped beyond one skill** — used by several skills, or by the project as a
  whole — curate it here, in this folder.

## Layout

- `user\` — the framework's canonical user-level resources. Each kind deploys
  to Claude Code's native home where one fits, and to `~\.agents\` where
  Claude Code has no matching slot:
  - `user\skills\` — project-level skills shared across more than one skill
    or workflow; the canonical copies deployed to `~\.agents\skills\`, each junctioned into `~\.claude\skills\` so Claude Code loads it (cs018).
  - `user\agents\` — the framework's own agent definitions (the roster the
    master's spawn section presents, bound by `virtual-minion-bootstrap`);
    deployed to `~\.agents\agents\` (personas, not Claude Code subagents).
    See that folder's README.
  - `user\rules\` — the framework's own rule collection (transcendent,
    always-apply judgment); deployed to `~\.agents\rules\` and loaded by every
    session through `@` imports in `~\.claude\CLAUDE.md`. See that folder's
    README.
- `scripts\` — framework scripts. `deploy-user.ps1` byte-copies the canonical
  `user\` tree to its homes; `verify-skills.ps1` is the hash and reference
  gate over the deployment.
