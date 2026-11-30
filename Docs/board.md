# Board

Last updated: 2026-11-30T20:17:57Z (UTC) · next key: T-002

## In Progress

## Up Next

### T-001 Remediate the committed OPNsense config backup credentials
- Created: 2026-11-27 · Last activity: 2026-11-30
- Inbox: analysis-20261127T173937Z-home-lab-operations-standard-baseline.md, internal-20261127T173937Z-home-lab-operations-minion-generic-analyst.md, internal-20261130T030236Z-home-lab-operations-minion-generic-developer-2026-11-29-8.md, internal-20261130T030334Z-mikes-virtual-agent-master-mvp-followers-cs001-cs002.md, internal-20261130T154000Z-mikes-virtual-agent-master-startup-skills-traefik.md, internal-20261130T165631Z-home-lab-operations-minion-generic-developer-2026-11-30-5.md, internal-20261130T170400Z-mikes-virtual-agent-master-reconstructed-e457e133.md, internal-20261130T175316Z-mikes-virtual-agent-master-takeover-profile-opencode.md, internal-20261130T190921Z-mikes-virtual-agent-master-transcripts-closes.md
- Notes:
  - 2026-11-27 - Created on the user's confirmation from the home-lab-operations baseline analysis. `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`, repo home-lab-operations) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. Work: (1) decide history rewrite vs accept the exposure, (2) rotate the root password and regenerate the GUI certificates (the urgent step; done on the router), (3) store future backups per I-010 (off-repo, encrypted, or `L:\Computers\k8s-secrets`), (4) run a full-history secrets scan (e.g. gitleaks). Open: run as a CS in home-lab-operations or as an immediate operational fix.
  - 2026-11-30 - Related, no state change: hogwarts cs001's OPNsense `config.xml` export (an open cs001 item) was deferred by the user until after the MVP window and must stay out of the repo per I-010, which matches step (3) here (internal-20261130T030236Z-home-lab-operations-minion-generic-developer-2026-11-29-8.md). The 2026-11-29 master report noted the same link and took no action. The remediation decision is still open.
  - 2026-11-30 - Related, no state change: hogwarts cs001 reached delivered (awaiting acceptance) and the tracked export `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` is still on `next-gen`, untouched. Purge vs accept is still this task's open question (internal-20261130T165631Z-home-lab-operations-minion-generic-developer-2026-11-30-5.md).

## Blocked

## In Review

## Done
