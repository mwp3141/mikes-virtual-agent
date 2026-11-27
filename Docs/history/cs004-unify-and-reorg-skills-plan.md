# cs004 unify-and-reorg-skills — Implementation Plan

> **For the executing session:** REQUIRED SUB-SKILL: Use executing-plans to
> implement this plan task-by-task.

**Goal:** Drive the opencode profile skills folder to zero — 8 skills
translated into the framework (normalized), 20 eliminated with recorded
basis, the 14 already-migrated canonicals normalized, the verification
instrument made line-ending-stable.

**Architecture:** The normalization contract (cs004 D3–D6) is codified
first, applied to the existing corpus second, then used for every
translation; the verification script (content-normalized hashes +
reference-integrity gate) is the repeating test at every task boundary.
All work on branch `unify-and-reorg-skills`; one commit per task; the
validation checklist gates each batch.

**Tech Stack:** PowerShell 7 (host-true scripts), git (branch,
`.gitattributes`), the `jira`-free file operations recorded in
`Docs\profile-change-log.md`, the `ashley-standards` MCP server for CASE-1
adequacy checks.

**CS:** [cs004-unify-and-reorg-skills.md](cs004-unify-and-reorg-skills.md)
(Final) · **Idea:** I-008 · **Statuses:** batch gates per the CS
Sequencing section.

**Standing rules for every task:**
- File edits use the edit/write tools, never shell content cmdlets.
- Every profile deletion is preceded by `Test-Path` of the target and
  followed by a directory-count check.
- "Normalized hash" = SHA256 over bytes with CRLF→LF normalized
  (`Get-Content -Raw` … `-replace "\`r\`n", "`n"`, or the script's
  equivalent) — never raw bytes.
- The verification script (Task 2) is the gate; run it after every
  content-bearing task.

---

## Batch 1 — Contract and instrument

### Task 0: Branch and pending writes

**Files:** repo root (git operations only).

1. Commit the pending writes on `main` (they must not ride into the
   branch): `Docs\ashleycode-integration.md`,
   `Docs\profile-change-log.md`, `Docs\virtual-agent-design.md`,
   `logs\activity-log.md`, `Docs\virtual-agent-ideas.md`,
   `Docs\cs004-unify-and-reorg-skills.md` (new),
   `.agents\skills\virtual-agent-bootstrap\SKILL.md`,
   `Tools\user\skills\writing-skills\SKILL.md`,
   `~\.agents\skills\grill-me\SKILL.md` — note: outside the repo, skip it
   (user-personal, no canonical; its fix is recorded in the log only) —
   and the four untracked folders
   `Tools\user\skills\{mermaid-expert, systematic-debugging,
   using-git-worktrees, opencode-session-export}`.
   Commit message: the repo's `scope: description` style, summarizing the
   session's writes (shutdown reminder, provenance fork, exporter
   migration, I-008 + cs004).
2. `git checkout -b unify-and-reorg-skills`
3. Verify: `git status` → clean; `git branch --show-current` →
   `unify-and-reorg-skills`.

### Task 1: Pin line endings

**Files:** Create `.gitattributes` (repo root).

```
* text=auto eol=lf
*.png binary
*.jpg binary
*.jpeg binary
*.gif binary
*.ico binary
*.exe binary
*.dll binary
```

1. Write the file.
2. `git add .gitattributes && git add --renormalize .`
3. `git status` — expect the renormalization to touch only files whose
   stored line endings differ from the new policy (canonical .md files
   written CRLF on disk stay CRLF in the working tree; the index stores
   LF — harmless under the normalized instrument).
4. Commit: `cs004: pin eol=lf via .gitattributes and renormalize`.

### Task 2: The verification instrument

**Files:** Create `Tools\scripts\verify-skills.ps1`.

Complete script (the D13 discipline's instrument from here on):

```powershell
# verify-skills.ps1 — canonical<->home verification + reference-integrity gate.
# Content-normalized: line endings never cause failures (cs004 D12).
param(
    [string]$CanonicalRoot = (Join-Path $PSScriptRoot "..\user\skills"),
    [string]$HomeSkillsRoot = (Join-Path $env:USERPROFILE ".agents\skills"),
    [string]$RepoSkillsRoot = (Join-Path $PSScriptRoot "..\..\.agents\skills"),
    [switch]$Quiet
)
$ErrorActionPreference = "Stop"
function Get-NormHash([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    $text = [Text.Encoding]::UTF8.GetString($bytes) -replace "`r`n", "`n"
    $sha = [Security.Cryptography.SHA256]::Create()
    ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($text))) -replace "-", "").ToLower()
}
# Known-allowlisted references (documented, not dangling):
$allowlist = @()
$fail = 0
# 1. Canonical <-> home, content-normalized, per file.
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object {
    $skill = $_.Name
    $homeDir = Join-Path $HomeSkillsRoot $skill
    if (-not (Test-Path $homeDir)) { Write-Host "MISSING in home: $skill"; $fail++; return }
    Get-ChildItem $_.FullName -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($_.FullName.IndexOf($skill) + $skill.Length).TrimStart("\")
        $homeFile = Join-Path $homeDir $rel
        if (-not (Test-Path $homeFile)) { Write-Host "MISSING file: $skill\$rel"; $fail++; return }
        if ((Get-NormHash $_.FullName) -ne (Get-NormHash $homeFile)) {
            Write-Host "MISMATCH: $skill\$rel"; $fail++
        }
    }
}
# 2. Reference-integrity gate over every canonical SKILL.md.
$knownSkills = @{}
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object { $knownSkills[$_.Name] = $true }
Get-ChildItem $HomeSkillsRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object { $knownSkills[$_.Name] = $true }
if (Test-Path $RepoSkillsRoot) { Get-ChildItem $RepoSkillsRoot -Directory | ForEach-Object { $knownSkills[$_.Name] = $true } }
Get-ChildItem $CanonicalRoot -Directory | ForEach-Object {
    $skill = $_.Name; $md = Join-Path $_.FullName "SKILL.md"
    if (-not (Test-Path $md)) { return }
    $text = Get-Content $md -Raw
    $refs = [regex]::Matches($text, "skill://([a-z0-9-]+)") | ForEach-Object { $_.Groups[1].Value }
    $refs += [regex]::Matches($text, '`([a-z0-9-]+/[a-zA-Z0-9._/\-]+)`') | ForEach-Object { $_.Groups[1].Value }
    foreach ($r in ($refs | Select-Object -Unique)) {
        if ($allowlist -contains $r) { continue }
        $head = ($r -split "/")[0]
        $isSkill = $knownSkills.ContainsKey($head)
        $isLocal = Test-Path (Join-Path $_.FullName $r)
        if (-not $isSkill -and -not $isLocal) {
            Write-Host "DANGLING in ${skill}: $r"; $fail++
        }
    }
}
if (-not $Quiet) { Write-Host "`nResult: $(if ($fail -eq 0) { 'GREEN' } else { "$fail finding(s)" })" }
exit ($fail -eq 0 ? 0 : 1)
```

1. Write the script.
2. Run: `pwsh Tools\scripts\verify-skills.ps1`
   **Expected (the failing-test analog):** hash section GREEN (all 14
   content-match after normalization), reference section reporting the
   audit's known dangling set — `opencode-expert`, mermaid-expert's
   `resources/implementation-playbook.md`, plus any path-shaped strings the
   heuristic catches. Non-zero exit is EXPECTED here; the findings list is
   the batch-2 work queue.
3. Commit: `cs004: add the verify-skills instrument (normalized hashes + reference gate)`.

### Task 3: writing-skills carries the migration checklist

**Files:** Modify `Tools\user\skills\writing-skills\SKILL.md` (the
provenance fork block, added 2026-11-19).

1. Immediately after the provenance fork bullets, add:

```markdown
   **Then land it normalized — the migration checklist:**
   - Frontmatter per the house schema: name (display), description opening
     "Use when…", `metadata.triggers` (≥3, agent-facing index — the runtime
     reads only name/description/autoinvoke), owner, determined license,
     semver version; no `tier` (no runtime consumer).
   - Reference integrity: every skill name, `skill://` link, and relative
     path resolves on disk — run the verify-skills gate before deploy.
   - Origin-vocabulary scrub: foreign namespaces (`superpowers:`), foreign
     tool names, foreign config files, foreign-OS commands → host-true
     equivalents; the principle stays, the costume goes.
   - Deploy hash-verified (content-normalized), then delete the source
     copy; record the change in the ledger.
```

2. Bump `version: 1.0.0` → `1.1.1` (today's earlier edits already took
   1.1.0 — if the file reads 1.1.0, bump to 1.1.1; if 1.0.0, bump to
   1.1.0).
3. Deploy: `Copy-Item Tools\user\skills\writing-skills\SKILL.md
   $env:USERPROFILE\.agents\skills\writing-skills\SKILL.md -Force`
4. Run the gate; expect the same findings as Task 2 (this edit adds none).
5. Commit: `cs004: writing-skills carries the migration checklist (D6)`.

**Batch-1 gate:** the instrument exists, is green on hashes, and its
reference findings match the audit's list. Proceed only then.

---

## Batch 2 — Normalize the 14

Per-skill procedure (repeat per task; DRY — the deltas are what differ):

1. Edit `Tools\user\skills\<skill>\SKILL.md` per the skill's manifest below.
2. If the skill has auxiliary files named in the manifest, edit those too.
3. Deploy every changed file:
   `Copy-Item Tools\user\skills\<skill>\* $env:USERPROFILE\.agents\skills\<skill>\ -Recurse -Force`
   (verify with the script — hash section must stay green).
4. Commit: `cs004: normalize <skill> (frontmatter, refs, vocabulary)`.

**Common frontmatter target** (replace whatever exists; keep the skill's
own description text, conformed to the "Use when…" opening):

```yaml
---
name: <skill-name>
description: Use when <conformed trigger text>. <aliases if any>
metadata:
  triggers: <3+ keywords, comma-separated>
owner: <existing owner, kept>
license: <existing MIT / LicenseRef-Ashley-Internal; UNVERIFIED resolved per manifest>
version: 1.1.0
---
```

`tier:` is dropped everywhere. `metadata.category`/`model`/`author`:
drop `author` (origin artifact), keep `model` only on mermaid-expert if
consciously reaffirmed (otherwise drop).

### Task 4: brainstorming
Manifest: frontmatter → common target (description keeps its text but
reopens "Use when you are about to do creative or constructive work…";
license MIT kept; add triggers: brainstorming, design, spec, refinement).
Line 233's `multi-agent-brainstorming` reference resolves (exists) — no
change.

### Task 5: multi-agent-brainstorming
Manifest: frontmatter → common target; **license `UNVERIFIED` → MIT**
(its content mirrors brainstorming's MIT terms; record the determination
in the commit message). `brainstorming` references resolve — no change.

### Task 6: writing-plans
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: implementation plan, plan document, task breakdown, cs plan).
**Resolve the path-convention conflict:** lines 21 and 109 use
`Docs\cs###-<branch>-plan.md` (backslash) while line 26 uses `docs/`,
`docs/history/` (forward) — unify to the backslash Windows form the
framework actually uses (`Docs\cs###-<branch>-plan.md`,
`Docs\history\`); fix all mentions in one pass.
**Rewrite the Execution Handoff section to the minion dispatch model**
(found 2026-11-19 during this plan's handoff discussion — pre-cs003
content, origin residue): the section's two options (in-session
subagent dispatch vs a raw parallel session with executing-plans)
predate cs003's D12 minion loop; the section should state that
implementation-size execution is hosted by a spawned minion
(`virtual-minion-bootstrap`, roster selection, placement policy) which
runs `subagent-driven-development` or `executing-plans` inside its own
session per its SDLC routing, while in-session subagent dispatch remains
for bounded, receipt-sized work and the raw parallel-session option is
retired (superseded by the minion; no binding, no persona, no collector
contract).

### Task 7: test-driven-development
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: TDD, red green refactor, failing test, test first). The
`@testing-anti-patterns.md` force-load (line 362) → plain reference "read
`testing-anti-patterns.md`" (no `@` syntax — house rule). npm/jest
examples: add a one-line note "examples are Node/jest; the discipline is
stack-agnostic" — do not rewrite the examples (YAGNI).

### Task 8: subagent-driven-development
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: subagent dispatch, implementation review, two-stage review,
task executor). **Vocabulary:** `TodoWrite` → the framework's todo
mechanism wording ("maintain the task list"); "Task tool (general-purpose)"
→ "spawned subagent (Task tool)". **Stale path:** line 110's
`~/.config/superpowers/hooks/` → delete the parenthetical example or
replace with `~\.agents\` (the real home). The
`requesting-code-review/code-reviewer.md` reference stays — Task 19 makes
it resolve.

### Task 9: executing-plans
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: execute plan, plan checkpoints, batch execution). `TodoWrite`
→ same wording fix as Task 8.

### Task 10: verification-before-completion
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: verification, evidence, before commit, completion claim).
No reference or vocabulary defects (audit-clean).

### Task 11: finishing-a-development-branch
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: merge branch, finish branch, pull request, cleanup). The bash
heredoc `gh pr create` example (lines 99–106) → keep the git/gh content
but note "(POSIX form shown; pwsh equivalent: `gh pr create --title "..."
--body "..."` with here-strings)" or convert to pwsh — convert, host-true.
`merge-base ... 2>/dev/null` (line 47) → `2>$null`. `grep` pipeline
(line 145) → `Select-String`.

### Task 12: writing-skills (second pass)
Manifest: frontmatter already conformant (has triggers ✓) — version bump
only if Task 3 didn't already set it. **Reference repairs:**
`skill://opencode-expert` line → delete the Related-Skills row (target
does not exist); `examples/CLAUDE_MD_TESTING.md` mention in
`testing-skills-with-subagents.md` → delete the sentence (file absent);
`references\cso\README.md`: `delegating-to-subagents` and
`defensive-programming` mentions → delete those example lines;
`examples.md` ≈ `references\templates\discipline.md` duplication — leave
(examples quoting the template is the skill's pedagogy).

### Task 13: jira-updates
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: jira update, issue comment, epic story task, discovery idea).
No reference or vocabulary defects.

### Task 14: mermaid-expert
Manifest: frontmatter → common target; **remove the
`ashleycode-generated: ci/policy/skill-tiers.yaml` marker** (the prior
record claimed it absent — disk says present); drop `metadata.model:
haiku` unless consciously reaffirmed (recommend: drop — no consumer);
**description** → open with "Use when…" (reform: "Use when creating
Mermaid diagrams for flowcharts, sequences, ERDs, and architectures —
visual documentation, system diagrams, or process flows."); add triggers:
mermaid, diagram, flowchart, sequence diagram. **Dangling file ref:**
`resources/implementation-playbook.md` (line 29) → delete the sentence
(file does not exist and never migrated).

### Task 15: systematic-debugging
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: debugging, root cause, bug investigation, four phases).
**Vocabulary:** `superpowers:test-driven-development` →
`test-driven-development`; `superpowers:verification-before-completion` →
`verification-before-completion` (both in SKILL.md); "your human partner's
Signals" heading → "Signals You're Doing It Wrong" (origin-platform
phrasing). macOS example block (lines 93–108, `security`/`codesign`) →
replace with a neutral or Windows-true equivalent example (or delete the
example — the phase it illustrates stands without it; recommend replace
with a pwsh snippet). CREATION-LOG.md: prepend one line
"Historical creation record from the origin project; paths and names in
it are historical." — do not rewrite history inside it.

### Task 16: using-git-worktrees
Manifest: frontmatter → common target (already "Use when…" ✓; add
triggers: git worktree, feature isolation, worktree cleanup). **Vocabulary:**
`~/.config/superpowers/worktrees/` global-location references (lines 49,
74, 94–95) → the host-true equivalent (`~\.worktrees\<project>\` or
repo-local `.worktrees\` — pick repo-local `.worktrees\` as the primary,
drop the global variant); `CLAUDE.md` references (lines 33–39, 154, 169,
204, 207) → the OpenCode reality ("the project's agent config — AGENTS.md
or opencode.jsonc"); bash blocks (`case … esac`, `$(...)`, `grep`,
`2>/dev/null`, `ls -d`) → pwsh equivalents (`switch`, subexpressions,
`Select-String`, `2>$null`, `Test-Path`); `/Users/jesse/...` (line 192) →
neutral example path.

### Task 17: opencode-session-export
Manifest: already conformant (deployed fresh today; frontmatter carries
the mechanism-first description — reform the description to open "Use
when…" per D3: "Use when the user asks to sync/export/import OpenCode
session history — recent sessions, last 7 days, or all — to an Obsidian
vault (the default target) or any folder."; version stays 1.1.0). No
reference defects. Redeploy after the description edit.

**Batch-2 gate:** the script's reference section reports ZERO dangling
findings (or findings traced to allowlisted false positives); hash section
green. The known dangling set from Task 2 is fully resolved. Proceed only
then.

---

## Batch 3 — Translate the 8

**Standard translation procedure** (applies to every task below; the
manifest carries only the deltas):

1. Read the profile source: `~\.config\opencode\skills\<name>\` (full
   folder).
2. Create the canonical folder `Tools\user\skills\<new-name>\` with the
   source's files, then conform: frontmatter → common target (D3);
   reference integrity (D4); vocabulary/platform scrub (D5); commands
   pwsh-true or dual-host.
3. Deploy: `Copy-Item Tools\user\skills\<new-name>\*
   $env:USERPROFILE\.agents\skills\<new-name>\ -Recurse -Force`
   (create the target folder first when the name is new).
4. Run the gate: hash section green for the new skill; no new dangling.
5. Delete the profile copy:
   `Remove-Item ~\.config\opencode\skills\<name> -Recurse -Force`
   then count: `(Get-ChildItem ~\.config\opencode\skills -Directory).Count`
   — expect one less than the prior count (start 28 → end 20 across
   batch 3; the final zero comes in batch 4).
6. Prune the archive copy
   `C:\Users\mpennell\source\projects\ashleycode-resource-archive\.config\opencode\skills\<name>\`
   (migrated posture: canonical is the sole home).
7. Ledger row in `Docs\profile-change-log.md` (skills\ section): dated,
   migrated-from → to, basis, hash receipt.
8. Commit: `cs004: translate <name> → <new-name> (canonical, deployed, profile removed)`.

### Task 18: requesting-code-review → `requesting-code-review`
Manifest: straight copy + normalize (no rename). **The point of the
task:** after deploy, `subagent-driven-development`'s
`requesting-code-review/code-reviewer.md` reference resolves to the home
canonical — verify by listing
`~\.agents\skills\requesting-code-review\code-reviewer.md` (Test-Path
True).

### Task 19: receiving-code-review → `receiving-code-review`
Manifest: straight copy + normalize. Its `receiving-code-review`-style
guidance needs the platform vocabulary scrub (any Claude/superpowers
references → OpenCode reality; check for `@`-mentions).

### Task 20: session-history-obsidian → `engineering-knowledge-capture`
Manifest: **rename** (D10). Conform: name/description per the naming
governance (mechanism in the name, Obsidian as default target, the
"Trigger Phrases" section keeps every Obsidian phrasing as aliases);
the POSIX `export OBSIDIAN_VAULT=...` first-run tip →
`$env:OBSIDIAN_VAULT = "..."` (pwsh); version 1.0.0 → 1.1.0 (rename +
edits); triggers: session capture, obsidian vault, engineering knowledge,
capture session. Cross-check: its destination convention
(`AI Coding Sessions/…`) matches `opencode-session-export`'s output
(they co-produce one vault structure — verify the frontmatter cores
agree; reconcile discrepancies in favor of the capture skill's richer
schema, then note the delta in opencode-session-export if any).

### Task 21: powershell-windows → `powershell-windows`
Manifest: copy + normalize. Likely already pwsh-native — the scrub is
mostly frontmatter. Check for `PSReadLine`/profile-path assumptions and
conform to the actual host.

### Task 22: python-testing-patterns → `python-testing-patterns`
Manifest: copy + normalize. Check pytest examples for POSIX-isms
(`python3` → `python` on this host; venv activation syntax → pwsh).

### Task 23: dotnet-backend-patterns → `dotnet-backend-patterns`
Manifest: copy + normalize. Check `dotnet` CLI examples for shell
assumptions; the xUnit guidance is host-neutral.

### Task 24: k8s-manifest-generator → `k8s-manifest-generator`
Manifest: copy + normalize. Check `kubectl` examples for shell
assumptions (`2>/dev/null`-style); YAML templates are host-neutral.

### Task 25: github-actions-templates → `github-actions-templates`
Manifest: copy + normalize. Workflow YAML is host-neutral; scrub any
`actions/checkout@vN`-adjacent shell steps assuming bash where they
should assume pwsh for Windows runners (only if the skill teaches
authoring Windows steps — otherwise leave).

**Batch-3 gate:** profile count = 20; the gate is green; all eight
canonicals present in home; ledger rows written; the
`requesting-code-review` resolution verified (Task 18).

---

## Batch 4 — Eliminate the 20

### Task 26: CASE-1 adequacy verification

Run the named corpus tools and record the evidence in the commit message
and the ledger rows (the exemplar — api v2.0.0 — is already verified):

1. `ashley-standards_get_database_standards` (covers database-design,
   supabase-postgres-best-practices, sql-optimization-patterns claims)
2. `ashley-standards_get_error_handling_standards`
   (error-handling-patterns)
3. `ashley-standards_get_performance_standards` (performance-profiling)

Expected: each response carries substantive standards covering the
eliminated skill's normative substance. **If any response is thin or
off-topic, STOP the elimination of that skill and raise it with the
user** (the doctrine's "adequately serves the need" clause).

### Task 27: delete the 20 profile skills

The list (exact, 20): architecture-decision-records, docs-architect,
api-design-principles, database-design, error-handling-patterns,
performance-profiling, sql-optimization-patterns,
supabase-postgres-best-practices, react-best-practices, typescript-pro,
nodejs-best-practices, terraform-skill, distributed-tracing,
code-review-excellence, incident-runbook-templates, postmortem-writing,
secrets-management, aprimo-workflow-optimization, remarkable-to-notion,
openapi-spec-generation.

1. Delete each:
   `Remove-Item ~\.config\opencode\skills\<name> -Recurse -Force`
2. Verify: `(Get-ChildItem ~\.config\opencode\skills -Directory).Count`
   → **0**.
3. Archive: the eliminated copies REMAIN in
   `ashleycode-resource-archive\.config\opencode\skills\` (abandoned
   corpus) — verify count unchanged (should hold all 20 + any earlier
   abandoned ones).
4. Ledger rows: one per skill (28 total for the CS by batch 3+4), with
   basis codes from the CS table.
5. Commit: `cs004: eliminate 20 profile skills (basis recorded; archive retains the corpus)`.

---

## Batch 5 — Capture-stack collateral

### Task 28: retire the duplicate prompt + AGENTS.md §6

1. Delete `~\.config\opencode\prompts\repo-skills\capture-session-history.md`.
2. Edit `~\.config\opencode\AGENTS.md` §6: remove the
   `capture-session-history.md` line (the capability lives in the
   framework's `engineering-knowledge-capture`). Ledger rows for BOTH
   profile edits (the ledger covers the whole profile).
3. Commit: `cs004: retire the capture-session-history duplicate; AGENTS.md §6 updated`.

### Task 29: full validation

1. `pwsh Tools\scripts\verify-skills.ps1` → GREEN (hashes + references).
2. Profile skills count = 0; profile prompts no longer carry
   capture-session-history.
3. Home count = 21 + 8 = **29** skill folders (14 normalized + 8
   translated + basic-docs + grill-me + enterprise-architect + 4
   pre-existing framework skills — recount at execution and record).
4. Reference sweep: grep the repo's docs for
   `opencode-session-sync-obsidian` and `session-history-obsidian` —
   only historical/ledger/log mentions remain (those stay as spoken).
5. Commit any doc deltas; the docs (at merge) fold happens at stage 6
   close per the CS checklist.

### Task 30: manual procedure — the re-skill-load (user)

1. Ask the user to quit and restart opencode.
2. In the fresh session: confirm the skill list shows NO profile-sourced
   skills; `engineering-knowledge-capture` triggers on "sync sessions to
   obsidian" phrasing; grill-me appears (the frontmatter fix).
3. Record the receipt in the activity log; report the batch/CS state.

The plan ends here; stage 5 (finishing-a-development-branch: merge
decision) and stage 6 (close: Docs-at-merge folds, I-008 → Done, archive
to `Docs\history\`) follow per the CS.
