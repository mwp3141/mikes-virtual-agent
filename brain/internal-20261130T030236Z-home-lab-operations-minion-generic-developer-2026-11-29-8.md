---
tags:
  - session-record
project: home-lab-operations
session: minion-generic-developer-2026-11-29-8
captured: 2026-11-30T03:02:36.448Z
agent: claude-code
source: inbox/internal/processed/internal-20261130T030236Z-home-lab-operations-minion-generic-developer-2026-11-29-8.md
workspace: "[[home-lab-operations]]"
---


# cs001 execution: Phase A complete, MVP window paused at S2

## Request

Continue executing the cs001 plan (`Docs/cs001-next-gen-plan.md`, accepted
to proceed 2026-11-29) as the generic-developer minion, resuming at Phase A
H1/H2 (prior head 978e28a), on branch `next-gen` only.

## Work performed

- **Phase A (before the window), all done:**
  - H1/H2: workstation tooling confirmed (kubectl, Helm v4.1.4, both
    contexts Ready); agent key set.
  - Task 1: render check 12/12; code review by a dispatched reviewer (no
    Critical/Important). Four Minor fixes: dropped the dead ClusterIP egress
    rule, added a websecure 404 isolation smoke test, made
    `retire-hogwarts-root.ps1` fail on any Ingress, updated the
    `edge-design.md` status line.
  - Task 2: Calico enforces NetworkPolicy on GANYMEDE.
  - H3: edge NIC added on JUPITER. H4: `02-network.sh` all PASS (edge0
    holds .8; ARP now answered by the edge MAC). H5: GANYMEDE ingress
    already disabled.
  - Task 3: hostIP gives two port-80 bindings on one node. Task 4 gate
    passed.
- **Found during execution and fixed (user-approved):** Calico's
  `first-found` autodetection moved GANYMEDE's node address to .8 once the
  NIC appeared. Pinned `IP_AUTODETECTION_METHOD=kubernetes-internal-ip`: in
  `04-k8s.sh` for new builds, and via the new one-time
  `GANYMEDE/build/migrations/cs001/pin-calico-node-ip.sh` for the running
  host. Verified back to .7. The CS gained matching items.
- **Phase B (the window), steps 1–3 done:**
  - Step 1 needed two fixes:
    - GANYMEDE lacked the cert-manager add-on its build lists (build
      drift); the user enabled it.
    - Traefik chart 42.1.3 writes `hostIP` into the entrypoint listen
      address, so Traefik crash-looped. `EDGE/values.yaml` now overrides
      the listen addresses via `additionalArguments`.
    - `deploy-edge.ps1` now waits 10s before its smoke tests.
    - After the fixes, the edge is up with all smoke tests passing.
  - Step 2: kreature cs002 deployed LiteLLM v1.108.9 (revision 11) on
    NodePort 30400. Confirmed: NodePort 200, through-edge 200.
  - Step 3: the user did the OPNsense DNS cutover (`apps.hogwarts` → .7,
    `kreature.hogwarts` removed). Verified: `/kreature/v1/models` 200 by
    name.
- Commits on `next-gen`: 5415d02 → ed454eb. Pushed through dc25dd1;
  **ed454eb (the step 3 ticks) is local and unpushed.**

## Decisions

- Helm v4 accepted in place of v3: it passes the render check and the
  script review.
- Calico pinned to `kubernetes-internal-ip` (user-approved).
- The `config.xml` export was deferred by the user until after the window.
  The CS item stays open, and the export must stay out of the repo (I-010).

## Follow-ups

- **Resume at S2:** relay to the kreature session "`hogwarts cs001` step 3
  is done ... run your through-edge validation". Wait for "through-edge
  validation passed" before Task 6 (step 4, `retire-hogwarts-root.ps1`).
  Step 4 is the last point with a path back to TLS.
- Then H8 (SATURN ingress off), Task 7 (redeploy check), Task 8 (MVP
  validation, including the .8 reply-path tcpdump from review item 3),
  Task 9, Task 10 docs, H9–H11, Tasks 11–12.
- Push ed454eb on the user's word.
- OPNsense `config.xml` export (off-repo).
- The live system is mid-window: the edge serves `apps.hogwarts`, and the
  old `hogwarts-root` CA and SATURN ingress are still present.

## Open questions

- None blocking. A process note: the user prefers one-step-at-a-time
  handoffs (saved as feedback memory). The session opened an unrequested
  kreature minion window (user had typed in the wrong window); it was
  told to close it before it did any work. Whether it was closed is not
  confirmed.
