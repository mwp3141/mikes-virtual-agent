---
tags:
  - session-record
project: home-lab-operations
session: minion-generic-developer-2026-11-28-9
captured: 2026-11-29T00:42:20.078Z
agent: claude-code
source: inbox/internal/processed/internal-20261129T004220Z-home-lab-operations-minion-generic-developer.md
workspace: "[[home-lab-operations]]"
---


# Session summary — portable-sdlc migration of home-lab-operations

## Request

- Reorganize the ideas doc and the change spec history to match `portable-sdlc`
  (the repo was developed under the precursor basic-sdlc/basic-docs process),
  then report the open CSs.
- Re-author cs001 as if it had been generated under `portable-sdlc`, align the
  SDLC materials, and stop when the CS is ready to grill. `home-lab-kreature` is
  owned and will get the same migration next.
- Commit, push, open a PowerShell tab, then close out.

## Work performed

- Launch check: repo `home-lab-operations`, branch `next-gen`, worktree clean.
  Persona `generic-developer`; `portable-sdlc` and `portable-docs` loaded.
- `Docs/hogwarts-ideas.md`:
  - New `portable-sdlc` intro.
  - `**Open**` markers on the grandfathered open ideas (I-002…I-004, I-007,
    I-009…I-014).
  - Standard I-008 In-progress marker.
  - Empty `## Candidates` section.
  - I-001 and I-005 given `✅ Implemented <date>`, worded "pre-CS convention,
    no CS" (2026-08-24 and 2026-07-25).
  - I-006 Dropped reason shortened to one line.
  - I-014 reference changed from `cr001` to `cs001`.
- `Docs/history/README.md`: new closed-change archive index, which is empty
  because there are no closed CSs. Git holds a deleted `Docs/cr001-next-gen.md`
  (commit 961206c). It is a pre-rename copy of cs001, not a separate closed CS,
  so it was deliberately not materialized.
- `Docs/cs001-next-gen.md`: re-authored to the `portable-docs` CS structure.
  - Status set to Draft, with a callout that MVP code was written under the
    precursor before the CS was Final.
  - Sources section added.
  - Kreature dependencies moved under Owned dependencies → home-lab-kreature,
    with a status column. kreature cs002 re-verified 2026-11-28: Final, not
    implemented, no PR.
  - External dependencies section added: none.
  - Cross-repo source-control table added to Sequencing.
  - Decisions table limited to Decided/Open, with the mixed rows split out.
  - Open questions merged into one numbered list (1–21), resolved items marked
    in place.
  - New Acceptance section holding a proposal marked Open, plus new Q21.
  - Every R/K/Q/step number cited by kreature cs002 kept stable; a
    `#kreature-dependencies` anchor kept.
- `utilities/{windows,ubuntu}/test-public-ip.*`: comment references changed
  from `cr001` to `cs001`. Comments only; the ps1 keeps its BOM.
- Committed `72a9234` "Conform ideas and cs001 to portable-sdlc." on `next-gen`
  and pushed it (`52c692d..72a9234`).
- Opened a PowerShell tab on the repo (`wt -w 0 nt`).

## Decisions

- cs001 status set to Draft rather than Implementing, to match the methodology:
  it has open questions and no Acceptance section. The MVP code already
  committed is recorded as checked Implementation items. The user may override
  this choice.
- The deleted pre-rename `cr001` was not archived as history.
- The Acceptance section is a labelled proposal (user-side acceptance per
  phase), not a decision. Settling it is Q21.

## Board items

- None touched or created.

## Follow-ups

- **Kreature migration** in a separate minion bound to `home-lab-kreature`:
  - The ideas doc, `docs/history/` index, and cs002, converted the same way
    (add a Sources section).
  - cs002 has no Acceptance section. Settle it together with hogwarts cs001
    Q21, which decides whether cs002's merge gate is "MVP validation passes" or
    "the user accepts MVP".
- **Grill cs001 to Final**:
  - Q4, Q5, Q6, Q9, Q10, Q20 (Public phase) and Q21 (acceptance).
  - Then the user's accepted-to-proceed word, then `writing-plans` writes
    `cs001-next-gen-plan.md`.
  - The pre-window `hostIP` check is still an MVP manual procedure.
- **Framework bug, `mikes-virtual-agent`**: `Tools\scripts\materialize-history.ps1
  -IndexOnly` crashes on an empty archive. Under StrictMode, `$files.Count` is
  read on `$null` because `$files` is not wrapped in `@(...)`. The index was
  written by hand in the script's output format instead.

## Open questions

- I-008's body in the ideas doc is stale: it still lists the NGINX approach and
  questions that cs001 has since resolved. It was left alone because the user
  owns the ideas doc; trimming it is offered, not done.
- None of cs001's open questions block kreature cs002. Only Q21 touches cs002,
  through its merge gate. Q9 (new public Kreature apps) or Q20 (a limit inside
  LiteLLM) could each create a future K requirement.
