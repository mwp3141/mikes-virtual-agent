# cs010 — analysis-report — Implementation Plan

> **For the executing session:** this plan is executed by the cs010 minion session
> itself (the standing routing, `virtual-agent-bootstrap` §5 — this session created the
> CS, grilled it to Final, and implements it). It routes internally per its SDLC table:
> `executing-plans` (batched with checkpoints), `test-driven-development` discipline on
> the converter work, `verification-before-completion` throughout.

**Goal:** land the `#reference/analysis-report` record class, the artifact post kind,
the locationless workspace, and the `#ea-entity` rename — per the Final CS
(`Docs\cs010-analysis-report.md`).

**Architecture:** the vault's contract lives in the repo-local `second-brain` skill; the
transport lives in `virtual-session-collector`; the routing lives in the converter
(`Tools\scripts\convert-to-brain.ps1`), which is the migration mechanism for all
generated classes (the vault itself is never hand-edited and stays out of CS commits).
Canonical framework skills are edited in `Tools\user\skills\` / `Tools\user\agents\`,
then byte-copied to the home and verified.

**Tech stack:** PowerShell 7 (converter, harness), Markdown skills/docs, git
(direct-to-main lineage on a feature branch per cs009 D8 posture).

**Ground rules for every task:**

- Stage **explicitly by path** — never `git add -A` / `git add .`. The vault (`brain\`)
  stays out of every commit; the master-session operational state that was dirty at
  launch (`Docs\attention-list.md`, `Docs\kanban-summary.md`, `logs\activity-log.md`,
  `inbox\internal\processed\*`) stays out too. Only the paths a task names are staged.
- Canonical framework skills are LF; home deploys are byte-copies of the canonical file
  (the cs008 byte-copy rule).
- Check off the CS's Implementation/Validation items in place as they complete.

---

### Task 1: Branch and commit the Final CS

**Files:** `Docs\cs010-analysis-report.md`, `Docs\virtual-agent-ideas.md` (already
edited — the In-progress marker, the bucket line, the duplicate-heading repair, and the
I-014 record itself were uncommitted master-state; committing the ideas doc on this
branch lands the idea record with its CS).

**Steps:**

1. `git switch -c analysis-report` (dirty worktree state carries over; it is not
   committed here).
2. Stage by path and commit:

   ```powershell
   git add Docs/cs010-analysis-report.md Docs/virtual-agent-ideas.md
   git commit -m "cs010: change spec Final (I-014 analysis-report)"
   ```

3. Verify: `git status --porcelain -- brain` → empty; the remaining dirty paths are
   exactly the master-state files listed above.

**Commit 1.**

---

### Task 2: Converter test harness (TDD red)

**Files:**

- Create: `Tools\scripts\test-convert-to-brain.ps1`

A repeatable, self-contained fixture harness. It builds a scratch source dir and a
scratch vault under the machine temp path, runs `convert-to-brain.ps1` against them
(the script's `-Source`/`-Vault`/`-DryRun` parameters make this possible without
touching the real inbox or vault), and asserts outcomes. Exit 0 + `ALL PASSED` on
success; a numbered failure list on any assertion miss.

**Fixtures (all written to the scratch source dir):**

1. `internal-20261120T100000Z-fixtureproj.md` — kind-less session summary
   (grandfathered shape): frontmatter `category: internal`, `project: fixtureproj`,
   `session: sess-aaa`, `captured: 2026-11-20T10:00:00.000Z`, `agent: opencode`,
   `status: ingested`; body with an H1 and the text `EAT-1234` (board-key mining).
2. `internal-20261121T100000Z-fixtureproj.md` — same shape plus `kind:
   session-summary`; body mentions `EAT-1234`.
3. `internal-20261121T110000Z-locationless.md` — `project: locationless`,
   `kind: session-summary`, `session: sess-ccc`, `captured` later than the others;
   body H1 `Locationless analysis test`.
4. `analysis-20261121T120000Z-fixtureproj-fixture-analysis.md` — the artifact:
   `category: internal`, `kind: analysis-report`, `project: fixtureproj`,
   `question: What does the fixture prove?`, `session: sess-aaa`,
   `captured: 2026-11-21T12:00:00.000Z`, `agent: generic-analyst`, `list: true`,
   `status: new`; body: H1 `Fixture analysis`, a `## Findings` section, `EAT-1234`
   in the text.
5. `analysis-20261121T130000Z-locationless-unlinked.md` — artifact with
   `project: locationless`, `session: sess-zzz` (matches no fixture session record —
   the `session:` property must be omitted, never invented), no `list`.
6. `internal-20261121T140000Z-remoteproj.md` — `project: remoteproj`,
   `kind: session-summary`; the harness pre-creates the scratch workspace folder
   `<temp>\remoteproj` as a git repo with a fake remote
   (`git init`, `git remote add origin https://example.com/fixture-remote.git`) so the
   converter's probe finds it and creates a repo note.

**Assertions (one per check, printed PASS/FAIL):**

- Session notes 1–2 and 6 exist in the vault with `tags: session-record`, correct
  `workspace: "[[fixtureproj]]"` / `"[[remoteproj]]"`, mined `board-keys: EAT-1234`.
- The artifact note 4 exists with tags `reference/analysis-report` AND `list`;
  `question:` copied; `workspace: "[[fixtureproj]]"`; `session: "[[<basename of note
  1>]]"` (resolved via the session id); `source: <scratch-source-rel>/<filename>`;
  `captured:`/`agent: generic-analyst`; body verbatim (H1 and Findings intact).
- The artifact note 5 exists with NO `session:` property, tags without `list`,
  `workspace: "[[locationless]]"`.
- The locationless workspace note `locationless.md` exists: tag `workspace`,
  `kind: locationless`, NO `path:` property, NO `repo:` property, body carries the
  binding line (`Binding: by question`) and NOT a `Path:` line, `sessions: 1`,
  and a Recent-sessions entry for note 3.
- The repo note `repo-remoteproj.md` exists with tag `ea-entity/repo` (the rename) and
  `remote: https://example.com/fixture-remote.git`.
- `fixtureproj`'s workspace note has `kind: folder` (no such folder exists) and its
  count is NOT inflated by the locationless record (count 2, not 3).
- Idempotency: run the converter a second time → artifact notes skipped (authored-once
  observable as skip), session records skipped, workspace/repo/index still updated.
- The index: counts contain `ea-entity/repo`, `reference/analysis-report`,
  `reference/unfiled` keys and do NOT contain `research-report` or a bare `reference`
  key; the Workspaces directory lists `locationless` with `kind locationless`.

**Step 1:** write the harness. **Step 2:** run it —
`pwsh Tools\scripts\test-convert-to-brain.ps1` — **Expected: FAIL** on the artifact,
locationless, and rename assertions (the features don't exist yet); the kind-less
session assertions may already pass (existing behavior).

**Commit 2:** `git add Tools/scripts/test-convert-to-brain.ps1`
→ `git commit -m "cs010: converter test harness (TDD red)"`

---

### Task 3: Converter implementation (TDD green)

**Files:**

- Modify: `Tools\scripts\convert-to-brain.ps1`

**Changes (complete shapes; final code in the file):**

1. **Route on `kind:`.** After `Split-Frontmatter`, classify each report:
   `$kind = $split.Props["kind"]` (lowercased by the parser). `analysis-report` →
   artifact list; anything else → session list (the grandfathered default).
2. **Separate the derivations.** Workspace grouping, `first`/`last` capture range,
   board-key aggregates, and `Get-VaultSessionCounts` continue to derive from
   **session posts only** — artifacts never join workspace derivation (they must not
   inflate launch history or repo-note aggregates). Artifacts get their own pass.
3. **`New-ArtifactNote`** — write-once:

   ```powershell
   function New-ArtifactNote {
       param($Item, $SessionLink)
       # frontmatter: tags reference/analysis-report (+ list when Props["list"]),
       # question, workspace "[[<project>]]", session (only when $SessionLink),
       # captured, agent, board-keys (mined), source "<sourceRel>/<file>"
       # body: $Item.Body verbatim (TrimEnd), the authored content untouched
   }
   ```

   - `session:` resolution: build a map from the **vault** (not the batch) — every
     `brain\*.md` tagged `session-record` whose frontmatter carries `session:` maps
     session-id → note basename; the artifact's `session:` value looks up that map;
     no match → omit the property. (The analyst posts artifact + summary in one
     close, so same-run resolution is the expected path; omission is the honest
     fallback.)
   - `workspace:` derives from the post's `project:` — including `locationless` —
     exactly like session records.
4. **Locationless in the workspace loop.** In the project-loop probe (the
   `foreach ($root in $workspaceRoots)` block), branch first on the reserved name:
   when `$name -eq "locationless"`, skip the probe entirely (`$wsPath = ""`,
   `$isRepo = $false`, `$remote = ""`) and mark `$ws.Kind = "locationless"`. Carry
   `Kind` on the workspace object instead of deriving it from `$IsRepo` at write time.
   - `New-WorkspaceNote`: `kind:` from `$Ws.Kind`; when locationless, emit the
     `- Binding: by question — no location` line instead of any `Path:` line; no
     `repo:` property (already gated on `$Ws.Remote`, which is empty).
   - `Update-WorkspaceComputed`: same kind/binding-line handling; preserve the
     existing `kind` property otherwise (it is not in the retired list today — keep
     that true, but overwrite `kind` with `$Ws.Kind` so a re-derived value wins).
   - The repo-note block stays gated on `$ws.Remote` — locationless never has one.
5. **The rename.** `New-RepoNote`/`Update-RepoComputed` emit tag `ea-entity/repo`
   (was `ea/repo`); the index counts key becomes `ea-entity/repo`.
6. **Index counts.** The counts dictionary becomes: `session-record`, `workspace`,
   `ea-entity/repo`, `reference/analysis-report`, `reference/unfiled`, `list`.
   (`reference` and `research-report` keys removed.) The Get-Tags loop counts exact
   strings, so the nested tags count naturally.
7. **Dry-run** gains an `Artifacts:` section (NEW/SKIP per artifact, project shown)
   and shows the locationless kind in the workspace lines.

**Step 1:** implement. **Step 2:** run the harness — **Expected: ALL PASSED.**
**Step 3:** run `pwsh Tools\scripts\convert-to-brain.ps1 -DryRun` against the REAL
inbox/vault and eyeball: existing 57 processed reports all `SKIP (exists)`, no
artifact lines, workspace lines unchanged in kind — a no-op read of current state.

**Commit 3:** `git add Tools/scripts/convert-to-brain.ps1`
→ `git commit -m "cs010: converter artifact feed, locationless kind, ea-entity rename"`

---

### Task 4: The second-brain skill (repo-local)

**Files:** Modify `.agents\skills\second-brain\SKILL.md` (no deploy — repo-local).

Edits, per the CS's design sections:

1. **Taxonomy table:** `#reference` row → replaced by two family rows
   (`#reference/analysis-report` — document kind, the refined output of an analysis
   session; `#reference/unfiled` — document kind, the catch-all for ad-hoc ingested
   informational documents); `#research-report` row removed; `#ea/repo` row →
   `#ea-entity/repo` (reservation note becomes `#ea-entity/app`, `#ea-entity/team`, …;
   `#ea-entity` is the family prefix — searching `tag:#ea-entity` matches every child).
   Add the note: the bare `#reference` is never a tag — family prefix only.
2. **Record classes:** the "two record classes" section gains the third — **the
   analysis report** (`#reference/analysis-report`): authored at analysis-close in the
   analyst session, gated by the optionality criterion (bounded, decision-relevant
   output); live-reviewed in the analyst's window; posted as an artifact post; converted
   by the run into `brain\<same-filename>.md`; **immutable thereafter — authored, never
   rewritten by the mechanism** (owner edits welcome; re-analysis → a new note; the
   `question:` property groups the series; no supersession machinery until a second
   instance exists). Frontmatter/body shape per the CS. Renamed "The record classes".
3. **Workspace class:** `kind:` gains `locationless` (set by the binding, not a path
   test); the locationless note (`locationless.md`, flat at the vault root, one shared)
   carries no `path:`, no `repo:`, and its Operational section states the binding
   instead of a Path line; derived launch history and sessions count still apply.
4. **Property mapping:** session records' `workspace:` meaning sharpened (what the work
   belongs to; locationless sessions bind to `[[locationless]]`); the analysis-report
   property list (`question`, `workspace`, `session` — resolved or omitted, `source`,
   `captured`, `agent`, `board-keys`); references (`#reference/unfiled`) unchanged
   (`source`, `captured`).
5. **Extraction workflows:** report conversion gains the routing rule (frontmatter
   `kind:` — `analysis-report` takes the artifact path; kind-less defaults to session);
   a new **Artifact conversion** subsection (write-once, skip-if-exists, the session
   resolution rule, artifacts excluded from workspace derivation); the ad-hoc ingestion
   subsection retargets to `#reference/unfiled` and gains the inbox-root drop zone
   (informal items land at the inbox root; curation stays the on-demand judgment act;
   no auto-pipeline); the **Research reports** reserved-workflow subsection is deleted
   (the class died unproduced).
6. **Retrieval recipe:** scopes gain `tag:#reference/analysis-report` (analysis
   reports), `tag:#reference/unfiled`, `tag:#ea-entity/repo`; the `#ea/repo` and
   `#reference` mentions updated.
7. **Index spec:** counts by taxonomy tag — the family children listed; the retired
   keys gone.

**Verification:** re-read the edited skill end to end; no `#ea/` or bare `#reference`
or `#research-report` remnants; the store contract's non-null workspace rule text
matches the sharpened meaning.

**Commit 4:** `git add .agents/skills/second-brain/SKILL.md`
→ `git commit -m "cs010: second-brain contract — reference family, analysis report, locationless"`

---

### Task 5: Transport and ingestion contracts

**Files:**

- Modify `Tools\user\skills\virtual-session-collector\SKILL.md` (canonical — deploy in
  Task 8).
- Modify `.agents\skills\virtual-administrator\SKILL.md` (repo-local).

**Collector edits:**

1. §3: the lane doctrine replaces the "other categories may appear beside it later"
   sentence — `internal` is the one producer lane; every internal post carries
   `category: internal` plus `kind:` (`session-summary` / `analysis-report`); the
   `kind:` field is the router of record.
2. §3 frontmatter block: session summaries gain `kind: session-summary`.
3. New §3 subsection — **the artifact post**: posted by the analyst session at close
   per the second-brain contract's optionality criterion; filename
   `analysis-YYYYMMDDTHHMMSSZ-<project-slug>-<slug>.md` in `inbox\internal\`;
   frontmatter `category: internal`, `kind: analysis-report`, `project:` (bound
   workspace, `locationless` included), `question:`, `session:`, `captured:`,
   `agent: generic-analyst`, `list: true` when list-form, `status: new`; one file per
   artifact, never rewritten; the status lifecycle is every post's
   (`new → ingested → processed`).
4. §5: ingestion contract wording generalized ("posts", not only summaries).

**Administrator edits (§2):**

1. "are session summaries posted with `status: new`" → "are internal posts — session
   summaries and analysis artifacts — posted with `status: new`" (the pass ingests
   them uniformly; an artifact's log line captures what it is: title/question/project).
2. New bullet: the informal-items report line — the inbox root is the drop zone for
   producer-less documents; the pass lists informal items awaiting curation (count and
   names) so nothing sits silently; curation itself stays the second-brain skill's
   on-demand ad-hoc ingestion.

**Verification:** re-read both; the collector's §4 permission block untouched; the
administrator's pass flow unchanged in sequence.

**Commit 5:** `git add Tools/user/skills/virtual-session-collector/SKILL.md .agents/skills/virtual-administrator/SKILL.md`
→ `git commit -m "cs010: artifact-post contract and informal intake in transport/ingestion"`

---

### Task 6: Persona, roster, spawn flow, guide, gitignore

**Files:**

- Modify `Tools\user\agents\generic-analyst.md` (canonical — deploy in Task 8).
- Modify `Tools\user\agents\registry.md` (canonical — deploy in Task 8).
- Modify `.agents\skills\virtual-agent-bootstrap\SKILL.md` (repo-local).
- Modify `Tools\user\skills\virtual-minion-bootstrap\SKILL.md` (canonical — deploy in
  Task 8).
- Modify `Docs\virtual-agent-guide.md`.
- Modify `.gitignore`.

**Persona edits:**

1. Posture: "Nothing changes" gains its two authorized writes — (a) the artifact post
   at close (the authored deliverable, per the collector's artifact contract and the
   second-brain class contract), (b) scratch inside its own `temp\<session-ref>\`
   subfolder in the framework's host repo. Everything else stays untouched-world.
2. New section **The artifact at close** (the declared duty, pointer-not-copy): at
   analysis-close, when the output is bounded and decision-relevant (the optionality
   criterion — not every session earns one), author the analysis report in the session's
   temp subfolder, live-review it with the user (corrections fold in before it
   travels), and post it per `virtual-session-collector`'s artifact-post contract. The
   class contract (shape, lifecycle, immutability) is defined by the `second-brain`
   skill — this declaration does not restate it.
3. Binding note: the session's workspace binding is carried by the launch prompt —
   locationless when no workspace holds relevant context (the binding rule), and the
   binding is independent of the artifact duty (a locationless session is not expected
   to produce an artifact).

**Registry edit:** the `generic-analyst` row's Description gains the
artifact-at-close duty (keep the cell pipe-free — the gate splits on `|`).

**virtual-agent-bootstrap §5 step 4:** the location question gains the explicit
"no location" option on every spawn: chosen → no recent-workspaces memory update (the
memory is path-keyed and a locationless workspace has none), the launch prompt carries
the locationless binding (e.g. `The workspace binding is locationless - no repo
expected.`), and the minion's cwd defaults to the host repo. The offer frames the
choice in relevance terms (does this workspace hold relevant context for the work?).

**virtual-minion-bootstrap §4:** the binding verification gains the locationless
variant — when the launch prompt carries the locationless binding, verify "no repo
expected" instead of the git trio: report the locationless binding, the host-repo cwd,
and that no workspace path attribution applies; skip the repo-root/branch/worktree
verification (the work is not the cwd's).

**Guide edits:**

1. §6 "What's in it": the reference family — **Analysis reports**
   (`#reference/analysis-report`, optionally `#list`): authored once at an analysis
   close, refined for human and machine consumption, immutable after conversion; the
   vault copy lands at the next extraction run's tail (the live surface is the
   analyst's window). **Unfiled references** (`#reference/unfiled`): ad-hoc ingested
   documents, curated at intake — including items dropped at the inbox root. Repo notes
   retagged `#ea-entity/repo` in the text.
2. §7 path table: the `inbox\` row gains the informal drop zone (the inbox root takes
   informal documents; `inbox\internal\` takes framework posts).

**.gitignore:** `temp/` joins `.state/` under the runtime-state comment.

**Verification:** `Tools\scripts\verify-skills.ps1` — the reference-integrity gate must
stay GREEN (use backslash path forms in skill prose so the gate's forward-slash
reference pattern doesn't flag them); the registry gate passes (name/category
unchanged).

**Commit 6:** `git add Tools/user/agents/generic-analyst.md Tools/user/agents/registry.md .agents/skills/virtual-agent-bootstrap/SKILL.md Tools/user/skills/virtual-minion-bootstrap/SKILL.md Docs/virtual-agent-guide.md .gitignore`
→ `git commit -m "cs010: analyst duty, spawn-flow locationless option, guide family docs"`

---

### Task 7: CS validation pass

Run the CS's Validation checklist in place:

1. Harness green (done in Task 3 — re-run to confirm nothing regressed).
2. Idempotency + locationless + artifact shapes — covered by harness assertions; check
   the boxes.
3. `git status --porcelain -- brain` empty at this point (no conversion was run
   against the real vault).
4. `New-Item -ItemType Directory temp\cs010-check` → `git status --porcelain` shows
   nothing for it → remove the folder.
5. `pwsh Tools\scripts\verify-skills.ps1` → GREEN (canonical/home still in sync —
   deploys happen next, so mismatches are expected only AFTER Task 8 edits home; run
   now to confirm the repo-local skill edits didn't break the gate).

Check the Validation boxes in the CS.

**Commit 7:** `git add Docs/cs010-analysis-report.md`
→ `git commit -m "cs010: validation pass recorded"`

---

### Task 8: Deploys and the gate

Byte-copy (exact file copy, no transformation) the four edited canonicals to the home,
then verify:

```powershell
Copy-Item Tools\user\skills\virtual-session-collector\SKILL.md "$HOME\.agents\skills\virtual-session-collector\SKILL.md" -Force
Copy-Item Tools\user\skills\virtual-minion-bootstrap\SKILL.md "$HOME\.agents\skills\virtual-minion-bootstrap\SKILL.md" -Force
Copy-Item Tools\user\agents\generic-analyst.md "$HOME\.agents\agents\generic-analyst.md" -Force
Copy-Item Tools\user\agents\registry.md "$HOME\.agents\agents\registry.md" -Force
pwsh Tools\scripts\verify-skills.ps1
```

Expected: `Result: GREEN`.

**Commit 8:** none needed (home is outside the repo) — the gate receipt is recorded in
the CS's Validation boxes instead (check the verify-skills box).

---

### Task 9: Stage 5 — finish

Report the verification summary (harness, gate, git-clean checks, the CS's checked
boxes) and present the finishing options (`finishing-a-development-branch`): merge to
`main` directly (the cs009 D8 posture — no PR flow), merge + push, or hold. The close
(stage 6: fold into current-state docs, mark I-014 Done, delete the CS and plan with
the traceability line) runs after the merge decision.

---

## Execution notes

- The converter's dry-run against the real inbox/vault (Task 3 step 3) is read-only —
  `-DryRun` writes nothing; the real vault stays untouched until the next extraction
  run after merge, which self-applies the taxonomy (repo-note tags, index keys).
- The `second-brain` skill's own execution contract is untouched: the run never
  commits; the master commits the vault on main.
- The scratch permission (Manual procedure in the CS) is the user's config edit —
  not executed by this plan; it is called out in the finish report.
