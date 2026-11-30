# Attention list

Last refreshed: 2026-11-30T03:04:00Z (UTC) · user-directed items only

## Review

- **cs019 delivered — awaiting your acceptance** — session-bound workstation sync (I-025), commit `0321bba` on main. The receipt cycle is complete: the claim (`a96b6ff`) and the depart push (`6133796`) both landed, and this session's pull and claim (`55ae1fd`) worked too. Once you accept, the admin pass runs the stage-6 close (arose 2026-11-28; internal-20261129T000654Z)
- **cs017 closed without a user-side acceptance hold** — the I-023 minion (minion-generic-developer-2026-11-27-3) recorded Q6 "the minion's own verification closes the work" and ran stage 6 itself (commit `4493df4`, I-023 Done). That skips the portable-sdlc stage-5 acceptance hold. Confirm the close stands, or reopen it for your review (arose 2026-11-27; internal-20261127T192939Z)

## Decide

- **T-001 OPNsense credential exposure (home-lab-operations)** — `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. Decide between a CS and an immediate operational fix (history rewrite or accept, rotate the root password, regenerate certs, gitleaks scan). Tracked as T-001 (Up Next) (arose 2026-11-27; analysis-20261127T173937Z)
- **hogwarts cs001 open questions from execution** — (1) the CS MVP validation expects 404 from `http://192.168.10.8` with `Host: apps.hogwarts`, but the `web` catch-all answers 308 first, and the plan checks the 404 on `websecure` instead: should the CS line be amended? (2) the egress NetworkPolicy's ClusterIP rule `10.152.183.1:443` is not in the CS egress table: keep it? (Task 1 review). Both asked in the cs001 minion session (arose 2026-11-29; internal-20261130T005547Z)
- **The stale I-008 body trim in hogwarts-ideas.md** — offered, not done (arose 2026-11-29; internal-20261129T004220Z)
- **Bucket-line scope** — "Track open ideas and CSs" is captured for this repo only. Should it be framework-wide? (arose 2026-11-29; internal-20261129T005301Z)
- **portable-sdlc first-test findings** — five frictions from cs017 are still live: branch-pinned CS naming; the shared dirty worktree (commit/stash before launch, or worktrees); broken `materialize-history.ps1 -IndexOnly`, now confirmed in three ways (it rewrites every Departed date, `$files.Count` throws under StrictMode on an empty or single-file archive so it needs `@()`, and the case-sensitive `Docs/` pathspec misses a lowercase `docs/`), so the two 2026-11-29 minions wrote their history indexes by hand; `virtual-administrator` §6 still says "delete" the CS and plan (portable-sdlc says move to `Docs\history\`); and owning skills skipped for receipt-sized work. Which should go into the bucket? Nothing is captured without your word (arose 2026-11-27; internal-20261127T194143Z, internal-20261129T004954Z)
- **I-011 dropped, I-019 annotated** — the agent dropped I-011 (AshleyCode upgrade) and added a migration note to I-019 on its own reading. Confirm or redirect (arose 2026-11-27)
- **Dual-runtime idea** — capture the proposed numbered idea (per-runtime instructions/permissions, runtime-neutral launcher, pwsh 7 profile gap)? cs018 already moved the skills to `~\.agents\skills\` (junctioned), so it no longer overlaps that work. Not captured without your word (arose 2026-11-27)

## Act

- **Restart Windows Terminal** — the Terminal process has been running since 16:40 and hands every new tab the environment it started with, from before kubectl/helm were installed (machine PATH, 17:58 and 18:08). Close all Terminal windows and reopen them. Until then, minion launches reload PATH, KUBECONFIG and KREATURE_API_KEY from the registry (arose 2026-11-29; internal-20261130T005913Z)
- **cs001 and cs002 plan handoffs (H1/H2)** — both plans are accepted to proceed and executing (`-8` on cs001 head `978e28a`, `-9` on cs002 head `2a51ff0`). H1: copy the saturn and ganymede kubeconfigs to this workstation and merge them (tooling is shared, whichever plan runs first does it). H2: set `KREATURE_API_KEY` (a LiteLLM virtual key, never the master key) in the user environment. Leg 2, migrating your two clients, is one receipt that accepts both CSs (arose 2026-11-29; internal-20261130T005547Z, internal-20261130T005913Z)

- **Set up the other two workstations** — each needs PowerShell 7, git and Claude Code installed, the repo cloned, and `Tools\scripts\setup-workstation.ps1` run once. The first `runagent` there is the cross-host test of the cs019 sync (arose 2026-11-28; internal-20261128T141534Z)
- **Grant cross-project inbox access** — add `permissions.additionalDirectories` (this repo's `inbox` and `logs`, and `~\.agents`) to `~\.claude\settings.json`. The agent's own write was denied as a self-grant, and the setting is still absent. The exact JSON is in `Docs\profile-change-log.md`'s pending row and `virtual-session-collector` §4 (arose 2026-11-27)
