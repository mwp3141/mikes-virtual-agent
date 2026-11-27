# cs018 plan — Framework layout cleanup

**CS:** [cs018-migrate-isolated-env.md](cs018-migrate-isolated-env.md)

**Goal:** Move the deployed skills to `~\.agents\skills\`, linking them back with
per-skill junctions. Remove the ashley-standards contract and ignore the root
`.obsidian\`.

**Architecture:** The canonical `Tools\user\skills\` is byte-copied to
`~\.agents\skills\<skill>\`, and `~\.claude\skills\<skill>` is a junction to
that folder. `verify-skills.ps1` gates the copy, the junctions, and the
references.

**Tech stack:** PowerShell 7 scripts and markdown.

## Task 1 — Retire ashley-standards (D4)

- File: `Tools\user\agents\generic-developer.md`. Delete the `## Standards consultation` section, from its heading up to the `## Boundaries` heading.
- Check: `grep -rn ashley-standards Tools .claude README.md` returns nothing.

## Task 2 — deploy-user.ps1 (D1, D2)

- `SkillsHome` defaults to `~\.agents\skills`. Add `LinkHome` = `~\.claude\skills`.
- After each `Copy-Tree`, call `Set-SkillLink <link> <target>`:
  - If the link is a reparse point, delete it as a link only (`[IO.Directory]::Delete(link, $false)`).
  - Else, if it is a real folder, remove it recursively (this clears the legacy copy).
  - Then `New-Item -ItemType Junction -Path link -Target target`.
  - With `-DryRun`, print the action and change nothing.
- Update the header comment.

## Task 3 — verify-skills.ps1 (D3)

- `HomeSkillsRoot` defaults to `~\.agents\skills`. Add `LinkSkillsRoot` = `~\.claude\skills`.
- New check 1b, for each canonical skill:
  - The link exists and has `LinkType -eq 'Junction'`.
  - Its resolved target equals the home folder. If not, report `LINK missing/wrong: <skill>`.
- Add the `LinkSkillsRoot` folders to the known-skill set.

## Task 4 — Deploy and verify

- `pwsh Tools\scripts\deploy-user.ps1 -DryRun`, then a real run, then `pwsh Tools\scripts\verify-skills.ps1`. Expect GREEN.
- Negative test: delete one junction, verify (expect a finding), redeploy, then verify GREEN again (this also proves the second run is idempotent).
- Confirm `grill-me` and `synced` are unchanged.

## Task 5 — Root .obsidian ignore (D5)

- Append `/.obsidian/` with a comment to `.gitignore`, then confirm `git status` no longer shows it.

## Task 6 — Path references

- Update the deployment-home lines in:
  - `Tools\README.md`, `README.md`, `Docs\virtual-agent-guide.md`
  - `portable-sdlc`, `virtual-minion-bootstrap`, `virtual-session-collector` (canonical)
  - `.claude\skills\virtual-administrator` (repo-local)
- Redeploy, then verify GREEN.

## Task 7 — Docs and commit

- Design doc: add D28 and update the deployment lines and the D13 annotation.
- Ideas doc: set I-024 to Implementing, with the Obsidian item dropped. It becomes Done at the stage-6 close after acceptance.
- Commit only the cs018 files: stage explicit paths, never `git add -A`. The pre-existing dirty edits stay out unless they belong to cs018.

## Execution handoff

The executing minion (minion-generic-developer-2026-11-27-5) runs this inline
as batched tasks (`executing-plans` shape). Each task is small and the set is
known.
