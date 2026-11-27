---
tags:
  - session-record
project: gtm-customs-efiling
session: cs001-nifi-invalid-archive (short reference; opencode session id not captured)
captured: 2026-10-30T22:08:14.337Z
agent: opencode
source: inbox/internal/processed/internal-20261030T220814Z-gtm-customs-efiling.md
workspace: "[[gtm-customs-efiling]]"
---


# Session summary — gtm-customs-efiling — NiFi invalid-file archive (cs001)

## Request

Continue standing up the AI-codes-NiFi workflow for the Customs eFiling repo:
capture leftover NiFi skill notes into the project docs (basic-docs/basic-sdlc
organization, project name `nifi`), then design, document, generate, deploy,
and test a change to the `QuestaWeb-Outbound-Invalid` flow so rejected files
are archived to a DFS network share. Standing instruction: actively look for
nifi-skill improvement opportunities as work proceeds.

## Work performed

- **Docs organization**: created `Docs/nifi-ideas.md` (project name `nifi`)
  with ideas I-001..I-006; added a Documentation section to the (previously
  stub) `README.md`; noted the old `Reference/Solution-Architect/` notes file
  was already removed by the user's reorg (content recoverable via git
  history) and moved the skill-improvement backlog into the ideas doc.
- **CS**: created `Docs/cs001-ai-code-and-deploy.md` for I-001, re-scoped
  multiple times at user direction (see Decisions). Status is now
  **Implementing (paused)**.
- **Skill/tooling improvements**: `deploy.py --parent-pg` made optional
  (root/canvas PG auto-resolved via `GET /flow/process-groups/root`;
  `NIFI_PARENT_PG` env supported); `nifi_client.py` gained
  `get_root_process_group()`; `nifi-deployer` SKILL.md corrected (sub-PG
  population uses the `/process-groups/{id}/process-groups/upload` multipart
  endpoint, container name sourced from `_container.json`, root==canvas
  documented).
- **Design doc**: added `Docs/nifi-design.md` §2.5 "Environment Identifiers
  (DEV)" and captured real values during the deploy session: DEV REST base
  `https://nifi-dev.ashleyfurniture.com/nifi-api`, UI
  `.../nifi/`, root canvas PG `6da63129-0195-1000-4291-b3cd562faaf0`,
  parameter context `Customs-Efiling-Env` id `34706742-019c-1000-d2c2-
  7f69c264ad25`, new `Customs-Efiling-Tests` container id
  `8e86bccb-01a1-1000-6a3a-067e8c50919c`.
- **Source flow**: created `src/Customs-Efiling-Tests/` (new container,
  `_container.json`), `git mv` of `QuestaWeb-Outbound-Invalid.json` into it,
  then edited the flow JSON: added `Fetch 7501 Invalid File` (FetchSFTP),
  `Put 7501 Invalid File to DFS` (PutSmbFile), `Format Archive Error`, and
  `Log Archive Error` (ERROR-level); existing detection LogMessage changed
  `error`→`warn`; fan-out from `Set 7501 Invalid Context` so the archive leg
  runs parallel to alerting. ISF branch later **removed entirely** (user
  direction — no ISF folders identified in DEV; 8 processors / 10
  connections remain). Canvas positions the user adjusted manually in the UI
  were synced back into the source JSON from the REST API (matched by name).
- **Migration**: `build/migrations/cs001/move_invalid_to_tests.py` (reuses
  deploy.py functions; `--remove-old` gated behind validation). Deployed to
  DEV: dry-run, real deploy, delete+recreate after ISF removal (sub-PG id
  `8e8ef139-01a1-1000-528b-7ba8cbdab274`), post-deploy per-processor
  `validationStatus` check all VALID.
- **Debugging**: initial "ListSFTP finds no files" worked through
  systematically (processor was Stopped → started; then listing succeeded
  with zero matches → root cause was file placement, not the flow). Then a
  real PutSMB failure surfaced: `s_OnBaseFileArchive` appears to lack write
  permission on the DFS test folder — the ERROR-level archive-alert path
  fired as designed.
- Session credentials (browser-extracted NiFi tokens) were used in-session
  and are deliberately excluded from this summary.

## Decisions

- `FetchSFTP` (not GetSFTP) — rejected files stay on SFTP after archiving.
- Archive legs run **parallel** to the alert path (relationship fan-out), so
  alerting is independent of archive health.
- New container process group `Customs-Efiling-Tests`; flow moved out of
  `Customs-Efiling-Integration-RC9` (old copy user-deleted manually in UI).
- CS scope: 7501 branch only; ISF branch removed entirely (follow-up CS once
  DEV ISF folders are identified; STAGE/PROD ISF invalid folders exist).
- Log levels: detection alert `warn`, archive malfunctions `error`.
- SMB credentials reused from the OnBase flow (`OnbaseDomain`/`Username`/
  `Password`); `Enable DFS: true` (differs from OnBase's plain-host `false`).
- Destination per environment: DEV/STAGE →
  `\\ashleyfurniture\afi-dfs\Arcadia\Vaults\Public\cachanthodi\Questaweb\Nifi-Test`;
  PROD → `...\Questaweb\7501\outbound\invalid`.
- Parameter-context writes stay manual for now (I-006 deferred); actual DEV
  context name confirmed as `Customs-Efiling-Env` (design doc §2's
  `Customs-Efiling` naming is inaccurate — reconcile at merge).
- New parameters (provisioned manually in `Customs-Efiling-Env`):
  `InvalidArchiveSmbHostname` (`ashleyfurniture.com`), `InvalidArchiveSmbShare`
  (`afi-dfs`), `InvalidArchiveSmbDir7501` (`Arcadia\Vaults\Public\cachanthodi\
  Questaweb\Nifi-Test`).

## Follow-ups

- **Blocked on IT**: grant `s_OnBaseFileArchive` write access to
  `\\ashleyfurniture\afi-dfs\...\Questaweb\Nifi-Test`; then clear the
  ListSFTP processor state to replay the failed archives once; complete the
  remaining CS validation (WARN alert + file lands in `Nifi-Test`).
- At cs001 merge: reconcile `Docs/nifi-design.md` §2 context naming, correct
  the DEV `IsfOutboundInvalidFolder` entry (folder doesn't exist in DEV),
  rewrite §4.7, update `Docs/nifi-operations.md` §4, mark I-001 Done.
- Follow-up CS: re-add the ISF branch (alert at `warn` + archive leg) once
  DEV ISF folders exist.
- Skill backlog (ideas I-002/I-003/I-004 + I-005 captures): migrate remaining
  learnings into skill docs; add nifi-inspector `groups` subcommand and a
  per-processor post-deploy `validationStatus` check; nifi-coder multi-
  container-dir note; potential `sync_positions.py` tool in nifi-coder.
- All session changes are **uncommitted** in the working tree (user has not
  requested a commit).

## Open questions

- Exact PutSMB failure cause (bulletin text not yet captured): permission
  denied vs DFS-referral issue; DFS hostname form (`ashleyfurniture.com` FQDN
  in the parameter vs NetBIOS) unverified against a live referral.
- If IT cannot grant the OnBase account write access to the Public vault
  path, revisit the credentials-reuse decision in cs001.
