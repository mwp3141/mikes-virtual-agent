---
name: writing-skills
description: Use when creating, updating, or improving agent skills.
metadata:
  category: meta
  triggers: new skill, create skill, update skill, skill documentation, skill template,
    agent skill, writing skill
  references: anti-rationalization, cso, standards, templates, testing, tier-1-simple,
    tier-2-expanded, tier-3-platform
owner: ashley-platform-ai-tooling
license: MIT
version: 1.1.0
---
# Writing Skills (Excellence)

Dispatcher for skill creation excellence. Use the decision tree below to find the right template and standards.

## ⚡ Quick Decision Tree

### What do you need to do?

1. **Create a NEW skill** — first pick the provenance on two axes (user policy, 2026-11-19):
   - Is it a **coordinated activity** — a lived workflow with records and receipts? → **mine the session where it ran**: decisions, corrections, gotchas, receipts. No external best practice exists for your own activity; guard against overfitting to the one episode.
   - Is it **specification-like** — formats, standards, declarative rules — or are you **not highly competent** in the domain? → **synthesize from established best practices**. Highest confidently-wrong risk; validate against real scenarios before trusting it. For specs the added risk is a nonstandard local dialect where a canonical form exists.
   **Then land it normalized — the migration checklist:**
   - Frontmatter per the house schema: name (display), description opening
     "Use when…", `metadata.triggers` (≥3, agent-facing index — the runtime
     reads only name/description/autoinvoke), owner, determined license,
     semver version; no `tier` (no runtime consumer).
   - Reference integrity: every skill name, `skill://` link, and relative
     path resolves on disk — run the verify-skills gate before deploy.
   - Origin-vocabulary scrub: foreign namespaces (`superpowers:`), foreign
     tool names, foreign config files, foreign-OS commands → host-true
     equivalents; the principle stays, the costume goes.
   - Deploy hash-verified (content-normalized), then delete the source
     copy; record the change in the ledger.

   Then pick the tier by complexity:
   - Is it simple (single file, <200 lines)? → [Tier 1 Architecture](references/tier-1-simple/README.md)
   - Is it complex (multi-concept, 200-1000 lines)? → [Tier 2 Architecture](references/tier-2-expanded/README.md)
   - Is it a massive platform (10+ products, AWS, Convex)? → [Tier 3 Architecture](references/tier-3-platform/README.md)

2. **Improve an EXISTING skill:**
   - Fix "it's too long" -> [Modularize (Tier 3)](references/templates/tier-3-platform.md)
   - Fix "AI ignores rules" -> [Anti-Rationalization](references/anti-rationalization/README.md)
   - Fix "users can't find it" -> [CSO (Search Optimization)](references/cso/README.md)

3. **Verify Compliance:**
   - Check metadata/naming -> [Standards](references/standards/README.md)
   - Add tests -> [Testing Guide](references/testing/README.md)

4. **Commands in a skill:**
   - Single-segment snippets → inline in SKILL.md
   - Compound, branching, or shape-varying commands → offload to the skill's `scripts\`
     folder → [Executable content](#executable-content-snippets-vs-scripts)

## 📚 Component Index

| Component | Purpose |
|-----------|---------|
| **[CSO](references/cso/README.md)** | "SEO for LLMs". How to write descriptions that trigger. |
| **[Standards](references/standards/README.md)** | File naming, YAML frontmatter, directory structure. |
| **[Anti-Rationalization](references/anti-rationalization/README.md)**| How to write rules that agents won't ignore. |
| **[Testing](references/testing/README.md)** | How to ensure your skill actually works. |

## 🛠️ Templates

- [Technique Skill](references/templates/technique.md) (How-to)
- [Reference Skill](references/templates/reference.md) (Docs)
- [Discipline Skill](references/templates/discipline.md) (Rules)
- [Pattern Skill](references/templates/pattern.md) (Design Patterns)

## When to Use

- Creating a NEW skill from scratch
- Improving an EXISTING skill that agents ignore
- Debugging why a skill isn't being triggered
- Standardizing skills across a team

## How It Works

1. **Identify goal** → Use decision tree above
2. **Select template** → From `references/templates/`
3. **Apply CSO** → Optimize description for discovery
4. **Add anti-rationalization** → For discipline skills
5. **Test** → RED-GREEN-REFACTOR cycle

## Quick Example

```yaml
---
name: my-technique
description: Use when [specific symptom occurs].
metadata:
  category: technique
  triggers: error-text, symptom, tool-name
---

# My Technique

## When to Use
- [Symptom A]
- [Error message]
```

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Description summarizes workflow | Use "Use when..." triggers only |
| No `metadata.triggers` | Add 3+ keywords |
| Generic name ("helper") | Use gerund (`creating-skills`) |
| Long monolithic SKILL.md | Split into `references/` |
| Inline multi-step or branching commands | Offload to the skill's `scripts\` folder with a 2-3 line parameter contract |

See [gotchas.md](gotchas.md) for more.

## Executable content: snippets vs scripts

Skills carry commands two ways. Choose by execution variance, not by line count -
permission systems evaluate commands per pipeline segment, so a short compound
command can still be the hazard.

**Embed the command inline in SKILL.md when all of these hold:**

- Single pipeline / single permission segment, no branching or fallback logic
- One or two substituted arguments (paths, names) - the command's *shape* is fixed
- No quoting gymnastics (no nested quote-in-quote)

**Offload to a standalone script in the skill's own `scripts\` folder when any of
these appear:**

- Fallback logic, conditionals, or multi-step sequences
- Nested quoting the agent would have to transcribe by hand
- The command's *shape* varies with the request (flags added or removed per invocation)
- It has already needed a retry or correction once - recurrence of failure is the
  strongest signal

Standing rules for offloaded scripts:

- `SKILL.md` carries a 2-3 line parameter contract instead of the mechanics.
- No `Invoke-Expression`; the script validates its own inputs.
- The script rides every redeploy of the skill (copy plus hash check), like SKILL.md.
- One stable invocation pattern means one permission rule to sync - improvise nothing
  at call time.

Example: `wt -w 0 nt -d "<dir>"` stays inline (single segment, one argument); a window
spawn that nests a launch command inside quoting and carries a Start-Process fallback
becomes `scripts\open-agent-window.ps1` with a `-Directory` / `-Tab|-Window` contract.

## ✅ Pre-Deploy Checklist

Before deploying any skill:

- [ ] `name` field matches directory name exactly
- [ ] `SKILL.md` filename is ALL CAPS
- [ ] Description starts with "Use when..."
- [ ] `metadata.triggers` has 3+ keywords
- [ ] Total lines < 500 (use `references/` for more)
- [ ] No `@` force-loading in cross-references
- [ ] Commands follow the snippets-vs-scripts rule - single-segment snippets inline;
      compound, branching, or shape-varying commands offloaded to `scripts\` with a
      parameter contract
- [ ] Tested with real scenarios
- [ ] Deployment copies bytes - never rewrite a deployed file with `Set-Content`
      or similar at deploy time (Windows writes CRLF and silently re-drifts the
      home copy; observed 2026-11-21, cs008)

## 🔗 Related Skills

- Use `/write-skill` command for guided skill creation

## Examples

**Create a Tier 1 skill:**
```bash
mkdir -p ~/.config/opencode/skills/my-technique
touch ~/.config/opencode/skills/my-technique/SKILL.md
```

**Create a Tier 2 skill:**
```bash
mkdir -p ~/.config/opencode/skills/my-skill/references/core
touch ~/.config/opencode/skills/my-skill/{SKILL.md,gotchas.md}
touch ~/.config/opencode/skills/my-skill/references/core/README.md
```
