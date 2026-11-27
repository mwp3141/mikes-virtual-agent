# Board

Last updated: 2026-11-27T18:00:00Z (UTC) · next key: T-002

## In Progress

## Up Next

### T-001 Remediate the committed OPNsense config backup credentials
- Created: 2026-11-27 · Last activity: 2026-11-27
- Inbox: analysis-20261127T173937Z-home-lab-operations-standard-baseline.md, internal-20261127T173937Z-home-lab-operations-minion-generic-analyst.md
- Notes:
  - 2026-11-27 - Created on the user's confirmation from the home-lab-operations baseline analysis. `OPNsense/config-OPNsense.hogwarts-20261104144828.xml` (commit `4b67494`, repo home-lab-operations) holds the router `root` bcrypt hash and three Web GUI TLS private keys, against the repo's I-010. Work: (1) decide history rewrite vs accept the exposure, (2) rotate the root password and regenerate the GUI certificates (the urgent step; done on the router), (3) store future backups per I-010 (off-repo, encrypted, or `L:\Computers\k8s-secrets`), (4) run a full-history secrets scan (e.g. gitleaks). Open: run as a CS in home-lab-operations or as an immediate operational fix.

## Blocked

## In Review

## Done
