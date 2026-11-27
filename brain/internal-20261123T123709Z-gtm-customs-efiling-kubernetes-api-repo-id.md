---
tags:
  - session-record
project: gtm-customs-efiling
session: kubernetes-api-repo-id (no resolvable opencode session id in the minion environment)
captured: 2026-11-23T12:37:09.512Z
agent: opencode
source: inbox/internal/processed/internal-20261123T123709Z-gtm-customs-efiling-kubernetes-api-repo-id.md
workspace: "[[gtm-customs-efiling]]"
---


# Session summary — gtm-customs-efiling (generic-analyst)

## Request
Identify the repo holding the Kubernetes APIs referenced by this workspace, then search the repo's documents.

## Work performed
- Listed the sibling repos under `source\repos` and probed `.platform\kubernetes\` — 140+ deployment-manifest folders, none for the customs APIs themselves (`gtm-customs-efiling-monitor-agent` is present; `gtm-customs-efiling` and the customs API are not).
- Searched the workspace's 14 markdown documents; "kubernetes" appears in 8 of them.
- Located the authoritative answer in `Reference\GTM-Dev-Team\new-dev-info.md` (the GTM dev team's access/deployment note): the Kubernetes Customs applications live in two external repos — `ashley-gtm-customs-api` (.NET 9.0 ASP.NET Core Web API, the "sftp-tracking API") and `ashley-gtm-customs-worker` (.NET 9.0 Worker Service); both deploy to the `global-trade` namespace in afi-dev/stage-eastus-kube; images at ashleyfurniture.azurecr.io; Swagger at globaltrade.dev/.stage.ashleyfurniture.com/customs/swagger; database afi-dev-sql.database.windows.net\CustomsEfilingDb.
- Cross-referenced the docs: `Docs\cr002a-nifi-reliability.md:4` names `ashley-gtm-customs-api` as the CR's target ("the Kubernetes sftp-tracking API, owned by the GTM developers"); `Docs\tobe-nifi-api-changes.md` carries the API's change requirements; `Docs\nifi-ideas.md:176` confirms it is "other repo"; `Docs\nifi-design.md:713` records the NiFi↔Kubernetes division of labor (Kubernetes owns response correlation and status interpretation; NiFi downloads, extracts identifiers, submits XML).
- Neither customs repo exists in this workspace; the answer lives in this repo's reference and design docs.

## Decisions
None required — read-only analyst session (no edits, no world actions); user declined an analysis-report artifact at close.

## Jira items
None.

## Follow-ups
None agreed; user closed the analysis ("analysis completed successfully").

## Open questions
None — the session's question is answered; deeper CR analysis was offered and not taken.
