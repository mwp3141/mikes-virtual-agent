# Virtual Agent — Owned repos

The registry of repos the user owns and tracks (cs020 D1). It is the single
source of truth for which repos' open ideas and change specs are tracked,
and for each repo's stage-1 ideas. Open CSs are tracked on the board
(`Docs\board.md`) as tasks with `Source:` and `Stage:` lines. This registry
holds the repo list and each repo's stage-1 line.

- **Who writes it:** the master's admin pass (`virtual-administrator` §2),
  working from close-outs' **Tracked work** lines and the user's word. A
  repo is added or removed only on the user's word.
- **Stage 1** lists the repo's open numbered ideas that no CS addresses
  (`portable-sdlc` stage 1). An idea leaves the line when a CS addresses it,
  or when it is Done or Dropped.
- **Last confirmed** gives the date and source of the row's latest update:
  a close-out file name, `drift check`, or `user`.
- **Drift check:** `Tools\scripts\survey-open-work.ps1` compares this
  registry and the board against each clone that is current. It only reads,
  and never writes here.

| Repo | Prefix | Path | Remote | Default branch | Stage 1 | Last confirmed |
|---|---|---|---|---|---|---|
| mikes-virtual-agent | virtual-agent | C:\Users\mwp31\source\repos\mikes-virtual-agent | https://github.com/mwp3141/mikes-virtual-agent | main | 1 open — I-019 | 2026-11-30 seed (this working tree; the guard skipped it as dirty) |
| home-lab-kreature | kreature | C:\Users\mwp31\source\repos\home-lab-kreature | https://github.com/mwp3141/home-lab-kreature | main | 10 open — I-001, I-004, I-005, I-006, I-008, I-013, I-015, I-017, I-018, I-019 | 2026-11-30 drift check |
| home-lab-operations | hogwarts | C:\Users\mwp31\source\repos\home-lab-operations | https://github.com/mwp3141/home-lab-operations | main | 10 open — I-002, I-003, I-004, I-007, I-009, I-010, I-011, I-012, I-013, I-014 | 2026-11-30 drift check |
