# Reconnaissance Commands

Read this when running Phase 1 — concrete commands to gather facts before writing anything. Adapt paths/extensions to the detected stack; every command must tolerate absence (`2>/dev/null`, `|| echo "not found"`).

## Fact gathering

```bash
# 1. Package manifest: name, scripts, dependency counts
cat package.json 2>/dev/null | python3 -c "
import json, sys
pkg = json.load(sys.stdin)
print(f\"Name: {pkg.get('name')}\")
print(f\"Scripts: {list(pkg.get('scripts', {}).keys())}\")
print(f\"Deps: {len(pkg.get('dependencies', {}))}, DevDeps: {len(pkg.get('devDependencies', {}))}\")
" || echo "No package.json"

# 2. Directory structure (top 3 levels, excluding noise)
find . -maxdepth 3 \
  -not -path '*/node_modules/*' -not -path '*/.git/*' \
  -not -path '*/.next/*' -not -path '*/__pycache__/*' \
  -not -path '*/dist/*' -not -path '*/.venv/*' | sort | head -80

# 3. Largest source files (complexity hot spots — read some of these in Phase 2)
find src/ app/ lib/ -name "*.ts" -o -name "*.tsx" -o -name "*.py" -o -name "*.go" 2>/dev/null | \
  xargs wc -l 2>/dev/null | sort -rn | head -20

# 4. Most-edited files (rank for the key-file map)
git log --format='' --name-only --since="1 year ago" 2>/dev/null | sort | uniq -c | sort -rn | head -20

# 5. API surface
find . -name "route.ts" -path "*/api/*" 2>/dev/null | sort          # Next.js
grep -rn "router\.\(get\|post\|put\|delete\)" src/ --include="*.ts" 2>/dev/null | head -30  # Express

# 6. Database schema location (domain-noun source for Phase 5)
find . -name "schema.ts" -o -name "schema.prisma" -o -name "models.py" -o -name "*.sql" 2>/dev/null | head -10

# 7. Test infrastructure: count + runner configs
find . -name "*.test.*" -o -name "*.spec.*" -o -name "test_*.py" -o -name "*_test.go" 2>/dev/null | wc -l
ls jest.config.* vitest.config.* pytest.ini playwright.config.* 2>/dev/null

# 8. Active code paths (last 90 days — conventions must come from these, not dead code)
git log --oneline --since="90 days ago" | grep -iE "feat|refactor|breaking|migrate" | head -20

# 9. CI/CD configuration
ls .github/workflows/ 2>/dev/null || ls .gitlab-ci.yml 2>/dev/null || echo "No CI config"

# 10. Environment variables referenced in code
grep -rh "process\.env\.\|os\.environ\.\|os\.getenv" src/ app/ lib/ --include="*.ts" --include="*.py" 2>/dev/null | \
  grep -oE "[A-Z_]{3,}" | sort -u | head -30
```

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
