# Attention list

Last refreshed: 2026-12-01T00:07:00Z (UTC) · user-directed items only

## Act

- **Finish the client side after the cs001 close** — migrate the second client (MIKES-WIN11 is done), then run `certutil -delstore` for `hogwarts-root` on both clients. Taken out of cs001 by your word and recorded there as not done (arose 2026-11-30; internal-20261130T190325Z)
- **Confirm the stray kreature minion window was closed** — the cs001 session opened an unrequested kreature minion window and told it to close before it did any work. Whether it closed is unconfirmed (arose 2026-11-30; internal-20261130T030236Z)
- **Set up the other two workstations** — each needs PowerShell 7, git and Claude Code installed, the repo cloned, and `Tools\scripts\setup-workstation.ps1` run once. The first `myagent` there is the cross-host test of the cs019 sync (arose 2026-11-28; internal-20261128T141534Z)
- **Grant cross-project inbox access** — add `permissions.additionalDirectories` (this repo's `inbox` and `logs`, and `~\.agents`) to `~\.claude\settings.json`. The agent's own write was denied as a self-grant, and the setting is still absent. The exact JSON is in `Docs\profile-change-log.md`'s pending row and `virtual-session-collector` §4 (arose 2026-11-27)

## Review

- **T-002 — mikes-virtual-agent cs020 - stage 6: Closed, awaiting your Done** — the CS and plan are in `Docs\history\`, I-026 is Done (`996dc9f`). Move T-002 to Done (arose 2026-11-30; internal-20261130T223756Z)
- **Reconstructed close-out for master session e457e133** — the window closed before `goodbye` reached it. The report was rebuilt at takeover from the activity log and the working tree (`reconstructed: true`, internal-20261130T170400Z). Its **What was lost** section says nothing after 16:33Z was recorded. Correct it if you gave direction after that point (arose 2026-11-30)

## Decide

- **`next-gen` after the closes (kreature and hogwarts)** — in both repos `next-gen` is identical to `main` (kreature `93c6f73`, hogwarts `d3ceab0`). Keep it as the long-lived branch, or reset it for the next CS? (arose 2026-11-30; internal-20261130T184510Z, internal-20261130T190325Z)
- **Followers close disposition** — at stage 6, Followers are minted as open ideas (the agent's choice when MVP/Followers was applied ad hoc). Confirm, then the bucket line is removed (arose 2026-11-29; internal-20261130T030334Z)
- **Bake the registry environment reload into minion launch lines (bootstrap §5)?** — a framework candidate from the stale-Terminal diagnosis. Not captured without your word (arose 2026-11-29; internal-20261130T030334Z)
- **portable-sdlc first-test findings** — five frictions from cs017 are still live: branch-pinned CS naming; the shared dirty worktree (commit/stash before launch, or worktrees); broken `materialize-history.ps1 -IndexOnly` (it rewrites every Departed date, `$files.Count` throws under StrictMode on an empty or single-file archive, and the case-sensitive `Docs/` pathspec misses `docs/`); `virtual-administrator` §6 still says "delete" the CS and plan (portable-sdlc says move to `Docs\history\`); and owning skills skipped for receipt-sized work. Which should go into the bucket? Nothing is captured without your word (arose 2026-11-27; internal-20261127T194143Z, internal-20261129T004954Z)
- **I-011 dropped** — the agent dropped I-011 (AshleyCode upgrade) on its own reading. Confirm or redirect. (I-019 was confirmed kept on 2026-11-30 and will be activated after your next heavy session.) (arose 2026-11-27)
- **Dual-runtime idea** — capture the proposed numbered idea (per-runtime instructions/permissions, runtime-neutral launcher, pwsh 7 profile gap)? On 2026-11-30 the skills layout was confirmed to suit both runtimes. The remaining gaps are in the skill contents: Claude-specific tools, `claude.exe` launch lines, CLAUDE.md and permissions, and personas. Not captured without your word (arose 2026-11-27; internal-20261130T154000Z)
