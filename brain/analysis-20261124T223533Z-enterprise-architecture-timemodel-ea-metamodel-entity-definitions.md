---
tags:
  - analysis-report
question: What are the current EA entity-type definitions in the enterprise-architecture-timemodel metamodel that the brain might adopt?
workspace: "[[enterprise-architecture-timemodel]]"
session: "[[internal-20261124T223533Z-enterprise-architecture-timemodel-minion-generic-analyst-2026-11-24-4]]"
captured: 2026-11-24T22:35:33.346Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261124T223533Z-enterprise-architecture-timemodel-ea-metamodel-entity-definitions.md
---


# EA Metamodel Entity Definitions — enterprise-architecture-timemodel

## The question

The second brain's tag taxonomy reserves the `#ea-entity/*` family for EA
entity records beyond the implemented `#ea-entity/repo`, and the
`enterprise-architect` skill's ecosystem metamodel carries seed glosses that
the owner refines as it is exercised. The owner asked this session to search
the `enterprise-architecture-timemodel` repository for the entities, folders,
and YAMLs that represent EA modelling entities, then to extract the metamodel
definition into an analysis report — capturing the **current definitions for
EA entity types that might be used in the brain**. The decision served: which
definitions the brain draws on when refining ecosystem seed glosses and when
future `#ea-entity/*` record classes are authored.

## Method and scope

**Examined (read in full):** the seven metamodel YAMLs in
`EA-intelligence-hub/metamodel/` — `metamodel.yaml` (entity-type list),
`entity_schemas.yaml` (per-type required/optional fields),
`relationship_types.yaml` (typed relationships), `enums.yaml` (controlled
vocabularies), `id_rules.yaml` (ID namespace), `constraints.yaml`
(repository constraints), `criticality_mapping.yaml` (canonical criticality
tiers). Plus the governing docs that position them: `docs/16-repo-manifest.md`
(SSOT rules) and `docs/03-metamodel-reference.md` (metamodel reference), the
registry layout under `EA-intelligence-hub/registries/` (instance storage),
and the two consumers that define "might be used in the brain": the
`second-brain` store contract (`#ea-entity/*` reservation) and the
`enterprise-architect` ecosystem metamodel.

**Excluded:** entity *instances* (the ~100 registry YAMLs' contents beyond
location), `EA-repository/` (the legacy store, mid-migration), the
`EA_intelligence-hub 2.0` copy, generated views under `graph/`, and the
uncommitted `sources/packs` deletions on this repo's detached HEAD — none of
these are metamodel definitions. The solution-oriented bias is explicit: what
follows is organized toward adoption decisions, not toward a complete
inventory of the hub.

## Findings

### 1. The metamodel, as currently defined

Version 1, living in `EA-intelligence-hub/metamodel/` (7 YAMLs). The hub's
docs declare these files authoritative; prose docs defer to them. Registries
+ mappings are SSOT; `facts/` and `graph/` are derived.

**Declared entity types — 43 in `metamodel.yaml`:**

| Layer | Entity types |
|---|---|
| Business / strategy | BusinessOutcome, KPI, ValueChain, ValueStream, ValueStreamStage, Capability, DomainService, Feature, BoundedContext, BusinessFunction, OrgUnit |
| Application | BusinessApplication, System, SoftwareComponent, Repository |
| Data | BusinessObject, Facet, DataProduct, DataContract, DataInterface, InformationFlow, SchemaArtifact |
| Platform / infrastructure | PlatformProduct, PlatformService, Environment, RuntimePlatform, InfrastructureResource, NetworkZone, SecurityZone |
| Governance / technology | TechRadarItem, TechStandard, PolicyControl, FitnessFunction, ExceptionDispensation, ComplianceFinding |
| Portfolio | InvestmentPortfolio, Initiative, Plateau, Scenario |
| AI | AIModel, VectorStore, AIGateway, AIControl |

**Per-type schemas** — `entity_schemas.yaml` defines required/optional fields
for 25 keys. Required fields are the definitional core; optional fields carry
the relationships (mostly `*_id` references) and evidence:

| Entity | Required | Optional |
|---|---|---|
| BusinessOutcome | id, name, description | owner_org_unit_id, kpi_ids, value_stream_ids, evidence_refs, tags |
| KPI | id, name, definition | unit, owner_org_unit_id, cadence, target, outcome_id, evidence_refs |
| ValueChain | id, name | description, primary_domains, evidence_refs |
| ValueStream | id, name | description, moat_id, stage_ids, evidence_refs |
| ValueStreamStage | id, value_stream_id, name | sequence, description, capability_ids, evidence_refs |
| Capability | id, name, level | description, parent_id, bounded_context_id, evidence_refs |
| BoundedContext | id, name | description, domain, evidence_refs |
| DomainService | id, name, capability_id | bounded_context_id, expected_feature_ids, evidence_refs |
| Feature | id, name | description, expected_in_domain_service_ids, realized_by_component_ids, evidence_refs |
| BusinessApplication | id, name | kind, owner_org_unit_id, system_ids, value_stream_ids, evidence_refs |
| System | id, name | tier, lifecycle, owner_org_unit_id, business_application_id, runtime_platform_ids, evidence_refs |
| SoftwareComponent | id, name | role, domain_service_id, system_id, repo_ids, apis, events, evidence_refs |
| Repository | id, name | kind, url, owner_org_unit_id, components, evidence_refs |
| BusinessObject | id, name | description, master_system_id, data_handling, evidence_refs |
| DataContract | id, name | business_object_ids, schema_id, sla, data_handling, evidence_refs |
| InformationFlow | id, name, producer_component_id, consumer_component_id | business_object_ids, data_contract_id, schema_id, evidence_refs |
| RuntimePlatform | id, name | type, environments, owner_org_unit_id, evidence_refs |
| InfrastructureResource | id, name | runtime_platform_id, environment, tags, network_zone_id, security_zone_id, evidence_refs |
| NetworkZone | id, name | description, constraints |
| SecurityZone | id, name | description, constraints |
| PlatformService | id, name | category, owner_org_unit_id, evidence_refs |
| OrgUnit | id, name | parent_id, leader, evidence_refs |
| Initiative | id, name | description, outcome_ids, start_date, end_date, status, evidence_refs |
| Moat | id, name | description, value_stream_ids, evidence_refs |
| Schema | id, name | format, location, version, evidence_refs |

`evidence_refs` is the provenance convention across every type (see
`docs/06-provenance-and-evidence.md`); ownership recurs as
`owner_org_unit_id`.

**Relationship types — 32 in `relationship_types.yaml`** (each with declared
from/to; four carry attributes):

Specific relationships: DRIVES (Capability→BusinessOutcome); MEASURED_BY
(BusinessOutcome→KPI); REALIZED_THROUGH (BusinessOutcome→ValueStream);
ALIGNED_TO (BusinessOutcome→ValueChain); VALUE_CHAIN_USES_VALUE_STREAM;
VALUE_CHAIN_USES_CAPABILITY; HAS_STAGE (ValueStream→ValueStreamStage);
STAGE_REQUIRES_CAPABILITY (ValueStreamStage→Capability);
CAPABILITY_COMPOSED_OF_DOMAIN_SERVICE;
DOMAIN_SERVICE_REALIZED_BY_COMPONENT (DomainService→SoftwareComponent);
DOMAIN_SERVICE_EXPECTS_FEATURE and DOMAIN_SERVICE_REALIZES_FEATURE
(DomainService→Feature); COMPONENT_PART_OF_SYSTEM;
SYSTEM_PART_OF_BUSINESS_APPLICATION; COMPONENT_IMPLEMENTED_IN_REPOSITORY
(SoftwareComponent→Repository); COMPONENT_RUNS_ON_RUNTIME_PLATFORM;
RUNTIME_PLATFORM_HAS_RESOURCE; RESOURCE_IN_NETWORK_ZONE;
RESOURCE_IN_SECURITY_ZONE; DATA_CONTRACT_PRODUCES (SoftwareComponent→
DataContract); DATA_CONTRACT_CONSUMED_BY (DataContract→SoftwareComponent);
DATA_CONTRACT_COVERS_BUSINESS_OBJECT;
INFORMATION_FLOW_TOUCHES_BUSINESS_OBJECT.

Generic relationships (with use-specific-when-available guidance): PART_OF
(hierarchical containment); SUPPORTS; IMPLEMENTS; DEPENDS_ON (attributes:
`dependency_type` ∈ runtime/build/deployment/data; `criticality` ∈
critical/high/medium/low); OWNED_BY (10 owning types → OrgUnit);
INTEGRATES_WITH (attributes: `interface_type` ∈ REST API/SOAP/GraphQL/gRPC/
Message Queue/Database/File/Event Stream; `message_pattern` ∈
request/response, pub/sub, fire-and-forget, streaming); USES; PROVIDES;
DEPLOYED_ON (attribute: `deployment_model` ∈ containerized/serverless/vm/
bare-metal/managed-service).

**Controlled vocabularies — 17 enums in `enums.yaml`:**

| Enum | Values |
|---|---|
| provenance_source_type | document_pack, pptx, pdf, xlsx, docx, repo, export, url |
| sensitivity | public, internal, confidential, restricted |
| asset_kind (alias: component_kind) | system, service, ui, batch_job, integration_service, library, module, data_pipeline, report_dashboard, interface, unknown |
| component_role | core, adapter, library |
| mapping_role | primary, shared, supporting |
| repo_kind | service, library, infra, data_pipeline, monorepo, docs |
| business_application_kind | experience, internal_app, shared_service, platform_portal |
| environment | prod, stage, dev, test, sandbox |
| system_tier | 1, 2, 3 |
| time_bucket | Tolerate, Invest, Migrate, Eliminate |
| data_handling_tag | PII, PCI, PHI, Confidential, Internal, Public, DataResidency-US/-EU/-CA/-Other |
| tech_radar_category | Adopt, Trial, Hold, Retire |
| application_type | Homegrown, COTS, SaaS, Open_Source, Hybrid, Unknown |
| deployment_model | On_Premises, Cloud_Hosted, Vendor_Hosted, Hybrid_Cloud, Edge, Unknown |
| licensing_model | Perpetual, Subscription, Usage_Based, Open_Source, Internal, Unknown |
| residency_region | US, EU, CA, Other, \<datacenter-code\> |
| data_classification | public, internal, confidential, restricted |

`asset_kind`, `application_type`, and `deployment_model` carry embedded
classification rules (worked examples: Maximo/Salesforce/Infor XA as
`system`; SAP/Oracle as COTS; Salesforce/Workday as SaaS; NiFi/Grafana/
PostgreSQL as Open_Source) — these rules, not just the value lists, are the
operational definitions for classification work.

**ID rules (`id_rules.yaml`):** stable opaque IDs, rename via name fields;
prefix encodes entity class; lowercase kebab-case `a-z0-9-`, max 80 chars, no
time or ownership encoded. Generation pattern
`<prefix><domain>-<shortname>-<nnn>` (e.g. `sys-commerce-oms-001`,
`cap-commerce-order-management-020`). 30 declared prefixes: out-, kpi-, vc-,
moat-, vs-, vss-, cap-, bc-, ds-, feat-, app-, sys-, cmp-, repo-, api-, evt-,
flow-, bo-, dc-, sch-, rtp-, res-, nz-, sz-, pol-, ff-, src-, run-, init-,
ou-. Validation: globally unique across registries/mappings; referenced IDs
must exist; prefix must match the entity class.

**Constraints (`constraints.yaml`) — 10:** c-unique-ids, c-referential-
integrity, c-stage-coverage-explainable, c-capability-coverage-explainable,
c-domain-service-has-core (a DomainService needs ≥1 Core component),
c-feature-coverage (warn), c-data-contracts-required-for-flows,
c-lineage-data-handling-inheritance (PII/PCI/residency enforceable via
lineage), c-time-explainable, c-time-tier1-coverage. Nine severity `error`,
one `warn`; each binds a fitness check (`ff-*`).

**Criticality (`criticality_mapping.yaml`):** canonical tiers tier1–tier4 —
tier1 mission-critical (99.9%+ SLA; aliases Critical/Supercritical/High),
tier2 business-critical (99.5%+), tier3 important (99.0%+), tier4 the
undefined catch-bucket. Conflict resolution: `higher_tier_wins` with
confidence-weighted rules (tier1-vs-anything → tier1 @0.95; defined beats
undefined @0.90).

### 2. Where instances live (the definitions in use)

`EA-intelligence-hub/registries/` holds the instance catalogs, foldered by
layer: `business/` (capabilities — 762 across L1–L4 in `capabilities.yaml` —
value streams/chains/stages, moats, outcomes, KPIs, domain services,
features, bounded contexts, business functions, org units), `applications/`
(business applications, systems, software components, repositories,
apis_and_events, batch jobs, databases), `data/` (business objects, data
contracts/products, schema artifacts, information flows, facets, glossary),
`technology/` (runtime platforms, environments, zones, security controls,
tech radar/standards, platform products/services), `portfolio/`
(initiatives, plateaus, scenarios, investment portfolios,
**time_model.yaml + time_assessments.yaml** — the repo's namesake),
`ai_stack/`, `semantic/`, `organization/`, `org_units/`, `infrastructure/`.
`mappings/` holds the 43 relationship-instance files.

### 3. Definitional gaps and drift (current-state defects, captured as-is)

1. **20 of 43 declared types have no schema.** `entity_schemas.yaml` covers
   25 keys; Facet, DataProduct, PlatformProduct, TechRadarItem, TechStandard,
   PolicyControl, FitnessFunction, ExceptionDispensation,
   ComplianceFinding, InvestmentPortfolio, Plateau, Scenario, AIModel,
   VectorStore, AIGateway, AIControl, BusinessFunction, DataInterface,
   SchemaArtifact, Environment are declared but schemaless.
2. **`Moat` is schema'd but not declared** in `metamodel.yaml`.
3. **Schema/SchemaArtifact drift:** metamodel declares `SchemaArtifact`;
   the schema key is `Schema`; the prefix is `sch-`; the registry file is
   `schema_artifacts.yaml`.
4. **API/Event are used but undeclared:** ID prefixes `api-`/`evt-` exist,
   relationships target `API` (IMPLEMENTS, USES, PROVIDES), the reference
   doc lists them as "optional detail" — but `metamodel.yaml` declares
   neither.
5. **The ID namespace outruns the type list:** `pol-`, `ff-`, `flow-`,
   `src-`, `run-` prefixes have no matching declared entity types.
6. **Criticality tier count differs:** `system_tier` enum has 3 values;
   `criticality_mapping.yaml` canonicalizes 4 (tier4 = the undefined bucket).
7. **Prose vs YAML drift:** `docs/03-metamodel-reference.md` groups a subset
   TOGAF-style and would not, read alone, surface the portfolio, AI, or
   governance types.

### 4. Cross-reference: what the brain already has

The ecosystem metamodel (`enterprise-architect` skill) is deliberately
small — Domain, Capability, Process, Application, Component, Repo, Platform
Service, Database, Software, plus future Value Stream and Stage — with seed
glosses (first refinement 2026-11-18) and an aliases rule. The brain's
`#ea-entity/repo` record class is implemented (schema per that skill);
everything else is reservation.

Overlap map, ecosystem ↔ hub:

| Ecosystem entity | Nearest hub type(s) | Note |
|---|---|---|
| Domain (IT Division/Team) | OrgUnit; BoundedContext | hub splits ownership (OrgUnit) from language boundaries (BoundedContext); ecosystem fuses them |
| Capability | Capability | direct match; hub adds level L1–L4 + parent hierarchy |
| Process | ValueStream, ValueStreamStage | both flagged "future" in the ecosystem list |
| Application | BusinessApplication; System | hub deliberately splits experience (app) from software package (system) |
| Component (Deployment Unit) | SoftwareComponent | hub types by role: core/adapter/library |
| Repo | Repository | direct match; brain already implements this record |
| Platform Service | PlatformService; PlatformProduct | hub adds platform-as-product |
| Database | — (no first-class hub type) | hub handles databases as asset_kind data and `registries/applications/databases_merged.yaml`; ecosystem has the entity, hub does not |
| Software (Runtime/Language/Framework) | TechRadarItem; TechStandard | partial — hub's tech layer is standards/radar, not a language inventory |
| Value Stream * | ValueStream | direct match |
| Stage * | ValueStreamStage | direct match |

The hub's definitional assets the ecosystem lacks entirely: KPI, outcome,
data contract/lineage, policy controls, fitness functions, TIME portfolio
machinery, the AI stack — and, notably, 17 enums with classification rules.

## Options

**A. Adopt the hub metamodel wholesale** — mirror all 43 types into the
brain's EA-entity family. Rejected leaning: the ecosystem metamodel's value
is its smallness ("the list grows by owner direction"); wholesale adoption
imports hub defects (schemaless types, Moat/Schema drift) and inverts the
altitude-ladder design.

**B. Use the hub as the definitional source, not the type list** *(selected)* — when the
owner refines an ecosystem seed gloss or authors a new `#ea-entity/*` record
class, draw the definition from the corresponding hub type's schema (required
fields as the definitional core, optional `*_id` fields as the relationship
slots) and enums (classification rules included). The hub remains the
candidate pool for future entities; adoption stays owner-directed.

**C. Bounded adoption of a named subset** — pick the handful of hub types
with mature schemas that match near-term brain needs (e.g. Capability,
BusinessApplication/System, SoftwareComponent, Repository, ValueStream,
ValueStreamStage) and author record classes from their schemas now,
deferring the rest.

## Recommendation

**B — confirmed by the owner (2026-11-24), with the rationale stated:** the
virtual agent needs a solid grasp of the metamodel, but it is not the brain's
job to structurally represent a complete model. The brain stays
structurally minimal; entities are **cherry-picked** to support knowledge
alignment with the EA hub.

Concretely, this report is the grasp: the extracted definitions above (43
types, 25 schemas, 32 relationships, 17 enums, ID rules, constraints,
criticality model) are the reference the virtual agent reads when EA-entity
questions arise. The ecosystem metamodel remains the brain's altitude ladder
— small by design, growing only by owner direction — and the hub metamodel
serves it two ways: as the **definitional source** when an ecosystem seed
gloss is refined or a new `#ea-entity/*` record class is authored (the
corresponding hub type's schema — required fields as the definitional core,
optional `*_id` fields as relationship slots — plus the enum classification
rules), and as the **candidate pool** from which entities are cherry-picked
as alignment needs with the EA hub arise. The gap analysis (item 3) tells
the owner which hub types are not yet definition-ready when a pick reaches
one of them. Database is the interesting edge: the ecosystem has it, the hub
does not declare it — a definition would have to come from elsewhere or be
authored.

## Limitations

- Extraction is at this repo's HEAD (detached); the metamodel YAMLs are
  committed and unaffected by the uncommitted `sources/packs` deletions.
- `metamodel.yaml`, `entity_schemas.yaml`, etc. carry `version: 1` with no
  change log; `criticality_mapping.yaml` is dated 2026-01-14. Definitions are
  point-in-time; the hub may move.
- Instance counts (e.g. 762 capabilities) are point-in-time observations.
- Registry-layout drift (org units in three places; registry files absent
  from `16-repo-manifest.md`) was observed during scoping but not reconciled
  — out of scope for this question.
- The `EA-repository/` legacy store was excluded; its 12 domain YAMLs and
  BC-01..BC-11 capability files are a separate, partially-migrated model.
