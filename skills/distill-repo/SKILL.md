---
name: distill-repo
description: Distill a repo's coding conventions, testing spec, and domain vocabulary into agent-ready docs — a lean CLAUDE.md, a project testing-patterns skill, and a CONTEXT.md glossary seed. User-invoked.
disable-model-invocation: true
---

# Distill Repo

Extract what an agent needs to work in this repo like a long-tenured teammate, and write it down where agents will find it. **Distillation**, not documentation: every output must be shorter than the evidence it came from, and contain only what changes how code gets written.

Three outputs, each with its own phase:

1. `CLAUDE.md` — detected coding conventions, commands, structure (≤ 100 lines)
2. `.claude/skills/testing-patterns/SKILL.md` — the repo's testing spec as a project skill
3. `CONTEXT.md` — a seeded domain glossary, finished interactively

Composed from the strongest parts of the surveyed prior art (see `.plan/code-base-analysis/ANALYSIS.md` if present): affaan-m's `codebase-onboarding` skeleton, borghei's fact-gathering commands, clear-solutions' test-rule structure.

## Ground rules

- **Verify, don't guess.** A convention is only reportable when you've seen it in ≥ 3 places, or in a config file that enforces it. If config and code disagree, trust the code. If you can't confidently detect something, write "not detected" — never invent.
- **Don't read everything.** Reconnaissance uses Glob/Grep; Read only representative files. On a large or remote repo, pack it first with [Repomix](https://github.com/yamadashy/repomix) (`npx repomix`) and analyze the packed output.
- **Enhance, don't replace.** If `CLAUDE.md` or `CONTEXT.md` already exists, read it first, preserve its content, and call out what you added.

## Phase 1 — Reconnaissance

Gather raw signals in parallel:

- Package manifests (`package.json`, `go.mod`, `Cargo.toml`, `pyproject.toml`, `pom.xml`, …) → languages, frameworks, scripts/commands
- Tooling configs (linter, formatter, `tsconfig`, CI workflows, `Makefile`, `Dockerfile`) → *enforced* conventions
- Directory tree, top 2 levels (ignore `node_modules`, `.git`, `dist`, build output)
- Test layout: test dirs, file-name patterns (`*.test.ts`, `*_test.go`, `*.spec.*`), runner configs
- Git history: commit-message style and branch naming from recent history (skip if shallow)

**Done when:** you can name the stack, the test runner, the entry points, and every dev command (dev/test/lint/build) — or have marked each as "not detected".

## Phase 2 — Conventions → `CLAUDE.md`

From the signals plus a targeted read of a few representative source files, detect:

- File and symbol naming patterns
- Error-handling style (exceptions, Result types, error codes)
- Module/import patterns (barrel files, deep imports, DI vs direct import)
- Where new code of each common kind goes (a "I want to add X → look at Y" map)
- Commit/PR conventions

Write or enhance `CLAUDE.md`: tech stack, commands, code style, structure map, conventions. **≤ 100 lines.** List only dependencies that shape how code is written; never explain obvious directory names or restate the README.

**Done when:** `CLAUDE.md` exists, every claim in it traces to observed evidence, and it's under 100 lines.

## Phase 3 — Testing spec → project skill

Read 3–5 representative test files (pick across layers: unit, integration, UI if present). Extract:

- Test file naming and placement relative to source
- Structure: describe/it nesting, Given-When-Then, `actual`/`expected` prefixes, test-name format
- Fixture/factory patterns and mocking strategy (what gets mocked, what never does)
- What the repo tests vs. skips (its implicit INCLUDE/EXCLUDE criteria)
- Verification bar: the exact commands, and whether tests must merely compile or pass in CI

Write `.claude/skills/testing-patterns/SKILL.md` (model-invoked, triggering on writing or modifying tests). It must instruct future agents to **check for existing tests covering the target before writing new ones, and match the surrounding conventions** — and show one real (anonymized-if-needed) example per pattern lifted from the actual test files, not invented ones.

**Done when:** the skill exists and a test written by following only that skill would be indistinguishable in style from the repo's existing tests.

## Phase 4 — Domain glossary seed → `CONTEXT.md`

Automatic extraction only *seeds* this; a human must finish it.

- Harvest recurring domain nouns from schema/model/type definitions, route names, and top-level directories — the words the code already thinks in.
- Drop generic programming terms (`user`, `id`, `config`, `handler` alone); keep terms a new hire would ask about.
- Write each into `CONTEXT.md` as `**Term** — best-guess definition from code`, with unclear ones marked `(unverified)`.

Then run the `/domain-modeling` skill to challenge and sharpen the seeded terms with the user. If it's unavailable, hand the user the `(unverified)` list and interview them on each term.

**Done when:** `CONTEXT.md` exists with every seeded term either verified through the interview or still explicitly marked `(unverified)`.

## Wrap-up

Report to the user: the three files written, what was detected vs. not detected, and which `(unverified)` glossary terms still need their input.
