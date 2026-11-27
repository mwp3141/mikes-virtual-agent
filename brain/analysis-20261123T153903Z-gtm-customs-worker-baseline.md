---
tags:
  - analysis-report
question: standard baseline assessment
workspace: "[[gtm-customs-worker]]"
session: "[[internal-20261123T154044Z-gtm-customs-worker-baseline]]"
captured: 2026-11-23T15:39:03.283Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261123T153903Z-gtm-customs-worker-baseline.md
---


# Standard baseline assessment — gtm-customs-worker

## The question

The framework's standardized repo-analysis baseline on this workspace, per the `repo-analysis` skill section 2: the condensed GitHub-maintained profile via the API, the deployment environment, and the external dependencies — in that fixed order. No investigative questions were attached to this run; it is a baseline-only assessment, run to make the workspace comparable and complete in the framework's corpus.

## Method and scope

- **Workspace:** `C:\Users\mpennell\source\repos\gtm-customs-worker`, reused as-is — origin matches the target remote; the workspace was never mutated (the run is read-only).
- **HEAD examined:** `4d5a3dc` ("GTMG-2156 Alerts", 2026-10-06T07:27:50Z) on `master`, clean worktree, in sync with `origin/master` — the registry's `pushed_at` is 2026-10-06T07:27:51Z, so the HEAD examined is the latest push and there is no staleness gap between profile and tree.
- **Sources:** the workspace's own declarations first — package manifests, the three Azure DevOps pipelines, the Dockerfile, the Helm values and raw Kubernetes manifests, the four-file appsettings hierarchy, `Program.cs`; the GitHub REST API for the registry profile and language breakdown (authenticated with the host's stored git credential for `github.com`); the tree itself for structure.
- **Excluded:** no build, test, or runtime execution; no read of the referenced external repos (`platform/infra-devops-pipelines` templates, the external Helm chart, the companion Customs API repo); no code-quality or security audit beyond what the declared files themselves surface.
- All three baseline areas were assessed; limitations are listed at the end, nothing skipped silently.

## Baseline

### 1. GitHub-maintained profile (condensed)

`GET https://api.github.com/repos/afi-internal/gtm-customs-worker` (+ `/languages`), captured 2026-11-23:

- **Identity:** owner `afi-internal`, repo `gtm-customs-worker` — https://github.com/afi-internal/gtm-customs-worker · visibility **internal** · not archived · default branch `master`
- **Profile fields:** description empty · topics none · homepage none · license none (the README carries only a © 2026 Ashley Furniture footer; no LICENSE file) · size 676 KB · open_issues_count 4 · created 2026-03-13 · pushed_at 2026-10-06T07:27:51Z
- **Language bytes:** C# 232,113 · PowerShell 6,386 · Dockerfile 335

Structure on disk: a two-project .NET 9 solution — `Ashley.GTM.Customs.Worker` (the worker service) and `Ashley.GTM.Customs.Worker.Tests`; `kubernetes\` holding one base Helm values file, three per-environment values files, and a legacy raw `deployment.yaml` + `configmap.yaml`; three Azure DevOps pipelines at the root (main CI/CD, operations, worker start/stop); one deploy script. The documentation corpus is unusually heavy: ~40 root-level markdown files (FIX/SUMMARY/CHECKLIST/RESTART/GUIDE — ImagePullBackOff, Kubernetes connection errors, managed identity, health checks, pipeline restart and start/stop procedures, Tier-2 operations) plus 85 documents under `docs\` [observed: a long operational-troubleshooting trail].

README drift [observed]: the clone URL points at Azure DevOps (`dev.azure.com/AshleyFurniture/GTM/_git/...`) while the git remote is GitHub; the project-structure section names `values-dev.yaml`/`values-prod.yaml`, which do not exist (actual: `worker-values-{dev,stage,prod}.yaml`); and it describes a single timer-driven `CustomsWorker`, while the code registers seven workers.

### 2. Deployment environment

- **Runtime:** .NET 9 Worker Service (`Microsoft.NET.Sdk.Worker`, `net9.0`) — a headless background host registering seven hosted workers: Inbound7501, InboundISF, Outbound7501Processor, Outbound7501Reconciler, OutboundISF, StatementExtract, and NiFiMonitoring (`Program.cs:106-112`). The `Program.cs` header comments claim some workers are disabled "for debugging"; as written, all seven are registered and gating is purely per-worker `Enabled` configuration [observed: comments lag the code].
- **Container:** repo-root `Dockerfile` — runtime-only image on `mcr.microsoft.com/dotnet/aspnet:9.0`, pre-built binaries copied from `app/` (the pipeline builds with `BuildFromArtifact: true`), non-root user uid 1000, `ASPNETCORE_URLS=http://+:8080`, forwarded-headers enabled.
- **CI/CD:** Azure DevOps, on shared templates from the `platform/infra-devops-pipelines` repo. `azure-pipelines.yml`: Build (SDK 9.0.100; image pushed to ACR `ashleyfurniture` as `afi/customs-worker`, tag `$(Build.BuildId)`) → Development → Staging → Production, chained by `dependsOn` into environments `dev-kube.global-trade` / `stage-kube.global-trade` / `prod-kube.global-trade`; triggers on `master`, `develop`, `features/*`.
- **Production is not wired [observed]:** the PROD stage carries placeholder Managed Identity values — `PROD_CLIENT_ID_HERE` / `PROD_RESOURCE_ID_HERE` with a TODO comment (`azure-pipelines.yml:178-182`) — so the production deployment path, as committed, would inject placeholders into the `azureIdentity` Helm overrides.
- **Deployment mechanism:** Helm (`UseHelm: true`) with base `customs-worker-helm-values.yaml` plus `worker-values-{dev,stage,prod}.yaml`; release name `{env}-customs-worker`, namespace `global-trade`. The chart itself is **not in this repo** (see limitations). Azure pod-identity style `azureIdentity` block, enabled, with per-environment user-assigned managed identities — dev and stage wired to distinct subscriptions (`ashley-supplier-gtm-api-role-{dev,stage}-eastus-mi`), noted in comments as "same managed identity as the API since both are in the same namespace".
- **Singleton by design [observed]:** `replicaCount: 1` in all three environments; autoscaling explicitly disabled with the values-file comment "Queue-based workers should run as single instance to prevent race conditions — workers pull from shared database queue with no row-level locking" (`worker-values-stage.yaml:35-42`); pod disruption budgets consequently disabled ("with only 1 replica, PDB would block all updates"). Rolling updates use `maxUnavailable: 1`, so deploys and restarts pass through zero-capacity windows — a deliberate, documented trade.
- **Per-environment specifics:** dev runs `DOTNET_ENVIRONMENT=Development` inside AKS, image tag `latest`/`Always`; stage and prod run `Staging`/`Production` with tag `stable`/`IfNotPresent`; the API base URL is overridden in-cluster (`http://{dev,stage,prod}-ashley-gtm-customs-api:5000`) while the appsettings defaults point at the public gateway (`globaltrade[.stage].ashleyfurniture.com`) — the Helm envVars win [observed: two URL regimes]. `TZ=America/Chicago` everywhere.
- **Observability:** Application Insights registered only when an instrumentation key is configured (injected via Kubernetes secret `appinsights-secret`, `optional: true`); Serilog logs to the enterprise Azure Event Hub. ServiceMonitor is enabled for stage (30 s) and prod (15 s), off in dev — while the base values deliberately omit health probes because "the worker doesn't expose HTTP endpoints". What the ServiceMonitor actually scrapes is not answerable from this repo [inference: chart internals not in-repo].
- **Operational control surface:** two manual pipelines. `azure-pipelines-operations.yml` — status / scale / restart / config-update. `azure-pipelines-scale.yml` — start/stop/restart with **selective worker control**: it calls the Customs API's `POST /customs/api/v1/worker-control/bulk-update` (all six controllable workers) or `/selective-update` (named workers: Inbound7501, InboundISF, Outbound7501Processor, Outbound7501Reconciler, OutboundISF, StatementExtract), then performs a rolling restart. The flags live in the API's database (`WorkerControlFlags` table per the pipeline's own diagnostic output) — runtime enable/disable state is environment data, not in this repo.
- **Legacy declarations alongside Helm [observed]:** a raw `kubernetes\deployment.yaml` + `configmap.yaml` (image `acrgtmdev.azurecr.io/afi/customs-worker:latest`, 1 replica, 100m/256Mi → 500m/512Mi, `runAsNonRoot` uid 1000) coexists with the Helm path — two parallel deployment declarations of the same service. The README still instructs `kubectl apply` on the raw manifests.
- **Platform-divergence observation:** the deploy path here — Azure DevOps pipelines, repo-managed Helm values and raw manifests, per-env identity wiring by hand — is the legacy pattern, not the Ashley One Platform (`a1p6m`) `PlatformApplication` flow the current Ashley deployment standard prescribes (standard document retrieved this session, self-declared v2.1.2). Recorded as an observation; any migration decision belongs to another session.
- The root-level fix/procedure docs corroborate a previously turbulent rollout (ImagePullBackOff, Kubernetes connection errors, managed identity, health-check and pipeline-restart fixes), consistent with the Tier-2 operations guide and runbook also present.

### 3. External dependencies

**Package manifests** (NuGet; `NuGet.config` clears sources and declares nuget.org only — no internal feed; no private shared-library dependencies, no cross-solution project references):

| Project | Packages (version) |
|---|---|
| Ashley.GTM.Customs.Worker | Microsoft.Extensions.Hosting / Http / Http.Polly 9.0.0 · ApplicationInsights.WorkerService 2.22.0 · Serilog.AspNetCore 8.0.2 · Serilog.Sinks.File 6.0.0 · Serilog.Sinks.AzureEventHub 6.0.0 · Serilog.Enrichers.CorrelationId 3.0.1 · Serilog.Formatting.Compact 2.0.0 · Azure.Messaging.EventHubs 5.11.5 · Azure.Identity 1.13.1 · Azure.Security.KeyVault.Secrets 4.7.0 |
| Ashley.GTM.Customs.Worker.Tests | xunit 2.9.2 · xunit.runner.visualstudio 2.8.2 · Moq 4.20.72 · coverlet.collector 6.0.2 · Microsoft.NET.Test.Sdk 17.12.0 · Microsoft.Extensions.DependencyInjection 10.0.2 · Microsoft.Extensions.Logging.Abstractions 10.0.2 |

[observed] The test project's DI/logging packages are at 10.0.2 on a `net9.0` solution — the same version-skew pattern recorded in the companion API repo's Infrastructure layer. [observed] The test stack (xUnit + Moq) matches the Ashley Code Quality Standards' C# requirement (retrieved this session); no coverage threshold is declared in-repo, and the test surface is thin — one real test file (`OutboundISFWorkerTests.cs`) plus a `UnitTest1.cs` placeholder against ~232 KB of C# and seven workers.

**External services and systems:**

- **Customs API (companion repo, `afi-internal/gtm-customs-api`)** — the worker's only application-level integration surface: seven typed HttpClients (`CustomsApiClient`, `Customs7501ApiClient`, `CustomsISFApiClient`, `InboundISFApiClient`, `StatementExtractApiClient`, `NiFiMonitoringApiClient`, `WorkerControlClient`), all pointed at `CustomsApi:BaseUrl`, each with Polly retry (3 attempts, exponential 2^n s) and circuit breaker (5 consecutive failures → 30 s break). Timeouts: **45 minutes** on the four heavy clients (comment: "increased for complex orders"), 60 s for NiFi monitoring, 30 s for worker control (`Program.cs:114-189`).
- **Azure Event Hub (enterprise logging)** — namespace `afi-enterprise-logging-ehns`: `logging-pre-prod-hub` (dev/stage, `generic-logging-pre-prod-send-key`) and `logging-prod-hub` (prod, `generic-logging-prod-send-key`) via the Serilog sink. **Security observation:** connection strings with literal SharedAccessKey values are committed in `appsettings.json` (line 16), `appsettings.Staging.json` (line 19), and `appsettings.Development.json` (line 30) — all pre-prod — and, more seriously, a **production** key in `appsettings.Production.json` (line 19). The credential values are deliberately not reproduced in this report. `Program.cs` attempts a Key Vault override first (secret `afi-gtm-bookingplatform-eventhub-connectionstring`, bound over the config value before Serilog reads it, `Program.cs:42`) — the committed literals remain the effective fallback whenever the vault path is absent or fails. The Helm values files carry no secrets [observed].
- **Azure Key Vault** — `afi-stage-kv` / `afi-prod-kv` via `DefaultAzureCredential` (`KeyVault:VaultUri`); loads the Event Hub connection string at startup; dev has no vault URI configured (dev appsettings define none).
- **Azure Application Insights** — conditional; enabled only with a configured instrumentation key.
- **Azure Managed Identity** — per-environment user-assigned identities via the `azureIdentity` Helm values (dev/stage wired, prod placeholder).
- **NiFi** — monitored through the API by `NiFiMonitoringWorker`; cadence differs by file: base appsettings says "Dev/Staging = 15 minutes, Prod = 2 hours", the stage file sets 30 minutes, dev 1 day [observed drift].
- **Legacy VHS system** — referenced only as payload fields in worker settings (`VhsName: VHSSERVER` / `masteryy`), i.e., an indirect dependency through the API.
- **Container registry** — ACR `ashleyfurniture` (pipeline build), `acrgtmdev.azurecr.io` (legacy raw manifest).
- **Platform dependencies outside the repo** — the `platform/infra-devops-pipelines` template repo and the external Helm chart.
- The companion API's own standardized baseline was captured the same day (session `2026-11-23-gtm-customs-api-baseline`); the two services share the namespace, the same pipeline-template repo, and the Event Hub logging namespace.

## Limitations

- The Helm chart is external and was not read; ServiceMonitor-vs-no-HTTP-endpoint tension, probe semantics, and deployment strategy details are unresolvable from this workspace.
- The `platform/infra-devops-pipelines` templates were not read; template parameter semantics (`HasConfigs`, `UseHelm`, `HelmOverrideFiles` merge behavior) are inferred from usage in this repo only.
- The companion Customs API repo was not read; its dependency posture is recorded here only as observed from the worker's client configuration.
- No build, test, or runtime verification was performed — the run is read-only by the persona's posture.
- Reading was manifest- and config-driven with targeted code reads (`Program.cs` end to end; worker implementations not read line by line); the dependency inventory is not an exhaustive code trace.
- The registry profile's description, topics, and license are empty in the API response — recorded as found, not invented.
- Runtime worker enable/disable state (the `WorkerControlFlags` data) and vault contents are environment data, not observable from the clone.
- All file:line citations are from HEAD `4d5a3dc`.
