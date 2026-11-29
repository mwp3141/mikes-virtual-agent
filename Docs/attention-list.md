# Attention list

Last refreshed: 2026-11-29T00:09:00Z (UTC) · user-directed items only

## Review

- **cs019 delivered — awaiting your acceptance** — session-bound workstation sync (I-025), commit `0321bba` on main, not pushed. The receipt is one real master cycle: startup pulls and pushes the claim, then `goodbye` pushes the depart commit and clears the lock. On the receipt, the admin pass runs the stage-6 close (arose 2026-11-28; internal-20261129T000654Z, not yet ingested)

- **my-movies-database cs001 at Final — awaiting your acceptance to proceed** — `docs/cs001-movie-crud-ganymede.md` on branch `movie-crud-ganymede` (movie CRUD endpoints + GANYMEDE deployment cloned from kreature's pattern). The Final revision is uncommitted. On your word the planning step (writing-plans) and a spawned execution minion follow (arose 2026-11-28; internal-20261128T210033Z)

- **Aaron Rodgers analysis report not live-reviewed** — minion-generic-analyst-2026-11-28-2 posted at your `goodbye` without the draft review. Read it when convenient (best season: 2011; 4 corrections to the from-memory summary). Optional: delete the git-ignored scratch folder temp\minion-generic-analyst-2026-11-28-2\ (arose 2026-11-28; analysis-20261128T201500Z)

- **cs017 closed without a user-side acceptance hold** — the I-023 minion (minion-generic-developer-2026-11-27-3) recorded Q6 "the minion's own verification closes the work" and ran stage 6 itself (commit `4493df4`, I-023 Done). That skips the portable-sdlc stage-5 acceptance hold. Confirm the close stands, or reopen it for your review (arose 2026-11-27; internal-20261127T192939Z)

## Decide

- **T-001 OPNsense credential exposure (home-lab-operations)** — `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. Decide between a CS and an immediate operational fix (history rewrite or accept, rotate the root password, regenerate certs, gitleaks scan). Tracked as T-001 (Up Next) (arose 2026-11-27; analysis-20261127T173937Z)
- **portable-sdlc first-test findings** — five frictions from cs017 are still live: branch-pinned CS naming, the shared dirty worktree (commit/stash before launch, or worktrees), broken `materialize-history.ps1 -IndexOnly` (rewrites every Departed date; cs018's close had to edit the index by hand), `virtual-administrator` §6 still says "delete" the CS and plan (portable-sdlc says move to `Docs\history\`), and skipped owning skills for receipt-sized work. The sixth (the silent ashley-standards skip) went away when cs018 retired ashley-standards. Which should go into the bucket? Nothing is captured without your word (arose 2026-11-27; internal-20261127T194143Z)
- **home-lab-kreature Ollama models don't fit together** — the 2026-11-28 analysis worked out (not yet observed) that the selected pair, Qwen3-14B and DeepSeek-Coder-6.7B, needs about 27-36 GB against the A4500's 20 GB at the 32k global context, which means eviction thrash or CPU offload. Next steps proposed: an `/api/ps` check under load, then a `num_ctx` cap on DeepSeek. Track it as a board task, or leave it in the report? (arose 2026-11-28; analysis-20261128T195933Z)
- **I-011 dropped, I-019 annotated** — the agent dropped I-011 (AshleyCode upgrade) and added a migration note to I-019 on its own reading. Confirm or redirect (arose 2026-11-27)
- **Dual-runtime idea** — capture the proposed numbered idea (per-runtime instructions/permissions, runtime-neutral launcher, pwsh 7 profile gap)? cs018 already moved the skills to `~\.agents\skills\` (junctioned), so it no longer overlaps that work. Not captured without your word (arose 2026-11-27)

## Act

- **my-movies-database → home-lab-operations companion CS** — reserve `192.168.10.7:30080` for `mmdb-api` in the hogwarts port registry and record the NodePort exception to hogwarts cs001. It needs a secondary CS on branch `movie-crud-ganymede`, written by a minion working inside home-lab-operations, and it must land before the first `deploy-api.ps1`. Spawn it when ready (arose 2026-11-28; internal-20261128T210033Z)
- **Install mmdb tooling on this workstation** — Python 3.12, Docker, kubectl, Helm are missing. The mmdb tests, image build and manifests are unverified until they're installed (arose 2026-11-28; internal-20261128T210033Z)

- **Set up the other two workstations** — each needs PowerShell 7, git and Claude Code installed, the repo cloned, and `Tools\scripts\setup-workstation.ps1` run once; the first `pullagent` there is the sync In path's first live test (arose 2026-11-28; internal-20261128T141534Z)
- **home-lab-operations portable migration strategy awaits approval** — the -7 minion ended before you approved; no files changed. Strategy: (1) annotated tag `cs001-precursor` on 52c692d, (2) migrate `hogwarts-ideas.md` to the portable format, (3) rewrite cs001 (Sources, Owned/External dependencies, Acceptance, struck-in-place questions, `cr001` script comments). Open: add a Buckets section to the ideas doc? push the tag to origin? Approve to have a new minion pick it up from internal-20261127T231635Z (arose 2026-11-27)
- **Grant cross-project inbox access** — add `permissions.additionalDirectories` (this repo's `inbox` and `logs`, and `~\.agents`) to `~\.claude\settings.json`. The agent's own write was denied as a self-grant, and the setting is still absent as of 23:01Z. The exact JSON is in `Docs\profile-change-log.md`'s pending row and `virtual-session-collector` §4 (arose 2026-11-27)
