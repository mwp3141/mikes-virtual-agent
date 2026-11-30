---
tags:
  - session-record
project: mikes-virtual-agent
session: minion-generic-developer-2026-11-30-20
captured: 2026-11-30T22:13:40.630Z
agent: claude-code
board-keys:
  - T-002
source: inbox/internal/processed/internal-20261130T221340Z-mikes-virtual-agent-minion-generic-developer-2026-11-30-20.md
workspace: "[[mikes-virtual-agent]]"
---


# cs020 second rework (D10, D11): track every owned repo's open work

## Request

Second rework of cs020 after the user rejected it again at the stage-5 hold
(brief: `.state\cs020-rework-brief-2.md`). Grill one question at a time,
write each answer into the CS as it is given, stay on `main`.

## User directions (every one given this session, verbatim)

1. Q15, answering "what did you tell minion -30-18 to take out of
   Followers?": "i told the master agent that sdlc is wonky today and now
   even in a new session. I'm positive that i explicitly specified to track
   all owned repos. and differently each time. don't think about anything
   except tracking all owned repos, not just this repo. fix it."
   Recorded in cs020 Q15 and D10 at the moment it was given (`abd7ac0`).
   Effect: the rework was narrowed to brief item 1. Brief items 2 to 4
   (portable-sdlc consistency duties, the decision-capture rule, the hogwarts
   F1 disposition) were **not pursued**, on that direction.

No other user directions were given.

## Work performed

- **Root cause:** the registry's Open work table carried only numbered ideas
  and CSs (D9, Q13). After the 2026-11-30 demotion, every open item in
  kreature and hogwarts was a bucket line or a Candidate, so both repos
  showed no rows and only this repo's work was visible. The I-009 bucket line
  only ever watched this repo.
- cs020 D10 (the rejection, the user's words, scope narrowed) and D11 (every
  open item in every owned repo is a row; one bucket line per repo; Q13
  superseded). `abd7ac0`.
- `Tools\scripts\survey-open-work.ps1` and its harness: `Bucket`/`Candidate`
  rows, the `Last swept` column, and drift items `bucket`, `candidates`,
  `swept`. Red first (3 failures), then green 31/31. `ba22770`.
- `Docs\virtual-agent-owned-repos.md`: `Last swept` column (this repo
  2026-11-27, kreature never, hogwarts never). The Open work table is seeded
  with 3 + 12 + 12 bucket and Candidate rows from all three ideas docs. Both
  other clones passed the guard. `af86c76`.
- Skills: `virtual-agent-bootstrap` §3 step 5 now gives one bucket line per owned
  repo with age and Last swept (overdue when never swept or more than 7 days
  old), and its table covers every repo and item kind. `virtual-administrator` §2
  now applies Candidate, Bucket and `bucket — swept` lines, and reads the new drift items.
  `virtual-session-collector` gets Tracked work lines for Candidates, bucket lines and sweeps.
  `portable-sdlc` gets the tracking map entry. `05a6e1b`.
- deploy-user.ps1 run; verify-skills.ps1 `Result: GREEN`. Live drift check:
  kreature and hogwarts stage-1, bucket, candidates and swept rows all `Differs`
  False. This repo was skipped as a dirty tree (the master's uncommitted
  `brain\` changes, which this session left untouched). No clone was written.
- cs020 status back to Delivered, with the Implementation and plan updated. `cbc6c8b`.

## Board items

- T-002 (cs020): stage 4 during rework, now stage 5 Delivered, awaiting
  acceptance. This session did not write the board.

## Tracked work

- mikes-virtual-agent cs020 Track open ideas and change specs with their SDLC stage — stage 5 Finish (rework 2 per D10, D11 delivered; Delivered — awaiting user acceptance)

## Follow-ups

- At the next master pass, the startup report should show the full table,
  including the 24 kreature/hogwarts bucket and Candidate rows, plus one
  bucket line per repo, with kreature and hogwarts flagged overdue (never
  swept). That is the acceptance test.
- Commits are local on `main` and not pushed (the cs019 shutdown push carries them).

## Open questions

- Brief items 2 to 4 were left out on the user's Q15 direction: the
  portable-sdlc sweep cadence per repo and Followers enforcement, the
  decision-capture rule, and the hogwarts cs001 F1 (numbered idea versus
  Candidate). They are for the user to raise again if wanted.
