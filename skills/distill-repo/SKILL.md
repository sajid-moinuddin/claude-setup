---
name: distill-repo
description: Distill a repo's coding conventions, testing spec, and domain vocabulary into agent-ready docs under docs/llm/, wired into CLAUDE.md. User-invoked.
disable-model-invocation: true
---

# Distill Repo

Extract what an agent needs to work in this repo like a long-tenured teammate, and write it down where agents will find it. **Distillation**, not documentation: every output must be shorter than the evidence it came from, and contain only what changes how code gets written.

Outputs:

1. `docs/llm/coding-patterns.md` — all detected coding **and** testing conventions
2. `docs/llm/domain-glossary.md` — a seeded domain glossary, finished interactively
3. The repo's agent-instructions file (`CLAUDE.md`, or `AGENTS.md` where that's what the repo uses) — untouched except for adding pointers to the two files above. If neither exists, create a `CLAUDE.md` holding only the pointer block from Phase 6 — generating a full `CLAUDE.md` is out of scope.

## Ground rules

- **Verify, don't guess.** A convention is only reportable when you've seen it in ≥ 3 places, or in a config file that enforces it. If you can't confidently detect something, write "not detected" — never invent.
- **Actual beats stated.** `README`/`CONTRIBUTING`/docs *state* conventions and tooling configs *enforce* them, but the code *is* the convention. When they diverge, report the actual and note the divergence.
- **Don't read everything.** Reconnaissance uses Glob/Grep/git; Read only representative files. On a large or remote repo, pack it first with [Repomix](https://github.com/yamadashy/repomix) (`npx repomix`) and analyze the packed output.
- **Enhance, don't replace.** If a `docs/llm/` file already exists, read it first, preserve its content, and call out what you added. Never rewrite `CLAUDE.md` content beyond adding the pointer lines.
- **No duplication.** Anything `CLAUDE.md` or the repo's docs already state is out of scope for `coding-patterns.md` — link, don't repeat.

## Phase 1 — Reconnaissance

Read `CLAUDE.md`/`AGENTS.md` (if present), `CONTRIBUTING.md`, and any style guide under `docs/` — these hold the *stated* conventions. Then gather raw signals in parallel — run the commands in the [appendix](#appendix--reconnaissance-commands), which also holds the architecture-classification table:

- Package manifests → languages, frameworks, scripts/commands
- Tooling configs (linter, formatter, CI workflows, `Makefile`) → *enforced* conventions
- Git-tracked file tree, language mix, test inventory
- Git history: commit-message style, branch naming, most-edited files, the **active code paths** (files touched in the last 90 days), and fix/revert commits (anti-pattern candidates). Skip history-based signals if history is shallow.

**Done when:** you can name the stack, the architecture pattern (including whether sibling packages might diverge), the test runner, the entry points, and every dev command (dev/test/lint/build) — or have marked each as "not detected".

## Phase 2 — Coding conventions

Read a few representative source files — **picked from the active code paths, never from code untouched in a year**, sampling every sibling package if there are several. Detect:

- File and symbol naming patterns
- Error-handling style (exceptions, Result types, error codes)
- Module/import patterns (barrel files, deep imports, DI vs direct import)
- Where new code of each common kind goes (a "I want to add X → look at Y" map; include scaffolds/templates the repo provides)
- A **key-file map**: the 10–20 most important files, ranked by edit frequency and coupling — entry points, config hubs, shared utilities — each annotated with why it matters and flagged if it's dangerous to modify without care
- Commit/PR conventions

Hold these findings for Phase 4; don't write yet.

**Done when:** each bullet above has ≥ 3 pieces of evidence behind it or is marked "not detected", and per-package divergences are recorded, not averaged away.

## Phase 3 — Testing conventions

Read 3–5 representative test files (pick across layers: unit, integration, UI if present). Extract:

- Test file naming and placement relative to source
- Grouping structure (describe/it blocks, test classes) and test-name format (Given-When-Then, `test_<behaviour>`, `{method}_{state}_{outcome}`, …)
- Fixture/factory patterns and mocking strategy (what gets mocked, what never does; how environment-dependent tests skip)
- What the repo tests vs. skips (its implicit INCLUDE/EXCLUDE criteria)
- Verification bar: the exact commands, and whether tests must merely compile or pass in CI

**Done when:** you could write a new test for an arbitrary module and defend every stylistic choice by pointing at an existing test.

## Phase 4 — Write `docs/llm/coding-patterns.md`

Combine Phases 2–3 into one file, **≤ 150 lines**, with three top-level sections: **Coding conventions**, **Testing conventions**, and **Anti-patterns** (things the repo deliberately avoids — mined from fix/revert commits and stated rules, shown as a bad/good pair when you have real evidence of the "good" side). Rules:

- **Imperative voice**: write each convention as a command the next agent follows ("Use type hints on all function signatures"), not an observation ("the code uses type hints").
- **Cite everything**: every pattern carries a `file:line` or commit-hash citation, and one real (anonymized-if-needed) example lifted from the actual code — not invented ones.
- Include the key-file map from Phase 2 under Coding conventions.
- Include the instruction that future agents must **check for existing tests covering the target before writing new ones, and match the surrounding conventions**.
- List only what shapes how code is written; never explain obvious directory names.

**Done when:** the file is ≤ 150 lines, every claim carries a citation, and code or tests written by following only this file would be indistinguishable in style from the repo's existing code.

## Phase 5 — Write `docs/llm/domain-glossary.md`

Automatic extraction only *seeds* this; a human must finish it.

- Harvest recurring domain nouns from schema/model/type definitions, route names, and top-level directories — the words the code already thinks in.
- Drop generic programming terms (`user`, `id`, `config`, `handler` alone); keep terms a new hire would ask about. The test: is this concept unique to this project's domain, or a general programming concept? Only the former belongs.
- **Be opinionated**: when the code uses multiple words for one concept, pick the canonical term and list the rest under `_Avoid_`.
- **Keep definitions tight**: one or two sentences, defining what the term IS, not what it does. No implementation details — this file is a glossary and nothing else.
- Format each entry as:

  ```markdown
  **Invoice**:
  A request for payment sent to a customer after delivery. (unverified)
  _Avoid_: Bill, payment request
  ```

  with `(unverified)` on every definition guessed from code alone.
- If the repo has multiple bounded contexts (sibling packages with clashing vocabularies), group terms under one subheading per context instead of forcing one flat list.

**Done when:** the file exists with every seeded term marked `(unverified)`. (Verification is Phase 7 — write the seed to disk first so the artifact survives an abandoned session.)

## Phase 6 — Wire into the agent-instructions file

Append (or verify already present) a short pointer block in the repo's agent-instructions file (`CLAUDE.md`, else `AGENTS.md`, else a new `CLAUDE.md` holding only this block):

```markdown
## LLM docs

- Coding and testing conventions: [docs/llm/coding-patterns.md](./docs/llm/coding-patterns.md) — read before writing or reviewing code.
- Domain vocabulary: [docs/llm/domain-glossary.md](./docs/llm/domain-glossary.md) — use these terms in code, comments, and conversation.
```

Change nothing else in the file.

**Done when:** both pointers exist in the agent-instructions file exactly once.

## Phase 7 — Sharpen the glossary

Interview the user through the `(unverified)` terms, a few at a time, updating `docs/llm/domain-glossary.md` inline as each resolves — don't batch edits to the end. The moves:

- **Challenge conflicts.** When the user's answer contradicts a definition already in the glossary, call it out immediately: "The glossary defines 'cancellation' as X, but you seem to mean Y — which is it?"
- **Sharpen fuzzy language.** When the user answers with a vague or overloaded word, propose a precise canonical term: "You're saying 'account' — do you mean the Customer or the User? Those are different things."
- **Stress-test with scenarios.** For each relationship between terms, invent a concrete edge-case scenario that forces the user to be precise about the boundary: "A customer cancels after the shipment is dispatched — is that still a Cancellation, or a Return?"
- **Cross-reference the code.** When the user states how something works, check whether the code agrees; surface contradictions: "The code cancels entire Orders, but you said partial cancellation is possible — which is right?"
- Remove a term's `(unverified)` marker only when its definition survived at least one challenge or scenario.

**Done when:** every term is either verified or the user has explicitly deferred it (leave those marked `(unverified)`).

## Wrap-up

Report to the user: the files written under `docs/llm/`, what was detected vs. not detected, any stated-vs-actual divergences found, and which `(unverified)` glossary terms still need their input.

## Appendix — Reconnaissance commands

Every command must tolerate absence (`2>/dev/null`, `|| echo "not found"`). Don't use shell to read individual files — Read the manifest, configs, and docs directly. Shell earns its keep only for **aggregations** the Read tool can't do: counting, ranking, and git statistics. `git ls-files` is the backbone: it is path-agnostic and respects `.gitignore`, so it works on any layout without guessing directory names.

```bash
# 1. Directory structure (git-tracked only, top 3 levels)
git ls-files | cut -d/ -f1-3 | sort -u | head -80

# 2. Language mix
git ls-files | grep -oE '\.[a-z]+$' | sort | uniq -c | sort -rn | head -10

# 3. Largest source files (complexity hot spots — candidates to Read in Phase 2)
git ls-files '*.py' '*.ts' '*.tsx' '*.go' '*.java' '*.rb' '*.rs' | xargs wc -l 2>/dev/null | sort -rn | head -20

# 4. Most-edited files (rank for the key-file map)
git log --format='' --name-only --since="1 year ago" | sort | uniq -c | sort -rn | head -20

# 5. Test inventory: count + locate runner configs
git ls-files | grep -cE '(test_|_test\.|\.test\.|\.spec\.)'
git ls-files | grep -E 'jest\.config|vitest\.config|pytest\.ini|playwright\.config|tox\.ini|conftest\.py' | head

# 6. Commit-message style and branch naming
git log --oneline -25
git branch -a --format='%(refname:short)' 2>/dev/null | head -15

# 7. Active code paths (last 90 days — conventions must come from these, not dead code)
git log --format='' --name-only --since="90 days ago" | sort -u | head -40

# 8. Anti-pattern mining: what keeps going wrong (feeds Phase 4's Anti-patterns section)
git log --oneline --since="1 year ago" | grep -iE "fix|revert|regress" | head -25

# 9. Environment variables referenced in code
git grep -hoE '(process\.env\.|os\.environ\[.|os\.getenv\(.|ENV\[.)[A-Z_]{3,}' 2>/dev/null | grep -oE '[A-Z_]{3,}' | sort -u | head -30

# 10. Domain-noun sources for Phase 5 (schemas, models, type definitions)
git ls-files | grep -iE 'schema|models|types|entities|domain|migrations' | grep -vE 'test|node_modules' | head -15
```

### Architecture classification

| Signal | Architecture pattern |
|--------|---------------------|
| `app/` directory with `page.tsx` | Next.js App Router (file-based routing) |
| `src/routes/` with Express imports | Express REST API |
| FastAPI decorators | Python REST/async API |
| `docker-compose.yml` with multiple services | Microservices |
| Single `main.go` with handlers | Go monolith |
| `packages/` or `apps/` at root | Monorepo |
| Prisma/Drizzle schema file | ORM-managed database |
| `k8s/` or `terraform/` directories | Infrastructure as Code |

Multiple sibling packages (e.g. two importable top-level packages, `packages/*`, or Maven modules) mean conventions may diverge per package — Phase 2 must sample each and note divergences instead of averaging them away.
