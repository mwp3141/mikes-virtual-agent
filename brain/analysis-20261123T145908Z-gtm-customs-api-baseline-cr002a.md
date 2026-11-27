---
tags:
  - analysis-report
question: standard baseline assessment + facts supporting cr002a (sftp-tracking API changes)
workspace: "[[gtm-customs-api]]"
session: "[[internal-20261123T150835Z-gtm-customs-api-repo-analysis]]"
captured: 2026-11-23T14:59:08.030Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261123T145908Z-gtm-customs-api-baseline-cr002a.md
---


# Standard baseline assessment — gtm-customs-api

## The question

The framework's standardized repo-analysis baseline on this workspace, per the `repo-analysis` skill section 2: the condensed GitHub-maintained profile via the API, the deployment environment, and the external dependencies — in that fixed order. No investigative questions were attached to this run; it is a baseline-only assessment, run to make the workspace comparable and complete in the framework's corpus.

## Method and scope

- **Workspace:** `C:\Users\mpennell\source\repos\gtm-customs-api`, reused as-is — origin matches the target remote; the workspace was never mutated (the run is read-only).
- **HEAD examined:** `e082722` ("Updated Sample fix", 2026-11-05T16:27:54+05:30) on `master`, clean worktree, in sync with `origin/master`.
- **Sources:** the workspace's own declarations first — package manifests, the Azure DevOps pipeline, Helm values, Dockerfiles, appsettings; the GitHub REST API for the registry profile and language breakdown (authenticated with the host's stored git credential for `github.com`); the tree itself for structure.
- **Excluded:** no build, test, or runtime execution; no read of the referenced external repos (`platform/infra-devops-pipelines` templates, the `platform/generic-api` Helm chart); no code-quality or security audit beyond what the declared files themselves surface.
- All three baseline areas were assessed; limitations are listed at the end, nothing skipped silently.

## Baseline

### 1. GitHub-maintained profile (condensed)

`GET https://api.github.com/repos/afi-internal/gtm-customs-api` (+ `/languages`), captured 2026-11-23:

- **Identity:** owner `afi-internal`, repo `gtm-customs-api` — https://github.com/afi-internal/gtm-customs-api · visibility **internal** · not archived · default branch `master`
- **Profile fields:** description empty · topics none · homepage none · license none (the README carries the `[Your License Here]` placeholder) · size 2,196 KB · open_issues_count 9 · pushed_at 2026-11-17T07:52:49Z
- **Language bytes:** C# 1,736,196 · TSQL 848,639 · XSLT 117,173 · PowerShell 19,606 · Dockerfile 678

Structure on disk: a .NET 9 Clean Architecture solution — `WebAPI` / `Application` / `Domain` / `Infrastructure` plus `Application.Tests` and `Infrastructure.Tests`; SQL scripts under `Scripts\` (`7501/`, `ISF/`, `CustomsFilingDB/`, `Legacy/`, `Configuration/` — TSQL is the second-largest language); ISF mapping/schema working files under `Xml\` (16 entries, including Office lock files and sample shipment XML) and a largely duplicated `Data mapping analysis\` folder; 46 documents under `docs\` covering 7501/ISF XML generation, migration analyses, and deployment guides.

### 2. Deployment environment

- **Container:** repo-root `Dockerfile` — runtime-only image on `mcr.microsoft.com/dotnet/aspnet:9.0`, pre-built app binaries copied from `app/`, non-root user (uid 1000), port 5000. A `docker-compose.yml` provides local SQL Server 2022 + Redis 7 alongside the API; compose maps 8080/8081 with `ASPNETCORE_URLS=http://+:8080`, drifting from the image's 5000 default [observed].
- **Orchestration:** Kubernetes via Helm — chart `platform/generic-api` (a platform-owned chart, not in this repo), namespace `global-trade`; base values file plus `values-dev.yaml` / `values-stage.yaml` / `values-prod.yaml` overrides. NGINX ingress with TLS (cert-manager `letsencrypt-prod` in prod), session affinity, 45-minute proxy timeouts and 50 m body size (documented for long-running manual filing and XML generation); Prometheus ServiceMonitor plus pod scrape annotations (interval 60 s dev / 30 s stage / 15 s prod); HPA (prod 3–10 replicas at 60% CPU); pod disruption budget (prod `minAvailable: 2`); RollingUpdate strategy; network policies in stage/prod (ingress from `ingress-nginx`, egress restricted to HTTPS/SQL/DNS); log persistence (`/app/logs`, prod 5 Gi premium storage, daily backup schedule); hardened `securityContext` — runAsNonRoot 1000, read-only root filesystem, all capabilities dropped, seccomp RuntimeDefault.
- **CI/CD:** Azure DevOps pipeline `.azuredevops\projectname-kebab-api-pipeline.yml` — triggers on `master`, `develop`, `features/*`; shared stage/job templates from the `platform/infra-devops-pipelines` repo; stages Build → Development → Staging → Production chained by `dependsOn`; Azure DevOps environments `dev-kube.global-trade`, `stage-kube.global-trade`, `prod-kube.global-trade`; per-environment user-assigned managed identities (eastus resource groups, distinct subscriptions); container registry `ashleyfurniture` (ACR), image `afi/ashley-gtm-customs-api/ashley-gtm-customs-api`, tag `$(Build.BuildId)`.
- **Hostnames:** pipeline HelmOverrides set `ingress.host` to `globaltrade.dev.ashleyfurniture.com` / `globaltrade.stage.ashleyfurniture.com` / `globaltrade.ashleyfurniture.com`, while the values files carry `ashley-gtm-customs-api-api[.dev/.stage].ashleyfurniture.com` — where both apply the pipeline override wins [observed].
- **Promotion conditions, as committed:** the Development stage's branch condition is commented out, and Staging/Production gate only on `succeeded()` — as written, every successful build (feature branches included) would deploy dev, then roll through stage and prod [inference from the YAML].
- **Naming holdovers:** the pipeline, the base values file, and the kubernetes README still carry the generated template names (`projectname-kebab-*`), and the prod stage references the variable group `SQL Accounts - non-prod` [observed: reads as template copy-paste].

### 3. External dependencies

**Package manifests** (NuGet; `NuGet.config` declares nuget.org only — no private feed):

| Project | Packages (version) |
|---|---|
| WebAPI | Swashbuckle.AspNetCore 7.2.0 · FluentValidation.AspNetCore 11.3.0 · AutoMapper.Extensions.Microsoft.DependencyInjection 12.0.1 · Serilog.AspNetCore 9.0.0, sinks Console/File 6.0.0, sink AzureEventHub 6.0.0, Formatting.Compact 3.0.0, Enrichers.CorrelationId 3.0.1 · Asp.Versioning.Mvc 8.1.0 (+ ApiExplorer) · Microsoft.Extensions.Diagnostics.HealthChecks 9.0.0 · Azure.Identity 1.13.1 · Azure.Security.KeyVault.Secrets 4.7.0 · Azure.Extensions.AspNetCore.Configuration.Secrets 1.3.2 · Microsoft.AspNetCore.OpenApi 9.0.0 |
| Application | AutoMapper 12.0.1 (+ DI extensions) · FluentValidation 11.11.0 (+ DependencyInjectionExtensions) · Microsoft.Extensions.DependencyInjection/Http/Logging.Abstractions 9.0.0 · Microsoft.Identity.Client 4.66.1 (MSAL) |
| Infrastructure | Dapper 2.1.35 · Microsoft.Data.SqlClient 5.2.2 · Microsoft.EntityFrameworkCore.SqlServer 9.0.0 (+ Design) · StackExchange.Redis 2.8.16 · Microsoft.Extensions.Configuration.Abstractions/Binder **10.0.2** · Microsoft.Extensions.DependencyInjection.Abstractions 9.0.0 |
| Both test projects | xunit 2.9.3 · xunit.runner.visualstudio 3.0.0 · Moq 4.20.72 · FluentAssertions 7.0.0 · coverlet.collector 6.0.2 · Microsoft.NET.Test.Sdk 17.12.0 |

[observed] The Infrastructure layer's configuration packages are 10.0.2 on a `net9.0` target — inconsistent with the 9.x versions used everywhere else. [observed vs Ashley corpus] The test stack (xUnit + Moq) matches the Ashley Code Quality Standards v1.0.0's C# test-framework requirement; that standard's 80% minimum coverage is not declared anywhere in-repo.

**External services and systems:**

- **SQL Server ×2** — `DefaultConnection` (the GTM BookingPlatform dynamic DB) and `CustomsFilingDatabase` (the customs-filing DB; EF Core per the Infrastructure csproj comment, Dapper elsewhere). Per-environment secrets come from Key Vault (`afi-gtm-bookingplatform-dynamicdb-secret`, `afi-gtm-customsfiling-azuredb-secret` in `afi-{dev,stage,prod}-kv`), also injected as `@Microsoft.KeyVault(...)` env fallbacks. Heavy in-repo SQL surface (the `Scripts\` tree and TSQL byte count).
- **Azure Key Vault** — `afi-dev-kv` / `afi-stage-kv` / `afi-prod-kv`; the application loads secrets at startup via managed identity (`Program.cs` `AddAzureKeyVault`), in addition to the CSI-style env fallbacks in the Helm values.
- **Azure Event Hub (enterprise logging)** — namespace `afi-enterprise-logging-ehns`: `logging-pre-prod-hub` (dev/stage) and `logging-prod-hub` (prod) via the Serilog sink. **Security observation:** the connection strings, with literal SharedAccessKey values, are committed in `appsettings.json` (line 35) and in all three `values-*.yaml` files.
- **CPSC Regulatory API** — `ps-regulatory-api.ashleyfurniture.com` (prod) and `ps-regulatory-api.stage.ashleyfurniture.com` (stage); dev points instead at the in-cluster service `http://afi-ps-regulatory-api.product-systems:5000`. Azure AD client-credentials flow (MSAL), per-environment client IDs, tenant `5a9d9cfd-…`, client secret loaded from Key Vault secret `afi-gtm-cpsc-azuread-clientsecret`. Wired as a typed HttpClient on `CpscService` (`Program.cs:307`); the companion `CPSC_DEPLOYMENT_CONFIGURATION.md` drifts from the values files on the dev URL and the dev/prod client IDs [observed].
- **Redis** — provisioned but conditional: `RedisConnectionHelper` is registered only when a `Redis` connection string exists (`Infrastructure\Dependency.cs:43-48`); no Redis usage observed in the request path as read [scope note]. Compose includes `redis:7-alpine`.
- **Platform dependencies outside the repo** — the `platform/generic-api` Helm chart, the `platform/infra-devops-pipelines` template repo, and the `ashleyfurniture` ACR.
- **Referenced-but-absent clients** — all three values files define logging categories for `System.Net.Http.HttpClient.ICustoms7501ApiClient` and `…ICustomsISFApiClient`; no such clients exist in the codebase (search: zero matches) [observed: dead or planned configuration].
- **SFTP** — appears only as database-tracked counts (`SFTPTrackingController`, `DashboardRepository.GetSftpFilesPendingAsync`); no SFTP client lives in this API [inference: the companion worker service owns the transport].

## Investigative findings — supporting cr002a (sftp-tracking API changes)

Mid-run, the user attached an investigative direction: gather facts from this workspace bearing on **cr002a — "sftp-tracking API changes for outbound status observability"** (`gtm-customs-efiling\Docs\cr002a-nifi-reliability.md`, Draft — the requesting side's authoritative ask to this API's owning team). The CR asks for three new endpoints (A2, A4, A9), two changed in place (A1, A3 — with the A5 cascade embedded), three deprecated (A6), and **no schema change**, and carries four open questions. This workspace answers them. The findings below are organized toward the CR's decision points: its open questions first, then the endpoint verification, then the schema facts.

### The CR's open questions, answered from this workspace

**Open question 1 — v1 version status.** The codebase declares exactly one version: `[ApiVersion("1.0")]` on `BaseApiController` (Extensions\BaseApiController.cs:12), `DefaultApiVersion 1.0`, read from the URL segment (`api/v{version:apiVersion}/…`) or an `X-API-Version` header, `ReportApiVersions = true` (Program.cs:160-173). No v2 exists anywhere. The validator's "v1 deprecated (sunset 2026-01-01)" reflects the Ashley standards corpus's registry, not this codebase — the repo has **no deprecation machinery at all** (no `Deprecation`/`Sunset` header writes anywhere in the code). So A6's deprecation headers are new code, and the CR's in-place cutover (matching signatures, coordinated per-environment windows) is the only realistic shape unless the owning team stands up v2 as part of this work. [evidenced]

**Open question 4 — `Ready`/`Cancelled` provenance.** The tracking table's `TransferStatus` is free-form varchar(50) with no CHECK constraint. Today's writes from this API: `Pending` at the outbound create-at-start POST (`SFTPTrackingService.cs:342` — `Direction.ToLower() == "outbound" ? "Pending" : "Downloaded"`) and `Downloaded` for inbound/statement rows; `PUT {id}` writes whatever status the caller supplies, unvalidated (`SFTPTrackingService.cs:386`). The entity's documented vocabulary is Pending/Sent/Downloaded/Processed/Failed (`SFTPFileTracking.cs:50`). **No code in this repo writes `Ready`, `Cancelled`, `Rejected`, or `Replaced` to the tracking table.** `Cancelled` exists only in the XML-side vocabulary (`OutboundXmlStatus.Cancelled`) and nothing here writes that either. If those states exist in data, something outside this API set them — the CR's "if used" caveat stands and A7's "not requested" is safe. [evidenced]

**Open question 5 — response envelope.** Confirmed, with a naming nuance the CR should absorb: the envelope is `ApiResponse<T>` — `{ success, data, code, message, timestamp (ISO 8601 UTC), correlationId }` (`Domain\Shared\ApiResponse.cs`, Ashley Standard #2). Every sftp-tracking endpoint routes through `BaseApiController.HandleResult`, so the envelope is uniform — but it is not literally `data`/`meta`; the meta fields are flattened top-level. [evidenced]

**Open question 6 — XML-row resend mechanism and vocabulary.** Both halves confirmed, one material caveat.
- *Mechanism confirmed* — the XML row is never regenerated; a resend resets the existing row's status to `Ready`. Two setters exist today: (a) the API writes `Ready` at row creation (DEFAULT constraint 'Ready' on the outbound Status columns; e.g., the 7501 generation flow inserts with Status Ready); (b) the **Support controller's reset endpoints** — `PUT /api/v1/support/isf-outbound/{id}/reset` and `PUT /api/v1/support/entry7501-outbound/{id}/reset` — "manual status resets" that set `Status=Ready, IsProcessed=false, ProcessedDateTime=null` (`SupportController.cs:44-93`). The current answer to "who sets `Ready`": the API at creation; re-queues by manual/administrative Support calls. **A9 formalizes what the Support endpoints do manually** — the owning team can treat A9 as the typed, monitor-facing sibling of those endpoints (type-agnostic route, no username body, idempotent 200). [evidenced]
- *Vocabulary caveat* — the XML row's `Status` is varchar(20) NULL DEFAULT 'Ready', documented `Ready, Pending, Sent, Failed, Cancelled` (010_Add_Status_Columns_Migration.sql), and enforced in code by `OutboundXmlStatus` enum validation on the PUT status endpoint (`SFTPTrackingService.cs:516-521`). **`Rejected` and `Processed` are not in the value set** — the A5 cascade's writes would fail the API's own validation today. The DB column physically accepts them (no CHECK constraint; both fit varchar(20)); what needs widening is the API's enum/validation plus the column's documented vocabulary (extended property). Also note `IsProcessed` semantics: set true only when status becomes `Sent` or `Failed` (`Entry7501OutboundXMLRepository.cs:132-139`) — the cascade must define `IsProcessed`/`ProcessedDateTime` behavior for `Rejected`/`Processed`, and explicitly not for `Replaced` (tracking-side only). [evidenced]

### Endpoint inventory — verified against the code, three discrepancies

The CR's inventory matches the controller (`SFTPTrackingController.cs`, route `api/v{version:apiVersion}/sftp-tracking`). Verified present: processing-count (A6 target), GET next (A1), POST root (A3), PUT `{id}` (A6 target), PUT `outbound/{type}/xml/{id}/status` (A6 target), and the three unchanged endpoints (GET `inbound/{type}/check`, POST `inbound/{type}/xml`, POST `statement-extract`).

1. **An omitted endpoint:** `GET inbound/{type}/filenames` (controller API 3 — the inbound deduplication list, referenced by this repo's own NiFi design doc) appears nowhere in the CR — neither in the endpoint inventory nor the unchanged list.
2. **No-work status code:** the CR states "404 (no next message)" as established behavior (A1 and the acceptance criteria); the code returns **204 No Content** on an empty queue — the service returns `Success(null)` and `HandleResult` maps null-value success to `NoContent()` (`BaseApiController.cs:34-36`). The acceptance criterion should say 204 — or the change should deliberately define 404 — since NiFi routes on this signal.
3. **The check endpoint's semantics:** the CR says the inbound check "reports whether a file is fully processed (from the inbound XML tables)". The code queries **SFTPFileTracking** — `Direction == "Inbound" && TransactionType == type && FileName == fileName` (`SFTPFileTrackingRepository.cs:121-128`) — i.e., *existence of a tracking row*, not completion status, and not the inbound XML tables. The CR's "intrinsic retry support" argument leans on that endpoint's semantics; the wording should be corrected to what the code does.

Also verified for A1/A2: GET next today returns the full record including the payload — `TransactionId` (int, the XML row ID), `RefNo` (OrderNumber), `FileName`, `XmlContent`, `Priority=0` — so the split is feasible off the existing shape. **A design detail the CR does not capture: GET next applies a server-side XSLT namespace transformation by default** (`applyNamespaces=true`; `TransformIsfXml`/`Transform7501Xml`, `SFTPTrackingController.cs:96-120`). When the payload moves to A2, the transformation must move with it or be pinned into A2's contract — otherwise files reach QuestaWeb without its namespaces. And today the claim-marking on GET next lands on the **XML row**, not the tracking record the CR's A1 sentence describes: `GetNextAndMarkProcessedAsync` selects `Status == 'Ready' || Status == null` (the null tolerance is the backward-compat seam), oldest first, and marks `Pending` (`Entry7501OutboundXMLRepository.cs:80-99`). [evidenced]

### Schema facts bearing on "no schema change"

- `SFTPFileTracking` (008_SFTPFileTracking_CreateTable.sql): `FileName` varchar(255) NOT NULL **with `IX_SFTPFileTracking_FileName`** — A4's exact-match lookup is already indexed; `TransactionType` varchar(10) NULL, `Direction` varchar(20) NOT NULL, `TransactionID` varchar(50) NULL — each singly indexed; composite `IX (TransactionType, TransferStatus)` exists. The "no schema change" claim holds for both lookup keys; a composite for the A8 sweep remains the owning team's indexing decision, as the CR says. [evidenced]
- **Direction-value hazard for the A8 match:** the table's documented vocabulary is "(Upload, Download)" (extended property) while the code writes `Outbound`/`Inbound` (DTO doc: "Outbound or Inbound"; the count query compares `Direction == "Outbound"` exactly, `SFTPFileTrackingRepository.cs:115`). With no CHECK constraint, historical rows may carry either vocabulary — A8's `TransactionType`/`Direction`/`TransactionID` match needs a case/value normalization rule stated in the design. [inference from the documented drift]
- **`transactionId` typing:** A3's linkage field lands in `TransactionID varchar(50)` (string), while the XML row IDs it links are ints (`NextOutboundXmlResponseDto.TransactionId` is int). The string column accepts int values and A8's match compares strings — the owning team should state the canonical string form. [inference]
- XML tables: `Status` varchar(20) NULL DEFAULT 'Ready' (outbound) / 'Received' (inbound, statement), with `IsProcessed`/`ProcessedDateTime` present — no CHECK constraints anywhere in the migration. [evidenced]
- Resilience context: `CustomsFilingDbContext` runs EF Core `EnableRetryOnFailure(3, 5s)` and a 30-minute command timeout — added specifically for "high concurrent load from NiFi polling" (`Infrastructure\Dependency.cs:90-105`). A5/A8's transaction boundaries compose with this retry policy: retry-on-failure re-executes the whole operation, so the supersede sweep's idempotency matters by construction. [evidenced; the idempotency implication is inference]

### Minor

- The processing-count deprecation (A6) quietly resolves a doc-vs-code drift in this repo: the NiFi design doc (`Scripts\CustomsFilingDB\nifi-design.md`) says the count comes from the outbound XML tables (`IsProcessed = false`), but the code queries `SFTPFileTracking` by `TransferStatus = 'Pending'` (`SFTPFileTrackingRepository.cs:111-119`).
- The CR's `QuestaWeb-*` caller names align with this repo's NiFi vocabulary (`downloadedBy: NiFi-ISF-Inbound-Process`, `nifiProcessorName` samples in `customs-efiling-db.md`).
- The CR's gateway placement ("behind the `global-trade-customs` gateway") is consistent with the base Helm values' ingress additionalPaths (`/customs`, `/swagger`).

## Limitations

- The pipeline template repo (`platform/infra-devops-pipelines`) and the `platform/generic-api` chart were not read; template parameter semantics (`HasConfigs`, `UseHelm`, backup/persistence wiring) are inferred from usage in this repo only.
- No build, test, or runtime verification was performed — the run is read-only by the persona's posture.
- Reading was manifest- and config-driven with spot reads of code (`Program.cs` via targeted search; no controller bodies read end to end); the dependency inventory is not an exhaustive code trace.
- The registry profile's description, topics, and license are empty in the API response — recorded as found, not invented.
- Date honesty: the workspace HEAD is the 2026-11-05 commit; the registry's `pushed_at` is 2026-11-17 — the profile reflects the later push (post/branch activity after the last commit), the code facts reflect the Nov 5 tree.
- The CR was read in full; the requesting repo's other material (cs002, `nifi-ideas.md`, the NiFi flows' canvases) was not read — the CR is self-contained by its own claim, and this run's scope is this workspace.
- The ISF outbound repository was verified by interface symmetry with the 7501 repository (same interface, identical call sites in the service); its file was not read line by line.
- All file:line citations in the investigative section are from HEAD `e082722`.
