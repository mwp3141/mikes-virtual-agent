# Attention list

Last refreshed: 2026-11-27T19:55:00Z (UTC) · user-directed items only

## Review

- **cs017 closed without a user-side acceptance hold** — the I-023 minion (minion-generic-developer-2026-11-27-3) recorded Q6 "the minion's own verification closes the work" and ran stage 6 itself (commit `4493df4`, I-023 Done). That skips the portable-sdlc stage-5 acceptance hold. Confirm the close stands, or reopen it for your review (arose 2026-11-27; internal-20261127T192939Z)

## Decide

- **T-001 OPNsense credential exposure (home-lab-operations)** — `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. Decide between a CS and an immediate operational fix (history rewrite or accept, rotate the root password, regenerate certs, gitleaks scan). Tracked as T-001 (Up Next) (arose 2026-11-27; analysis-20261127T173937Z)
- **portable-sdlc first-test findings** — six frictions from cs017: branch-pinned CS naming, the shared dirty worktree (commit/stash before launch, or worktrees), broken `materialize-history.ps1 -IndexOnly` (rewrites every Departed date; stage 6 depends on it), `virtual-administrator` §6 still says "delete" the CS and plan (portable-sdlc says move to `Docs\history\`), the silent ashley-standards skip, and skipped owning skills for receipt-sized work. Which should go into the bucket? Nothing is captured without your word (arose 2026-11-27; internal-20261127T194143Z)
- **basic-* vs portable-* skills** — both docs/SDLC pairs are installed in `~\.claude\skills\` and can match the same request. Decide which is canonical (arose 2026-11-27; design doc Risks)
- **I-011 dropped, I-019 annotated** — the agent dropped I-011 (AshleyCode upgrade) and added a migration note to I-019 on its own reading. Confirm or redirect (arose 2026-11-27)
- **Dual-runtime idea** — capture the proposed numbered idea (shared `~\.agents\` deploy, per-runtime instructions/permissions, runtime-neutral launcher, pwsh 7 profile gap)? It overlaps the "Migrate skills to .agents" bucket item. Not captured without your word (arose 2026-11-27)

## Act

- **Grant cross-project inbox access** — add `permissions.additionalDirectories` (this repo's `inbox` and `logs`, and `~\.agents`) to `~\.claude\settings.json`. The agent's own write was denied as a self-grant. The exact JSON is in `Docs\profile-change-log.md`'s pending row and `virtual-session-collector` §4 (arose 2026-11-27)
