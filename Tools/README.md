# Tools

This folder curates project-level tooling: scripts, skills, and similar assets whose
scope is broader than a single skill.

## Placement rule

- **Scoped to one skill** — keep it inside that skill's own folder.
  Example: the Jira API test script lives in
  `.internal\skills\jira-cli-adapter\scripts\` because only that skill uses it.
- **Scoped beyond one skill** — used by several skills, or by the project as a
  whole — curate it here, in this folder.

## Layout

- `user\` — the framework's canonical user-level resources, one parent
  mirroring the deployed home `~\.agents\`:
  - `user\skills\` — project-level skills shared across more than one skill
    or workflow; the canonical copies deployed to `~\.agents\skills\`.
  - `user\agents\` — the framework's own agent definitions (the roster the
    master's spawn section presents, bound by `virtual-minion-bootstrap`);
    deployed to `~\.agents\agents\`. See that folder's README.
  - `user\rules\` — the framework's own rule collection (transcendent,
    always-apply judgment), loaded by every session through the config
    instructions glob; deployed to `~\.agents\rules\`. See that folder's README.
