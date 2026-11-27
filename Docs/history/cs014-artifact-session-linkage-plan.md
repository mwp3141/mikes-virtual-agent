# cs014 Implementation Plan — Artifact-path session linkage

> **For the executing session:** this plan is executed by the mission's own
> spawned minion (this session — the launch assigned implementation here;
> cs003 D12's dispatch model satisfied by the launch itself). The session
> routes internally per its SDLC table: `executing-plans` (batched with
> checkpoints) — the task set is small and sequential. TDD discipline per
> `test-driven-development`; `verification-before-completion` throughout.

**Goal:** every preserved artifact's reference note is always linked to the
session that created it, with exactly one contextual anchor — the analysis
report (set members, exclusively) or the workspace (standalone, the
analysis-report shape) — and the vault's one existing reference note gains
its missing session link by hand-patch.

**Architecture:** three surfaces change — the transport-post template
(`virtual-session-collector`) gains the `session:` field at authoring; the
converter (`convert-to-brain.ps1`) resolves it against the vault's session
records and applies the exclusive second-anchor rule via a set-membership
scan; the store contract (`second-brain`) records the link configuration.
The seam stays frontmatter-free. No migration mode (D3: hand-patch wins).

**Tech stack:** PowerShell 7 (converter + harness), Markdown skill
contracts, Obsidian vault (user-side acceptance).

**Standing postures this plan obeys:**
- **D14 (cs007):** vault (`brain\`) and inbox writes NEVER enter the commit
  series — the master commits them. Commit steps below stage only the named
  files; never `git add -A`.
- **The acceptance hold (2026-11-24):** acceptance is user-side (Obsidian).
  Stage 6 does not execute; the session ends at **delivered — awaiting user
  acceptance**, the hold recorded in the close-out.
- **Direct-to-main (cs009 D8):** the branch slug names the change; commits
  land on `main`.

---

### Task 1: The harness coverage — red

**Files:**
- Modify: `Tools\scripts\test-convert-to-brain.ps1` (fixture 10, new
  fixtures 13–14 after fixture 12, run-count assertions, reference-note
  assertions, index counts)

**Step 1: Update fixture 10 (set-member artifact, session recorded)**

In fixture 10's frontmatter (`artifact-20261122T100000Z-locationless-fixture-roster.md`),
insert after the `summary:` line:

```
session: sess-ccc
```

(`sess-ccc` is fixture 3's session id — it resolves to the vault note
`internal-20261121T110000Z-locationless`.) Fixture 12's analysis post
already claims `[[fixture-roster]]` in its `artifacts:` list — fixture 10's
note is the **set-member** case.

**Step 2: Add fixture 13 (standalone artifact, resolvable session)**

After fixture 12's `Write-Post` block:

```powershell
# 13. standalone artifact (cs014): unclaimed by any artifacts: list, session resolves
Write-Post "artifact-20261122T130000Z-fixtureproj-fixture-spec.md" @"
category: internal
kind: artifact
project: fixtureproj
session: sess-aaa
title: Fixture Spec
summary: A standalone fixture artifact carrying the analysis-report link shape.
captured: 2026-11-22T13:00:00.000Z
agent: opencode
status: new
"@ @"
FIXTURE SPEC - RAW CONTENT

1. one
2. two
"@
```

(`sess-aaa` resolves to `internal-20261120T100000Z-fixtureproj`.)

**Step 3: Add fixture 14 (standalone artifact, no session id)**

Immediately after fixture 13:

```powershell
# 14. standalone artifact with no session id: the session property is omitted
Write-Post "artifact-20261122T140000Z-locationless-fixture-note.md" @"
category: internal
kind: artifact
project: locationless
title: Fixture Note
summary: A standalone artifact whose post carries no session id; the property is omitted, never invented.
captured: 2026-11-22T14:00:00.000Z
agent: opencode
status: new
"@ @"
FIXTURE NOTE - RAW CONTENT

Nothing to link home.
"@
```

**Step 4: Update the run-count assertions**

- Run A (line ~287): `'artifact notes: 2 written, 0 skipped, 1 collision'`
  → `'artifact notes: 4 written, 0 skipped, 1 collision'` (four seam files
  write — the colliding fixture 11's seam file counts as a write; only its
  reference note collides)
- Run C (line ~300): `'artifact notes: 0 written, 2 skipped, 0 collisions'`
  → `'artifact notes: 0 written, 4 skipped, 0 collisions'`

**Step 5: Replace the reference-note assertions (set-member case)**

Replace the block at lines ~347–353 (fixture-roster assertions) — the
`workspace:` assertion and the closing `Assert-NotMatch ... session:` line
— with:

```powershell
Assert-NotMatch $rn '(?m)^workspace:' "set-member reference note carries no workspace (anchored via the analysis report)"
Assert-Match $rn 'session: "\[\[internal-20261121T110000Z-locationless\]\]"' "set-member reference note resolves its creating session"
```

(The `artifact:`, `source:`, H1, body, impostor assertions stay.)

**Step 6: Add the standalone-case assertions**

After the `$a12` block (line ~357):

```powershell
# cs014: the standalone reference note matches the analysis-report shape
$rs = Read-Note "fixture-spec.md"
Assert-Match $rs 'workspace: "\[\[fixtureproj\]\]"' "standalone reference note binds the workspace (analysis-report shape)"
Assert-Match $rs 'session: "\[\[internal-20261120T100000Z-fixtureproj\]\]"' "standalone reference note resolves its creating session"
Assert-Match $rs 'artifact: "\[\[artifact-20261122T130000Z-fixtureproj-fixture-spec\]\]"' "standalone reference note links its seam file"
$ru = Read-Note "fixture-note.md"
Assert-Match $ru 'workspace: "\[\[locationless\]\]"' "id-less standalone reference note still binds its workspace"
Assert-NotMatch $ru '(?m)^session:' "id-less artifact omits the session property (never invented)"
```

**Step 7: Update the index-count assertions**

- `- `artifact-summary`: 1` → `- `artifact-summary`: 3` (three reference
  notes: roster, spec, note)
- `- Artifacts: 2` → `- Artifacts: 4` (four seam files)

**Step 8: Run the harness — verify RED**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: **FAIL** on the new/changed reference-note assertions (the
converter still writes `workspace:` on the set member, never writes
`session:`) and the run-count assertions (3 written vs 2). The pre-existing
assertions still pass.

**Step 9: Commit (harness only)**

```powershell
git add Tools/scripts/test-convert-to-brain.ps1
git commit -m "cs014: the harness coverage (red) - the link-configuration fixtures and assertions"
```

---

### Task 2: The converter mechanism — green

**Files:**
- Modify: `Tools\scripts\convert-to-brain.ps1` (`New-ReferenceNote` ~L373,
  new `Get-ClaimedReferenceSlugs`, the seam pass ~L719, the artifact pass's
  session map hoisted)

**Step 1: Add the membership scan (after `Get-ReferenceNoteName`, ~L371)**

```powershell
function Get-ClaimedReferenceSlugs {
    # cs014: the set-membership scan - the reference-note slugs claimed by
    # an analysis report's artifacts: list, from this run's analysis posts
    # and the vault's existing analysis-report notes.
    $claimed = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($item in $artifactItems) {
        foreach ($a in (Get-FrontmatterListBlock $item.Raw "artifacts")) {
            if ($a -match '\[\[([^\]|]+)(\|[^\]]*)?\]\]') { [void]$claimed.Add($Matches[1].Trim()) }
        }
    }
    if (Test-Path -LiteralPath $vaultDir) {
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter *.md)) {
            $text = Get-Content -LiteralPath $f.FullName -Raw
            if ((Get-Tags $text) -notcontains "analysis-report") { continue }
            foreach ($a in (Get-FrontmatterListBlock $text "artifacts")) {
                if ($a -match '\[\[([^\]|]+)(\|[^\]]*)?\]\]') { [void]$claimed.Add($Matches[1].Trim()) }
            }
        }
    }
    return $claimed
}
```

**Step 2: Rewrite `New-ReferenceNote`**

Replace the body's property block (keep the authored-once comment, extend
it) — the property order becomes: tags → (`workspace:` standalone only) →
(`session:` when resolved) → `artifact:` → `source:` → `captured:`:

```powershell
function New-ReferenceNote {
    param($Item, $SessionLink, $IsSetMember)
    # The reference note (cs013; link configuration cs014): the knowledge
    # record for one preserved artifact. Always linked to the session that
    # created it (the resolved id; omitted when unresolvable, never
    # invented). One contextual anchor: a set member anchors exclusively
    # via its analysis report (no workspace); a standalone matches the
    # analysis-report shape (workspace + session). Authored-once - written
    # once, never rewritten by the mechanism. A missing value is omitted,
    # never invented.
    $p = $Item.Props
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - artifact-summary")
    if (-not $IsSetMember) { $lines.Add('workspace: "[[' + $Item.Project + ']]"') }
    if ($SessionLink) { $lines.Add('session: "[[' + $SessionLink + ']]"') }
    $seamBase = $Item.File -replace "\.md\z", ""
    $lines.Add('artifact: "[[' + $seamBase + ']]"')
    $src = if ($p.ContainsKey("source") -and $p["source"]) { $p["source"] } else { "$sourceRel/$($Item.File)" }
    $lines.Add("source: $src")
    if ($p.ContainsKey("captured") -and $p["captured"]) { $lines.Add("captured: $($p["captured"])") }
    $lines.Add("---")
    $lines.Add("")
    if ($p.ContainsKey("title") -and $p["title"]) { $lines.Add("# $($p["title"])"); $lines.Add("") }
    if ($p.ContainsKey("summary") -and $p["summary"]) { $lines.Add($p["summary"]) }
    return (($lines -join "`n") + "`n")
}
```

**Step 3: Hoist the session map and wire the seam pass**

Replace the seam-pass block (~L719–737) — build the vault session map once
before the seam pass (the session records are already written, so this
run's ids resolve), compute the claimed set, and pass both to the writer:

```powershell
# Artifact transport pass (cs013; link configuration cs014): kind:artifact
# posts preserve the raw content byte-identical in the seam and write one
# reference note each - before the analysis notes so same-run links
# resolve. The reference note is always linked to its creating session
# (the post's session id resolved against the vault's session records,
# omitted when unresolvable) and carries exactly one contextual anchor:
# a set member anchors exclusively via its analysis report (no workspace),
# a standalone matches the analysis-report shape. The seam filename is the
# identity binding and the idempotency check; a reference-note name
# collision reports loudly and never overwrites.
$seamWritten = 0; $seamSkipped = 0; $seamCollisions = 0
if ($seamItems.Count) {
    $seamDir = Join-Path $vaultDir "artifacts"
    New-Item -ItemType Directory -Force -Path $seamDir | Out-Null
    $sessionMap = Get-VaultSessionMap
    $claimed = Get-ClaimedReferenceSlugs
    foreach ($item in $seamItems) {
        $seamTarget = Join-Path $seamDir $item.File
        if (Test-Path -LiteralPath $seamTarget) { $seamSkipped++; continue }
        Set-Content -LiteralPath $seamTarget -Value $item.Body -NoNewline -Encoding utf8
        $seamWritten++
        $refName = "$(Get-ReferenceNoteName $item).md"
        $refTarget = Join-Path $vaultDir $refName
        if (Test-Path -LiteralPath $refTarget) {
            Write-Output "COLLISION: reference note $refName already exists - the artifact's slug is not unique; the note was not overwritten (seam file written)"
            $seamCollisions++
        } else {
            $sid = if ($item.Props.ContainsKey("session") -and $item.Props["session"]) { $item.Props["session"] } else { "" }
            $link = if ($sid -and $sessionMap.ContainsKey($sid)) { $sessionMap[$sid] } else { $null }
            $isSetMember = $claimed.Contains((Get-ReferenceNoteName $item))
            Set-Content -LiteralPath $refTarget -Value (New-ReferenceNote $item $link $isSetMember) -NoNewline -Encoding utf8
        }
    }
}
```

**Step 4: De-duplicate the artifact pass's map**

The analysis-note pass (~L741–755) builds its own `$sessionMap` — replace
its local build with the hoisted one: delete the line
`$sessionMap = Get-VaultSessionMap` inside `if ($artifactItems.Count) {`
and let the pass use the map already in scope. (When `$seamItems.Count`
is 0 the map is not built — restore the local build in that branch, or
hoist the call above both passes unconditionally; prefer the unconditional
hoist: one map, both passes.)

**Step 5: Run the harness — verify GREEN**

Run: `pwsh -NoProfile -File Tools\scripts\test-convert-to-brain.ps1`
Expected: `RESULT: ALL PASSED` (all assertions, including the new
set-member/standalone/id-less cases and the updated counts).

**Step 6: Commit**

```powershell
git add Tools/scripts/convert-to-brain.ps1
git commit -m "cs014: the converter mechanism (green) - session resolution and the exclusive second anchor"
```

---

### Task 3: The canonical skill contracts + gate

**Files:**
- Modify: `.agents\skills\second-brain\SKILL.md` (four sections)
- Modify: `Tools\user\skills\virtual-session-collector\SKILL.md` (the
  artifact-transport template)
- Deploy: `~\.agents\skills\virtual-session-collector\SKILL.md` (hash-verified)

**Step 1: `second-brain` — the reference-note record class**

In the record-class list, replace the frontmatter sentence of the
**reference note** bullet (the parenthetical listing `workspace:` as
non-null) with the link-configuration rule: always `session:` (a wikilink
resolved from the post's `session:` id against the vault's session
records; omitted when unresolvable, never invented); a **set member**
(slug in an analysis report's `artifacts:` list) links to the analysis
report exclusively — via the existing backlink mechanism, no reciprocal
property, **no `workspace:`**; a **standalone** artifact's link
configuration is identical to an analysis report's — `workspace:`
(derived from the post's `project:`, non-null, `[[locationless]]`
included) plus `session:`. Keep `artifact:`, `source:`, `captured:` and
the body sentence as-is. Mark the bullet `(cs013; link configuration
cs014)` and note the cs013-D2 amendment (the never-unanchored
  guarantee now belongs to the link configuration, not to a single
  property).

**Step 2: `second-brain` — the property-mapping reference-note bullet**

Replace the `**Reference notes**` bullet's property list to match the
record class: `session:` always (the resolution rule; `source:` never
consulted to resolve a session), the conditional `workspace:` (standalone
only — the cs014 amendment), `artifact:`, `source:`, `captured:`.

**Step 3: `second-brain` — the cross-reference convention**

In the first bullet's enumeration, add **"and on reference notes
(cs014)"** to the `session:` clause and note the chain completing:
session → analysis → reference → seam.

**Step 4: `second-brain` — the artifact-transport converter contract**

In the artifact-transport section's Output bullet, add a following bullet:
**The reference note's link configuration (cs014)** — the session map is
built before the seam pass so this run's session records resolve; the
membership scan covers this run's analysis posts plus the vault's existing
analysis-report notes; claimed → no `workspace:`; unclaimed → the
standalone shape; undeterminable → standalone (never unanchored). Extend
the Authored-once bullet: membership is evaluated once, at write time — a
later claim does not rewrite an existing note.

**Step 5: `virtual-session-collector` — the transport template**

In the artifact-transport post's frontmatter block, insert after the
`summary:` line:

```yaml
session: <the producing session's id - omit when unknown (cs014)>
```

Add one line below the bullets: the field feeds the reference note's
always-on session link (resolved against the vault's session records);
omit when unknown — never invented.

**Step 6: Home re-deploy (hash-verified) + gate**

```powershell
Copy-Item Tools\user\skills\virtual-session-collector\SKILL.md "$HOME\.agents\skills\virtual-session-collector\SKILL.md" -Force
pwsh -NoProfile -File Tools\scripts\verify-skills.ps1
```

Expected: `Result: GREEN` (the content-normalized hash parity proves the
re-deploy).

**Step 7: Commit**

```powershell
git add .agents/skills/second-brain/SKILL.md Tools/user/skills/virtual-session-collector/SKILL.md
git commit -m "cs014: the store contract and the collector contract carry the link configuration"
```

---

### Task 4: The vault hand-patch (never committed) + validation receipt

**Files:**
- Modify: `brain\ashleydirect-repo-inventory.md` (frontmatter only) —
  **stays out of every commit (D14); the master commits it**

**Step 1: The hand-patch (D3)**

In `brain\ashleydirect-repo-inventory.md`, insert one line immediately
after the `workspace: "[[locationless]]"` line:

```
session: "[[internal-20261123T193733Z-locationless-generic-analyst]]"
```

Nothing else in the note changes (the user's direction: the session
relationship is broke and only that; no artifact synthesized).

**Step 2: Verify the patch**

```powershell
Select-String -Path brain\ashleydirect-repo-inventory.md -Pattern '^session:|^workspace:|^artifact:|^source:'
```

Expected: `workspace`, `session`, `artifact`, `source` — the case-2
(standalone) shape, `session` pointing at the analyst session record.

**Step 3: Idempotence on the real vault**

```powershell
pwsh -NoProfile -File Tools\scripts\convert-to-brain.ps1 -DryRun
```

Expected: the reference note reports SKIP (authored-once — the patched
line is never rewritten); no other surprise in the plan.

**Step 4: The live validation receipt**

Confirm (and record in the CS's Validation section): the harness passed;
the hand-patch verified; the gate GREEN; the DryRun plan shows no
reference-note rewrite. Vault and inbox untouched by the commit series —
verify with `git status --short` (only `Docs\`, `Tools\`, `.agents\` paths
staged/committed by this series).

---

### Task 5: The CS sync + the hold

**Files:**
- Modify: `Docs\cs014-artifact-session-linkage.md` (checklists only)

**Step 1: Sync the CS checklists** to the implemented state (stage 4's
in-flight rule): check every implemented item; leave the Docs (at merge)
items unchecked (stage 6 does not execute).

**Step 2: Commit**

```powershell
git add Docs/cs014-artifact-session-linkage.md
git commit -m "cs014: the CS checklists synced to the implemented state (awaiting user acceptance)"
```

**Step 3: End at the hold.** The close-out (via `virtual-session-collector`)
reports **delivered — awaiting user acceptance**: the user's Obsidian test
is the acceptance criterion; the master's admin pass executes the close on
the receipt. This session does not execute stage 6.
