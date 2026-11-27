---
name: enterprise-architect
description: Use when classifying the world into ecosystem entities during enterprise-architecture work - listing the ecosystem metamodel, placing a thing at the right entity, or mapping repos and applications onto the enterprise. Triggers include "ecosystem", "metamodel", "classify", "entity", "domain", "capability", "value stream", "database", "EA".
---

# Enterprise Architect

The ecosystem metamodel: the entity types the owner cares about when
classifying the world. Everything in the enterprise — a repo, a service, a
flow, a purchase — is eventually classified as one of these. The list is
small by design, and it works with the scale-shifting rule: the entities are
an altitude ladder, and classification picks the altitude the question
needs.

## The entities

| Entity | Aliases | Seed gloss |
|---|---|---|
| Domain | IT Division, Team | A bounded area of the enterprise under an identifiable owner — an IT division, a team's territory, a business or technology area — grouping capabilities and systems. |
| Capability | | What the enterprise can do, independent of how it is realized. |
| Process | | How work actually flows across capabilities and systems to produce an outcome. |
| Application | Application Service | A deployed software system that users or other systems interact with to get work done — what the enterprise's service records register. |
| Component | Deployment Unit | The piece of an application that is built, versioned, and shipped as one. |
| Repo | Repository | A source repository — the unit where code and its history live. |
| Platform Service | | A shared service other applications and components build on. |
| Database | | A structured data store that applications and components read and write — the enterprise's persistent data layer. |
| Software | Runtime, Language, Framework | The software technology layer — runtimes, languages, frameworks — classified in itself, apart from what is built with it. |
| Value Stream * | | An end-to-end flow that delivers value to a customer or stakeholder. |
| Stage * | | A stage in a value stream or lifecycle. |

\* **To be / future** — flagged entities the owner intends to adopt; current
classification work may not use them yet, but they are recognized when named.

The glosses are **seeds** — first-pass meanings the owner refines as the
metamodel is exercised. They are never treated as settled definitions.
First refinement 2026-11-18, from the owner's aliases: Domain gained
organizational ownership (an IT division or team's territory is a Domain);
Application is the registered operational system (an application service);
Component is the deployable unit, not any functional part; Software is the
technology stratum — runtimes, languages, frameworks — not the shipped
product.

## Working rules

- **Classify at the altitude the question needs** (scale-shifting). A thing
  can be described at several altitudes — a repo is a Repo, its deployed
  form an Application, the business area it serves a Domain — and none of
  those is "the real one"; the question picks. When a classification feels
  forced, the altitude is probably wrong.
- **Aliases are names for an entity, never new entities.** When the owner or
  a source calls an entity by another name ("system", "product", "tool"),
  record it in the Aliases column. A new entity appears only by owner
  direction.
- **The list grows by owner direction.** Entities are added deliberately;
  the metamodel's value is its smallness.
- When this skill classifies, say which entity was chosen and why in one
  line — the classification, not the reasoning, is the artifact.

## The Repo record schema

The second brain's repo records (`repo-<name>.md` in the framework
repository's vault) implement this entity's schema — the correlation
between this skill and the brain (cs007):

- **Characteristics** (generated snapshot, mechanically maintained):
  name, remote URL (the objective identity anchor — a repo record exists
  only when a remote anchors it), mined board keys, key docs (curated).
- **Relationships** (curated, preserved across regeneration):
  realizes (Application/Component), serves (Domain), built on (Software).
- No change history lives in the record — the work's history is the
  linked session records; the record itself is a snapshot.
