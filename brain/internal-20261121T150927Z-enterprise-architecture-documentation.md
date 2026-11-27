---
tags:
  - session-record
project: enterprise-architecture-documentation
session: generic-analyst-minion (opencode session id not recorded)
captured: 2026-11-21T15:09:27.443Z
agent: opencode
source: inbox/internal/processed/internal-20261121T150927Z-enterprise-architecture-documentation.md
workspace: "[[enterprise-architecture-documentation]]"
---


# Session summary — enterprise-architecture-documentation

## Request

The user asked whether the `enterprise-architecture-documentation` repository holds any documentation explaining the metamodel or ERD of its representation of the ecosystem, and whether a catalog of entities could otherwise be derived from the repo's contents.

## Work performed

Read-only analysis session, run as the `generic-analyst` minion persona (bound to the EAD repo, branch `agent-platform-notes`, working tree clean). No edits, no actions on the world.

- Surveyed `README.md`, `CONTRIBUTING.md`, `docs/`, and the `data/` source YAML/JSON files.
- Verified by glob that no ontology artifact exists anywhere in the repo (no `.ttl`, `.owl`, `.rdf`, `.xsd`, `.jsonld`).
- Located and read the direct precedent: `docs/working/mpennell/deck-infra-ops-review-notes-20261117.md`, notes N16, N21, N26, N28 — a reviewer asked this same question on 2026-11-17 and the repo-side answers are recorded there.
- Sampled the data files (`capabilities.yaml`, `building_blocks.yaml`, `logical_components.yaml`, `deployment.yaml`, `decisions.yaml`) to assess field regularity for derivability.

## Findings

- **No metamodel or ERD document exists in the repo.** The actual metamodel (`metamodel.owl.ttl` v5.40.0, LinkML-generated, ~270 classes, 2,108 skos:definition) is not in the repo and not published at a stable address — recorded in B14's deep-dive as B14's declared, unmet duty.
- The model is described piecemeal: README "The chain" (capability → requirement profile → building block → logical component → placement → decision), the README Identifiers table (a de-facto entity-type catalog: B/L/Z/W/D/F/C/DC ranges), the B14 and B18 deep-dives, CONTRIBUTING's source-of-truth mapping, and inline field help in the YAML files.
- **Derivability is half:** the EA-entity half is derivable — 148 capabilities, 26 blocks (6 families), 65 logical components, 11 zones, 47 decisions, plus docs-side W/F/C/DC registers, with edges (`serves`, placement, `checks`, `unblocks`, capability→block via `capability-map.json`) recoverable by parsing `data/*.yaml` + `capability-map.json`. Not derivable: the metamodel itself (class definitions, relations, keys from instances), and the technology-layer half (technology nodes, node-kind relations, per-class key regimes, tool records as pointers, IT-work objects — incident/problem/change/request/asset/contract/licence), which exist nowhere in the repo per N16/N21/N26.
- The 2026-11-17 review already classified the fixes: publish the metamodel at a stable address (N21), extend the ontology with the IT-work object catalog and its ERD (N16), model identity flexibly per class (N26), and the metamodel-verification work item that is gated on N21 (N28).

## Decisions

None — analysis persona; the session changed nothing.

## Jira items

None touched or created.

## Follow-ups

- The four review-classified items above (N16, N21, N26, N28) remain open in the EAD repo's review notes; they are the repo's own record, not new work created here.
- Offered in-session: if the user wants the derived entity catalog or an ERD as a real deliverable, the analyst would consult the diagramming standards before producing it (the analysis itself consulted no standard — read-only repo survey).

## Open questions

- Whether the user wants the derivable entity catalog produced as an artifact (a projection of the data files, not the metamodel the reviewers asked for).
