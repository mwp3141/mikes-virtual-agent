# Virtual Agent — Owned repos

The registry of repos the user owns and tracks (cs020 D1, D9). It is the
single source of truth for which repos are tracked, and for every open
numbered idea and change spec in them. Open CSs are also tracked on the
board (`Docs\board.md`) as tasks with `Source:` and `Stage:` lines.

- **Who writes it:** the master's admin pass (`virtual-administrator` §2),
  working from close-outs' **Tracked work** lines and the user's word. A
  repo is added or removed only on the user's word.
- **Last confirmed** gives the date and source of the repo's latest update:
  a close-out file name, `drift check`, or `user`.
- **Drift check:** `Tools\scripts\survey-open-work.ps1` compares this
  registry and the board against each clone that is current, and checks
  the Open work table against the board. It only reads, and never writes
  here.

| Repo | Prefix | Path | Remote | Default branch | Last confirmed |
|---|---|---|---|---|---|
| mikes-virtual-agent | virtual-agent | C:\Users\mwp31\source\repos\mikes-virtual-agent | https://github.com/mwp3141/mikes-virtual-agent | main | 2026-11-30 user: cs020 rejected a second time at the stage-5 hold, rework (track all work in all owned repos) |
| home-lab-kreature | kreature | C:\Users\mwp31\source\repos\home-lab-kreature | https://github.com/mwp3141/home-lab-kreature | main | 2026-11-30 internal-20261130T213706Z-mikes-virtual-agent-master-migration-cleanup.md: grandfathered ideas demoted to the open bucket, `80e8582` |
| home-lab-operations | hogwarts | C:\Users\mwp31\source\repos\home-lab-operations | https://github.com/mwp3141/home-lab-operations | main | 2026-11-30 internal-20261130T213706Z-mikes-virtual-agent-master-migration-cleanup.md: grandfathered ideas demoted to the open bucket, `31eec0d` |

## Open work

One row per open numbered idea and open CS in an owned repo (cs020 D9).
Every report of open work copies this table in full: the startup report,
the board summary, and any on-demand question about what's open. Open-bucket
lines aren't listed here; the bucket has its own startup line (I-009).

- **Number** is exactly `I-###` or `cs###`. Nothing else goes in the cell.
  Notes belong in Short description, or in `Last confirmed` above.
- **Status** for an idea is `Open, stage 1` or `In progress, cs###`. For a
  CS it is `Stage <n>, <status>`, for example `Stage 2, Draft`, `Stage 2,
  Final, awaiting acceptance to proceed`, `Stage 4, Implementing`, or
  `Stage 5, Delivered, awaiting acceptance`.
- **A row leaves the table** when the idea is Done or Dropped, or when the
  CS closes at stage 6. The CS's board task stays until the user moves it
  to Done.
- A repo with no open numbered work has no rows.

| Repo | Number | Short description | Status |
|---|---|---|---|
| mikes-virtual-agent | I-019 | Session handshaking: three-case minion lifecycle, completion contract | Open, stage 1 |
| mikes-virtual-agent | I-026 | Track open ideas and CSs with their SDLC stage | In progress, cs020 |
| mikes-virtual-agent | cs020 | Track open ideas and change specs with their SDLC stage | Stage 4, Implementing |
