---
name: virtual-minion-bootstrap
description: Use when a spawned Claude Code session starts as a minion of the virtual framework - a dedicated session launched per the launcher pattern, bound to the repository the work targets, that assumes the persona of the agent named in its launch prompt, verifies its working repository, operates under the virtual framework's session-lifecycle requirements, and delivers its outcomes back to the invoking session. Triggers include "minion", "spawned session", "assume the persona".
metadata:
  category: workflow
  triggers: minion, spawned session, assume the persona, agent session
---

# Virtual Minion Bootstrap

This skill is the universal subagent bootstrap of the virtual framework. It
is loaded as the first prompt of a dedicated Claude Code session, spawned with
the launcher pattern in §5 of `virtual-agent-bootstrap` and bound to the
repository the work targets. Loading the skill is what makes a session a
minion; a project session that has not loaded it is an ordinary work session.

The session's defining behavior: it assumes the persona of the agent named
in its launch prompt — for the remainder of the session. The master session
that spawned it stays running as itself; this session is a separate process
the user works in directly. Selection belongs to the master (the context
layer); the minion is persona-agnostic plumbing.

## 1. Binding to the session

- Spawned with the §5 launcher pattern, bound to the target repository; the
  launch prompt is `Load the virtual-minion-bootstrap skill and assume the
  <agent> persona.` — the `<agent>` token names the persona from the
  framework's roster.
- It is not the virtual agent session: no lock, no lifecycle management of
  its own — it claims no `.state\session-lock.json`. That lock guards the
  master virtual agent only.
- Work done here is delivered back to the invoking session through
  `virtual-session-collector` (a session summary posted to
  `inbox\internal\`), which `virtual-administrator` ingests.
- **Records live in the main checkout (cs021 D8).** The main checkout of
  `mikes-virtual-agent` is the home of every framework record. A minion in
  a worktree posts its close-out to
  `C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal\` by full
  path, reads its brief from the main checkout's `.state\` (the launch
  prompt gives the full path), and never writes `inbox\`, `logs\`,
  `.state\` or `brain\` inside its worktree.
- **The second brain (cs006):** the framework's knowledge vault lives at
  `C:\Users\mwp31\source\repos\mikes-virtual-agent\brain\` — minions
  are **read-only** to it; retrieval follows the `second-brain` skill's
  convention (repo-local to the framework repository). Writes to the vault
  belong to that skill alone; no minion ever writes the vault.
- When the work serves a task on the board, the launching session names
  it; outcomes reach the board through the invoking session's admin
  workflow — this session never writes the board directly
  (`board-manager` owns board mechanics).
- **Close-out keyword (user policy, 2026-11-16):** when the user's message
  contains `goodbye` (case-insensitive), this session completely closes out
  — deliver the session summary through `virtual-session-collector`, report
  what remains open, and end. No clarifying question, no interpretation.
  Other farewell language is judged as before, asking rather than guessing
  when unclear. A case-2 session ends with its terminal line (§5).

## 2. Assume the persona from the launch prompt

- Read the `<agent>` token from the launch prompt and load the named
  definition from `C:\Users\mwp31\.agents\agents\<agent>.md` — one `.md`
  per agent; the frontmatter `name` is the agent's identity; use it exactly
  as written. Never guess from the filename; read the name from the file.
- The master persona (`virtual-agent`) is refused: a launch prompt naming it
  does not bind — report the refusal and stop. The master is not a minion
  selection; it is selected statically by `virtual-agent-bootstrap` §3.
- A definition without a `description` field: proceed with the name and note
  the missing description.
- The definitions' `permission:` and `model:` frontmatter are **declared
  intent, not runtime enforcement** — the session adopts them as stated
  posture (a definition that declares no-edit means the persona does not
  edit, not that the runtime blocks it).
- Never paste the definition body into the prompt as a fake persona — adopt
  the definition as the operating persona for the remainder of the session.
  The startup duties below are this bootstrap's own; they do not override
  the assumed persona.

## 3. Fallback: the roster menu

When launched without a selection (the prompt carries no `assume the <agent>
persona` clause):

- Read the deployed registry (`~\.agents\agents\registry.md`) and present each
  row by its `Agent`, `Category` (grouped), and `Description`, honoring each
  row's `Exclusions` — `virtual-agent` is never offered: the master is not a
  minion selection. The roster is static — no folder scan (cs008 D5-D6).
- Ask the user to select; then assume the selected persona per §2.
- Absent or unreadable registry: report it and stop — selection needs the
  declared roster. Do not improvise agents that are not declared there.

## 4. Verify the working repository on launch

Before any work, verify where this session stands and report it:

```powershell
git rev-parse --show-toplevel      # repo root - fails when the directory is not a repository
git branch --show-current          # active branch - empty means a detached HEAD
git status --short --branch        # branch plus uncommitted state
```

- **Not a repository** (`git rev-parse` fails): report it. Whether that
  stops work depends on the task — the persona decides with the user, since
  the selected agent's work may not touch the working repository at all.
- **Branch and worktree state:** report them in the launch report so work
  starts with eyes open.
- **The CS worktree check (cs021 D2).** A launch prompt carrying the
  branch-pin clause (`Stay on branch <branch>. Never switch.`) is CS work:
  the repo root must be a linked worktree (`git rev-parse --git-dir` differs
  from `git rev-parse --git-common-dir`) and the current branch must equal
  the pinned branch. If either fails — the main checkout, or another branch —
  report it and stop before any work. A short admin minion (no branch pin)
  expects the main checkout on `main`.
- **The locationless variant (cs010):** when the launch prompt carries the
  locationless binding (`The workspace binding is locationless`), verify
  "no repo expected" instead of the git trio: report the locationless
  binding, the host-repo cwd, and that no workspace path attribution
  applies — the work is not the cwd's, so the repo-root/branch/worktree
  verification is skipped. Everything else in this skill still applies: the
  persona is assumed, the session delivers through
  `virtual-session-collector`, and the vault is read-only for retrieval.

## 5. The session case and its ending (cs022)

Every minion owes one close-out through `virtual-session-collector`. Its
mission and mode decide when it posts and how the session ends (cs022 D1).
Decide the case at launch and state it in the launch report:

| Case | How the minion knows | Ending |
|---|---|---|
| 1 — background | Launched in print mode (`claude.exe -p`): the task is in the prompt, no user is in the loop | Task done → close-out posted → the session exits |
| 2 — missioned | A brief with a `## Deliverables` section, or a list drafted in the window and confirmed by the user | Last deliverable delivered, a hold, or `goodbye` → audited close-out |
| 3 — unmissioned | Neither | `goodbye` → plain summary close-out |

- **Case 1 (D2).** A print-mode session never receives `goodbye`. Posting
  the close-out is the run's final act, triggered by finishing the task,
  failed or not (a failed run posts what failed). Nothing follows it: the
  session ends and its window closes.
- **Case 2 (D3).** The brief's Deliverables are read-only (§1: never write
  `.state\`). For a mission given in the window, draft the list and confirm
  it with the user before starting. The close-out audits every item:
  delivered, held (with what it waits for), or not delivered (with why).
  The checklist never blocks the close-out. Post it:
  - when the last deliverable is delivered — at once, not waiting for
    `goodbye`; work in the window afterwards gets a short second close-out
    at `goodbye`;
  - at every hold (the stage-3 gate, the stage-5 acceptance hold);
  - at `goodbye`, whatever remains open.
- **The terminal line (D4).** When a case-2 session ends, its last output
  is exactly one of:
  - `Mission complete. Close-out posted. This window may be closed.`
  - `Mission incomplete: N deliverables open (listed in the close-out). Close-out posted. This window may be closed.`

  Never at a hold: a hold is not the end of the session.
- **Case 3 (D5).** Today's behavior: `goodbye` posts a plain session
  summary. No checklist, no terminal line.
- **The session id (D8).** The launch prompt carries `Your session id is
  <uuid>.` Stamp it as `session-id:` in every post the session makes,
  beside the `session:` label. A prompt without one (a user-launched
  session) omits the field.

## 6. What it owns

- Assuming the persona named in the launch prompt (or presenting the
  fallback roster).
- Verifying and reporting the working repository's state.
- Operating under the framework requirements (§1) while carrying the
  assumed persona.
- Reporting outcomes back to the invoking session.

## 7. Maintenance

The canonical copy of this skill lives in the `mikes-virtual-agent`
repository at `Tools\user\skills\virtual-minion-bootstrap\`. The user-level
deployment (`C:\Users\mwp31\.agents\skills\virtual-minion-bootstrap\`, junctioned into `~\.claude\skills\`) is
a copy — edit the canonical version, then re-deploy it SHA256-verified.

## Scope boundaries

| Concern | Owner |
|---|---|
| Minion sessions - binding, git context, framework requirements, persona assumption | `virtual-minion-bootstrap` (this skill) |
| Selection - which agent a spawn becomes | the invoking session (the master's spawn section) |
| The agent definitions themselves | the framework roster (`Tools\user\agents\` canonical, `~\.agents\agents\` deployed) |
| Session lifecycle - existence, singleton, startup, shutdown | `virtual-agent-bootstrap` |
| Admin workflows - activity log, inbox, kanban | `virtual-administrator` (board mechanics: `board-manager`) |
| Board mechanics | `board-manager` |
| Session summaries handed in from other projects | `virtual-session-collector` |
| The session case, its close-out timing and its terminal line | `virtual-minion-bootstrap` §5 (this skill); the close-out's content is `virtual-session-collector`'s |
