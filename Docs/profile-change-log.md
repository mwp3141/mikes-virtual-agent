# User-level configuration changes ledger

An append-only record of changes to the user-level Claude Code configuration and the
framework's deployed homes - state that lives outside this repository and outside git
(`virtual-administrator` §4; user policy, 2026-11-16). The AshleyCode-era ledger is
archived at [history/profile-change-log-ashleycode.md](history/profile-change-log-ashleycode.md).

Rules:

- Append at the moment a change is made - deletions, edits, and additions alike. Newest
  entries first, one dated row each: what, where, why.
- The activity log (`logs\activity-log.md`) stays the session narrative; this ledger is
  the surviving delta list. Changes reported in ingested inbox items get a row here at
  ingestion.
- The `Last verified` line under each section states when the section was last checked
  against the live tree.

## ~\.claude\ (settings.json, CLAUDE.md, skills\)

Last verified: 2026-11-28 (`verify-skills.ps1` GREEN, via `setup-workstation.ps1`)

| Date | What | Where | Why |
|---|---|---|---|
| 2026-11-29 | Redeployed `portable-docs` (CS structure: Overview's in-scope list labeled **MVP**, new **Followers** section, `Deferred to Followers` question marking) and `portable-sdlc` (stage 2 grill deferral rule, stage 6 step 3 mints Followers as open ideas) via `deploy-user.ps1` | `~\.agents\skills\portable-docs\`, `~\.agents\skills\portable-sdlc\` (junctioned into `~\.claude\skills\`) | Ad hoc bucket item **Grill deferrals to Followers** - the user needs MVP/Followers for home-lab-operations cs001 (user direction) |
| 2026-11-28 | `CLAUDE.md` given a canonical copy, `Tools\user\claude\CLAUDE.md` (byte copy of the live file, unchanged); full framework redeploy by `setup-workstation.ps1`, byte-identical; `verify-skills.ps1` GREEN | `~\.claude\CLAUDE.md`, `~\.claude\skills\`, `~\.agents\` | Workstation setup reproducible from the repo (user direction) |
| 2026-11-27 | Replaced the 26 deployed framework skill folders with per-skill directory junctions to `~\.agents\skills\<skill>\` (legacy copies removed by the deploy); `grill-me`, `synced` untouched; `verify-skills.ps1` GREEN | `~\.claude\skills\` | cs018 D1-D2: deployed skills move to `~\.agents\`; the junctions keep Claude Code discovery |
| 2026-11-27 | Redeployed `repo-analysis` (§2 "The artifact": optional `Follow-ups` subsection), SHA256-verified; `verify-skills.ps1` GREEN | `~\.claude\skills\repo-analysis\` | cs017 D4 - target-repo follow-ups captured in the analysis report |
| 2026-11-27 | Redeployed `virtual-session-tools` (§3 launch-command example now `claude.exe`); full deploy re-run, other skills byte-identical | `~\.claude\skills\virtual-session-tools\` | Launch lines call `claude.exe` directly - pwsh 7 minion windows carry no profile (user direction: fix the minion command) |
| 2026-11-27 | **Pending - the user applies it:** add `permissions.additionalDirectories` for this repo's `inbox\` and `logs\`, and `~\.agents\` (the agent's write was denied as a permission self-grant) | `~\.claude\settings.json` | Collector posts and activity-log reads from other projects; minions read the deployed roster (`virtual-session-collector` §4) |
| 2026-11-27 | Created, importing the three framework rules | `~\.claude\CLAUDE.md` | Replaces opencode's `instructions` glob: always-apply rules in every session |
| 2026-11-27 | Deployed the 26 canonical framework skills (first deployment) | `~\.claude\skills\` | Environment migration: Claude Code's user skill home replaces `~\.agents\skills\`; existing `basic-docs`, `basic-sdlc`, `grill-me`, `synced` untouched |

## Shell (PowerShell profile, Windows Terminal)

Last verified: 2026-11-28 (fresh `pwsh` loads `popout`, `run-virtual-agent`, `lf-cli-explorer`, `myagent`, `lf`)

| Date | What | Where | Why |
|---|---|---|---|
| 2026-11-28 | Deleted the retired 5.1 profile backups (`Microsoft.PowerShell_profile.ps1.bak`, `Microsoft.VSCode_profile.ps1.bak`) via `setup-workstation.ps1`, which now removes 5.1 profiles instead of renaming them; deleted the Windows Terminal `settings.json.bak-20261128` | `~\OneDrive\Documents\WindowsPowerShell\`, Windows Terminal `LocalState\` | Exactly one Windows profile (user direction); the repo is the backup |
| 2026-11-28 | Profile moved from the all-hosts `profile.ps1` to `$PROFILE` (`Microsoft.PowerShell_profile.ps1`) by `setup-workstation.ps1`; `profile.ps1` removed | `~\OneDrive\Documents\PowerShell\` | `notepad.exe $profile` found no file (user report) - `$PROFILE` is the file the user opens |
| 2026-11-28 | Redeployed the profile from its new canonical `Tools\user\shell\profile.ps1` by `setup-workstation.ps1` (header comment names the canonical; prior copy backed up as `profile.ps1.bak-20261128`) | `~\OneDrive\Documents\PowerShell\profile.ps1` | Every workstation set up identically from the repo (user direction) |
| 2026-11-28 | Windows Terminal `defaultProfile` changed from Windows PowerShell `{61c54bbd-...}` to PowerShell 7 `{574e775e-...}`; backup `settings.json.bak-20261128` beside it | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` | Single shell version (user direction): new tabs open in pwsh |
| 2026-11-28 | Retired the Windows PowerShell 5.1 profiles: `Microsoft.PowerShell_profile.ps1` and `Microsoft.VSCode_profile.ps1` renamed to `.bak` (VS Code's was a subset of the main one) | `~\OneDrive\Documents\WindowsPowerShell\` | Two profiles is an antipattern (user); pwsh 7 is the only version |
| 2026-11-28 | Created the single profile of record, PowerShell 7 all-hosts: the 5.1 profile's content (`popout` now launches `pwsh`, `run-virtual-agent`/`myagent`, `lf`, Chocolatey import) | `~\OneDrive\Documents\PowerShell\profile.ps1` | Standardize on pwsh 7 - the framework scripts require it, and minion windows run pwsh |

## ~\.agents\ (agents\, rules\, skills\)

Last verified: 2026-11-27 (`verify-skills.ps1` GREEN)

| Date | What | Where | Why |
|---|---|---|---|
| 2026-11-27 | Deployed the 26 canonical framework skills to the new skill home; redeployed `generic-developer` (Standards consultation removed) and `portable-sdlc`, `virtual-minion-bootstrap`, `virtual-session-collector` (deployment-path lines) | `~\.agents\skills\`, `~\.agents\agents\` | cs018 D1, D4 |
| 2026-11-27 | Deployed the agent roster (3 personas, registry, README) and the rules (3 rules, README) - first deployment | `~\.agents\agents\`, `~\.agents\rules\` | Environment migration: framework-only assets with no Claude Code native slot |
| 2026-11-30 | Redeployed `virtual-session-tools`: §3 launch command now clears inherited `CLAUDE*` variables before `claude.exe` (Start-Process fallback with a plain `;`) | `~\.agents\skills\virtual-session-tools\` | Ad hoc on the user's direction: master-launched minions wrote no transcript (tested 2026-11-30, minions -30-8/-9/-10) |
| 2026-12-04 | Redeployed `virtual-minion-bootstrap` (§5 session cases and endings), `virtual-session-collector` (`session-id:` field, Deliverables, standing posting authorization), `repo-analysis` (brief launch with Deliverables); `verify-skills` GREEN | `~\.agents\skills\` | cs022 close (merge `bc43751`), internal-20261204T012303Z-mikes-virtual-agent-cs022-closed.md |
