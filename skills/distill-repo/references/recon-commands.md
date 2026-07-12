# Reconnaissance Commands

Read this when running Phase 1 — commands to gather facts before writing anything. Every command must tolerate absence (`2>/dev/null`, `|| echo "not found"`).

Don't use shell to read individual files — Read the manifest, configs, and docs directly. Shell earns its keep only for **aggregations** the Read tool can't do: counting, ranking, and git statistics. `git ls-files` is the backbone: it is path-agnostic and respects `.gitignore`, so it works on any layout without guessing directory names.

## Fact gathering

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

Files to Read directly (no shell): the package manifest(s) (`package.json`, `pyproject.toml`, `go.mod`, `pom.xml`, …), linter/formatter configs, CI workflow files, `README.md`, `CONTRIBUTING.md`, and any style guide under `docs/`.

## Architecture classification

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
