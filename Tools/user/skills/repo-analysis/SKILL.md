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
     `C:\Users\mwp31\source\repos\<repo-name>`, an entry in the
     recent-workspaces memory (`.state\recent-workspaces.json`), or a path
     the user names — and its `origin` matches the target remote, **use it
     as-is**: never pull, never mutate a workspace the user may be working
     in. The analyst records the HEAD examined (method/scope), so staleness
     is honest, not hidden.
   - If the standard path exists but is not the target repo, do not clobber
     it — ask the user.
   - Otherwise **clone**:
     `git clone https://github.com/<org>/<repo>.git C:\Users\mwp31\source\repos\<repo-name>`
     When the org is not stated and cannot be resolved from context, ask the
     user — never guess.
2. **Update the recent-workspaces memory** for the chosen location (path,
   last-used in ISO 8601 UTC, count) — the `skill://virtual-agent-bootstrap`
   §5 memory duty, applied without re-asking the location question: a
   repo-analysis run determines the location by its flow (clone-then-bind),
   so the interactive ask is overridden.
3. **Spawn the analyst minion** per `skill://virtual-agent-bootstrap` §5 —
   its own new window (the placement policy), cwd = the workspace path, the
   launcher pattern, with the session id and launch record (cs022 D7, D8).
   The run is a missioned minion (cs022 D3): the master first writes a brief,
   `C:\Users\mwp31\source\repos\mikes-virtual-agent\.state\analysis-<slug>-<date>.md`,
   holding the mission (the repo-analysis run on this workspace per this
   skill's section 2 - the standardized baseline - plus the investigative
   questions, or "none - baseline run only") and a `## Deliverables` list:

   ```markdown
   ## Deliverables

   - [ ] analysis report posted (analysis-*.md)
   - [ ] close-out posted
   ```

   The launch prompt (ASCII only, no semicolons — the wt hazard):

   ```text
   Load the virtual-minion-bootstrap skill and assume the generic-analyst persona. Your task is in the brief C:\Users\mwp31\source\repos\mikes-virtual-agent\.state\<brief>.md. Read it first and follow it. Your session label is <label>. Your session id is <uuid>.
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
than padded. When the run surfaces actions that belong to the target repo
(pin a dependency, fix a doc line), the findings close with an optional
**`Follow-ups`** subsection — fixed heading, one action per line, each
naming its target (`file:line` or component) — cs017 D4. Follow-ups are
captured in the report only: nothing routes them at ingestion; the report
and its vault note are the record. A baseline-only run carries the short-form question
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
- **The curation policy (cs016):** the trigger fired — same-question
  re-runs recurred and the hand-prune (2026-11-23) is doctrine. When a
  run's set lands for a question already answered, the collision surfaces
  to the user before converting: keep both, supersede (prune the prior
  set), or skip — `skill://second-brain`'s "Curation" section carries the
  clause and the four-element doctrine. There is still no supersession
  machinery; the policy governs.

## Scope boundaries

| Concern | Owner |
|---|---|
| The repo-analysis run flow | `repo-analysis` (this skill) |
| Spawn mechanics, the launcher pattern, the memory write | `virtual-agent-bootstrap` §5 |
| The analyst posture, the artifact-at-close duty | the `generic-analyst` persona |
| The record classes, the vault, the conversion feed | `second-brain` |
| The artifact-post transport | `virtual-session-collector` |
| The repo-note schema | `enterprise-architect` |
