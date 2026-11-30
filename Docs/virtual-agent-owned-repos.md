# Virtual Agent — Owned repos

The registry of repos the user owns and tracks (cs020 D1, D9). It is the
single source of truth for which repos are tracked, and for every open
item in them: numbered ideas, change specs, Candidates and bucket lines
(cs020 D11). Open CSs are also tracked on the
board (`Docs\board.md`) as tasks with `Source:` and `Stage:` lines.

- **Who writes it:** the master's admin pass (`virtual-administrator` §2),
  working from close-outs' **Tracked work** lines and the user's word. A
  repo is added or removed only on the user's word.
- **Last confirmed** gives the date and source of the repo's latest update:
  a close-out file name, `drift check`, or `user`.
- **Last swept** is the date of the repo's last bucket sweep, from its
  ideas doc's `Last swept:` line, or `never` (cs020 D11). The startup
  report gives one bucket line per repo from it.
- **Drift check:** `Tools\scripts\survey-open-work.ps1` compares this
  registry and the board against each clone that is current, and checks
  the Open work table against the board. It only reads, and never writes
  here.

| Repo | Prefix | Path | Remote | Default branch | Last swept | Last confirmed |
|---|---|---|---|---|---|---|
| mikes-virtual-agent | virtual-agent | C:\Users\mwp31\source\repos\mikes-virtual-agent | https://github.com/mwp3141/mikes-virtual-agent | main | 2026-11-27 | 2026-11-30 user: cs020 rejected a second time at the stage-5 hold, rework (track all work in all owned repos) |
| home-lab-kreature | kreature | C:\Users\mwp31\source\repos\home-lab-kreature | https://github.com/mwp3141/home-lab-kreature | main | never | 2026-11-30 cs020 D11 seed (guarded clone, clean on main = origin): 10 bucket lines, 2 Candidates |
| home-lab-operations | hogwarts | C:\Users\mwp31\source\repos\home-lab-operations | https://github.com/mwp3141/home-lab-operations | main | never | 2026-11-30 cs020 D11 seed (guarded clone, clean on main = origin): 11 bucket lines, 1 Candidate |

## Open work

One row per open item in every owned repo (cs020 D9, D11): each open
numbered idea, CS, Candidate, and bucket line. Every report of open work
copies this table in full: the startup report, the board summary, and any
on-demand question about what's open.

- **Number** is exactly `I-###`, `cs###`, `Candidate`, or `Bucket`. Nothing
  else goes in the cell. Notes belong in Short description, or in
  `Last confirmed` above.
- **Status** for an idea is `Open, stage 1` or `In progress, cs###`. For a
  CS it is `Stage <n>, <status>`, for example `Stage 2, Draft`, `Stage 2,
  Final, awaiting acceptance to proceed`, `Stage 4, Implementing`, or
  `Stage 5, Delivered, awaiting acceptance`. A Candidate is `Candidate,
  stage 1`. A bucket line is `Bucket, captured <date>`, or `Bucket, applied,
  awaiting sweep` once it's applied ad hoc (✅) but not yet swept.
- **Short description** for a Candidate is its heading. For a bucket line
  it is the line's bold title.
- **A row leaves the table** when the idea is Done or Dropped, when the
  CS closes at stage 6, or when a Candidate or bucket line is promoted to
  `I-###`, dropped, or removed at a sweep. The CS's board task stays until the user moves it
  to Done.
- A repo with no open work has no rows.

| Repo | Number | Short description | Status |
|---|---|---|---|
| mikes-virtual-agent | I-019 | Session handshaking: three-case minion lifecycle, completion contract | Open, stage 1 |
| mikes-virtual-agent | I-026 | Track open ideas and CSs with their SDLC stage | In progress, cs020 |
| mikes-virtual-agent | cs020 | Track open ideas and change specs with their SDLC stage | Stage 4, Implementing |
| mikes-virtual-agent | Bucket | Grill deferrals to Followers | Bucket, applied, awaiting sweep |
| mikes-virtual-agent | Bucket | Clear inherited Claude environment | Bucket, applied, awaiting sweep |
| mikes-virtual-agent | Bucket | Host, Cluster, Namespace entities | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Per-client virtual keys | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Gateway rules and persona injection | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Library and skills MCP | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Per-model performance monitoring | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | vLLM model cache cleanup | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Ollama disk preflight and cleanup | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Codebase RAG | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Helm lint in CI | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | Optional vLLM benchmarking NodePort | Bucket, captured 2026-11-30 |
| home-lab-kreature | Bucket | vLLM hf.token secrets convention | Bucket, captured 2026-11-30 |
| home-lab-kreature | Candidate | Fix OpenCode Desktop's KREATURE_API_KEY pickup | Candidate, stage 1 |
| home-lab-kreature | Candidate | Revisit the OpenCode small_model choice | Candidate, stage 1 |
| home-lab-operations | Bucket | Delete hogwarts-root key pair | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | SMB storage class for k8s | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | Resources share mapped as R: | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | WSL distro on JUPITER | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | GPU and node monitoring | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | VLAN 10 internal network | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | OPNsense config backup | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | Guest WiFi isolation VLAN 60 | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | Network-wide DNS ad blocking | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | SQL Server on JUPITER | Bucket, captured 2026-11-30 |
| home-lab-operations | Bucket | Edge patching and upgrades | Bucket, captured 2026-11-30 |
| home-lab-operations | Candidate | Public edge: expose cybertotem.net | Candidate, stage 1 |