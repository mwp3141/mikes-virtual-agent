---
tags:
  - session-record
project: gtm-customs-api
session: 2026-11-23-gtm-customs-api-baseline
captured: 2026-11-23T15:08:35.168Z
agent: opencode
source: inbox/internal/processed/internal-20261123T150835Z-gtm-customs-api-repo-analysis.md
workspace: "[[gtm-customs-api]]"
---


# Session summary — repo-analysis baseline + cr002a supporting facts (gtm-customs-api)

**Request:** Launched as the generic-analyst minion per the `repo-analysis` skill section 2 — the standardized baseline on the `gtm-customs-api` workspace, "none - baseline run only" (the skill's first live use; the master cloned the repo at 14:56:36Z and spawned this session in its own window). Mid-run the user attached an investigative direction: "gather additional details related to this cr: `gtm-customs-efiling\Docs\cr002a-nifi-reliability.md`". Close-out: approved the reviewed draft, then "finish up and goodbye".

**Work performed:**

- **Baseline (section 2, fixed order).** (1) GitHub profile via the REST API, authenticated with the host's stored git credential (`git credential fill` for `github.com`; no env token): `afi-internal/gtm-customs-api` — internal, not archived, master, 2,196 KB, 9 open issues, pushed 2026-11-17T07:52:49Z, description/topics/license empty; languages C# 1,736,196 / TSQL 848,639 / XSLT 117,173 / PowerShell 19,606 / Dockerfile 678 bytes. (2) Deployment environment: runtime-only Dockerfile (non-root uid 1000, port 5000); docker-compose with SQL Server 2022 + Redis 7 for local dev; Kubernetes via the `platform/generic-api` Helm chart, namespace `global-trade`, base values + values-dev/stage/prod (NGINX+TLS ingress, cert-manager, Prometheus ServiceMonitor, HPA, PDB, network policies, hardened securityContext, log persistence); Azure DevOps pipeline `.azuredevops\projectname-kebab-api-pipeline.yml` — Build → Development → Staging → Production chained, per-env managed identities, ACR `ashleyfurniture`, image `afi/ashley-gtm-customs-api/ashley-gtm-customs-api`. (3) External dependencies: NuGet inventory across six csproj files (nuget.org only, no private feed); SQL Server ×2 (BookingPlatform dynamic DB + customs-filing DB) via Key Vault secrets; Key Vaults `afi-{dev,stage,prod}-kv`; Azure Event Hub logging via Serilog; CPSC Regulatory API via MSAL client-credentials; optional Redis helper; the platform chart/template repo/ACR outside the repo.
- **Investigative pass for cr002a** (attached mid-run): read the CR in full; swept this repo — `SFTPTrackingController` (9 actions), `SFTPTrackingService`, `SupportController`, the outbound XML repositories, the `SFTPFileTracking` entity, the `ApiResponse` envelope, `Program.cs` versioning, and schema scripts 008/010. Established: the CR's four open questions answered from code (v1-only versioning with **no deprecation machinery anywhere**; no code writes `Ready`/`Cancelled`/`Rejected`/`Replaced` to the tracking table; the envelope is `ApiResponse<T>` `{success, data, code, message, timestamp, correlationId}`, not literally `data`/`meta`; the resend mechanism confirmed — the XML row is reset to `Ready` by the Support controller's manual reset endpoints, and the XML status vocabulary lacks `Rejected`/`Processed` so the A5 cascade needs an API-side widening); **three CR-vs-code discrepancies** (`GET inbound/{type}/filenames` omitted from the CR's inventory; empty queue returns 204 No Content, not the 404 the CR states as established; the inbound `check` endpoint is tracking-row *existence*, not "fully processed from the inbound XML tables"); schema facts (FileName index exists for A4; Direction vocabulary drift is a hazard for the A8 match; `TransactionID` varchar(50) vs int XML-row IDs; EF `EnableRetryOnFailure` — added for NiFi polling load — makes the A8 sweep's idempotency load-bearing); and a design detail the CR omits — GET next applies a server-side XSLT namespace transform by default, which must move with the payload under A2.
- **Authored the analysis-report artifact** (cs010 class): drafted in the host repo's scratch (`temp\2026-11-23-gtm-customs-api-baseline\`), live-reviewed with the user (baseline approved; investigative findings folded in and reviewed), posted byte-identical (SHA256-verified): `inbox\internal\analysis-20261123T145908Z-gtm-customs-api-baseline-cr002a.md` (22,188 bytes, `kind: analysis-report`, `status: new`, session `2026-11-23-gtm-customs-api-baseline`).

**Decisions:**

- Held the approved baseline draft open when the CR was attached mid-run: folded the CR facts into the **same** artifact as the run's investigative findings (baseline subsection + investigative section, per the skill's composition for a run carrying investigative direction) rather than posting twice; the draft file was renamed to reflect the added scope.
- The report carries no `list: true` — narrative findings with supporting tables, not a roster note (per the 2026-11-22 `#list` ruling).
- Standards consultation: called `ashley-standards` (`get_code_quality_standards`) once; the response carried no `standard_id` or `source_url` (version 1.0.0 in the body only), so the honest no-citable-id line was emitted; the corpus was applied once (the repo's xUnit+Moq stack vs the corpus's C# test frameworks).
- Security and pipeline anomalies were recorded as findings, not acted on (analyst posture): committed Event Hub SAS keys (`appsettings.json:35` and all three `values-*.yaml`), the prod stage's "SQL Accounts - non-prod" variable group, the commented-out Development condition chaining feature branches toward prod, and pipeline paths referencing `src/kubernetes/` against a root-level `kubernetes/` tree.

**Follow-ups:**

- The artifact post awaits the administrator's ingestion pass; the pass-tail extraction run converts it into `brain\` as the second `#reference/analysis-report` note (authored once, immutable thereafter), with the `session:` link resolvable to this summary.
- The cr002a findings await the CR owner's disposition — whether the three discrepancies and design notes fold into the CR before it is issued to the API's owning team. The requesting repo (`gtm-customs-efiling`) was not edited.
- The committed Event Hub SAS keys in `gtm-customs-api` are a security-cleanup item for that repo's owners.
- Re-run doctrine: a re-run is user-initiated and produces a new report; this baseline is honest as of HEAD `e082722` (2026-11-05), with the registry `pushed_at` at 2026-11-17.

**Open questions:** none carried by this session — the CR's own ten open questions are its record; the four answerable from this workspace are answered in the artifact (§ Investigative findings).
