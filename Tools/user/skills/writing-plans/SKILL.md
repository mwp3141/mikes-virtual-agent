---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
metadata:
  triggers: implementation plan, plan document, task breakdown, cs plan
owner: ashley-platform-ai-tooling
license: MIT
version: 1.2.0
---
# Writing Plans

## Overview

Write comprehensive implementation plans assuming the engineer has zero context for our codebase and questionable taste. Document everything they need to know: which files to touch for each task, code, testing, docs they might need to check, how to test it. Give them the whole plan as bite-sized tasks. DRY. YAGNI. TDD. Frequent commits.

Assume they are a skilled developer, but know almost nothing about our toolset or problem domain. Assume they don't know good test design very well.

**Announce at start:** "I'm using the writing-plans skill to create the implementation plan."

**Context:** work runs on the CS's branch; a worktree is optional mechanics
(`using-git-worktrees`), invoked only when isolation is actually needed.

**Save plans to:** `Docs\cs###-<branch>-plan.md` - the CS-correlated
name (parent-CS number + branch; one CS, one plan), beside the CS in
`Docs\`. The plan is spawned at CS Final, referenced from the CS both ways,
and moves beside the CS to `Docs\history\` at close - the archive index is
regenerated, git history retains every version, and the close records the
traceability line (cs016 D5, amending cs006 D11) - managed together with
the CS. CS, CR, and plan share the same folder locations at every status:
active in `Docs\`, `Docs\history\` once closed.

The plan document standard of record lives in `portable-docs` (the
cs###-<branch>-plan.md section); this skill owns the writing discipline.

**Framework role:** stage-3 owner in the `portable-sdlc` methodology; the
plan document standard lives in `portable-docs`.

## Bite-Sized Task Granularity

**Each step is one action (2-5 minutes):**
- "Write the failing test" - step
- "Run it to make sure it fails" - step
- "Implement the minimal code to make the test pass" - step
- "Run the tests and make sure they pass" - step
- "Commit" - step

## Plan Document Header

**Every plan MUST start with this header:**

```markdown
# [Feature Name] Implementation Plan

> **For the executing session:** this plan is executed by a spawned minion
(cs003 D12): the minion loads the plan and routes internally per its SDLC
table — `subagent-driven-development` (dispatch-per-task with two-stage
review) or `executing-plans` (batched with checkpoints) — inside its own
session.

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

---
```

## Task Structure

```markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py:123-145`
- Test: `tests/exact/path/to/test.py`

**Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

**Step 2: Run test to verify it fails**

Run: `pytest tests/path/test.py::test_name -v`
Expected: FAIL with "function not defined"

**Step 3: Write minimal implementation**

```python
def function(input):
    return expected
```

**Step 4: Run test to verify it passes**

Run: `pytest tests/path/test.py::test_name -v`
Expected: PASS

**Step 5: Commit**

```bash
git add tests/path/test.py src/path/file.py
git commit -m "feat: add specific feature"
```
```

## Remember
- Exact file paths always
- Complete code in plan (not "add validation")
- Exact commands with expected output
- Reference relevant skills by name (no `@` force-loading — house rule)
- DRY, YAGNI, TDD, frequent commits

## Execution Handoff

After saving the plan, execution is hosted by a spawned minion:

**The minion dispatch model (cs003 D12):** implementation-size execution is
hosted by a spawned minion session — launched per the launcher pattern in §5
of `virtual-agent-bootstrap`, assuming the roster persona the work needs
(`generic-developer` for plan execution), placed per the placement policy
(its own window), and bound by `virtual-minion-bootstrap`. The minion loads
the plan and routes internally per its SDLC table (the stage
cross-reference map in `portable-sdlc`): `subagent-driven-development`
(dispatch-per-task with two-stage review) or `executing-plans` (batched with
checkpoints) runs inside the minion's own session.

**In-session subagent dispatch remains for bounded, receipt-sized work** —
the master holds decisions and review at command altitude; work whose
discovery would flood the master's context offloads to the minion.

**The raw parallel-session option is retired** — superseded by the minion
(no binding, no persona, no collector contract).
