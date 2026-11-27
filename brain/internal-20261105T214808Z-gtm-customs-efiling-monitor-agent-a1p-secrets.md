---
tags:
  - session-record
project: gtm-customs-efiling-monitor-agent
session: opencode 2026-11-05 (gtm-customs-efiling-monitor-agent)
captured: 2026-11-05T21:48:08.442Z
agent: opencode
source: inbox/internal/processed/internal-20261105T214808Z-gtm-customs-efiling-monitor-agent-a1p-secrets.md
workspace: "[[gtm-customs-efiling-monitor-agent]]"
---


# Session summary — a1p deployment docs and secrets setup

## Request

Document deployment of the gtm-customs-efiling-monitor-agent service to the a1p (a1p6m) dev environment with ArgoCD, including secrets handling; then set up the application's secrets following the platform's documented pattern, using the sibling enterprise-architecture-hub-snow-adapter repo as the working reference.

## Work performed

- Added a Deployment section to README.md, then split the content per basic-docs/basic-sdlc conventions at the user's request: README keeps a high-level 4-step flow (PR merge → GitHub Actions build → ArgoCD auto-deploy to dev → manual stg/prd promotion via the Promote Tag workflow); the detail moved to a new Docs/efiling-agent-design.md (pipeline flow, .platform/kubernetes layout, secrets procedure, kubectl verification, ArgoCD UI at https://a1p-apps-argocd.o11n.a1p6m.com/).
- Aligned the .platform manifests to the p6m Secret Injection walkthrough (developer.p6m.dev/docs/development/deployments/walkthrough/secrets/): added `spec.secrets` entries `customs-efiling-db-credentials` and `questaweb-sftp-credentials` to .platform/kubernetes/base/application.yaml; emptied .platform/kubernetes/dev/application_patch.yaml (`config: {}`), replacing the previous DB_CONNECTION_STRING-in-config approach that used `${customs-efiling-db-user}` / `${customs-efiling-db-password}` placeholders (no such interpolation is documented by the platform).
- Vault identified as `gcema44c69488` (collision-resistant name; `feature.p6m.dev/use-keyvault-collision-resistant-name` annotation). Documented the compact-JSON secret format for both credential sets and that the platform fails to parse whitespace in the JSON.
- Diagnosed the `az keyvault secret set` failures on Windows PowerShell: `az` is a cmd batch wrapper that re-parses arguments; bare embedded quotes get stripped from the stored value (invalid JSON), and a `)` in the password breaks cmd parsing outright ("was unexpected at this time"). Whitespace in the JSON also shifts PowerShell→cmd quote parity — which is why a compact command can appear to succeed while storing quote-stripped, invalid JSON.
- After the user set the secrets manually and verified them working, updated Docs/efiling-agent-design.md: status callout (both secrets provisioned in vault `gcema44c69488`, ExternalSecrets synced), Azure Portal documented as the verified method, `az` CLI marked unreliable on Windows (confirmed empirically), `Set-AzKeyVaultSecret` documented as the CLI-family alternative, plus a `secret show` verification step.
- Consulted the ashley-standards MCP server (deployment and folder-naming standards) while authoring the deployment docs; the responses carried no standard id or version, so no citations were recorded.

## Decisions

- Doc split: README high-level; details in Docs/efiling-agent-design.md (user request).
- Secrets mechanism: `spec.secrets` + JSON key/value vault secrets, mirroring the snow-adapter's `service-now-credentials` pattern; dashed key names (`customs-efiling-db-user`/`-password`, `questaweb-sftp-user`/`-password`).
- Azure Portal chosen as the documented, verified way to set vault secrets; the `az keyvault secret set` commands were removed from the docs.
- Compact JSON (no whitespace/newlines) mandated for vault secret values.

## Follow-ups

- App wiring (user plans code changes next): pods cannot consume dashed JSON keys as environment variables (invalid env names) — the keys likely need renaming to `CUSTOMS_EFILING_DB_USER`-style, or the app must assemble the values; verify what the pod actually received with `kubectl exec ... -- env | grep -iE 'customs|questaweb'` first. Documented as "Known gap" in the design doc.
- `admins` (Entra group object IDs) not yet configured on either secret; the walkthrough recommends adding them with the group name as a trailing comment.
- Rotate the DB service-account password: it was pasted into this agent session's transcript while debugging the `az` command (value not recorded here).
- Docs/efiling-agent-design.md has uncommitted local edits; README and manifests are already merged via PR #12 "Initial dependencies" (version bump to 0.1.14). PR #11 "Removed secret to reset and purge p6m resources" had purged a prior secret setup — relevant context for the Argo troubleshooting in this session.

## Open questions

- Whether `Set-AzKeyVaultSecret` becomes the standard CLI path or the portal remains the way (alternative documented but untested here).
- Exact env-var naming the platform derives from dashed vault keys — to be confirmed against the live pod before the app code consumes the secrets.
