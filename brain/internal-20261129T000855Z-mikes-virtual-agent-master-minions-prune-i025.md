---
tags:
  - session-record
project: mikes-virtual-agent
session: virtual-agent-master-2026-11-28-2
captured: 2026-11-29T00:08:55.000Z
agent: claude-code
board-keys:
  - T-001
source: inbox/internal/processed/internal-20261129T000855Z-mikes-virtual-agent-master-minions-prune-i025.md
workspace: "[[mikes-virtual-agent]]"
---


# Master session: minion launches, demonstration-record pruning, I-025 / cs019

## Request

The user loaded `virtual-agent-bootstrap` on MERCURY and then asked for the following:

- Open VS Code.
- A repo analysis on home-lab-kreature. The question was "what AI models are available?"
- A locationless analysis minion.
- A new `my-movies-database` folder with a developer minion on it.
- Inbox ingestion.
- Deletion of brain notes made for a demonstration, then a commit.
- Whether `C:\Users\mwp31` could be mapped to `V:`, and running the agent from a JUPITER share.
- A host name in the lock file.
- A numbered idea for session-bound git sync, with a minion to complete it.
- Then the session closed with `goodbye`.

## Work performed

- **Startup** at 19:39:43Z (session `5cfe631f`): no lock was on disk, so the claim was clean.
  - Ingested the prior master close-out.
  - Fired extraction minion `-2026-11-28-2`.
  - Added "set up the other two workstations" to the attention list.
- **Repo analysis on home-lab-kreature** (`minion-generic-analyst-2026-11-28`):
  - Surfaced the 2026-11-27 baseline report first. The user chose a run with the question.
  - The report covered 5 presets and found that the selected Ollama pair is derived to exceed the A4500's 20 GB.
  - Ingested the report.
- **Locationless analyst** (`minion-generic-analyst-2026-11-28-2`): produced an Aaron Rodgers report and a Wikipedia artifact. Both were ingested.
- **my-movies-database:**
  - Created an empty folder and launched a developer minion on it, with no label pre-assigned. Its close-out named itself `minion-generic-developer-2026-11-28`, which collides with the first extraction run's label.
  - The minion ran `git init`, built the mmdb scaffold, and took cs001 to Final (uncommitted, on branch `movie-crud-ganymede`).
  - Ingested its close-out.
- **Extraction minions:** fired `-2`, `-3`, `-4` and `-6`. The close-outs from runs 8-10 were ingested. Vault commits: `b4f76a6`, `57a5f2d`, `f148b47`.
- **Demonstration pruning** (user direction, done in three steps). Each step removed the vault notes and their transport posts in `processed\`, so the extraction run cannot rebuild them:
  - the my-movies-database workspace and session record
  - the locationless workspace and the Rodgers set: analysis, reference note, seam file and session record
  - the home-lab-kreature available-models analysis and its session record, with the workspace note and index fixed back to 1 session
  - Committed as `a1135a4` (vault) and `4623e0c` (admin collateral).
- **V: mapping discussion:** set out the `subst` and DOS Devices options and the Claude Code project-key caveat. Compared the JUPITER share with git sync. The user chose git sync, with a lock that every machine can see.
- **Host name in the lock:** added `host: MERCURY` to the live lock.
- **I-025:** minted in `Docs\virtual-agent-ideas.md` (commit `44d2c60`). Launched `minion-generic-developer-2026-11-28-7` on it. That minion delivered cs019 (commit `0321bba`) and posted its close-out, which is not yet ingested.

## Decisions

- Git sync is preferred over running from a `V:` share. The share's advantage, a lock that every machine can see, is kept by pushing the lock (user, 2026-11-28).
- The lock carries the host name (user).
- The demonstration records are pruned. Each set was named by the user, and the prune included the transport posts.

## Board items

None. T-001 is unchanged in Up Next.

## Follow-ups

- **cs019 awaits acceptance.** The receipt is the next master startup and `goodbye` cycle, which is the first session to run the new bootstrap §2-§4. This session ran the old bootstrap, so its shutdown did not push. Run `pushagent` after it (cs019 D9).
- **Uningested:** the extraction-11 close-out and the cs019 close-out. The next startup pass ingests both, together with this report.
- **Uncommitted on `main`:** the activity log, the attention list, `.state\recent-workspaces.json` changes (not tracked), and the inbox posts. The live lock was cleared, so `pushagent` records no lock.
- **Demonstration leftovers, user's call:**
  - attention items: the Rodgers review, the three mmdb items, and the kreature GPU-fit finding (its report was deleted)
  - the `my-movies-database` folder and its recent-workspaces entry
  - the scratch folder `temp\minion-generic-analyst-2026-11-28-2\`
  - the session records for extraction-9 and extraction-10, which still mention pruned files

## Open questions

- Should the demonstration attention items and leftovers be removed?
- The earlier carry-overs on the attention list are unchanged.
