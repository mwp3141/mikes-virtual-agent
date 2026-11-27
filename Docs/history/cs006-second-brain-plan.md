# cs006 second-brain Implementation Plan

> **For the executing session:** this plan is executed by a spawned minion
> (cs003 D12): the minion loads the plan and routes internally per its SDLC
> table — `subagent-driven-development` (dispatch-per-task with two-stage
> review) or `executing-plans` (batched with checkpoints) — inside its own
> session.

**Goal:** Build the second brain — a standalone Obsidian vault at `brain\` in
this repo, fed by an offloaded extractor stream, retrievable by convention.

**Architecture:** One repo-local `second-brain` skill carries the store
contract, the extraction workflows, the retrieval convention, the
recent-workspaces memory mechanics, and the execution contract (cs006 D2).
The vault is flat; tags are the only classification; the extractor is the
sole mechanism-writer; minions are read-only. The backfill converts only the
processed session reports (cs006 D10); change files stay in source control.

**Tech Stack:** Markdown skills (house convention, `writing-skills`
checklist), Obsidian-compatible vault (plain Markdown + frontmatter +
wikilinks), PowerShell 7 converter script, the `verify-skills` gate
(`Tools\scripts\verify-skills.ps1`), git. Work runs on branch
`second-brain`; a worktree is optional mechanics (`using-git-worktrees`).

**References:** the CS `Docs\cs006-second-brain.md` is authoritative for
every decision cited below (D-numbers refer to its table). Skills referenced
by name, no `@` force-loading: `writing-skills` (authoring checklist),
`portable-sdlc` (stage gates), `verification-before-completion` (evidence
before claims), `finishing-a-development-branch` (stage 5).

---

### Task 1: Delete `engineering-knowledge-capture` (batch 1)

**Files:**
- Delete: `Tools\user\skills\engineering-knowledge-capture\` (canonical)
- Delete: `~\.agents\skills\engineering-knowledge-capture\` (home copy)

**Step 1: Verify the canonical↔home hashes are identical before deletion**
(record the hash for the log)

Run: `Get-FileHash ~\.agents\skills\engineering-knowledge-capture\SKILL.md -Algorithm SHA256`
Expected: matches the canonical's hash (both exist; note the value).

**Step 2: Delete both copies**

```powershell
Remove-Item -Recurse -Force "Tools\user\skills\engineering-knowledge-capture"
Remove-Item -Recurse -Force "$HOME\.agents\skills\engineering-knowledge-capture"
```

**Step 3: Verify the counts**

Run: `(Get-ChildItem Tools\user\skills -Directory).Count` → **27** (was 28)
Run: `(Get-ChildItem $HOME\.agents\skills -Directory).Count` → **28** (was 29)

**Step 4: Run the gate**

Run: `pwsh Tools\scripts\verify-skills.ps1`
Expected: GREEN, exit 0.

**Step 5: Commit**

```powershell
git add -A; git commit -m "cs006: delete engineering-knowledge-capture (batch 1) - canonical and home copy removed outright per D14; git history retains the text; counts 28->27 / 29->28"
```

### Task 2: Delete `opencode-session-export` (batch 1)

**Files:**
- Delete: `Tools\user\skills\opencode-session-export\` (canonical, includes `scripts\sync_sessions.py`)
- Delete: `~\.agents\skills\opencode-session-export\` (home copy)

**Step 1: Delete both copies**

```powershell
Remove-Item -Recurse -Force "Tools\user\skills\opencode-session-export"
Remove-Item -Recurse -Force "$HOME\.agents\skills\opencode-session-export"
```

**Step 2: Verify the counts**

Run: `(Get-ChildItem Tools\user\skills -Directory).Count` → **26** (was 27)
Run: `(Get-ChildItem $HOME\.agents\skills -Directory).Count` → **27** (was 28)

**Step 3: Run the gate** — GREEN, exit 0.

**Step 4: Commit**

```powershell
git add -A; git commit -m "cs006: delete opencode-session-export (batch 1) - D16; unused in practice, raw-transcript function superseded by curated extraction; counts 27->26 / 28->27"
```

### Task 3: Author the `second-brain` store contract (batch 1)

**Files:**
- Create: `.agents\skills\second-brain\SKILL.md`

**Step 1: Author the frontmatter + store contract**

Frontmatter per the repo-local convention (`writing-skills`): `name:
second-brain`; description opens Use-when; no tier, no origin markers,
version 1.0.0. Body — Part 1, the **store contract**, complete in this task:

- **Vault location (D1):** `<repo>\brain\` — a standalone Obsidian vault;
  ordinary git-versioned folder; resolves repo-relative; never guessed,
  never external.
- **Flat layout (D4):** all notes at vault root; kind is never expressed by
  folder; `attachments\` exists only if non-Markdown material arrives.
- **The tag taxonomy (D3)** — the table, verbatim:

  | Tag | Type | Meaning |
  |---|---|---|
  | `#session-record` | doc kind | an extracted collector session report |
  | `#workspace` | thing-type (framework-native) | a workspace the framework touches |
  | `#ea/repo` | thing-type (EA family, nested) | the workspace is a repo — the EA element; `#ea/app`, `#ea/team`, … reserved; `#ea-entity` retired (prefix search subsumes) |
  | `#reference` | doc kind | ad-hoc ingested document |
  | `#list` | optional second tag | the reference is list-form |
  | `#research-report` | doc kind | **reserved — no feed produces it yet** |

  Dual-duty statement: tags are the classification of record — the owner's
  Obsidian tag-pane browsing/filtering AND agent-side retrieval scoping.
  Tags say what it is; properties say where from.

- **Property mapping:** session records — `project`, `session`, `captured`,
  `agent`, `status`, `source`; `workspace:` wikilink property (non-null,
  D17). Workspace notes — `kind` (repo/folder), `path`, `remote` (repos
  only), `first-captured`, `last-used`, `sessions`; EAT keys and key docs in
  the body's operational section. References — `source`, `captured`.
- **Note formats:** source filenames preserved (traceability + converter
  idempotency); humanized title in the H1; every note self-contained.
- **The `.obsidian\` two-list contract (D18):** the commit list
  (`app.json`, `core-plugins.json`, `community-plugins.json`, `plugins\**`,
  behavioral plugin configs, `graph.json`) and the ignore list
  (`workspace*.json`, `appearance.json`, `hotkeys.json`, panel-state files,
  `snippets\`); tiebreak: dominant nature.
- **The index (D4):** one `index.md`, frontmatter `type: index` +
  `generated: true`; contents — counts by tag, the workspace directory,
  the twelve most recent session records, reference/research counts;
  regenerated wholesale by every extraction run; presentation, never truth.
- **Safety rules (mined from the deleted capture skill):** no secrets into
  notes; no raw-chat dumps; uncertainty marked, never invented; the vault
  location is fixed by this contract, never guessed.
- **Skeletons** (section headings + one-line scope each, completed in Tasks
  4–5): Extraction workflows; Retrieve side; Recent-workspaces memory;
  Execution contract.

**Step 2: Run the gate** — GREEN (the new repo-local skill is scanned
in-repo). Fix any dangling-reference findings before committing.

**Step 3: Commit**

```powershell
git add -A; git commit -m "cs006: author second-brain store contract (batch 1) - D1/D3/D4/D18: in-repo standalone vault, flat layout, the dual-duty taxonomy, property mapping, note formats, the .obsidian two-list contract, the index spec, mined safety rules; repo-local skill count 4->5"
```

### Task 4: Author the extraction workflows (batch 2)

**Files:**
- Modify: `.agents\skills\second-brain\SKILL.md` (Extraction workflows +
  Execution contract sections)

**Step 1: Author the workflows** — complete in this task:

- **Report conversion:** input = a file in `inbox\internal\processed\`;
  output = a note at `brain\<source-filename>` (filename preserved),
  tagged `#session-record`, near-verbatim body, frontmatter properties
  mapped (never invent a missing value), `workspace:` set to the
  report's project/repo. Idempotent: skip if the target exists.
- **Workspace create/update (D7):** on first reference from any report,
  create `brain\<workspace-name>.md` — tags `#workspace` + `#ea/repo` when
  the path is a git repository (else `#workspace` alone); operational
  section (path(s), kind, launch history, EAT keys, key docs) + enterprise
  section (anchor: `remote:` from `git remote get-url origin` + name; EA
  observations accumulate); update `last-used`/`sessions` on every run.
- **Ad-hoc ingestion (D12):** on demand; `#reference` (+`#list` when
  list-form); curated at intake; `source`/`captured` provenance.
- **Research reports:** reserved — the workflow exists as a named stub; no
  feed invokes it yet.
- **Index regeneration (D4):** every run ends by regenerating `index.md`
  wholesale from the vault's notes.
- **Execution contract (D5):** runs are fire-and-forget — no await, no
  findings returned to the pass; the record is the vault's git diff;
  failures surface as unconverted backlog at the next startup check; batch
  volume always runs in a spawned background session bound to this repo;
  inline only for single trivial ad-hoc items; never inside the
  administrator's ingestion pass.

**Step 2: Run the gate** — GREEN. **Step 3: Commit**

```powershell
git add -A; git commit -m "cs006: author second-brain extraction workflows (batch 2) - report conversion, workspace create/update per D7, ad-hoc ingestion, index regeneration; the fire-and-forget execution contract per D5"
```

### Task 5: Author the retrieve side (batch 4)

**Files:**
- Modify: `.agents\skills\second-brain\SKILL.md` (Retrieve side section)

**Step 1: Author the convention** — the recipe, verbatim in the skill:
start at `index.md` → scope by tag/property (`tag:#ea/repo`,
`tag:#session-record`, property matches) → read the self-contained notes →
**answers cite note references**. State the split: out-of-band enrichment
(tags, properties, index) owns findability; the inline act owns the answer;
algorithm-class, not a workflow (D8); available to any session, including
minions in other repos (read-only — D14).

**Step 2: Run the gate** — GREEN. **Step 3: Commit**

```powershell
git add -A; git commit -m "cs006: author second-brain retrieval convention (batch 4) - index -> tag/property scope -> self-contained notes -> cited answers; algorithm-class per D8"
```

### Task 6: Wire the spawn flow and the extraction triggers (batch 3)

**Files:**
- Modify: `.agents\skills\virtual-agent-bootstrap\SKILL.md` (§5 spawn + the
  ingestion-pass tail)

**Step 1: Edit §5** — the location offer reads
`.state\recent-workspaces.json` (D6: path, last-used, count) and resolves
workspace notes best-effort; most-recent/frequent first; fall back to
asking; repo-shaped offers point at the workspace note.

**Step 2: Edit the ingestion-pass tail** — after the pass completes with new
processed reports, fire the offloaded background extraction run
(fire-and-forget — one launch line, no await, no findings incorporated);
the startup report's inbox check also detects unconverted backlog and offers
the run.

**Step 3: Run the gate** — GREEN. **Step 4: Commit**

```powershell
git add -A; git commit -m "cs006: spawn-flow integration (batch 3) - the offer reads the recent-workspaces memory best-effort (D6); the pass tail fires the offloaded extraction fire-and-forget (D5); startup backlog check"
```

### Task 7: The minion read-only pointer (batch 3)

**Files:**
- Modify: `Tools\user\skills\virtual-minion-bootstrap\SKILL.md` (one line)

**Step 1: Add the line** — the brain's location
(`<the framework repo>\brain\`) and its status: minions are **read-only** to
the vault; retrieval follows the `second-brain` convention (D14).

**Step 2: Deploy hash-verified to the home**

```powershell
Copy-Item "Tools\user\skills\virtual-minion-bootstrap\SKILL.md" "$HOME\.agents\skills\virtual-minion-bootstrap\SKILL.md" -Force
$h1 = (Get-FileHash "Tools\user\skills\virtual-minion-bootstrap\SKILL.md" -Algorithm SHA256).Hash
$h2 = (Get-FileHash "$HOME\.agents\skills\virtual-minion-bootstrap\SKILL.md" -Algorithm SHA256).Hash
"$h1 -eq $h2"   # expected: True
```

**Step 3: Run the gate** — GREEN. **Step 4: Commit**

```powershell
git add -A; git commit -m "cs006: minion read-only pointer (batch 3) - one line in virtual-minion-bootstrap: the brain's location and read-only status (D14); deployed hash-verified"
```

### Task 8: Author the converter (batch 5)

**Files:**
- Create: `Tools\scripts\convert-to-brain.ps1`

**Step 1: Author the script** — parameters: `-DryRun` (print the mapping,
write nothing), `-Source` (default `inbox\internal\processed`),
`-Vault` (default `brain`). Behavior:

1. Enumerate `*.md` in `-Source`.
2. Per file: parse frontmatter (project, session, captured, agent, status —
   map what exists, omit what doesn't, never invent); target
   `<vault>\<source-filename>`; skip if it exists (idempotent).
3. Derive the workspace from the project/repo value; create or update its
   note per Task 4's spec (`#workspace` + `#ea/repo` for git repos — test
   `Test-Path <path>\.git`; `remote:` from `git -C <path> remote get-url
   origin`, empty if none).
4. Write the session note: frontmatter (tags `session-record`, properties,
   `workspace: "[[<workspace>]]"`), humanized H1 from the report title,
   near-verbatim body.
5. Regenerate `index.md`.
6. `-DryRun` prints: per-file source→target, workspace creates/updates,
   index diff summary — then exits without writing.

**Step 2: Test — dry-run against the real corpus**

Run: `pwsh Tools\scripts\convert-to-brain.ps1 -DryRun`
Expected: five source files mapped to five session records; workspace
creates listed for `mpennell-virtual-agent` and `gtm-customs-efiling` (both
repos, both `#ea/repo`); no files written (`brain\` absent or unchanged).

**Step 3: Commit**

```powershell
git add -A; git commit -m "cs006: author convert-to-brain.ps1 (batch 5) - reports-only converter per D10; idempotent per source filename; dry-run mode; index regeneration; dry-run verified against the five processed reports"
```

### Task 9: Execute the backfill (batch 5)

**Files:**
- Create: `brain\*.md` (five session records, two workspace notes, `index.md`)
- Create: `brain\.gitignore` (the D18 ignore list: `workspace*.json`,
  `appearance.json`, `hotkeys.json`, `backlink.json`, `outline.json`,
  `snippets\`)

**Step 1: Review the dry-run output** — confirm the mapping (five records,
two workspaces) before writing.

**Step 2: Run for real**

Run: `pwsh Tools\scripts\convert-to-brain.ps1`
Expected: five session records + two workspace notes + `index.md` written.

**Step 3: Verify**

- `(Get-ChildItem brain -Filter *.md).Count` → **8** (5 + 2 + index)
- Every session note: tagged `session-record`, `workspace:` resolves to an
  existing note (D17 — no dangling links).
- Both workspace notes: `#workspace` + `#ea/repo`, `remote:` populated.
- `index.md` counts match the actual notes.
- **Negative check:** zero change-file content in the vault (D10).

**Step 4: Commit**

```powershell
git add -A; git commit -m "cs006: backfill executed (batch 5) - five session records + two workspace notes (mpennell-virtual-agent, gtm-customs-efiling) + index; the vault created at brain\\ with the D18 gitignore; D17 integrity verified"
```

### Task 10: Retrieval validation (batch 4)

**Files:**
- Possibly modify: `.agents\skills\second-brain\SKILL.md` (convention fixes
  found by use)

**Step 1: Run real questions against the vault**

- `tag:#workspace` in the vault (or `git grep`-equivalent) → both workspace
  notes resolve.
- "Which repos has the framework touched?" → answerable from `index.md`
  alone in one read.
- "What happened in the gtm-customs-efiling sessions?" → tag/property scope
  finds the two session records; the answer cites them.

**Step 2: Fix and re-verify** any convention defect the questions expose;
record the results (they are the retrieval receipt's in-session half).

**Step 3: Commit (if changed)**

```powershell
git add -A; git commit -m "cs006: retrieval validated against real questions (batch 4) - convention defects fixed; results recorded"
```

### Task 11: The stage-6 disposition edit (batch 6)

**Files:**
- Modify: `Tools\user\skills\portable-sdlc\SKILL.md` (stage 6 + the
  cross-reference map)

**Step 1: Edit stage 6** — the archive-to-`Docs\history\` step is replaced:
at close, delete the CS and plan from the working tree and write a
**traceability line in the activity log** — source (CS/plan id, branch),
timing (merge/close date), disposition ("removed; text in git history")
(cs006 D11). The design/README/ideas folds at close are unchanged.

**Step 2: Update the cross-reference map** — stage-6 close writes the
traceability line; the `second-brain` rows name the extractor as the
consumer of stage-1 intake reports.

**Step 3: Deploy hash-verified** (same pattern as Task 7).

**Step 4: Run the gate** — GREEN. **Step 5: Commit**

```powershell
git add -A; git commit -m "cs006: stage-6 disposition retargeted (batch 6) - delete + activity-log traceability line replaces archive-to-history per D11; cross-reference map rows; deployed hash-verified"
```

### Task 12: Retire `Docs\history\` (batch 6)

**Files:**
- Delete: `Docs\history\` (the archived CSs and plans — git retains the text)
- Modify: `Docs\virtual-agent-ideas.md` (dead `history\` links → plain
  references; the I-005 tag bullet's `#minion-export` → `#session-record`)

**Step 1: Verify the backfill is GREEN first** — Task 9's checks stand
(sequencing per the CS: conversion lands before the folder retires).

**Step 2: Delete and sweep**

```powershell
Remove-Item -Recurse -Force "Docs\history"
git grep -n "history/" -- "*.md"   # sweep; fix live links to plain references (historical mentions excepted)
git grep -n "Docs\\history" -- "*.md"
```

**Step 3: Commit**

```powershell
git add -A; git commit -m "cs006: Docs\\history retired (batch 6) - change files deleted, text retained in git history; ideas-doc links to plain references; #minion-export renamed #session-record in the ideas record; sweep clean"
```

### Task 13: Docs at merge (batch 6)

**Files:**
- Modify: `README.md` (documentation list; cs006 added to the history list)
- Modify: `Docs\virtual-agent-design.md` (the store in the component view; a
  decision row; the canonical enumeration 28 → 26)
- Modify: `Docs\ashleycode-integration.md` (the capture-stack rows — both
  deletions)

**Step 1: Fold each doc.** No profile-change-ledger rows (no cs006 commit
touches a profile path).

**Step 2: Commit**

```powershell
git add -A; git commit -m "cs006: docs folded at merge - README, design doc (component view + D-rows + 26-canonical enumeration), integration doc (capture-stack deletions)"
```

### Task 14: Verification, merge, close (stages 5–6)

**Step 1: Run the full validation sweep** — every box in the CS's
Validation section, with evidence (per `verification-before-completion`).
Including the manual retrieval receipt coordination with the user.

**Step 2: Merge per `finishing-a-development-branch`** — present the
options; the user decides.

**Step 3: Close (stage 6) under the NEW disposition** — the folds land
(Task 13 + the ideas-doc I-005 Done callout), then the CS and plan are
**deleted** from the working tree and the traceability line is written to
the activity log — the first CS to close under D11's new rule.

**Step 4: Commit**

```powershell
git add -A; git commit -m "cs006: merged and closed (stage 6) - I-005 Done; folds landed; CS and plan deleted at close per the new D11 disposition with the traceability line recorded"
```

---

**Execution notes for the minion:**

- One commit per task boundary; gate GREEN before every commit that touches
  a skill (canonical or repo-local).
- The `.obsidian\` config files materialize only when the user opens the
  vault in Obsidian — the two-list contract is *documented* in Task 3 and
  *enforced* by `brain\.gitignore` in Task 9; committing the config files is
  the user's first Obsidian open, verified at Task 14.
- The five processed reports are the entire backfill corpus as of this
  plan's writing; if more have arrived, the converter handles them the same
  way — the count checks become "all files in `-Source`, whatever N is."
- Judgment calls are adjudicated by the master (cs005 pattern): disclose,
  don't improvise silently.
