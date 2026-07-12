# claude-setup

Portable Claude Code setup for a senior Java developer. Clone-and-deploy into `~/.claude` on any machine.

## What's here

| File / dir | Purpose |
|------------|---------|
| `CLAUDE.md` | Global behavioral guidelines + Java engineering defaults, injected into every session |
| `AGENTS.md` | Cross-harness agent policy (Kun Chen's), for Codex/opencode symlinking |
| `settings.json` | Model defaults, hooks, plugin config |
| `skills/` | 17 skills - 13 Java-focused + graphify, distill-repo, teach, writing-great-skills |
| `wezterm/` | Terminal config |
| `ATTRIBUTIONS.md` | Where the curated pieces came from |

## Deploy on a machine

```bash
mv ~/.claude ~/.claude.bak          # keep credentials/history to restore
git clone <repo-url> ~/.claude
# restore machine-local state you want back:
cp ~/.claude.bak/.credentials.json ~/.claude/ 2>/dev/null || true
```

One `AGENTS.md` can serve every harness (the Kun Chen pattern):

```bash
ln -sf ~/.claude/AGENTS.md ~/.codex/AGENTS.md
ln -sf ~/.claude/AGENTS.md ~/.config/opencode/AGENTS.md
```

## The Java skill set

Curated from the highest-quality community sources (see `ATTRIBUTIONS.md`):

- **java-architect** - Spring Boot 3.x / Java 21 architecture with deep reference docs (WebFlux, JPA optimization, Spring Security, testing patterns)
- **java-code-review, test-quality, concurrency-review, performance-smell-detection** - review workflows
- **spring-boot-patterns, jpa-patterns, logging-patterns** - framework know-how (N+1, LazyInitializationException, transactions)
- **maven-dependency-audit, security-audit** - dependency and OWASP auditing
- **java-migration** - Java 8→17→21 upgrades
- **api-contract-review, architecture-review** - design reviews

Deliberately excluded: generic skills (clean-code, solid-principles, design-patterns) - Claude already knows these; they only add token cost.
