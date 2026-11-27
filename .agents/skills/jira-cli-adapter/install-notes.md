\# Jira CLI - Install Notes



\_Updated: 2026-10-29\_



\## Overview



`jira.exe` - the \[ankitpokhrel/jira-cli](https://github.com/ankitpokhrel/jira-cli) interactive CLI for Jira Cloud, installed manually (no package manager).



```

Version:    1.7.0 (GitCommit 79067e24, 2025-08-30)

Build:      go1.24.1 / gc / windows/amd64

Instance:   Ashley Jira Cloud, version 1001.0.0-SNAPSHOT, locale en\_US

Account:    mpennell@ashleyfurniture.com (verified via `jira me`)

```



\## Folder layout



```

C:\\Users\\mpennell\\.jira-cli\\

|-- jira.exe          # the CLI binary (\~20 MB)

|-- README.md         # upstream docs from the GitHub repo

|-- set-token.ps1     # sets JIRA\_API\_TOKEN for the current session

|-- install-notes.md  # this file

\\-- skills\\

&#x20;   \\-- jira-cli\\SKILL.md   # agent skill copy (also referenced from the

&#x20;                            # mpennell-virtual-agent repo under .internal\\skills\\jira-cli)

```



Note: the dot-folder style is a Unix convention; the Windows convention for

per-user CLI tools is %LOCALAPPDATA%\\Programs\\<tool>. The current location

works fine - the only thing that matters is that the folder is on PATH.



\## Configuration



The CLI config file was created by `jira init` on 2026-10-29 and lives at the

CLI's default location, \*\*not\*\* in `.jira-cli`:



```

C:\\Users\\mpennell\\.config\\.jira\\.config.yml

```



It contains the configured project, issue types, and custom field definitions

(\~65 KB). Override per-invocation with `--config` / `-c` or the

`JIRA\_CONFIG\_FILE` env var.



\## Authentication



\- The API token is applied by dot-sourcing the helper script in the same

&#x20; shell that runs `jira`:



&#x20; ```powershell

&#x20; . "$env:USERPROFILE\\.jira-cli\\set-token.ps1"

&#x20; ```



&#x20; This sets `JIRA\_API\_TOKEN` for that session only.



\- The token is \*\*not\*\* currently set in any persistent scope (profile,

&#x20; user env, machine env). Every new shell needs the dot-source line above,

&#x20; or the env var set another way.



\## Verified working (2026-10-29)



| Check | Result |

|---|---|

| `jira me` | Authenticated as `mpennell@ashleyfurniture.com` |

| `jira serverinfo` | Jira Cloud 1001.0.0-SNAPSHOT, build 100295 |



\## Known gaps / TODO



1\. \*\*PATH not persistent.\*\* `.jira-cli` is not in the user or machine PATH,

&#x20;  so bare `jira` does not resolve in a new terminal. To add it (user scope):



&#x20;  ```powershell

&#x20;  \[Environment]::SetEnvironmentVariable(

&#x20;    "Path",

&#x20;    \[Environment]::GetEnvironmentVariable("Path","User") + ";$env:USERPROFILE\\.jira-cli",

&#x20;    "User")

&#x20;  ```



&#x20;  New terminals pick this up immediately; already-running apps need a restart.



2\. \*\*Token not persistent.\*\* Decide where `JIRA\_API\_TOKEN` should live

&#x20;  long-term (PowerShell `$PROFILE`, Windows user environment variable, or a

&#x20;  secret manager). If it goes in `$PROFILE`, the profile file must be

&#x20;  protected - it would contain the token in plain text.

3\. \*\*Config sync.\*\* `.config.yml` is a snapshot from `jira init`; over time it

&#x20;  can drift from Jira (issue types, custom fields). Refreshing requires

&#x20;  `jira init` again - do not run it casually, and never without explicit

&#x20;  confirmation, since it rewrites the local config.



\## Safety notes for agent use



\- Never expose `JIRA\_API\_TOKEN` or config credentials; `--debug` may print

&#x20; auth headers.

\- Confirm destructive actions and externally visible changes before running.

\- Prefer machine-readable output for scripting: `--raw` (JSON), `--csv`, or

&#x20; `--plain --columns ... --no-headers`.

