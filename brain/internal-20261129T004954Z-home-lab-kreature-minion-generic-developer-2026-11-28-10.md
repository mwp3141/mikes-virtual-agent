---
tags:
  - session-record
project: home-lab-kreature
session: minion-generic-developer-2026-11-28-10
captured: 2026-11-29T00:49:54.536Z
agent: claude-code
source: inbox/internal/processed/internal-20261129T004954Z-home-lab-kreature-minion-generic-developer-2026-11-28-10.md
workspace: "[[home-lab-kreature]]"
---


# home-lab-kreature - portable-sdlc conformance (minion-generic-developer-2026-11-28-10)

## Request

Repeat on home-lab-kreature the migration to portable-sdlc that was performed
on home-lab-operations (its commit 72a9234, "Conform ideas and cs001 to
portable-sdlc"); then commit and push.

## Work performed

Bound to home-lab-kreature, branch `next-gen`, clean at launch (HEAD 4172f88).
home-lab-operations was read only, as the reference.

- `docs/kreature-ideas.md`: added a portable-sdlc intro stating that
  I-001…I-019 keep their numbers (grandfathered). Added **Open** markers to
  the 10 open ideas and an empty **Candidates** section. Done entries I-009,
  I-011, I-014 and I-016 now carry `**✅ Done 2026-10-22** (cs001, ...)`,
  replacing the retired "✅ Implemented in cs001" shape; their detail is kept
  as **Outcome:** notes. The Dropped entries I-002 and I-003 now read
  "Dropped — superseded by hogwarts cs001".
- `docs/cs002-next-gen.md`: added a **Sources** section (I-010; no board
  tasks) and a proposed user-side **Acceptance** section with Q4, aligned
  with `hogwarts cs001` Q21. The status went from Final back to **Draft**
  pending Q4. The README-tree item in the at-merge docs checklist is checked
  off, because it was applied early.
- `README.md`: the repo-tree comment for `docs/history/` now says closed
  change specs (`cs###-*.md`).
- `docs/history/README.md`: new archive index with the cs001 row (departed
  2026-11-03), written by hand in the script's format.
- Commit `fd035b2` "Conform ideas and cs002 to portable-sdlc.", pushed to
  origin/next-gen (4172f88..fd035b2).

## Decisions

- cs002 went back to Draft because it had no settled Acceptance section. The
  portable-sdlc stage-2 rule makes Acceptance a precondition for Final. This
  mirrors how home-lab-operations cs001 handles its Q21.

## Board items

None touched or created.

## Follow-ups

- Framework: `Tools\scripts\materialize-history.ps1 -IndexOnly` failed again.
  This adds detail to the breakage the cs017 addendum already reported. With
  a single archive file, `$files.Count` throws under StrictMode (wrap it in
  `@()`). The departed-date lookup uses the case-sensitive git pathspec
  `Docs/<name>`, which misses repos with a lowercase `docs/`, such as
  kreature.
- home-lab-kreature uses the large-project layout but has no
  `kreature-operations.md`. Noted only; nothing captured.

## Open questions

- **Awaiting the user's acceptance:** kreature cs002 Q4 (Acceptance
  criteria). Accepting it returns cs002 to Final, and the user's acceptance
  to proceed then gates the plan.
