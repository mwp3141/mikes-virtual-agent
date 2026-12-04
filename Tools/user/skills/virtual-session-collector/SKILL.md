---
name: virtual-session-collector
description: Use when the user asks to collect, hand off, or report the current agent session to the virtual agent - reviews the virtual-administrator activity log for background context, authors a structured session summary (and, for analyst sessions, the analysis artifact post at close) and posts it to the mikes-virtual-agent inbox for ingestion. Triggers include "collect session", "send to the virtual agent", "session summary", "hand off this session", "post the analysis artifact". Does not cover Obsidian archiving or general session-history capture.
---

# Virtual Session Collector

This skill bridges the current agent session — which may run in any project folder — to
the virtual agent maintained in the `mikes-virtual-agent` repository
(`C:\Users\mwp31\source\repos\mikes-virtual-agent`). It collects what happened in
this session and posts a structured summary to an inbox that the `virtual-administrator`
skill later ingests.

This skill acts only when the user requests it. It does not post automatically at session
end, and it never posts trivial exchanges unless asked. One standing exception: the
virtual agent session itself submits its own session report when it shuts down — that
auto-post is pre-authorized by user policy (2026-11-13; see `virtual-agent-bootstrap`
§4) and needs no per-session ask. Everything below applies to that self-report exactly
as to a requested hand-off; its project slug is `mikes-virtual-agent`, and being
inside the repo it needs none of the §4 permissions.

Minions carry a second standing authorization (cs022): a minion posts its
close-out at the points its session case sets — a background run as its final
act, a missioned minion at completion, at holds and at `goodbye`
(`virtual-minion-bootstrap` §5) — with no per-post ask.

Because the session usually runs outside the `mikes-virtual-agent` repo, every path it
touches there is an external directory and needs permission. See "Configuration
prerequisite".

## 1. Background context first

Before authoring anything, review what the virtual agent already knows:

- The activity log maintained by `virtual-administrator`:
  `C:\Users\mwp31\source\repos\mikes-virtual-agent\logs\activity-log.md`.
  The log rolls over at each calendar month; months that have already closed are
  archived in `C:\Users\mwp31\source\repos\mikes-virtual-agent\logs\archive\`
  as `activity-<year>-<month>.md` (e.g. `activity-2026-10.md`). Read the current log
  first, and go to the archive (newest file first) only when older context is needed.
- Use it to avoid re-reporting work that is already recorded, and to reference recent
  context such as recent board items and ongoing threads.
- If the read is permission-blocked from this project, continue without it and say so in
  the summary ("activity log not readable from this project"). A missing background read
  never blocks the hand-off.

## 2. Author the summary

When requested, author a summary from the current session. Detail is proportional to the
session: a short Q&A gets a few lines; a multi-hour implementation session gets every
section filled.

Sections (omit any with nothing to report):

- **Request** — what the user asked for, in their terms.
- **Work performed** — what was actually done, with file paths where relevant.
- **Decisions** — choices made and why.
- **Board items** — every task key the session touched or created (`T-###`) and what
  happened to it. This matches the activity log format; never omit keys.
- **Tracked work** (cs020) — when the session created, advanced, or closed a CS, or
  opened, numbered, or closed a numbered idea, in an owned repo (the registry
  `Docs\virtual-agent-owned-repos.md` in `mikes-virtual-agent`): one line per item,
  `<repo> <cs###|I-###> <short description> — <stage n Name|Done|Dropped> (<what changed>)`,
  e.g. `home-lab-kreature cs003 Backup retention check — stage 2 Design (Draft created;
  addresses I-010)`. The short description is the item's title, abbreviated; the
  master records it in the registry's Open work table, one row per item (cs020 D9). The
  stage is where the item stands when the session ends (the `portable-sdlc` stages).
  The master applies these lines at ingestion; never omit an item.
  Bucket lines and Candidates get no Tracked work line (cs020 D12); an item pulled
  out of the bucket gets one as the `I-###` it becomes.
- **Stages** (cs021 D7) — a CS minion's close-out names the owning skill
  loaded at each `portable-sdlc` stage the session ran, one line:
  `Stages: 2 grill-me · 3 writing-plans · 4 executing-plans+verification-before-completion · 5 finishing-a-development-branch · 6 finishing-a-development-branch`
  (stage number, then the skills joined with `+`; stages separated by ` · `;
  only the stages run). The master checks it at ingestion.
- **Deliverables** (cs022 D3) — a missioned minion's close-out lists every
  item of its Deliverables checklist (the brief's `## Deliverables`, or the
  list confirmed in the window), one line each: `- [x] <item> — delivered`,
  `- [ ] <item> — held: <what it waits for>`, or
  `- [ ] <item> — not delivered: <why>`. Never omit an item.
- **Follow-ups** — work the user agreed to, or that clearly remains.
- **Open questions** — anything needing a later decision.

Never include secrets, tokens, or credentials in a summary.

## 3. Deliver to the inbox

Post one file per hand-off to:

```
C:\Users\mwp31\source\repos\mikes-virtual-agent\inbox\internal\
```

Always post by this full path — from a worktree too, and from inside
`mikes-virtual-agent` itself — never a relative `inbox\` path (cs021 D8).

`internal` is the one **producer lane** of the inbox: everything a framework
contract posts lands there, and the header explains exactly what it is (cs010).
Folders key on producer contracts, never on post kinds or taxonomy — a post's
`kind:` frontmatter field is the router of record, not its folder. If the folder
does not exist, create it (including `internal\processed\` for the ingestion
lifecycle).

File name for a session summary:

```
internal-YYYYMMDDTHHMMSSZ-<project-slug>[-<short-session-ref>].md
```

- Timestamp is UTC in basic ISO 8601 without colons (`20261030T141500Z`) — the
  filename-safe encoding of the `captured` value, because `:` is illegal in Windows file
  names.
- `<project-slug>` is the repository's folder name, lowercased, with spaces and
  underscores replaced by hyphens. In a worktree that is the main checkout's
  folder — the parent of `git rev-parse --git-common-dir` — never the worktree
  folder, which carries the branch name (cs021 D8).
- The short session reference is optional; the full session identifier belongs in the
  frontmatter.
- Example: `internal-20261030T141500Z-aprimo-tools.md`

> A dot-prefixed working folder (e.g. `.platform`) may keep its dot in the slug —
> the extraction mechanism normalizes dot-prefixed project slugs to the
> dot-stripped workspace note (cs012); do not pre-drop the dot.

Every summary carries this frontmatter:

```yaml
---
category: internal
kind: session-summary
project: <project-slug>
session: <a stable session label - minion-<persona>-<date>[-<n>], or the Claude Code session id when known - stamped identically in every post this session makes>
session-id: <the Claude Code session id from the launch prompt - omit when the prompt carries none>
captured: <YYYY-MM-DDTHH:MM:SS.sssZ>
agent: claude-code
status: new
---
```

`captured` uses the full Ashley ISO 8601 UTC form with milliseconds. `kind:
session-summary` (cs010) says what the post is — the converter routes on it.
`status: new` is set by this skill; only `virtual-administrator` ever changes it.
`session:` is the session's **stable label** — stamped identically in every
post the session makes (its summary, any artifact post, any analysis post) so
every record it produces resolves back to it (user direction, 2026-11-24). A
minion composes its label at bootstrap (`minion-<persona>-<date>`, suffixed
`-2`, `-3`, … when the persona runs again the same day).

`session-id:` (cs022 D8) is the UUID the master launched the session with
(`--session-id`). The master's launch check (`survey-launches.ps1`) matches
launches to posts by it, so it is copied exactly, in every post the session
makes. A session launched without one omits the field.

### The artifact post (cs010)

An analysis session whose output meets the optionality criterion (bounded,
decision-relevant output — defined by the `second-brain` skill's class contract,
not restated here) also posts its refined analysis as an **artifact post** at
close, after the live review with the user:

- File name: `analysis-YYYYMMDDTHHMMSSZ-<project-slug>-<slug>.md`, in the same
  `inbox\internal\` lane — the folder says the producer, the prefix says the kind.
  `<project-slug>` is the bound workspace's slug, `locationless` for question-only
  analyses.
- Frontmatter:

```yaml
---
category: internal
kind: analysis-report
project: <project-slug or locationless>
question: <short form>
session: <the producing session's id>
captured: <YYYY-MM-DDTHH:MM:SS.sssZ>
agent: generic-analyst
artifacts:
  - "[[<reference-note-slug>]]"
status: new
---
```

  The `artifacts:` list (cs013) names the set's reference-note slugs when the
  report ships with artifacts; omit it when the report ships alone.
- One file per artifact, never appended to or rewritten — the posted artifact is
  the authored artifact. The status lifecycle is every post's
  (`new` → `ingested` → `processed`); the extraction run converts it into the
  vault under the same filename.

### The artifact transport post (cs013)

A raw text artifact ships as its own post — the preserve-first transport
(cs013; the store contract defines the record classes). The analyst's
set-shipment and any session's in-session grab use the same post:

- File name: `artifact-YYYYMMDDTHHMMSSZ-<project-slug>-<slug>.md`, in the
  same `inbox\internal\` lane. `<slug>` is composed by the producing
  session as the artifact's unique name — the reference note takes it bare
  at the vault root, and a name collision reports loudly, so make it
  unique.
- Frontmatter:

```yaml
---
category: internal
kind: artifact
project: <project-slug or locationless>
title: <the humanized title for the reference note's H1>
summary: <the one-line summary; the reference note's body>
session: <the session's stable label - the same one its session summary carries (cs014)>
captured: <YYYY-MM-DDTHH:MM:SS.sssZ>
agent: <the producing session's agent>
source: <optional - the artifact's original lineage path when the material has an earlier home>
status: new
---
```

- `session:` (cs014) feeds the reference note's always-on session link —
  the label resolves against the vault's session records, which carry the
  same label from the session summary's frontmatter. **The label is never
  omitted**: a session that cannot know an id still stamps its stable
  label in every post, so the resolution always has a join key (user
  direction, 2026-11-24 — the cs014 acceptance lesson: omit-when-unknown
  reproduced the original bug whenever the id was unknown, which is every
  minion).

- The post's **body is the artifact content** — it lands in the vault's
  `artifacts\` seam byte-identical. Never mix commentary into the body;
  commentary belongs in the `summary:` or the analysis report.
- The size-policy escape: for secrets/credentials that must never land in
  the vault, and genuinely enormous material, ship a reference note alone
  instead — a `kind: analysis-report`-shaped post is not the tool; ask the
  store contract's escape shape (reference note + `source:` pointer). No
  size gate exists otherwise; the ship decision is the judgment.

## 4. Configuration prerequisite

From a project other than `mikes-virtual-agent`, the inbox write and the activity-log
read reach outside the session's working folder. The user-level Claude Code settings
(`~\.claude\settings.json`) must grant them:

```json
"permissions": {
  "additionalDirectories": [
    "C:\\Users\\mwp31\\source\\repos\\mikes-virtual-agent\\inbox",
    "C:\\Users\\mwp31\\source\\repos\\mikes-virtual-agent\\logs"
  ]
}
```

Settings apply to sessions started after the edit. When the session runs inside
`mikes-virtual-agent` itself, no extra permission is needed.

If a post is denied anyway, do not retry blindly: give the user the exact rule above,
offer to write the summary to a local file in the current project so nothing is lost, and
continue.

## 5. Ingestion contract

- This skill posts files with `status: new` and never touches a posted file again.
- `virtual-administrator` reads `inbox\internal\`, ingests each post into the activity
  log (and the board, where applicable), sets `status: ingested`, and moves the file to
  `inbox\internal\processed\`. Session summaries and artifact posts flow through the
  same pass; the post's `kind:` says what it is.
- One file per hand-off; never append to or rewrite a posted summary or artifact.

## 6. Maintenance

The canonical copy of this skill lives in the `mikes-virtual-agent` repository at
`Tools\user\skills\virtual-session-collector\`. The user-level deployment
(`C:\Users\mwp31\.agents\skills\virtual-session-collector\`, junctioned into `~\.claude\skills\`) is a copy — edit the
canonical version here, then re-deploy it there.
