---
name: distill-repo
description: Distill a repo's coding conventions, testing spec, and domain vocabulary into agent-ready docs under docs/llm/ — coding-patterns.md and domain-glossary.md — wired into the existing CLAUDE.md. User-invoked.
disable-model-invocation: true
---

# Distill Repo

Extract what an agent needs to work in this repo like a long-tenured teammate, and write it down where agents will find it. **Distillation**, not documentation: every output must be shorter than the evidence it came from, and contain only what changes how code gets written.

The repo is assumed to already have a `CLAUDE.md`. This skill does not generate one — it writes distilled docs into `docs/llm/` and wires them into the existing `CLAUDE.md`:

1. `docs/llm/coding-patterns.md` — all detected coding **and** testing conventions
2. `docs/llm/domain-glossary.md` — a seeded domain glossary, finished interactively
3. `CLAUDE.md` — untouched except for adding pointers to the two files above

## Ground rules

- **Verify, don't guess.** A convention is only reportable when you've seen it in ≥ 3 places, or in a config file that enforces it. If config and code disagree, trust the code. If you can't confidently detect something, write "not detected" — never invent.
- **Don't read everything.** Reconnaissance uses Glob/Grep; Read only representative files. On a large or remote repo, pack it first with [Repomix](https://github.com/yamadashy/repomix) (`npx repomix`) and analyze the packed output.
- **Enhance, don't replace.** If a `docs/llm/` file already exists, read it first, preserve its content, and call out what you added. Never rewrite `CLAUDE.md` content beyond adding the pointer lines.
- **No duplication with `CLAUDE.md`.** Read it first; anything it already states is out of scope for `coding-patterns.md`.

## Phase 1 — Reconnaissance

Read `CLAUDE.md`, then gather raw signals in parallel — run the commands in [references/recon-commands.md](references/recon-commands.md), which also holds the architecture-classification table:

- Package manifests (`package.json`, `go.mod`, `Cargo.toml`, `pyproject.toml`, `pom.xml`, …) → languages, frameworks, scripts/commands
- Tooling configs (linter, formatter, `tsconfig`, CI workflows, `Makefile`, `Dockerfile`) → *enforced* conventions
- Directory tree, top levels (ignore `node_modules`, `.git`, `dist`, build output)
- Test layout: test dirs, file-name patterns (`*.test.ts`, `*_test.go`, `*.spec.*`), runner configs
- Git history: commit-message style, branch naming, most-edited files, and the **active code paths** (files touched in the last 90 days). Skip if history is shallow.

**Done when:** you can name the stack, the architecture pattern, the test runner, the entry points, and every dev command (dev/test/lint/build) — or have marked each as "not detected".

## Phase 2 — Coding conventions

From the signals plus a targeted read of a few representative source files — **picked from the active code paths, never from code untouched in a year** — detect:

- File and symbol naming patterns
- Error-handling style (exceptions, Result types, error codes)
- Module/import patterns (barrel files, deep imports, DI vs direct import)
- Where new code of each common kind goes (a "I want to add X → look at Y" map)
- A **key-file map**: the 10–20 most important files, ranked by edit frequency and coupling — entry points, config hubs, shared utilities — each annotated with why it matters and flagged if it's dangerous to modify without care
- Commit/PR conventions

Hold these findings for Phase 4; don't write yet.

## Phase 3 — Testing conventions

Read 3–5 representative test files (pick across layers: unit, integration, UI if present). Extract:

- Test file naming and placement relative to source
- Structure: describe/it nesting, Given-When-Then, `actual`/`expected` prefixes, test-name format
- Fixture/factory patterns and mocking strategy (what gets mocked, what never does)
- What the repo tests vs. skips (its implicit INCLUDE/EXCLUDE criteria)
- Verification bar: the exact commands, and whether tests must merely compile or pass in CI

## Phase 4 — Write `docs/llm/coding-patterns.md`

Combine Phases 2–3 into one file with three top-level sections: **Coding conventions**, **Testing conventions**, and **Anti-patterns** (things the repo deliberately avoids, shown as a bad/good pair when you can find real evidence of the "good" side). Rules:

- Every pattern gets one real (anonymized-if-needed) example lifted from the actual code or test files — not invented ones.
- Include the key-file map from Phase 2 under Coding conventions.
- Include the instruction that future agents must **check for existing tests covering the target before writing new ones, and match the surrounding conventions**.
- List only what shapes how code is written; never explain obvious directory names or restate the README or `CLAUDE.md`.
- **Link, don't repeat**: reference ADRs, issues, and external docs instead of duplicating their content.

**Done when:** the file exists, every claim traces to observed evidence, and code or tests written by following only this file would be indistinguishable in style from the repo's existing code.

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

Then run the `/domain-modeling` skill to challenge and sharpen the seeded terms with the user. If it's unavailable, hand the user the `(unverified)` list and interview them on each term.

**Done when:** the file exists with every seeded term either verified through the interview or still explicitly marked `(unverified)`.

## Phase 6 — Wire into `CLAUDE.md`

Append (or verify already present) a short pointer block in `CLAUDE.md`, e.g.:

```markdown
## LLM docs

- Coding and testing conventions: [docs/llm/coding-patterns.md](./docs/llm/coding-patterns.md) — read before writing or reviewing code.
- Domain vocabulary: [docs/llm/domain-glossary.md](./docs/llm/domain-glossary.md) — use these terms in code, comments, and conversation.
```

Change nothing else in `CLAUDE.md`.

**Done when:** both pointers exist in `CLAUDE.md` exactly once.

## Wrap-up

Report to the user: the files written under `docs/llm/`, what was detected vs. not detected, and which `(unverified)` glossary terms still need their input.
