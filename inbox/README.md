# Inbox

Landing zone for agent-generated input awaiting ingestion by `virtual-administrator`,
which runs in this repository.

Each subfolder is one category of agent-generated input:

- `internal\` — agent session summaries posted by the `virtual-session-collector` skill (deployed at
  user level, maintained in `Tools\user-skills\virtual-session-collector`). Files arrive with
  `status: new`; after ingestion they are marked `status: ingested` and moved to
  `internal\processed\`.

File naming, frontmatter, and the ingestion lifecycle are defined in
`Tools\user-skills\virtual-session-collector\SKILL.md`.
