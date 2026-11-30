# cs004 — unify-and-reorg-skills

> **Status:** Closed 2026-11-19 (status line repaired 2026-11-30; the date is the idea's Done date) — previously Final — branch `unify-and-reorg-skills` (grilled to Final
> 2026-11-19; all eight open questions resolved)
>
> **Plan:** [cs004-unify-and-reorg-skills-plan.md](cs004-unify-and-reorg-skills-plan.md)
> — spawned at Final, per `writing-plans`.
>
> Complete abandonment of the opencode profile skills: every remaining
> profile skill is translated into the virtual framework (normalized),
> or eliminated with a recorded basis.

## Addresses

- [I-008](virtual-agent-ideas.md) — Complete abandonment of the opencode
  skills: translation, normalization, elimination.

## Overview

**What changes.** The profile skills folder (`~\.config\opencode\skills\`,
28 skills after the 2026-11-19 `opencode-session-export` migration) goes to
zero. Each skill receives one of three dispositions before deletion:

1. **Translate** — migrate to `Tools\user\skills\` as framework canonical,
   normalized under the contract (D3–D6), deployed hash-verified to
   `~\.agents\skills\`, profile copy deleted, archive copy pruned (migrated
   posture).
2. **User-personal** — domain- or project-specific skills move to the home
   as user-personal skills (no canonical; the `basic-docs`/`grill-me`
   pattern), profile copy deleted.
3. **Eliminate** — profile copy deleted; the preserved archive retains the
   content as abandoned corpus; a ledger row records the disposition and
   basis.

In the same pass, the **14 already-migrated canonicals receive the
normalization pass** (D9) — the 2026-11-19 audit found the corpus's
inherited variance concentrated in them — and the **normalization contract
is codified in `writing-skills`** (D6) so future migrations land normalized
the first time.

**Grounds for dispositions** (D2), applied in order:

- **Stack evidence** — the 2026-11-19 scan of `C:\Users\mpennell\source\`
  (17 projects): Python ×5, .NET ×1 (Blazor/WebUI/DataLayer/SSIS), K8s/Helm
  ×4, PowerShell universal, Markdown/knowledge repos ×6-7; **zero** hits
  for Terraform, React/Vue/Angular/Svelte/Next, Go, Rust, Maven/Gradle,
  Ruby, PHP, Supabase, `tsconfig.json`, and real Node applications (the
  three `package.json` hits are tooling artifacts).
- **The externality doctrine (D2, user 2026-11-19)** — two delegation
  cases: organization-specific knowledge delegates to the `ashley-standards`
  corpus channel *provided it adequately serves the need* (CASE-1 rows;
  verified by exemplar — the corpus API standards, v2.0.0, retrieved
  2026-11-19, carry versioning, rate limiting, timestamps, response format,
  HTTP semantics, security, and pagination rules); general/craft knowledge
  always keeps a local skill as the improving artifact (case 2). Each
  CASE-1 elimination re-verifies adequacy against the relevant corpus tool
  at execution.
- **Process-decided** — `virtual-agent-sdlc` already excludes two skills by
  name: "The ADR skill is not used in converted repos, and wholesale doc
  generation (docs-architect) is out of process."
- **Dependency** — a skill another framework skill depends on at runtime
  translates even if its standalone likelihood is modest
  (`requesting-code-review`, D8).

**In scope:** the 28 profile skills; the profile `capture-session-history`
prompt duplicate (victim of the capture-stack consolidation, D10); the
profile `AGENTS.md` §6 skill references those changes force; the
normalization of the 14 migrated canonicals; `.gitattributes` line-ending
pinning; the verification-instrument fix (D12).

**Out of scope:** the rest of the profile (`opencode.jsonc`, the profile
`AGENTS.md` beyond the §6 skill lines, `prompts\repo-skills\` beyond
`capture-session-history.md`, the standards snapshot); the I-005 second
brain; I-007's `portable-*` recreation; the harvester architecture
(discussed 2026-11-19, uncaptured); corpus content authoring (the corpus is
a channel, not edited here).

**Dependencies:** ✅ the I-002 inventory protection (superseded 2026-11-18 —
archive + ledger in place); ✅ the preserved archive
(`ashleycode-resource-archive`); ✅ the `ashley-standards` server reachable;
✅ the D13 home deployment discipline exists to extend (D12).

## Design changes

| # | Decision | Choice | Why | Status |
|---|---|---|---|---|
| D1 | Placement doctrine | Framework canonical = cross-variant workflow capability (SDLC stack, disciplines, utilities every session may need). Domain- or product-specific knowledge = **user-personal** (home only, no canonical). Repo-specific project guidance = **repo-local** (lives in the repo it describes). | The user's placement/encapsulation/cohesion doctrine, made explicit and applied per skill. Prevents the next misplacement class. | Decided |
| D2 | Externality doctrine — two delegation cases (user, 2026-11-19) | **Case 1 — delegate to the MCP because the knowledge is organization-specific:** A1P/enterprise rules and standards live in the corpus channel, provided it *adequately serves the need* (verified per skill at execution); no local copy — a local copy of org rules is a stale dialect. **Case 2 — delegate only because the MCP is smarter today:** general/craft knowledge always keeps a local skill, and **the local skill is the artifact that gets improved over time** — session-mined refinements per the writing-skills provenance fork; external sources serve as reference, never replacement. Residual: generic craft the base model already carries, with no local use, earns nothing. | The user's doctrine in their words: "if the mcp can adequately serve my need for knowledge regarding the a1p platform then i am ok with that. if however it is knowledge that is generic to kubernetes, i need to have that ability locally... for purposes of case 2, i would always want to be improving the local skill." The Kubernetes example directly confirms k8s-manifest-generator's translate row; case 2 makes local skills living artifacts and couples this doctrine to the provenance fork. The offline concern ("locally stupid without the server") is bounded: case-1 loss = cannot *verify* compliance (warn-and-continue per the constitution, PR-26/TR-54), never loss of competence; the TR-53 snapshot mechanism, once provisioned, closes the gap and is recorded below as an external dependency whose value this CS raises. | Decided |
| D3 | Normalization contract — frontmatter | Canonical schema: `name` (display; folder name is the runtime ID), `description` (**the discovery field** — opens "Use when…", trigger-phrase aliases allowed after), `metadata.triggers` (≥3 keywords — agent-facing corpus index and house standard; **not runtime-consumed**), `owner` (provenance), `license` (determined — never `UNVERIFIED`), `version` (semver, bumped on every change). **`tier`: retired** — the runtime contract (opencode docs, verified 2026-11-19) interprets only `name`/`description`/`autoinvoke`; "V2 accepts portability fields such as `license` and `compatibility` but does not interpret them" — `tier` never had a consumer. | One form across the corpus ends the 4-grammar / no-triggers / UNVERIFIED-license drift the audit measured; writing-skills' own pre-deploy checklist already demands most of it; the tier retirement is now evidence-backed, not assumed. | Decided |
| D4 | Reference integrity gate | At translation and at final validation: every cross-reference in every framework skill (skill names, `skill://` links, relative file paths) must resolve in (canonical ∪ repo skills ∪ home ∪ explicit "not carried" list). Dangling refs are repaired or removed before deploy, never shipped. | The audit's dangling list (`opencode-expert`, `skill-creation`, `delegating-to-subagents`, `defensive-programming`, `CLAUDE_MD_TESTING.md`, mermaid-expert's missing playbook) ships today; the gate makes it impossible to re-ship. | Decided |
| D5 | Origin-vocabulary scrub | `superpowers:` namespaces → plain names; Claude-Code tool names (`TodoWrite`, "Task tool") → OpenCode equivalents; `CLAUDE.md` couplings → the OpenCode reality; POSIX-only/macOS-only examples → pwsh/Windows-true (or dual-host where the skill is host-agnostic); `/Users/jesse`-style paths → neutral. The *principle* each artifact taught is preserved; the foreign costume is not. | Residue from the skills' birth environments is the nondeterministic variance made concrete; on this Windows/OpenCode host it silently misleads. | Decided |
| D6 | Migration checklist | Codified in `writing-skills` beside the provenance fork: frontmatter conformance (D3), reference-integrity check (D4), origin-vocabulary scrub (D5), platform conformance, deploy + normalized-hash verify (D12), profile deletion, archive posture, ledger row. | The provenance fork decides *where content comes from*; the checklist decides *what landing normalized means*. Together they make migration a repeatable, verifiable act. | Decided |
| D7 | Disposition table | Every profile skill disposed (table below), each row carrying its ground. Judgment rows are open questions, not silent calls. | The user asked for elimination candidates to be identified explicitly. | Decided (judgment rows pending OQs 3–7) |
| D8 | Dependency-driven translation | `requesting-code-review` translates even though its standalone likelihood is modest — `subagent-driven-development`'s code-quality-reviewer template depends on its file at runtime, and that dependency currently resolves only into the profile (a rebuild silently breaks a framework skill). | The audit's worst encapsulation finding; translation is the fix, not a repoint. | Decided |
| D9 | Normalize the already-migrated 14 | Full contract pass over all 14 canonicals in this CS (not opportunistically). Includes: mermaid-expert's stale `ashleycode-generated` marker (the prior record claimed it absent — disk says present), writing-plans' internal path-convention conflict, systematic-debugging's macOS/`superpowers:`/CREATION-LOG residue, using-git-worktrees' `CLAUDE.md`/superpowers residue, TodoWrite vocabulary, dangling references, `UNVERIFIED` licenses, **and writing-plans' Execution Handoff section rewritten to the minion dispatch model** (pre-cs003 residue found 2026-11-19 while planning execution — the handoff still teaches the raw parallel-session option the minion loop supersedes). | A two-tier corpus (old migrations un-normalized, new ones clean) is its own incoherence; the contract's first application should be the corpus that already exists. | Decided |
| D10 | Capture-stack collateral | `session-history-obsidian` translates **renamed to `engineering-knowledge-capture`** (the 2026-11-19 naming-governance decision: "obsidian" is reserved for vault-substance skills; mechanism = multi-platform engineering-knowledge capture, Obsidian = default target, trigger aliases preserved). The profile `capture-session-history.md` prompt — a near-verbatim duplicate — is retired; profile `AGENTS.md` §6's reference to it is updated (ledger-recorded profile edit). | The naming rule applied consistently; the duplicate dies rather than drifting further from its twin. | Decided |
| D11 | Profile end state | Profile skills folder = **zero**. A subsequent CI rebuild generates zero skills by design — the framework no longer holds skills there, completing the skills tier of the profile abandonment (agents/rules tiers closed by cs003). | The goal, stated. | Decided |
| D12 | Verification instrument | The D13 deployment discipline's hash check switches from raw SHA256 to **content-normalized** (CRLF→LF before hashing), and `.gitattributes` pins `eol=lf` for the repo's canonical tree so the git channel stops converting tracked canonicals. Raw-hash failures like today's 8/14 become impossible. | The audit showed raw-hash verification decays silently across the git/`Copy-Item` channel asymmetry (`core.autocrlf=true`). | Decided |

### The disposition table (28 profile skills)

Basis codes: **STACK** = 2026-11-19 scan · **CASE-1** = organization-specific
→ corpus channel (D2; adequacy verified at execution) · **PROCESS** =
virtual-agent-sdlc exclusion · **DEP** = runtime dependency · **CAPTURE** =
capture-stack consolidation · **JUDG** = low-likelihood judgment (→ open
question).

| Skill | Disposition | Basis | Notes |
|---|---|---|---|
| session-history-obsidian | Translate (renamed `engineering-knowledge-capture`) | CAPTURE | The capture stack's schema-definer; I-005 substrate. |
| requesting-code-review | Translate | DEP | Resolves subagent-driven-development's runtime dependency (D8). |
| receiving-code-review | Translate | JUDG → decided | User-confirmed 2026-11-19 (translate both): the two-stage review makes minions receivers of feedback; keeps the requester/receiver loop coherent. |
| openapi-spec-generation | Eliminate | STACK | User-confirmed 2026-11-19: no OpenAPI artifacts in any scanned project; base model authors specs competently; corpus API standards govern the normative side (residual tier). |
| powershell-windows | Translate | STACK | Universal on this host; every session runs pwsh. |
| python-testing-patterns | Translate | STACK | Python ×5 repos (uv services, pytest in use). |
| dotnet-backend-patterns | Translate | STACK | strategic-architecture (.sln, Blazor/WebUI/DataLayer/SSIS). |
| k8s-manifest-generator | Translate | STACK | K8s/Helm ×4 repos incl. recent .platform. |
| github-actions-templates | Translate | STACK | `.github/workflows` in 4 repos. |
| aprimo-workflow-optimization | Eliminate | JUDG | User direction 2026-11-19: "i don't even know what aprimo is. why would i want that?" — provisioned for a domain the user does not work in. |
| remarkable-to-notion | Eliminate | STACK | User-confirmed 2026-11-19; the guided repo (remarkable-md-agent) is absent from the source trees — orphaned project guidance; repo-local placement if the project ever revives (D1). |
| architecture-decision-records | Eliminate | PROCESS | virtual-agent-sdlc: ADR skill not used in converted repos; decisions live in CS design sections. |
| docs-architect | Eliminate | PROCESS | virtual-agent-sdlc: wholesale doc generation out of process; current-state docs maintained incrementally. |
| api-design-principles | Eliminate | CASE-1 | Corpus API standards (v2.0.0 verified 2026-11-19) + validators cover the substance. |
| database-design | Eliminate | CASE-1 | Corpus database standards cover SQL Server/PostgreSQL/MySQL/Oracle/BigQuery schema, naming, migrations, CI/CD. |
| error-handling-patterns | Eliminate | CASE-1 | Corpus error-handling standards (HTTP codes, secure messaging). |
| performance-profiling | Eliminate | CASE-1 + STACK | Corpus performance standards; zero frontend work locally (Core Web Vitals focus is moot). |
| sql-optimization-patterns | Eliminate | STACK | User-confirmed 2026-11-19: no demonstrated tuning work; corpus DB standards/operations cover the normative and monitoring layers (residual tier). |
| supabase-postgres-best-practices | Eliminate | STACK + CASE-1 | Zero Supabase anywhere; corpus DB standards cover Postgres. |
| react-best-practices | Eliminate | STACK | Zero React/Vue/Angular/Svelte/Next in any project. |
| typescript-pro | Eliminate | STACK | Zero `tsconfig.json`; TypeScript appears only as a tooling dependency. |
| nodejs-best-practices | Eliminate | STACK | No real Node applications (package.json hits are tooling artifacts). |
| terraform-skill | Eliminate | STACK | Zero `.tf` files in 17 projects. |
| distributed-tracing | Eliminate | STACK | No Jaeger/Tempo footprint; observability is Observe-based (per board records). |
| code-review-excellence | Eliminate | JUDG | User-confirmed 2026-11-19: reviews are agent-run two-stage (covered by the review pair + the SDLC); human-team review culture unused. |
| incident-runbook-templates | Eliminate | JUDG | User-confirmed 2026-11-19: no runbook-writing work anywhere in the record. |
| postmortem-writing | Eliminate | JUDG | User-confirmed 2026-11-19: no postmortem work; EAT incident handling is board-tracked. |
| secrets-management | Eliminate | JUDG | User-confirmed 2026-11-19: the framework's secrets rule is one line (gateway/environment, never commit); no Vault/AWS-SM infrastructure locally. |

**Tally (all dispositions resolved 2026-11-19):** translate **8** ·
eliminate **20** · user-personal 0 (both candidates resolved to eliminate;
the user-personal class remains defined doctrine with no takers from this
profile — `basic-docs` and `grill-me` remain its members). After execution
the profile folder reaches zero.

### Sequencing (user direction 2026-11-19: one branch, gated batches)

One branch (`unify-and-reorg-skills`), five batches in order, the
validation checklist gating each boundary:

1. **Contract and instrument first** — `.gitattributes` pinning, the
   normalized-hash verification script, the writing-skills checklist. Every
   later batch verifies through this instrument; nothing proceeds until it
   runs green against the current 14.
2. **Normalize the 14** — the contract's first application is the corpus
   that already exists, proving the contract on known content before new
   translations.
3. **Translate the 8** — each: canonical + normalize + deploy + profile
   copy deleted + archive pruned + ledger row. `requesting-code-review`
   lands here, resolving subagent-driven-development's runtime dependency
   before any profile deletion of the dependency's neighbors.
4. **Eliminate the 20** — adequacy verification for the CASE-1 rows, then
   profile deletion; the archive retains the eliminated content. Batch 3
   precedes this so no translated skill's profile neighbor disappears
   before its home copy exists.
5. **Capture-stack collateral** — the capture-session-history retirement
   and the profile `AGENTS.md` §6 update, after the renamed capture skill
   is live (batch 3).

The manual procedure (opencode restart) closes the sequence; the post-restart
validation is the final gate before stage 5/6.

## Implementation

### 1. Contract and instrument first

- [ ] `.gitattributes`: pin `eol=lf` for the canonical tree (`Tools/**`,
      `Docs/**`, `.agents/**` text files); commit.
- [ ] `writing-skills`: add the migration checklist (D6) and the
      normalization contract reference beside the provenance fork; bump
      version; redeploy hash-verified (normalized).
- [ ] Verification script (`Tools\scripts\` or the D13 discipline's
      location): content-normalized canonical↔home comparison +
      reference-integrity existence check (D4). Re-run green against the
      current 14 after the line-ending pinning (raw-hash failures
      disappear).

### 2. Normalization pass over the 14 (D9)

- [ ] Frontmatter conformance per D3 (all 14; retire/keep `tier` per OQ 2;
      resolve `UNVERIFIED` ×2; bump versions).
- [ ] Reference repairs: remove `skill://opencode-expert` +
      `examples/CLAUDE_MD_TESTING.md` from writing-skills (or restore the
      file); `delegating-to-subagents`/`defensive-programming` removed from
      the CSO reference; mermaid-expert marker removed +
      `resources/implementation-playbook.md` reference resolved; CREATION-LOG
      old-layout paths marked historical or repaired.
- [ ] Vocabulary scrubs: systematic-debugging (`superpowers:` ×3, macOS
      security/codesign example → neutral or Windows-true, `/Users/jesse`
      paths); subagent-driven-development (`~/.config/superpowers/hooks/`,
      `TodoWrite`/Task-tool wording); executing-plans (`TodoWrite`);
      using-git-worktrees (`~/.config/superpowers/worktrees/`, `CLAUDE.md`
      → OpenCode config reality, POSIX case/esac → pwsh or dual-host);
      writing-plans (path-convention conflict resolved to one form);
      finishing-a-development-branch (bash heredoc/`gh` examples → pwsh or
      dual-host); TDD (npm/jest examples → dual-stack or Python-first where
      sensible).
- [ ] Redeploy all 14 hash-verified (normalized instrument); profile
      unchanged for these (no profile copies remain).

### 3. Translation batch (translate rows)

Per skill (session-history-obsidian→engineering-knowledge-capture,
requesting-code-review, receiving-code-review if OQ 5, openapi-spec-generation
if OQ 6, powershell-windows, python-testing-patterns, dotnet-backend-patterns,
k8s-manifest-generator, github-actions-templates):

- [ ] Canonical created in `Tools\user\skills\` with D3 frontmatter, D4
      reference integrity, D5 scrub, platform conformance.
- [ ] Deployed hash-verified (normalized) to `~\.agents\skills\`.
- [ ] Profile copy deleted; archive copy pruned (migrated posture).
- [ ] Ledger row appended (per skill or per batch-group, dated).

### 4. Elimination batch (eliminate rows — 20 skills)

- [ ] Adequacy verified per CASE-1 row against the named corpus
      tool at execution (api, database, error-handling, performance).
- [ ] Profile copies deleted; **archive retains** the eliminated content
      (abandoned corpus); ledger rows record disposition + basis per skill.

### 6. Capture-stack collateral (D10)

- [ ] engineering-knowledge-capture translated (renamed, aliases preserved);
      profile + archive copies handled per the migrated posture.
- [ ] Profile `capture-session-history.md` deleted; profile `AGENTS.md` §6
      updated; ledger rows for both profile edits.

### 7. Docs (at merge)

- [ ] `Docs\virtual-agent-design.md` — implementation-structure block (the
      skills enumeration), the placement doctrine (D1), the end-state claim
      (D11).
- [ ] `Docs\ashleycode-integration.md` — the profile `skills\` row → 0
      directories; the resource map rows for every translated skill; the
      capture-stack note.
- [ ] `Docs\profile-change-log.md` — the skills\ section: Last verified →
      0 directories; rows for every disposition.
- [ ] Root `README.md` — the framework description's skill posture.
- [ ] `Docs\virtual-agent-ideas.md` — I-008 → Done at close (stage 6).

## Migration scripts

- The verification script from step 1 is **repeatable** — it lives on as
  the D13 discipline's instrument, not under `build\migrations\`.
- No one-time scripts anticipated; per-skill moves are file operations
  recorded in the ledger.

## Manual procedures

- [ ] User quits and restarts opencode after the final batch; the new
      session's skill list confirms: profile contributes zero skills; home +
      repo skills resolve; the renamed capture skill triggers on the old
      Obsidian phrasings.

## Validation

- [ ] Profile skills count = 0 (directory enumeration).
- [ ] Home count = expected (21 + translated − 0; user-personal additions
      counted separately).
- [ ] Normalized-hash verification green across the full canonical set.
- [ ] Reference-integrity sweep green across all framework skills (D4 gate).
- [ ] Every eliminated CASE-1 row's adequacy claim verified against the
      corpus tool (or sampled per category, user's call).
- [ ] Ledger rows complete for all 28 dispositions + the collateral edits.
- [ ] Post-restart session loads with no profile skills and correct home
      resolution (Manual procedure receipt).
- [ ] The writing-skills migration checklist present and exercised by this
      CS's own batches (dogfooding receipt).

## Open questions

1. ~~**Branch name.**~~ **Resolved 2026-11-19 (user):** `unify-and-reorg-skills`.
2. ~~**`tier` consumption.**~~ **Resolved 2026-11-19:** opencode's own
   skills documentation states the runtime interprets only `name`,
   `description`, `metadata.opencode/autoinvoke` /
   `disable-model-invocation`, and skill permissions; "V2 accepts
   portability fields such as `license` and `compatibility` but does not
   interpret them." `tier` has no consumer → **retired** from the
   canonical schema (D3). Corollary: `metadata.triggers` is likewise
   runtime-unconsumed (discovery runs on `description` alone) — retained
   in the contract as the agent-facing corpus index and house standard,
   not as a runtime feature. Also confirmed: the profile source outranks
   the home on duplicate IDs (matching the I-006 observation), and
   unparseable frontmatter (no description) silently drops a skill from
   advertisement — the mechanism behind grill-me's registry absence,
   fixed same day.
3. ~~**aprimo-workflow-optimization.**~~ **Resolved 2026-11-19:** eliminate
   — the user does not work the Aprimo domain ("i don't even know what
   aprimo is. why would i want that?"); provisioned for a foreign domain,
   exactly the inherited-variance class this CS removes.
4. ~~**remarkable-to-notion.**~~ **Resolved 2026-11-19:** eliminate — the
   project is not alive for the user; the guided repo is absent from the
   local trees (orphaned project guidance).
5. ~~**receiving-code-review.**~~ **Resolved 2026-11-19:** translate — the
   pair stays coherent; the two-stage review makes minions receivers of
   feedback, and requesting-code-review's template is load-bearing for the
   code-quality-reviewer prompt.
6. ~~**openapi-spec-generation.**~~ **Resolved 2026-11-19:** eliminate —
   no demonstrated local use; residual tier (generic craft, base-model
   competent, corpus governs the normative side).
7. ~~**sql-optimization-patterns.**~~ **Resolved 2026-11-19:** eliminate —
   no demonstrated tuning work; residual tier; corpus covers the standards
   side.
8. ~~**Low-likelihood eliminations.**~~ **Resolved 2026-11-19:** eliminate
   all four (code-review-excellence, incident-runbook-templates,
   postmortem-writing, secrets-management) — user-confirmed.
