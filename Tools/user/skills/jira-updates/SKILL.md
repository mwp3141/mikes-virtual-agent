---
name: jira-updates
description: Use when creating, updating, or clarifying Jira epics, stories, tasks, bugs, discovery ideas, comments, or todo-to-Jira conversions. Enforces draft-before-write, field validation, parent linking, and clear Jira update summaries.
metadata:
  triggers: jira update, issue comment, epic story task, discovery idea
owner: ashley-enterprise-architecture
license: LicenseRef-Ashley-Internal
version: 1.1.0
---
# Jira Updates

Use this skill whenever the user asks to create, update, clarify, triage, or convert todos into Jira work. It turns loose todos into well-formed Jira artifacts and keeps updates explicit, linked, and verifiable.

**Framework role:** stage-1 serving skill in the `portable-sdlc` methodology — Discovery Idea issuance and the external CR's Jira channel.

## Operating Rules

- Never guess project keys, issue keys, issue types, required fields, custom field IDs, priorities, components, sprints, teams, or users.
- Read the target issue or project metadata before updating Jira unless the user only asks for a draft.
- Draft first. Create or update Jira only after explicit confirmation such as `create it`, `update it`, `go`, or `apply this`.
- Show every proposed change before writing it, including field changes, description edits, parent links, epic links, labels, and comments.
- After writing, report the issue key, URL, fields changed, and any field or relationship that could not be set.
- Use ticket keys and URLs when referencing existing Jira work.
- Use one clarifying question at a time when required information is missing.
- Do not store or expose Jira API tokens, emails, or base URLs beyond normal environment variable references.

## Required Inputs

For any Jira write, confirm these first:

- Project key or target issue key.
- Intended issue type: Epic, Story, Task, Bug, or Discovery Idea (team-specific - validate the type against the target project).
- Parent relationship, when applicable.
- Required fields for the project and issue type.
- Whether the user wants a draft only or a live Jira update.

If the request is a todo-to-Jira conversion, infer the likely issue type from content, then ask only for missing required fields.

## Workflow

1. Classify the work as Epic, Story, Task, Bug, or Comment.
2. Fetch project fields or the target issue before proposing a write.
3. Build a complete draft using the templates below.
4. Include a `Jira Fields` block with explicit field values.
5. Ask for confirmation before any create or edit operation.
6. Execute the write after confirmation.
7. Return a concise update receipt.

## Update Receipt

After any Jira write, respond in this shape:

```markdown
Updated: PROJ-123 - <summary>
URL: <jira issue URL>

Changed:
- <field or section>: <old value if known> -> <new value>

Not Changed:
- <field or relationship that could not be updated, with reason>

Next:
- <only if a manual follow-up is needed>
```

## Jira Parent Field Rules

When setting Jira hierarchy, use Jira REST field `parent`, not labels, comments, URLs, `Epic Link`, or custom field guesses.

Use this payload:

```json
{
  "fields": {
    "parent": {
      "key": "PARENT-123"
    }
  }
}
```

Endpoint:

```http
PUT /rest/api/3/issue/{issueKey}
```

Important hierarchy rule:

- Initiative -> Epic: set Epic `parent.key` to the Initiative key.
- Epic -> Task: set Task `parent.key` to the Epic key.
- Do not set a Task directly to an Initiative parent unless the Jira project hierarchy explicitly allows it.
- If Jira returns `Issues with this Issue Type must be created in the same project as the parent`, use the same-project Epic as the Task parent.

Example from Track Ashley:

- `EAT-225` through `EAT-230`: `parent.key = AFIINIT-222`.
- `EAT-231` through `EAT-254`: `parent.key = corresponding EAT Epic`.

Verification command:

```http
GET /rest/api/3/issue/{issueKey}?fields=summary,status,parent
```

Expected verification:

- Epic parent: `AFIINIT-222`.
- Task parent: `EAT-225`, `EAT-226`, etc.

Do not treat comments like `Parent Initiative: <url>` as the parent relationship. Comments are only supplemental context.

## Epic Standard

Use an Epic only when the work has a clear outcome, spans multiple stories or teams, and should fit within one quarter.

```markdown
## Epic Summary

<one-line description of the epic goal>

## Objective

<primary goal and value delivered>

## Dependencies

- <external dependency or related epic>

## Timeframe

- Start Date: <YYYY-MM-DD>
- End Date: <YYYY-MM-DD>

## Stakeholders

- <team or individual responsible for delivery>

## Notes

<architectural decisions, constraints, or planning context>
```

Epic field mapping:

| Jira Field | Guidance |
| --- | --- |
| Summary | Short, scannable, outcome-focused |
| Description | Full template above |
| Epic Name | Same as summary unless the project requires a shorter display name |
| Labels | Grouping terms such as `auth`, `migration`, `platform` |
| Components | Responsible service or team |
| Start Date | Required for planned epics, use `YYYY-MM-DD` |
| Due Date | End date from timeframe |
| Team | Set when the project uses Jira Native Team or a custom team field |

Epic guardrails:

- Do not include a `User Stories` section in the epic description. Create stories as child issues instead.
- Do not create junk drawer epics such as `Miscellaneous` or `Other`.
- Split epics that exceed one quarter.
- If a team custom field is required and cannot be set, flag it as incomplete.

## Story Standard

Use a Story for user-facing or stakeholder-facing value, including technical stories where the persona is an engineer or downstream system.

```markdown
## User Story

**As a** <specific persona>,
**I want to** <capability or outcome>,
**so that** <clear benefit>.

## Acceptance Criteria

- [ ] Given <context>, when <action>, then <observable result>.
- [ ] Given <context>, when <action>, then <observable result>.
- [ ] Given <context>, when <action>, then <observable result>.

## Out of scope

- <explicit non-goal>

## Notes / open questions

- <assumptions, links, or decisions pending>
```

Story field mapping:

| Jira Field | Guidance |
| --- | --- |
| Summary | Short, value-focused, specific |
| Description | Full template above |
| Epic Link / Parent | Link to the parent epic |
| Story Points | Use the team's scale only when known |
| Priority | Critical, High, Medium, or Low, using project values |
| Labels | Cross-cutting concerns such as `api`, `security`, `backend` |
| Components | Responsible service or team |
| Sprint | Set only when requested or already known |

Story guardrails:

- Avoid `As a user`; name the persona.
- Keep implementation details out of `I want to`; put them in notes or child tasks.
- Acceptance criteria must be testable and include edge or error behavior when relevant.
- If the story spans multiple sprints, propose an epic instead.

## Task Standard

Use a Task for technical work that supports a story or epic but does not directly describe user value.

```markdown
## Task Description

<brief description of the technical work>

## Technical Context

- <architecture, API, config, or dependency detail>

## Implementation Notes

- <specific approach, tool, migration, or deployment note>

## Definition of Done

- [ ] Code implemented
- [ ] Tests passing
- [ ] Documentation updated
- [ ] Deployed and verified
```

Task field mapping:

| Jira Field | Guidance |
| --- | --- |
| Summary | Imperative technical action under 80 characters |
| Description | Full template above |
| Parent | Link to parent story or epic |
| Story Points | Team-dependent, only when known |
| Priority | Urgency using project values |
| Labels | Grouping terms such as `ci-cd`, `infrastructure`, `devops` |
| Components | Responsible service or team |
| Sprint | Set only when requested or already known |

Task guardrails:

- Start summaries with a verb.
- Always link to a parent where the project supports it.
- Include enough technical context that an engineer can execute without re-discovery.
- Definition of Done must include verification signals, not just implementation intent.

## Bug Standard

Use a Bug when existing behavior is broken, regressed, or different from expected behavior.

```markdown
## Summary

<component and symptom>

## Description

<what happened, when it started, frequency, and recent changes if known>

## Environment

- **Application version**: <version or commit hash>
- **Environment**: <production / staging / development>
- **Browser / OS**: <if UI-related>
- **Service / component**: <affected service or module>

## Steps to Reproduce

1. <first step>
2. <second step>
3. <observe the error>

## Expected behavior

<what should have happened>

## Actual behavior

<what actually happened, including error messages or stack traces>

## Severity

<Critical / High / Medium / Low>

## Evidence

- <screenshots, logs, alert links, request IDs, or reproduction commands>

## Related issues

- <related ticket, epic, duplicate, or parent>
```

Bug field mapping:

| Jira Field | Guidance |
| --- | --- |
| Summary | Component plus symptom |
| Description | Full template above |
| Priority | Urgency using project values |
| Severity | Critical, High, Medium, or Low if project supports it |
| Environment | Field or description section, depending on project setup |
| Affects Version/s | Version where introduced, if known |
| Parent | Link to parent story or epic if applicable |
| Labels | `regression`, `performance`, `security`, or affected area |
| Components | Responsible service or team |

Severity scale:

| Severity | Criteria |
| --- | --- |
| Critical | System down, data loss, security breach, or production fully blocked |
| High | Major feature broken, no workaround, affects multiple users |
| Medium | Feature impaired, partial workaround exists, limited impact |
| Low | Cosmetic issue or minor inconvenience |

Bug guardrails:

- Do not file `it does not work` bugs. Require symptom, environment, and evidence.
- If reproduction is intermittent, state frequency and include observability links or request IDs.
- Include expected and actual behavior separately.
- Do not mark everything Critical.

## Discovery Idea Standard

How to file a Discovery Idea **when the target team requests one** - this is how it is
done in that case, nothing more (observed: the GTM project, issue type `Idea`, initial
status `Parking lot`, 2026-11-18). Do not default to creating one: teams are effectively
domains and are free to run their own work intake, and process-interaction details by
team and situation are tracked outside Jira (user policy, 2026-11-18). This pattern is
validated for GTM only; the SDLC external path in `portable-sdlc` (see its stage cross-reference map) governs the channel choice and records it
in the CR's status log.

```markdown
## Problem

<the pain in the owning team's terms - what is broken or invisible today>

## Shape of the ask

<the net of the request - counts and outcomes, not endpoint-level detail; e.g.
"three new endpoints, two changed in place, three deprecated, no schema change">

## Detail

<a pointer to the authoritative spec (the change request) and the open questions
reserved for the owning team; offer to share the full document on request>
```

Idea field mapping:

| Jira Field | Guidance |
| --- | --- |
| Summary | One-line problem statement in the target board's idiom, under 80 characters - not the requesting repo's document title |
| Description | Full template above |
| Priority | Leave the project default unless the user directs otherwise |
| Sprint / Assignee | Do not set - grooming and assignment belong to the owning team's process; record what project defaults set instead |

Idea guardrails:

- Discovery-sized, not spec-sized: the description carries the problem and the shape of
  the ask; the full change request travels as an attachment on the issue (Jira Cloud
  comments cap around 32,767 characters - a full CR does not fit a comment).
- Do not lead with the requesting repo's internal numbering; the Idea must stand alone
  for a reader who has never seen the requesting repo.
- Keep process choreography out of the description - process-interaction details by team
  and situation are tracked outside Jira; the description is about the work.
- Read the issue back after creation and report what the project defaults set (assignee,
  priority, initial status) in the receipt.

## Comment Standard

Use comments for status updates, investigation notes, handoffs, or clarifications that should not rewrite the issue description.

```markdown
Update:
- <concise status or decision>

Evidence:
- <logs, PR, deployment, screenshot, metric, or test run>

Next:
- <owner and next action, if any>
```

## Todo-To-Jira Conversion

When converting todos into Jira:

- Preserve the user's wording as source context, but rewrite the Jira summary and description for clarity.
- Group related todos into one story only when they deliver one coherent outcome.
- Promote a todo group to an epic when it needs multiple independently shippable stories.
- Convert implementation-only todos into tasks under a story or epic.
- Convert defects, regressions, and broken behavior into bugs.
- Carry unchecked todo items into acceptance criteria or Definition of Done, not vague notes.
- Include parent links in the draft and verify that Jira actually accepted those links after creation.

## Cross-Team Alignment

When asked to align Jira work across teams:

- Search related projects with JQL and ground every finding in real tickets.
- Identify overlap, blockers, theme or OKR mismatches, and timeline risks.
- Propose links before creating them.
- Do not create dependency links without explicit confirmation.

Alignment report shape:

```markdown
## Alignment Report: <initiative>
Scanned: <project keys> | As of: <date>

### Overlap
- <KEY> <summary> -> <duplicate | adjacent | clear>, <recommendation>

### Dependencies
- <OURS-KEY> is blocked by <THEIR-KEY> -> <recommended link>

### Theme / OKR
- <ticket> tagged <X>; related work uses <Y> -> <recommendation>

### Timeline
- <ticket> lands <date>; <dependent ticket> needs it by <date> -> <risk>

### Recommended Actions
1. <concrete next step>
```
