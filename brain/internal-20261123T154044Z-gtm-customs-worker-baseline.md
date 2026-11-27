---
tags:
  - session-record
project: gtm-customs-worker
session: 2026-11-23-gtm-customs-worker-baseline
captured: 2026-11-23T15:40:44.818Z
agent: opencode
source: inbox/internal/processed/internal-20261123T154044Z-gtm-customs-worker-baseline.md
workspace: "[[gtm-customs-worker]]"
---


# Session summary — gtm-customs-worker baseline analysis

## Request

Spawned as the analyst minion for the `repo-analysis` skill's second live run, on the
`gtm-customs-worker` workspace (cloned by the master at 15:32:59Z). Scope per the launch
prompt: the standardized baseline only (repo-analysis section 2) — no investigative
questions. The session loaded `virtual-minion-bootstrap`, assumed the generic-analyst
persona, verified the working repository, and closed on the `goodbye` keyword.

## Work performed

Read-only assessment at HEAD `4d5a3dc` ("GTMG-2156 Alerts", 2026-10-06) on `master`,
clean and in sync with origin — the registry's `pushed_at` matches the HEAD, so no
staleness gap. All three baseline areas assessed:

- **GitHub profile (condensed):** `afi-internal/gtm-customs-worker`, internal, default
  branch `master`, C# 232,113 bytes (plus PowerShell 6,386, Dockerfile 335), 676 KB,
  4 open issues; description/topics/homepage/license all empty (recorded as found).
  API authenticated with the host's stored git credential.
- **Deployment environment:** Azure DevOps pipelines ×3 (main CI/CD, operations,
  worker start/stop with selective worker control via the Customs API's
  worker-control endpoints), shared templates from `platform/infra-devops-pipelines`,
  Helm deploy through an external chart into namespace `global-trade`
  (`{env}-customs-worker`), runtime-only non-root Dockerfile. Findings: the production
  stage carries placeholder Managed Identity values (`PROD_CLIENT_ID_HERE` /
  `PROD_RESOURCE_ID_HERE`); the service is singleton by design (replicaCount 1,
  autoscaling and PDB deliberately disabled — shared DB queue, no row-level locking);
  legacy raw `deployment.yaml`/`configmap.yaml` coexist with the Helm path; the deploy
  pattern is the legacy Azure DevOps shape rather than the a1p6m `PlatformApplication`
  flow of the current Ashley deployment standard (recorded as observation); README
  drifts from the tree (clone URL, values-file names, single-worker description vs
  seven registered workers).
- **External dependencies:** nuget.org-only NuGet (Serilog + Azure Event Hub sink,
  Key Vault client, Polly resilience, App Insights); seven typed HttpClients targeting
  the companion Customs API (`gtm-customs-api`) with Polly retry/circuit-breaker and
  45-minute timeouts on the heavy clients; Azure Event Hub enterprise logging
  (`afi-enterprise-logging-ehns`), Key Vault `afi-{stage,prod}-kv`, conditional App
  Insights; test project carries 10.0.2 DI packages on a net9.0 solution and one real
  test file against seven workers.

**Security finding (redacted in the artifact):** literal Event Hub connection strings
with SharedAccessKey values are committed — the pre-prod key in `appsettings.json`,
`appsettings.Staging.json`, and `appsettings.Development.json`, and a **production**
key in `appsettings.Production.json:19`. The Key Vault override in `Program.cs:42`
masks but does not remove the committed literals. Credential values are reproduced
nowhere in the artifact or this summary.

## Decisions

- The committed credentials are reported as findings, redacted — remediation belongs
  to another session per the persona's nothing-changes posture.
- Divergences (a1p6m pattern, prod placeholders, README drift, version skew) recorded
  as observations with provenance markers, not acted on.
- The artifact was drafted in the cs010 scratch
  (`temp\2026-11-23-gtm-customs-worker-baseline\`), live-reviewed with the user, and
  posted as-authored on the `goodbye` close (no corrections received).

## Jira items

None touched or created — no EAT keys this session; no board association expected.
(The workspace's recent commits reference GTMG-2156; observed only, not acted on.)

## Follow-ups

- **Repo owners:** remediate the committed Event Hub keys (including the prod key);
  wire the production-stage Managed Identity; address the test-coverage gap and the
  10.0.2-on-net9.0 package skew; reconcile the README.
- **Framework (the ingestion pass):** the artifact's pass-tail conversion yields all
  four record classes for this workspace — the `gtm-customs-worker` workspace note,
  the session record, the analysis-report note, and this remote's first repo note.

## Open questions

None from the user. The artifact's Limitations section carries what could not be
assessed from the clone: the external Helm chart internals (including the
ServiceMonitor-vs-no-HTTP-endpoint tension), the pipeline-template semantics, the
companion API repo, and the runtime worker-control state.
