---
name: jira-cli-adapter
description: Use when working with Jira API connectivity or the local jira CLI installation - configuration file, authentication, connectivity checks, machine-readable output, and safe execution. Workflow rules such as managing and documenting time are defined in other skills.
---

# Jira CLI Adapter

Use this skill when operating Jira through the `jira` command, and especially when the focus is API connectivity or the local installation. Start with `jira --help`, then inspect the relevant command and subcommand help (for
example, `jira issue list --help`) before using them. The installed CLI's help is the source of truth for its available commands, flags, and syntax; it also
contains command-specific examples. This skill adds agent-oriented safety guidance and useful workflow patterns that may not be obvious from the flags.

This skill covers the adapter layer only: reaching the Jira API and maintaining the local CLI installation. Rules about how to manage and document time are defined in other skills.

How the CLI is installed and wired up on this machine — binary location, PATH entry, `JIRA_API_TOKEN`, and the `jira init` config — is documented in [install-notes.md](install-notes.md). Consult it before diagnosing a connectivity or environment problem, and when a fresh install or upgrade is needed.

**Framework role:** serving skill to the board skills in the `portable-sdlc` methodology — the Jira CLI mechanics.

## Prefer machine-readable output

List commands are interactive by default. When reading data programmatically, prefer an output format intended for parsing:

```sh
# JSON
jira issue list --raw

# Plain text, optionally selecting fields and omitting headers
jira issue list --plain --columns key,summary --no-headers

# CSV
jira issue list --csv
```

Use `--raw` when supported and JSON is needed. Otherwise, use `--plain` with `--columns` and `--no-headers` to minimize parsing ambiguity.

Not every command supports these flags: `jira project list` rejects `--plain` and
`--no-headers` (observed 2026-11-18). Use its default table output and filter with
`Select-String` when a project listing is needed. When a flag is rejected, read the error
and fall back to the command's default output rather than hunting for substitutes.

Verify comments with `jira issue view` - `jira issue comment` has no list or view
subcommand (only `add`); the view output shows the comment count and content.

## Configuration and fields

The default configuration file is:

```text
$XDG_CONFIG_HOME/.jira/.config.yml
```

When `XDG_CONFIG_HOME` is unset, it is:

```text
~/.config/.jira/.config.yml
```

The configuration file can be used as a data source. It contains the configured project, issue types, and custom field definitions. In particular, inspect
`issue.types` and `issue.fields.custom` before constructing `create`, `edit`, or `--custom` commands.

Use `--config/-c` or `JIRA_CONFIG_FILE` to select another configuration file.

This metadata is created during `jira init` and, over time, can become out of sync with Jira. Refreshing the configuration with `jira init` changes local
configuration. NEVER do it without obtaining explicit confirmation first.

For custom fields, use `--custom key=value`. The key is derived from the configured field name in lowercase with words separated by hyphens (for example,
`Story Points` becomes `story-points`). The expected value format depends on the field type; array values are comma-separated. Only use fields present in the
configuration, and inspect their schema rather than guessing the format.

Do not guess a field name, ID, allowed value, or issue type when it is missing or inconsistent. Instead, use another authorized source of truth, such as the Jira
UI or API. Some error messages contain relevant data; for instance, when `jira issue move` fails due to an invalid transition state, it lists available
states in the error output. If everything fails, ask the user.

## Useful JQL patterns

Use `jira issue list --jql` (`-q`) when the built-in filters are insufficient. For example, raw JQL can search across multiple projects, use a saved filter, or
approximate a backlog query:

```sh
# Issues in either project
jira issue list -q "project IN (PRJ1, PRJ2)"

# Issues matching a saved Jira filter
jira issue list -q "filter='my saved filter'"

# Backlog-style issues (adapt statuses and issue types to the project workflow)
jira issue list -s~Done -q "sprint is empty and issuetype not in (Epic, Sub-task)" --order-by rank --reverse
```

When the JQL itself contains a project condition, it takes precedence over `--project` (`-p`); do not expect `-p` to further restrict that query.

## Cross-project operations

The configured project (EAT) does not bound the CLI. `-p<KEY>` works on `create`, `list`,
and `link` for any project the credentials can reach - no config change needed (observed:
creating an Idea in GTM from the EAT-configured CLI, 2026-11-18).

- **Issue types per project.** There is no issue-type listing command. Validate a type
  against a project with a JQL probe (`jira issue list -p<KEY> -q "issuetype = Idea"`) or
  read `jira issue create --help`, which lists the configured project's types. Discovery
  (next-gen) projects carry types like `Idea` that classic projects do not.
- **Read back after creating in an unfamiliar project.** Project defaults fire silently:
  the issue may be auto-assigned (observed: the GTM Discovery project assigned its project
  lead), given a default priority, auto-watch granted to the creator, and landed in the
  project's own initial status (observed: `Parking lot` for Ideas). The receipt reports
  what actually got set, not what was requested.
- **Cross-project links.** `jira issue link <EAT-key> <EXT-key> "Relates"` links across
  projects; quote the link type name as-is.

## Attachments and large documents

- The CLI has no file-attachment subcommand. Delivering a large document to an issue is a
  browser action (drag onto the issue, or ••• → Attach files) - the user's action, unless
  they direct otherwise.
- Jira Cloud comments cap around 32,767 characters. A 38K-character document does not fit
  one comment and should not be split across several; attach it or link it instead
  (observed 2026-11-18 with a 38,094-character change request).
- A remote web link (`jira issue link remote`) can point at a repository blob URL, but
  only after the file is committed and pushed, and only if the target audience can read
  that repository - prefer a real attachment when access is uncertain.

## Safe execution

- NEVER expose `JIRA_API_TOKEN` or config credentials; `--debug` may print auth headers.
- ALWAYS confirm destructive actions and externally visible changes the user did not explicitly request.
- Read an issue before updating it when its current state matters. Verify consequential or uncertain updates.
- Use `jira <command> [<subcommand>] --help` for flags, requirements, and examples. Supply explicit arguments and use `--no-input` when supported.
- Cache useful discoveries for the session.
