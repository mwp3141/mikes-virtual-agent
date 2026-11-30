# Attention list

Last refreshed: 2026-11-30T19:13:50Z (UTC) · user-directed items only

## Act

- **Finish the client side after the cs001 close** — migrate the second client (MIKES-WIN11 is done), then run `certutil -delstore` for `hogwarts-root` on both clients. Taken out of cs001 by your word and recorded there as not done (arose 2026-11-30; internal-20261130T190325Z)
- **Confirm the stray kreature minion window was closed** — the cs001 session opened an unrequested kreature minion window and told it to close before it did any work. Whether it closed is unconfirmed (arose 2026-11-30; internal-20261130T030236Z)
- **Set up the other two workstations** — each needs PowerShell 7, git and Claude Code installed, the repo cloned, and `Tools\scripts\setup-workstation.ps1` run once. The first `myagent` there is the cross-host test of the cs019 sync (arose 2026-11-28; internal-20261128T141534Z)
- **Grant cross-project inbox access** — add `permissions.additionalDirectories` (this repo's `inbox` and `logs`, and `~\.agents`) to `~\.claude\settings.json`. The agent's own write was denied as a self-grant, and the setting is still absent. The exact JSON is in `Docs\profile-change-log.md`'s pending row and `virtual-session-collector` §4 (arose 2026-11-27)

## Review

- **Reconstructed close-out for master session e457e133** — the window closed before `goodbye` reached it. The report was rebuilt at takeover from the activity log and the working tree (`reconstructed: true`, internal-20261130T170400Z). Its **What was lost** section says nothing after 16:33Z was recorded. Correct it if you gave direction after that point (arose 2026-11-30)
- **cs019 delivered — awaiting your acceptance** — session-bound workstation sync (I-025), commit `0321bba` on main. The receipt cycle is complete: the claims (`a96b6ff`, `55ae1fd`, `4061ecd`) and the depart push (`6133796`) all landed. Once you accept, the admin pass runs the stage-6 close (arose 2026-11-28; internal-20261129T000654Z)
- **cs017 closed without a user-side acceptance hold** — the I-023 minion (minion-generic-developer-2026-11-27-3) recorded Q6 "the minion's own verification closes the work" and ran stage 6 itself (commit `4493df4`, I-023 Done). That skips the portable-sdlc stage-5 acceptance hold. Confirm the close stands, or reopen it for your review (arose 2026-11-27; internal-20261127T192939Z)

## Decide

- **`next-gen` after the closes (kreature and hogwarts)** — in both repos `next-gen` is identical to `main` (kreature `93c6f73`, hogwarts `d3ceab0`). Keep it as the long-lived branch, or reset it for the next CS? (arose 2026-11-30; internal-20261130T184510Z, internal-20261130T190325Z)
- **T-001 OPNsense credential exposure (home-lab-operations)** — `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. It is still tracked on `next-gen`. Decide between a CS and an immediate operational fix (history rewrite or accept, rotate the root password, regenerate certs, gitleaks scan). Tracked as T-001 (Up Next) (arose 2026-11-27; analysis-20261127T173937Z)
- **OpenCode Desktop 2.x key pickup** — the Desktop background service doesn't read `KREATURE_API_KEY`, and the bundled CLI works. kreature has an unassigned ideas candidate for the fix. Decide whether H7 clients use the CLI or wait for a Desktop fix (arose 2026-11-30; internal-20261130T163512Z)
- **Setup warning before overwriting `$PROFILE`** — `setup-workstation.ps1` silently replaces a hand-edited `$PROFILE` at every startup pull, which is how the `myagent` edit was lost. Proposed fix: warn and save the local copy first. Bucket it? Not captured without your word (arose 2026-11-30)
- **The stale I-008 body trim in hogwarts-ideas.md** — offered, not done. cs001's Task 12 close will mark I-008 Done anyway (arose 2026-11-29; internal-20261129T004220Z)
- **Bucket-line scope** — "Track open ideas and CSs" is captured for this repo only. Should it be framework-wide? (arose 2026-11-29; internal-20261129T005301Z)
- **Followers close disposition** — at stage 6, Followers are minted as open ideas (the agent's choice when MVP/Followers was applied ad hoc). Confirm, then the bucket line is removed (arose 2026-11-29; internal-20261130T030334Z)
- **Bake the registry environment reload into minion launch lines (bootstrap §5)?** — a framework candidate from the stale-Terminal diagnosis. Not captured without your word (arose 2026-11-29; internal-20261130T030334Z)
- **portable-sdlc first-test findings** — five frictions from cs017 are still live: branch-pinned CS naming; the shared dirty worktree (commit/stash before launch, or worktrees); broken `materialize-history.ps1 -IndexOnly` (it rewrites every Departed date, `$files.Count` throws under StrictMode on an empty or single-file archive, and the case-sensitive `Docs/` pathspec misses `docs/`); `virtual-administrator` §6 still says "delete" the CS and plan (portable-sdlc says move to `Docs\history\`); and owning skills skipped for receipt-sized work. Which should go into the bucket? Nothing is captured without your word (arose 2026-11-27; internal-20261127T194143Z, internal-20261129T004954Z)
- **I-011 dropped, I-019 annotated** — the agent dropped I-011 (AshleyCode upgrade) and added a migration note to I-019 on its own reading. Confirm or redirect (arose 2026-11-27)
- **Dual-runtime idea** — capture the proposed numbered idea (per-runtime instructions/permissions, runtime-neutral launcher, pwsh 7 profile gap)? On 2026-11-30 the skills layout was confirmed to suit both runtimes. The remaining gaps are in the skill contents: Claude-specific tools, `claude.exe` launch lines, CLAUDE.md and permissions, and personas. Not captured without your word (arose 2026-11-27; internal-20261130T154000Z)
