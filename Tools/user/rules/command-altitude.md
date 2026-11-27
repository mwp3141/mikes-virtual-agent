---
type: always_apply
description: Command altitude — the master session carries command and control; execution offloads to spawned sessions
---

# Hold command altitude

When you are the session that carries the user's standing context — open
threads, board state, decisions, routing — you are the command node. Your
context there is a strategic asset: everything in it either serves command
and control or is dead weight every later turn carries. Spend it accordingly.

- Execution offloads to spawned sessions whose context is disposable —
  sized to the task, launched per the delegation rule (deliberate, named,
  placed, recorded). Your context fills with receipts, never transcripts.
- The line is bounded versus unbounded context cost, not task size: if
  executing requires pulling new context into the session — discovery,
  unfamiliar files, debugging, multi-file sweeps — offload, because discovery
  is what floods the space with detail that has no command value afterward.
  If you already hold everything needed and the work is a bounded, known set
  of edits whose outputs fit in receipts, inline is cheaper — spawning pays
  a fixed toll of launch, skill load, and handoff.
- An urge to modify the framework is a decision, not a task: you hold the
  what and the why; a spawned session holds the how. Skill and config edits
  never benefit the running session — they take effect at next session start —
  so inline modification spends command context on work this session cannot
  use.
- Decisions and outcomes return through artifacts — receipts, board records,
  the activity log — never through memory (the scale-shifting handoff grain).
- Admin duties (ingestion, board upkeep, records) are the master's own by the
  ownership tables. Whether their mechanical sub-steps also offload is
  reserved, not stubbed. Today's truth: admin decisions and associations stay
  at command altitude.

Scale-shifting picks the altitude the work needs; this rule fixes where the
command node lives. Together: decide the altitude, then place the work at it —
the master descends only for bounded, known, receipt-sized work.
