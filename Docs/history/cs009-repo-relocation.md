# cs009 — repo-relocation

> **Status:** Closed 2026-11-21 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `repo-relocation` (grilled to Final in-session 2026-11-21; 13 decisions, all 7 open questions resolved). Implementation complete on the branch 2026-11-21 (commits `89fd732`–`8ae3219`); the merge, the stage-6 close, and the push are **deferred to the master session** — the user's stage-5 hold (2026-11-21): the remote's first state is the fully closed repo. The master also executes the stale-branch deletion (D9), the branch retirement after the merge, the manual move's procedure steps, and records the post-move vault receipts. The plan's Tasks 6–8 describe that work exactly.

**Plan:** [cs009-repo-relocation-plan.md](cs009-repo-relocation-plan.md) — spawned at Final; the execution record.

## Addresses

- **I-012** — Host the virtual agent repo on GitHub: afi-sandbox/mpennell-virtual-agent, moved to source\repos (user direction 2026-11-20; target path confirmed in-session; the who-creates refinement 2026-11-21 rides this CS's creation commit).

## Overview

Host this repository on GitHub under the `afi-sandbox` organization and relocate the working copy from `C:\Users\mpennell\source\projects\` to `C:\Users\mpennell\source\repos\`, consolidating with the other repos. Four strands:

1. **Remote attach + first push** — the repo exists (`https://github.com/afi-sandbox/mpennell-virtual-agent`, private — verified by anonymous-API 404 this session); the agent attaches `origin` and pushes.
2. **The reference sweep** — every live surface carrying the projects path is updated; the verified inventory is below (the idea's "full inventory" open question, grounded this session).
3. **The converter path rule** — the vault's workspace note self-heals its path at the next extraction run (the idea's "implementation question", resolved by code reading this session).
4. **The move as a manual procedure** — the relocation happens after the live sessions end; it relocates this repo out from under both running sessions, so work-then-move is forced by process handles, not preference (confirmed D2).

**In scope:** the four strands above; deletion of the stale fully-merged `second-brain` branch before the push (verified merged: zero commits ahead of main; cs006 residue); the posture decisions recorded below.

**Out of scope:** the vault repair itself and the repo-note creation — both ride the master's next extraction run automatically (minions are read-only to the vault; no vault commits from this session); Jira/board seeding (idea-stage work, none per the idea record); PR-flow mechanics (D8: direct-to-main stays — nothing built).

**Dependencies:**

- The GitHub repo `afi-sandbox/mpennell-virtual-agent` — ✅ exists, private (created by the user 2026-11-21; URL provided in the grill).
- A github.com credential for Git Credential Manager — ✅ HTTPS push via GCM (`credential.helper=manager` verified; no SSH keys, no `gh` CLI on this machine). The first push may surface the GCM browser flow — user-side acceptance if it does.

## Design changes

### 1. Remote attach and first push

- **Repo creation was the user's act** (D1) — `https://github.com/afi-sandbox/mpennell-virtual-agent`, **private** (D6 — confirmed by evidence: the anonymous GitHub API returns 404 for the repo; a public repo would answer 200; the disabled visibility control in the browser is afi-sandbox org policy and moot). The agent runs `git remote add origin <URL>` and `git push -u origin main` this session (D7 — immediate, so `origin` exists before the vault's next extraction run; the repo-note anchor depends on it).
- **The remote starts clean:** the stale `second-brain` branch is deleted first (D9), so origin carries `main` alone. Nothing else publishes: `.state\` is gitignored (verified — machine-local state never leaves the machine), and `brain\` is committed content by design (the D15 vault posture).
- **Post-remote posture (D8): direct commits to main stay** — no PR flow, no branch protection. Single maintainer, framework repo, cs001–cs009 direct-commit history; a PR flow can begin if a second maintainer ever appears.

### 2. The reference sweep — verified inventory

Grounded by full-repo grep this session (git grep + escaped-path pass):

**In-repo committed surfaces (edited):**

| File | Occurrences | What carries the path |
|---|---|---|
| `README.md` | 1 | the launcher function block's `cd` |
| `.agents\skills\virtual-agent-bootstrap\SKILL.md` | 3 | §1 the repo binding; §5 the launcher `cd`; §5 the minion-launch window path |
| `Tools\user\skills\virtual-minion-bootstrap\SKILL.md` | 1 | §1 the vault location published for minion retrieval (the idea's flagged-unverified candidate — verified real) |
| `Tools\user\skills\virtual-session-collector\SKILL.md` | 6 | intro path, activity-log path, archive path, the inbox path — plus 2 escaped `\\` permission-example paths (a second pass caught them; the first grep's pattern missed escaped forms) |

**Out-of-repo surfaces:**

- The user's PowerShell profile — `Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`, the `My-Virtual-Agent` function (alias `myagent`) with its `cd`. **The agent edits it during implementation** (D10) — one recorded edit, receipt in the CS; the launcher is stale only until the move, and `myagent` must not be run in that window (`cd` fails; the session would start in the wrong directory).
- The home deployments of the two edited canonical skills (`~\.agents\skills\virtual-minion-bootstrap\`, `~\.agents\skills\virtual-session-collector\`) — re-deployed **byte-copy + hash-verified** per the cs008 D11 rule.

**Deliberately unchanged:**

- `Tools\user\agents\README.md` — references `source\projects\ashleycode-resource-archive`, a *different* repo that stays put.
- Historical records — the ideas doc's older idea bodies, `Docs\profile-change-log.md`, the activity log, brain records (the leave-alone doctrine).
- `Tools\scripts\convert-to-brain.ps1` `$workspaceRoots` — already probes both `source\projects` and `source\repos`; the move needs no root change.
- `Docs\virtual-agent-guide.md`, `Docs\virtual-agent-design.md` — no projects-path references (verified).

### 3. The converter path rule (the idea's implementation question — resolved by code reading)

Verified this session against `Tools\scripts\convert-to-brain.ps1`:

- Workspace notes are matched to folders **by name**, not path (`$workspaces[$name]`, note `$name.md`) — the move does not break matching.
- The workspace record's `Path` is re-probed against `$workspaceRoots` on **every run** — after the move, the record carries the new path (and `Remote` picks up the new origin automatically, since the push precedes the run).
- But `Update-WorkspaceComputed` refreshes only `last-used`, `sessions`, and `repo:` — **never the `path:` frontmatter property or the body's `- Path:` line**. A moved workspace's note would stay stale forever under the current code.

**The rule:** when the workspace record's `Path` is non-empty (present on this machine) and differs from the note's current value, update both the `path:` frontmatter property and the body's `- Path:` line in the same pass; when the record's path is empty (a workspace that exists only on another machine), leave the note's path untouched. Frontmatter and body derive together — the cs007 single-sourcing lesson applied to the one property this CS makes volatile.

### 4. The move — a manual procedure (D2 confirmed: the user, after both sessions end)

The physical relocation cannot be an agent step: the master session and this minion session (and their shells) hold the directory, and Windows cannot move a tree with open handles. After both sessions end:

1. Move `C:\Users\mpennell\source\projects\mpennell-virtual-agent` → `C:\Users\mpennell\source\repos\mpennell-virtual-agent` (git is relocation-neutral — `.git` is self-contained and relative).
2. Machine-local state (`.state\` lock and recent-workspaces memory) travels with the folder. The memory's stale entry **self-heals** (D11) at the next master-side spawn write — expect exactly one stale spawn offer in the meantime.
3. Relaunch via the updated `myagent` function.
4. Post-move receipts (next master session): the startup pass verifies the binding; the next extraction run reconciles the workspace note's path via the new rule and — origin now set — creates `repo-mpennell-virtual-agent.md`, closing the I-010 analysis's standing local-only example. The user confirms both in Obsidian (the cs008 receipt pattern).

## Decisions

| # | Decision | Choice | Why | Status |
|---|---|---|---|---|
| D1 | Repo creation | The user created `afi-sandbox/mpennell-virtual-agent` and provided the URL; the agent attaches `origin` and pushes | 2026-11-21 direction; mechanically forced (no `gh`, importer can't take a local path) | Decided 2026-11-21 |
| D2 | Work-then-move sequencing | All work happens at the old path; the move is a post-session manual procedure the user executes after both sessions end | The running sessions hold the directory; the move cannot execute under them | Decided 2026-11-21 |
| D3 | Sweep scope | The verified inventory above; the archive path and historical records untouched | The audit is the truth; leave-alone doctrine for history | Decided 2026-11-21 |
| D4 | Converter rule | Path refresh on the update path — local-present case only; frontmatter and body together | Resolves the idea's implementation question; keeps the remote-machine case intact | Decided 2026-11-21 |
| D5 | Branch name | `repo-relocation` | User pick (grill Q1) | Decided 2026-11-21 |
| D6 | Repo visibility | Private — confirmed by anonymous-API evidence (404) | The idea's assumption, verified in the grill | Decided 2026-11-21 |
| D7 | First-push timing | Immediate, this session | The vault's next-run anchor depends on origin existing | Decided 2026-11-21 |
| D8 | Post-remote posture | Direct commits to main stay; no PR flow, no branch protection | Single maintainer, framework repo, cs001–cs009 direct-commit history; user's call in the grill | Decided 2026-11-21 |
| D9 | Stale branch | Delete `second-brain` before the push (verified fully merged) | The remote starts clean; cs004's branch-retirement precedent | Decided 2026-11-21 |
| D10 | Profile edit timing | The agent edits the profile function during implementation | One recorded edit, receipt in the CS; the launcher is stale only until the move | Decided 2026-11-21 |
| D11 | recent-workspaces memory | Let it self-heal at the next master-side spawn write; one stale spawn offer expected | Zero action preferred over a manual touch | Decided 2026-11-21 |
| D12 | Commit/staging discipline | cs008 D12 restated: explicit-path staging only; the ideas doc rides the CS-creation commit (its pending content is the addressed I-012 refinement); the activity log and remaining master collateral ride uncommitted; no vault commits | Spawn direction; the CS and its idea record land together | Decided 2026-11-21 |
| D13 | Merge and close | In this session; the stage-5 merge decision is the user's single approval point | The cs008 precedent; the manual move stays open at close like cs008's Obsidian check | Decided 2026-11-21 |

## Implementation

- [x] **1. Reference sweep:** edit the four in-repo surfaces (README, `virtual-agent-bootstrap` §1+§5, `virtual-minion-bootstrap` §1, `virtual-session-collector` ×6); byte-copy + hash-verify the two home deployments; profile function per D10. *Receipt: `30260aa` — plus a CRLF drift catch: the collector's working copy carried CRLF, normalized from git (the committed blob is LF) and re-deployed before verification.*
- [x] **2. Converter rule:** `Update-WorkspaceComputed` gains the path refresh (frontmatter + body, local-present case); parse check. *Receipt: `6505d80` — PARSE OK; harness red-first (`FRONTMATTER REFRESH FAIL`) then green.*
- [ ] **3. Stale branch:** delete `second-brain` (D9).
- [ ] **4. Remote + push:** `git remote add origin https://github.com/afi-sandbox/mpennell-virtual-agent.git`; `git push -u origin main` (GCM flow as needed).
- [x] **5. Gate:** `Tools\scripts\verify-skills.ps1` — Result: GREEN (run after every edit batch; final receipt below).

### Docs (at merge)

- [ ] `Docs\virtual-agent-design.md` — the D18 decision row (hosting + the move + the converter rule); the implementation-structure section if it states the repo's local location.
- [ ] `Docs\virtual-agent-guide.md` — launch instructions, if they name the old path or launcher (verified: no path reference; check at merge).
- [ ] `README.md` — the launcher edit is implementation item 1 itself, not a merge-time fold.

## Migration scripts

- `build\migrations\cs009\` — the converter-rule harness test (a workspace note carrying the old path processed against a record carrying the new path; verifies frontmatter + body refresh, idempotency, and the empty-path case). Deleted at close.

## Manual procedures

- [ ] **The move** (after both sessions end): relocate the folder projects→repos; relaunch via `myagent`. (The recent-workspaces entry self-heals — one stale spawn offer expected, D11.)
- [ ] **Post-move vault receipts** (next master session): the extraction run reconciles the workspace note's path and creates `repo-mpennell-virtual-agent.md`; the user confirms both in Obsidian.

## Validation

- [x] Path-reference sweep: a full-repo grep for the projects path returns zero live references outside the deliberately-unchanged historical records and the archive path.
- [x] Converter harness (`build\migrations\cs009\`): old-path note + new-path record emits the new path in both frontmatter and body; a second pass changes nothing (idempotent); an empty-path record leaves the note's path untouched. Exit 0. *HARNESS PASS: refresh + empty-path preserved + idempotent.*
- [x] Converter parse check: no parse errors. *PARSE OK.*
- [x] Gate: `Tools\scripts\verify-skills.ps1` — Result: GREEN.
- [x] Deploys: the two edited canonical skills byte-copy raw-hash-match their home copies. *Both `True`; the collector pair re-verified after the CRLF normalization.*
- [ ] Remote: `git ls-remote origin` lists `main`; local `main` equals `origin/main` after the push. *(Pending — the push follows the merge and close.)*

## Open questions

1. ~~**Branch name** (D5)~~ Resolved: `repo-relocation` (user pick).
2. ~~**Repo creation + timing** (D1/D6/D7)~~ Resolved: the repo exists at `https://github.com/afi-sandbox/mpennell-virtual-agent`; private confirmed by anonymous-API 404; the push happens this session.
3. ~~**Post-remote posture** (D8)~~ Resolved: direct commits to main stay; no PR flow, no branch protection.
4. ~~**Profile edit timing** (D10)~~ Resolved: the agent edits the profile function during implementation.
5. ~~**recent-workspaces memory** (D11)~~ Resolved: self-heal at the next master-side spawn write; one stale offer expected.
6. ~~**Merge and close** (D13)~~ Resolved: in this session; the stage-5 merge decision is the user's single approval point.
7. ~~**Move executor + timing** (D2)~~ Resolved: the user moves the folder after both sessions end.
