---
tags:
  - session-record
project: home-lab-operations
session: minion-generic-developer-2026-11-30-5
captured: 2026-11-30T16:56:31.935Z
agent: claude-code
board-keys:
  - T-001
source: inbox/internal/processed/internal-20261130T165631Z-home-lab-operations-minion-generic-developer-2026-11-30-5.md
workspace: "[[home-lab-operations]]"
---


# hogwarts cs001: MVP window finished, delivered and awaiting user acceptance

## Request

As the generic-developer minion on `home-lab-operations` (branch `next-gen`):
- Bring the clone up to date and check that `ed454eb` (the step 3 ticks made on MERCURY) is on origin.
- Resume the cs001 MVP window, paused at S2, and check the plan and CS checkboxes against the live cluster.
- Hold step 4 (CA retirement) until the user relays that cs002's through-edge validation passed.
- Continue the window one step at a time. The user then asked for Task 10 and Task 11, plus the closing ceremonies.

## Work performed

- **Repo:** already up to date (the reported "18 behind" no longer held). `ed454eb` is on `origin/next-gen`, so nothing was stranded.
- **Reconciliation:** steps 1–3 matched the live state. The edge pod was Running, LiteLLM was on NodePort 30400 with no Ingress, `apps.hogwarts` resolved to .7, and `kreature.hogwarts` returned NXDOMAIN.
- **S2:** the user relayed "cs002 through-edge validation passed (2026-11-30)". Ticked in `ba7bb9c`.
- **Step 4:** `retire-hogwarts-root.ps1` passed and removed the ClusterIssuer and the CA Secret from SATURN. The user disabled SATURN's ingress add-on (H8). Verified: no DaemonSet or IngressClass left, kreature returns 200 through the edge. Committed `fa9b98b`.
- **Step 5a, the redeploy check:** the edge was redeployed twice, with a temporary annotation and then after reverting it (Helm revisions 4 and 5). All smoke tests passed both times. Run 1 logged one transient host-port `FailedScheduling`, resolved in under a second. Committed `917748c`.
- **Acceptance leg 1:** all 15 MVP validation items passed and are ticked with their results. Committed `805a485`.
- **Push:** with the user's word, pushed `ed454eb..805a485`.
- **Task 10, current-state docs:**
  - `e369a7f` covers the GANYMEDE README and design doc, SATURN's README, the EDGE README and design doc, and the next-steps hint in `GANYMEDE/build/install.sh`.
  - `3d07074` covers `hogwarts-architecture.md` (new Services § Edge, the DNS names, the TLS rewrite, 4 new decision rows, the Kreature section), `hogwarts-kubernetes.md` (Ingress & TLS rewrite, new `## Port registry`), `hogwarts-operations.md` (the CA section replaced by `## Edge`), `opnsense-design.md`, `secrets/README.md` and the root README.
  - The sweep is clean apart from deliberate retirement notes and `hogwarts-ideas.md`, which is updated at close.
- **Task 11:** the CS status was set to "Delivered — awaiting user acceptance". Committed `4ddcf74`.

## Decisions

- **Leg 2 stays after leg 1:** cs001's own leg 1 had to pass first (CS Acceptance). The user agreed.
- **Clients deferred:** the user will migrate the clients later. Per Task 11's "no receipt yet" path, stage 5 ends at "delivered — awaiting user acceptance". The CS can't close before the receipt.
- **Leg 1 deviations, recorded in the CS:**
  - V1 needed `max_tokens` 400, because Qwen3's thinking uses up 20 tokens before the answer.
  - The `web` redirect returns 301, not 308.
  - V6 also shows Traefik's built-in `ping` and `prometheus` routers, on internal-only entrypoints.
  - V9's DNS probe was proven with `getent`, because netshoot v0.13's `nslookup` and `dig` segfault in every namespace.
  - V11: connections asking for `cybertotem.net` are refused, since there is no certificate before the Public phase.

## Board items

- None touched. Related: T-001 ("Remediate the committed OPNsense config backup credentials"). `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` is still tracked on `next-gen`. This session did not touch it.

## Follow-ups

- **Push:** 3 local commits are unpushed (`e369a7f`, `3d07074`, `4ddcf74`; 3 ahead, 0 behind). The push at Task 11 was refused because it wasn't authorized. It needs the user's word.
- **User:**
  - H9: run `certutil -delstore` on both clients, then delete the `hogwarts-root` key pair from isolated storage.
  - H11, leg 2: on both clients, copy `resources/opencode.jsonc` and chat on a vLLM model and an Ollama model, using the CLI where OpenCode Desktop 2.x is installed. That receipt accepts both cs001 and kreature cs002.
  - OPNsense `config.xml` export, kept off-repo (I-010).
- **On the receipt (the master's admin pass or a new minion):**
  - Tick Step 5's client part plus the H9 items, and record the receipt in the CS Acceptance section.
  - Then run Task 12, the close, after kreature cs002 merges: ideas updates (I-008 Done, mint F1, I-005 note, which also fixes I-005's now-broken `#certificates-hogwarts-root-ca` link, and re-examine I-014), delete the migration scripts, move the CS and plan to `Docs/history/`, merge.
- **Plan fixes worth folding into the history copy or a later plan:**
  - V11's snippet: the loop variable `$p` overwrites `$P` (PowerShell variable names ignore case).
  - V1's `max_tokens` is too small.
  - V9 should use `getent`, not `nslookup`.
- **Outside cs002:** litellm-postgres shows 7 restarts. The last one was 2026-10-22 (exit 255, reason Unknown), at the same time as vllm's 39-day age, so most likely a node or MicroK8s restart. It is not restarting now.

## Open questions

- None blocking. Whether to purge the tracked OPNsense export from history is T-001's question.
