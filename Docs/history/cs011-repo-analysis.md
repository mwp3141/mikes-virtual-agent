# cs011 — repo-analysis

> **Status:** Closed 2026-11-23 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `repo-analysis` — implementation complete
> (2026-11-23); the first live run is user-initiated from the virtual agent
> session (amended 2026-11-23, user direction).

## Addresses

- [I-015](virtual-agent-ideas.md) — the `repo-analysis` skill.
- Plan: [cs011-repo-analysis-plan.md](cs011-repo-analysis-plan.md) — spawned at
  Final, referenced both ways.

## Overview

The framework gains a repeatable **repo-analysis** run: given a target
repository, the virtual agent clones it to local if needed, spawns a
`generic-analyst` minion on that workspace, and the minion performs a
**standardized assessment** — the condensed, GitHub-maintained repo profile
via the API, the deployment environment, the external dependencies — while
additionally pursuing the run's **investigative question(s)**, and produces an
**analysis-report** artifact (the cs010 class) covering both. The run yields
all four record classes: the workspace note (the clone), the session record,
the analysis report, and the repo note (`#ea-entity/repo`, identity-gated on
the remote).

**In scope:**

- The `repo-analysis` skill — its home, its master-side orchestration
  (clone, spawn), and its minion-side standardized assessment.
- The standardized baseline definition (what every run covers) and its home.
- The composition of baseline and investigative findings in one artifact.
- The clone policy (where clones land, reuse, workspace registration).
- The data sources and record-homes for deployment environment and external
  dependencies.
- The GitHub profile grab (API surface, auth, the "condensed" field set).
- Documentation: the design doc's decision record; the guide where the run is
  user-invoked.

**Out of scope:**

- Any automatic cadence or scheduling — the run is on-demand, user-initiated.
- Changes to the repo-note schema as a class (the enterprise-architect
  skill's definition) — unless the grill decides otherwise on data homes.
- Any board task — idea-stage work (I-015 posture; seeded to Jira when
  actioned).

**Dependencies:**

- The cs010 artifact path (artifact post kind, converter feed, authored-once
  rule) — exists. ✅
- The `generic-analyst` persona with its artifact-at-close duty — on the
  roster, deployed. ✅
- The spawn mechanics with the location question and the no-location option
  (cs010) — exist. ✅
- GitHub API access for the profile grab — a **soft dependency**: the run
  prefers an environment token (`GITHUB_TOKEN`/`GH_TOKEN`, then
  `git credential fill`), and proceeds without the grab when none is
  available (the area becomes a limitation). ✅ (resolved 2026-11-23)

## Design changes

### The flow (Decided — user direction, 2026-11-23)

The idea record fixes the flow; this CS implements it:

1. **Clone the repo to local if needed** — the virtual agent can clone the
   target to the local workspace.
2. **Spawn a `generic-analyst` minion** on that workspace, carrying the run's
   investigative question(s) if any.
3. **Grab the condensed, GitHub-maintained repo profile** via the API.
4. **Capture the deployment environment.**
5. **Identify external dependencies.**
6. **Produce an analysis-report** — the cs010 artifact class, covering the
   standardized baseline and the investigative findings, posted at close per
   its contract.

### The assessment shape (Decided — user direction, 2026-11-23)

Repo analysis consists of a **standardized definition of the information and
characteristics to assess** — a fixed baseline every run covers — **and**
will also likely be initiated with a **specific question or set of
investigative questions** that the run additionally pursues. The standard
baseline makes runs comparable and complete; the investigative questions make
each run guided.

### The brain outcome (Decided — user direction, 2026-11-23)

The run yields all four record classes: the **workspace** note (the clone),
the **session record** (the analyst session's close-out), the **analysis
report** (the artifact — the next live use of cs010's artifact path), and the
**repo** note (`#ea-entity/repo`, identity-gated on the remote).

### The skill's home and the orchestration split (Decided — 2026-11-23)

One skill at `Tools\user\skills\repo-analysis\SKILL.md` — canonical + home
deploy — carrying both sides of the flow in one contract:

- **Why home-deployed:** the analyst minion spawns with cwd = the clone's
  path, where the host repo's repo-local skills (`.agents\skills\`) are not
  loadable; a home-deployed skill loads in every session. (The repo-local
  alternative was rejected: it saves nothing and costs loadability in the
  clone's window; the persona's absolute-path pointer pattern exists but adds
  a hop the placement makes unnecessary.)
- **Master-side section:** clone-if-needed; the spawn per
  `virtual-agent-bootstrap` §5 mechanics (referenced, not restated); the
  launch prompt carries the binding and the run's investigative question(s),
  and points the minion at the skill's analyst-side section.
- **Analyst-side section:** the standardized assessment, culminating in the
  analysis-report per the persona's existing artifact-at-close duty.
- **The `generic-analyst` persona stays unchanged** — its artifact-at-close
  duty already covers the output; the duty-map flat principle holds (the
  skill defines the workflow; the persona keeps only the duty it already
  declares).

### The standardized baseline (Decided — 2026-11-23)

The skill enumerates a fixed baseline as an explicit checklist of three
areas, every run covering all three:

1. **The GitHub-maintained profile** (condensed) — the registry facts the
   API maintains (the exact field set is open question 6's decision).
2. **The deployment environment** — how and where the repo runs:
   containerization, orchestrator manifests, CI/CD pipelines and their deploy
   targets, environment configuration (IaC where present).
3. **External dependencies** — what the repo depends on outside itself:
   package-manager manifests (`.csproj`/NuGet, `requirements.txt`,
   `package.json`, …), external services and systems it calls, shared or
   internal libraries.

- **The baseline lives in the skill itself** — no separate template or data
  file; the analyst following the skill is the only consumer, so a second
  file adds a hop with no second reader. A mechanism consuming the baseline
  (converter, validator) would be the emergence that earns the data-file
  split — the escalation doctrine, no process ahead of use.
- **Ownership:** the user, through the skill's normal edit flow (canonical
  edit → home deploy). Agents propose refinements when runs show gaps; they
  never rewrite unasked.

### Baseline × investigation composition (Decided — 2026-11-23)

- **One artifact, both parts:** the report's `findings` opens with a
  standardized `Baseline` subsection — fixed heading, the three areas in
  fixed order — followed by the investigative findings organized toward the
  decision served. Comparability comes from the fixed heading and order
  inside `findings`.
- **The cs010 class contract is not amended:** the body shape stays question
  → method/scope → findings → options → recommendation → limitations; the
  baseline is a content convention within `findings`, not a new structural
  element. The repo note stays untouched — it is mechanism-generated (the
  converter cannot author), and pushing authored content through the
  converter into a generated note would cross the authored/generated
  boundary and invent machinery.
- **Baseline-only runs are valid:** `question:` carries the fixed short form
  `standard baseline assessment`; body sections that don't apply (options,
  recommendation) are omitted rather than padded — the uncertainty doctrine,
  never invented.
- **Honest coverage:** the method/scope section records which baseline areas
  were assessed; an area that could not be assessed is marked as a
  limitation, never skipped silently.

### Clone policy (Decided — 2026-11-23)

- **Location: `C:\Users\mpennell\source\repos\<repo-name>`** — the user's
  existing one-location convention; the spawn offer, the workspaces, and the
  recent-workspaces memory already speak it. No dedicated analysis subfolder
  — a second location convention costs more than the clutter it prevents.
- **Reuse:** a target already local (the standard path, the memory, or a
  path the user names) is used **as-is** — never pulled, never mutated; the
  report's method/scope records the HEAD examined, so staleness is honest,
  not hidden. If the standard path exists but is not the target repo, the
  master does not clobber — it asks.
- **Registration rides existing machinery:** the clone path is the spawn's
  chosen location — the master updates the recent-workspaces memory per the
  §5 flow; the workspace note materializes (first-captured, `kind: repo`) at
  the next extraction run; the clone's origin anchors the repo note through
  the existing identity gate. The brain outcome's workspace and repo classes
  fall out of the normal flow — no new registration mechanism.
- **Flow-specific override:** the §5 location question is normally
  interactive; a repo-analysis run determines the location by its flow
  (clone-then-bind), so the master selects it and updates the memory without
  re-asking.
- **No new permissions:** the master clones via bash from its own workspace;
  the clone is the minion's workspace root (no boundary crossed to read it);
  cross-boundary posting into the host repo's inbox rides the collector's
  existing machinery.

### Data sourcing and homes (Decided — 2026-11-23)

- **Sources — the clone first, the user next.** External dependencies are
  read from what the repo *declares*: package-manager manifests
  (`.csproj`/NuGet, `requirements.txt`, `package.json`, …). The deployment
  environment is read from container/orchestrator manifests (Dockerfile,
  compose, helm/k8s), CI/CD pipeline definitions (GitHub Actions, Azure
  Pipelines, …), and IaC (Terraform/Bicep, …) where present. Where the repo
  does not declare a fact — the real deploy target, environment values, the
  actual cluster — the analyst **asks the user** (the persona's
  ask-don't-assume doctrine) and marks what remains unknown as a limitation,
  never invented. The GitHub profile (baseline area 1) contributes registry
  context — description, language, topics — not deployment facts.
- **Homes — the analysis report's Baseline section carries both findings.**
  The report is authored; the repo note is mechanism-generated (the converter
  reads only what it can observe — remotes, board keys); the extraction run
  stays the vault's sole mechanism-writer. Routing authored findings into the
  generated note would require the converter to parse authored content — new
  machinery crossing the authored/generated boundary.
- **The repo-note schema is not touched by this CS.** Its Characteristics
  slots (name, remote, board keys, curated key docs) are the
  `enterprise-architect` skill's definition; enriching the generated snapshot
  with analyst facts would be that skill's schema evolution — its own idea if
  it ever emerges. Retrieval joins work without it: the report's
  `workspace:` link reaches the workspace note, whose `repo:` link reaches
  the repo note — the Obsidian graph carries the join.

### The GitHub profile grab (Decided — 2026-11-23)

- **API surface:** GitHub REST `GET /repos/{owner}/{repo}` — one call per
  run; optionally `GET /repos/{owner}/{repo}/languages` for the language
  breakdown. Two calls max; no search endpoints.
- **Auth — a token from the environment, tried in order:** `GITHUB_TOKEN`/
  `GH_TOKEN` when set; otherwise `git credential fill` for `github.com` (the
  credential git already uses for private clones). Without a token, the run
  **proceeds without the profile grab**: the area is marked as a limitation
  in method/scope — uncertainty marked, never invented — and the analysis
  stands on the clone alone. Installing `gh` is not required by this CS.
- **Rate limits:** not load-bearing at this cadence — one run is 1–2 calls,
  inside even the unauthenticated 60/hr window; recorded in the skill as a
  note, not a mechanism.
- **The condensed field set** (baseline area 1 made concrete, living in the
  skill): `description`, `language`, `topics`, `size`, `default_branch`,
  `visibility`, `license` (SPDX), `homepage`, `pushed_at`,
  `open_issues_count`, `archived`, plus `owner` — omitting the API's
  plumbing (ids, node ids, URL blobs).
- **Org/name resolution:** the run takes the target as `[org/]repo`; bare
  names resolve against the user's org context — verified by the first live
  run with auth (today's anonymous 404 probe is privacy or org mismatch,
  unresolved by design).

### Trigger and cadence (Decided — 2026-11-23)

- **Trigger — on-demand, user-initiated.** The user asks the master,
  naming the target and any investigative questions. No scheduling, no hooks,
  no automatic triggers.
- **Re-run warrant — the user judges.** The agent may note staleness when
  retrieving (the existing report's `captured:` against the repo's
  `pushed_at`) and *offer*; it never re-runs unasked.
- **Re-run output — a new analysis-report per the authored-once rule.** The
  mechanism never rewrites; each run is a fresh authored artifact. The
  `question:` property groups the series: same investigative question →
  matching `question:` values; fresh baseline re-runs group under
  `standard baseline assessment`. Before a re-run, the master surfaces the
  repo's existing reports via the retrieval convention
  (`tag:#reference/analysis-report` + workspace match) so the user decides
  with the corpus in view.
- **The supersession trigger is noted, not built:** the first same-question
  re-run creates the second instance that cs010's open-question-5 resolution
  named as the trigger to design supersession as its own idea. This CS
  builds no supersession machinery.

## Implementation

- [x] `Tools\user\skills\repo-analysis\SKILL.md` (canonical): the full
      contract — the master-side flow (clone-then-bind at the decided
      location, the §5 location-ask override, the memory update), the
      analyst-side standardized assessment (the three-area baseline with the
      profile field set, the sourcing and homes rules, the composition
      contract, the no-token degradation), the re-run doctrine, and the
      launch-prompt shape pointing the minion at the skill.
      *(Executed 2026-11-23 — commit 5706264; 145 lines.)*
- [x] Home deploy: `~\.agents\skills\repo-analysis\SKILL.md` byte-copied,
      hash-verified against the canonical.
      *(Executed 2026-11-23 — SHA256 `6CE6CAFA…FBC29`, identical both
      sides.)*
- [x] `Tools\scripts\verify-skills.ps1` → GREEN after the deploy.
      *(Executed 2026-11-23 — `Result: GREEN`; the skill's `skill://`
      references resolve, the canonical↔home pair hashes match.)*

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md`: the decision row for the repo-analysis
      skill and its flow.
- [ ] `Docs\virtual-agent-ideas.md`: I-015 → Done with the cs011 marker (the
      close procedure's act).
- [ ] `Docs\virtual-agent-guide.md`: the run as a user-invocable capability.

## Manual procedures

- **The cross-boundary permission delta (user-applied, ledger-recorded):**
  sessions running outside the host repo — the analyst minion in a clone's
  window — write the artifact post and session summary into the host repo's
  `inbox\internal\`, read its activity log, and write their scratch into its
  `temp\`; all three are external-directory accesses. The user config's
  `external_directory` object gains, at the end of the object (last-match
  wins):

  ```jsonc
  "C:\\Users\\mpennell\\source\\repos\\mpennell-virtual-agent\\inbox\\**": "allow",
  "C:\\Users\\mpennell\\source\\repos\\mpennell-virtual-agent\\logs\\**": "allow",
  "C:\\Users\\mpennell\\source\\repos\\mpennell-virtual-agent\\temp\\**": "allow"
  ```

  The `temp\**` line is cs010's still-open manual procedure, applied by the
  same edit (the live run needs it too). The pre-move `source\projects`
  entries stay — harmless legacy. A newly spawned session picks the config
  up at its own startup; running sessions need no restart. The
  profile-changes ledger records the delta.
- None otherwise. The profile grab's token rides the environment
  (`GITHUB_TOKEN`/`GH_TOKEN` when present, else Git Credential Manager via
  `git credential fill` — verified holding a github.com credential,
  2026-11-23). Setting an env token is optional user setup, not a
  procedure of this CS.

## Validation

- [x] `Tools\scripts\verify-skills.ps1` → GREEN after the canonical deploy,
      with the hash-verification receipt. *(Executed 2026-11-23 —
      `Result: GREEN`; canonical↔home SHA256 identical
      `6CE6CAFA…FBC29`.)*
- [x] **The first live run** — *(amended 2026-11-23, user direction mid-run
      preparation: the implementation session does not initiate the
      process; only the clone occurs from the virtual agent)* — initiated
      by the user from the **virtual agent session**, per the skill's
      master-side flow: clone-then-bind (or reuse-as-is) of
      `afi-internal/gtm-customs-api`, the analyst spawn in its own window,
      the standardized assessment (the profile grab authenticated via the
      credential-manager fallback), the artifact live-review and post — and
      the four record classes verify through the master's ingestion +
      extraction pass. Preconditions recorded: the permission delta (Manual
      procedures) applied before the spawn; the org resolved by the authed
      probe (2026-11-23, recorded in the plan and the ideas doc). The run's
      receipts belong to the virtual agent session's records.
      *(Executed 2026-11-23 — the master cloned
      `C:\Users\mpennell\source\repos\gtm-customs-api` (HEAD `e082722`,
      branch `master`), spawned the analyst with the skill's exact launch
      prompt; the artifact post
      `analysis-20261123T145908Z-gtm-customs-api-baseline-cr002a.md` and the
      analyst close-out posted; the restart pass ingested all five pending
      posts and the pass-tail run converted them. The four record classes
      verified in the vault: the workspace note (`kind: repo`, the clone's
      path, `sessions: 1`), the repo note (`remote:` anchored), the
      analysis-report note (`session:` and `workspace:` wikilinks both
      resolved), and the session records. The user's receipt: the graph
      joins render correctly in Obsidian graph view.)*
- [x] No vault writes from this CS's commits: `git status --porcelain -- brain`
      clean at every commit boundary (the cs010 rule; the vault's records
      arrive through the extraction run). *(Verified 2026-11-23 — clean
      through the records commit.)*

## Open questions

1. ~~**Where the skill lives.**~~ Resolved: one skill at
   `Tools\user\skills\repo-analysis\SKILL.md` (canonical + home deploy),
   carrying both sides of the flow in one contract — master-side (clone,
   spawn, launch prompt) and analyst-side (the standardized assessment, the
   artifact); `virtual-agent-bootstrap` §5 mechanics referenced, not
   restated; the `generic-analyst` persona unchanged. User direction,
   2026-11-23.
2. ~~**The standardized definition.**~~ Resolved: the baseline is an explicit
   checklist of three fixed areas in the skill — the GitHub-maintained
   profile (condensed), the deployment environment, the external
   dependencies; it lives in the skill itself (the analyst is the only
   consumer; the escalation doctrine governs any future data-file split);
   the user owns its evolution through the normal edit flow. User direction,
   2026-11-23.
3. ~~**Baseline × investigation composition.**~~ Resolved: sections of one
   report — `findings` opens with a standardized `Baseline` subsection (fixed
   heading, fixed order), investigative findings follow; the cs010 class
   contract is not amended (the baseline is content within `findings`); the
   repo note stays untouched; baseline-only runs carry the fixed short-form
   question `standard baseline assessment` and omit non-applicable body
   sections. User direction, 2026-11-23.
4. ~~**Clone policy.**~~ Resolved: clones land at
   `C:\Users\mpennell\source\repos\<repo-name>`; a locally-present target is
   reused as-is (never pulled, never mutated; HEAD recorded in method/scope;
   non-matching path → ask, never clobber); registration rides the existing
   machinery (memory update master-side, workspace note at the next
   extraction run, repo note via the identity gate); the §5 location ask is
   overridden by the flow (clone-then-bind). User direction, 2026-11-23.
5. ~~**Data sourcing and homes.**~~ Resolved: sources are the clone's own
   declarations (package manifests for dependencies; container/orchestrator,
   CI/CD, and IaC manifests for the deployment environment), with the analyst
   asking the user where the repo does not declare and marking the rest as
   limitation; both findings live in the analysis report's Baseline section —
   the repo note and its schema are untouched (mechanism-generated; the
   authored/generated boundary holds). User direction, 2026-11-23.
6. **The GitHub profile grab** — which API surface, auth, rate limits, and
   what "condensed" keeps.
7. ~~**Trigger and cadence.**~~ Resolved: on-demand, user-initiated (no
   scheduling, no hooks); re-run warrants are the user's judgment (agents
   offer staleness observations, never re-run unasked); a re-run produces a
   new analysis-report per the authored-once rule, the `question:` property
   grouping the series; no supersession machinery — the first same-question
   re-run is the future design's trigger. User direction, 2026-11-23.
