# repo-analysis Implementation Plan — cs011

> **For the executing session:** this plan is executed by the spawned
> `generic-developer` minion that authored and grilled cs011 — the user
> directed CS creation, grilling, planning, and implementation in one window
> (launch direction, 2026-11-23). A later re-execution would follow the
> standing routing: the minion loads the plan and routes internally per its
> SDLC table (`executing-plans` batched with checkpoints).

**Goal:** author, deploy, and live-prove the `repo-analysis` skill — the
standardized repo-analysis run (master-side clone-then-spawn, analyst-side
three-area baseline, analysis-report artifact).

**Architecture:** one home-deployed skill file carries both sides of the
flow; the run's outputs ride existing machinery (the collector's artifact
post, the converter's feed, the vault's record classes). The only new
artifact is prose. Validation: structural here (deploy, gate); **the first
live run is user-initiated from the virtual agent session** (amended
2026-11-23, user direction mid-execution — the implementation session does
not initiate the process).

**Tech stack:** Markdown skills (opencode), PowerShell 7 (`pwsh`), git,
GitHub REST API.

**Standing rules for every commit:** stage with **explicit paths only** —
the worktree carries the master's uncommitted admin collateral
(`Docs\attention-list.md`, `Docs\kanban-summary.md`, `logs\activity-log.md`,
the untracked inbox posts); none of it is ours to stage. Bash commands not
on the user config's allowlist will prompt — expected, the user approves.

---

### Task 1: Author the canonical skill

**Files:**
- Create: `Tools\user\skills\repo-analysis\SKILL.md`

**Step 1: Write the file — complete content:**

````markdown
---
name: repo-analysis
description: Use when the user asks for a repository analysis - the virtual framework's standardized repo-analysis run - clone the target to local if needed, spawn a generic-analyst minion on its workspace, and the minion performs the standardized baseline assessment (the condensed GitHub-maintained profile via the API, the deployment environment, the external dependencies) plus the run's investigative questions, producing an analysis-report artifact at close. Triggers include "repo analysis", "analyze repo", "analyze the repository", "repo profile".
metadata:
  category: workflow
  triggers: repo analysis, analyze repo, analyze the repository, repo profile, clone and analyze
---

# Repo Analysis

The framework's standardized repo-analysis run. One skill, two roles: the
**master side** locates or clones the target to local and spawns the analyst
minion; the **analyst side** is the standardized assessment the minion
performs on that workspace. Every run covers a fixed baseline — the
condensed, GitHub-maintained repo profile via the API, the deployment
environment, the external dependencies — and additionally pursues the run's
investigative question(s) when the user gives any. The standard baseline
makes runs comparable and complete; the investigative questions make each
run guided.

The run yields all four record classes (`skill://second-brain`): the
**workspace** note (the clone), the **session record** (the analyst
close-out), the **analysis report** (the artifact), and the **repo** note
(`#ea-entity/repo`, identity-gated on the remote).

## 1. The master-side flow

The master session (the virtual agent) runs this flow when the user asks for
a repo analysis. The target is `[org/]repo`; the run's investigative
question(s), if any, come from the user's request.

1. **Determine the location.**
   - If a local path is already known — the standard path
     `C:\Users\mpennell\source\repos\<repo-name>`, an entry in the
     recent-workspaces memory (`.state\recent-workspaces.json`), or a path
     the user names — and its `origin` matches the target remote, **use it
     as-is**: never pull, never mutate a workspace the user may be working
     in. The analyst records the HEAD examined (method/scope), so staleness
     is honest, not hidden.
   - If the standard path exists but is not the target repo, do not clobber
     it — ask the user.
   - Otherwise **clone**:
     `git clone https://github.com/<org>/<repo>.git C:\Users\mpennell\source\repos\<repo-name>`
     When the org is not stated and cannot be resolved from context, ask the
     user — never guess.
2. **Update the recent-workspaces memory** for the chosen location (path,
   last-used in ISO 8601 UTC, count) — the `skill://virtual-agent-bootstrap`
   §5 memory duty, applied without re-asking the location question: a
   repo-analysis run determines the location by its flow (clone-then-bind),
   so the interactive ask is overridden.
3. **Spawn the analyst minion** per `skill://virtual-agent-bootstrap` §5 —
   its own new window (the placement policy), cwd = the workspace path, the
   launcher pattern. The launch prompt (ASCII only, no semicolons — the wt
   hazard; use "section 2", not the section sign):

   ```text
   Load the virtual-minion-bootstrap skill and assume the generic-analyst persona. This session performs the repo-analysis run on this workspace per the repo-analysis skill section 2 - the standardized baseline - plus these investigative questions - <questions, or "none - baseline run only">.
   ```

4. **Report to the user**: what was cloned or reused, where, and the spawned
   window.

## 2. The analyst-side run (the standardized assessment)

The analyst minion executes this section on the bound workspace. The
`generic-analyst` persona's posture governs throughout — nothing changes;
the run reads the workspace and writes nothing into it (the two authorized
carve-outs are the artifact post and the host repo's temp scratch).

### The standardized baseline

Every run covers all three areas, in this fixed order. Sources are the
workspace's own declarations first; where the repo does not declare a fact,
ask the user (the persona's ask-don't-assume doctrine) and mark what remains
unknown as a limitation — uncertainty marked, never invented.

1. **The GitHub-maintained profile (condensed).** One API call —
   `GET https://api.github.com/repos/<org>/<repo>` — optionally a second,
   `GET .../repos/<org>/<repo>/languages`, for the language breakdown.
   **Auth, tried in order:** the `GITHUB_TOKEN` or `GH_TOKEN` environment
   variable; otherwise `git credential fill` for `github.com` (the
   credential git already uses for private clones). Without a token, mark
   the area as a limitation and continue — the analysis stands on the clone
   alone. Keep the condensed field set: description, language, topics, size,
   default_branch, visibility, license (SPDX), homepage, pushed_at,
   open_issues_count, archived, owner. Rate limits are not load-bearing at
   this cadence (one run is 1-2 calls).
2. **The deployment environment.** How and where the repo runs, read from
   what it declares: Dockerfile/compose, orchestrator and helm manifests,
   CI/CD pipeline definitions (GitHub Actions, Azure Pipelines, and the
   like), IaC (Terraform/Bicep) where present. The registry profile
   contributes context (description, language, topics) — not deployment
   facts.
3. **The external dependencies.** What the repo depends on outside itself:
   package-manager manifests (`.csproj`/NuGet, `requirements.txt`,
   `package.json`, and the like), external services and systems it calls,
   shared or internal libraries.

### The investigative questions

When the run carries investigative questions, pursue them after (or
alongside) the baseline, organized toward the decision served. A baseline
without investigative questions is a valid run.

### The method and scope honesty

Record the HEAD examined, which baseline areas were assessed, and every
limitation — an area that could not be assessed is marked as a limitation,
never skipped silently.

### The artifact

The analysis report per the persona's artifact-at-close duty — the class
contract lives in `skill://second-brain`; transport per
`skill://virtual-session-collector`. This run's composition: the report's
**findings open with a standardized `Baseline` subsection** — fixed heading,
the three areas in the fixed order above — followed by the investigative
findings organized toward the decision served. Body sections that do not
apply (options, recommendation on a baseline-only run) are omitted rather
than padded. A baseline-only run carries the short-form question
`standard baseline assessment`. Draft in the host repo's
`temp\<session-ref>\`, live-review with the user, post at close.

## 3. The re-run doctrine

- On-demand, user-initiated — no scheduling, no hooks.
- A re-run produces a **new** analysis report (the authored-once rule — the
  mechanism never rewrites); the `question:` property groups the series.
- Before a re-run, surface the repo's existing reports (the retrieval
  convention: `tag:#reference/analysis-report` scoped to the workspace) so
  the user decides with the corpus in view; staleness observations (the
  report's `captured:` against the repo's `pushed_at`) are offers, not acts.
- No supersession machinery: the first same-question re-run is the trigger
  to design supersession as its own idea.

## Scope boundaries

| Concern | Owner |
|---|---|
| The repo-analysis run flow | `repo-analysis` (this skill) |
| Spawn mechanics, the launcher pattern, the memory write | `virtual-agent-bootstrap` §5 |
| The analyst posture, the artifact-at-close duty | the `generic-analyst` persona |
| The record classes, the vault, the conversion feed | `second-brain` |
| The artifact-post transport | `virtual-session-collector` |
| The repo-note schema | `enterprise-architect` |
````

**Step 2: Read back and sanity-check** — frontmatter parses (the `---`
delimited block), the three numbered sections exist, and no lowercase
forward-slash path sits inside backticks except known-safe ones (the gate's
reference-integrity rule matches `` `head/...` `` and `skill://name`
patterns; `skill://second-brain`, `skill://virtual-agent-bootstrap`, and
`skill://virtual-session-collector` all resolve to known skills).

**Step 3: Commit (explicit paths):**

```powershell
git add Tools/user/skills/repo-analysis/SKILL.md
git commit -m "cs011: the repo-analysis skill (canonical) - one skill, two roles - master-side clone-then-spawn, analyst-side three-area baseline, the analysis-report artifact"
```

### Task 2: Commit the CS-creation set

The CS, the plan, and the ideas doc's I-015 block. The ideas doc is shared
with the master's uncommitted collateral (two open-bucket lines) — stage
**only the I-015 hunk** via a filtered patch:

**Step 1: Extract the I-015 hunk** (the second hunk of
`git diff Docs/virtual-agent-ideas.md`, the block adding I-015 and the
In-progress marker) into a patch file at
`$env:TEMP\opencode\cs011-ideas-hunk.patch`, keeping the diff header and
hunk header, dropping the bucket-lines hunk.

**Step 2: Apply to the index only:**

```powershell
git apply --cached $env:TEMP\opencode\cs011-ideas-hunk.patch
```

**Step 3: Verify the staged diff shows only the I-015 block:**

```powershell
git diff --cached --stat
git diff --cached Docs/virtual-agent-ideas.md
```

Expected: only `Docs/virtual-agent-ideas.md` shows a change here, and it is
exactly the I-015 record + the In-progress marker (the bucket lines remain
unstaged).

**Step 4: Stage the CS and plan, commit:**

```powershell
git add Docs/cs011-repo-analysis.md Docs/cs011-repo-analysis-plan.md
git commit -m "cs011: CS Final + plan + ideas-doc In-progress marker - I-015 grilled to Final in-window (7 open questions resolved, validation scope confirmed); partial-staged the I-015 hunk past the master's uncommitted bucket lines"
```

### Task 3: Deploy home and run the gate

**Step 1: Byte-copy canonical to home:**

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.agents\skills\repo-analysis" | Out-Null
Copy-Item "Tools\user\skills\repo-analysis\SKILL.md" "$env:USERPROFILE\.agents\skills\repo-analysis\SKILL.md" -Force
```

**Step 2: Hash-verify both sides:**

```powershell
(Get-FileHash "Tools\user\skills\repo-analysis\SKILL.md").Hash
(Get-FileHash "$env:USERPROFILE\.agents\skills\repo-analysis\SKILL.md").Hash
```

Expected: identical hashes.

**Step 3: Run the gate:**

```powershell
pwsh -File Tools\scripts\verify-skills.ps1
```

Expected: `Result: GREEN` — the new skill's canonical↔home pair hashes
match and its references resolve.

**Step 4: Record receipts in the CS** (check off the Implementation boxes;
the deploy writes no repo files, so no commit here).

### Task 4: Stage-4 sync — commit the receipt-carrying CS

```powershell
git add Docs/cs011-repo-analysis.md
git commit -m "cs011: CS synced in place (stage-4 rule) - skill authored, home deploy hash-verified, gate GREEN"
```

### Task 5: The live end-to-end run — REASSIGNED (amended 2026-11-23)

**Not this minion's act.** The user direction landed during run preparation:
"only clone occurs from the virtual agent — don't initiate the process from
this minion." The first live run is initiated by the user from the
**virtual agent session**, per the skill's master-side flow: clone-then-bind
(or reuse-as-is) of `afi-internal/gtm-customs-api` — org resolved by the
authed probe, 2026-11-23 (private, C# with TSQL/XSLT/PowerShell and a
Dockerfile, default branch `master`, pushed 2026-11-17) — the
recent-workspaces memory update, the analyst spawn in its own window, the
standardized assessment, the artifact live-review and post. The four record
classes verify through the master's ingestion + extraction pass.

Preconditions recorded in the CS: the permission delta (the Manual
procedures — the three `external_directory` entries) applied before the
spawn. The run's receipts belong to the virtual agent session's records;
this plan carries no run steps.

### Task 6: The close-out report

Post this session's summary to `inbox\internal\` per
`skill://virtual-session-collector` (the `kind: session-summary` contract):
request, work performed, decisions, receipts, the open residual. The report
arrives for ingestion — the master's next startup pass consumes it. No
commit: inbox posts ride uncommitted for the master's pass.
