# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes, plus engineering defaults for a senior Java developer. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

## 5. Java Engineering Defaults

These apply to any Java project unless the project's own CLAUDE.md/AGENTS.md says otherwise. **The project's conventions always win over these defaults.**

### Toolchain

- Detect the build tool from the repo: `pom.xml` → Maven, `build.gradle(.kts)` → Gradle. Always prefer the wrapper (`./mvnw`, `./gradlew`) over a global install.
- Detect the Java version from the build file, `.sdkmanrc`, or toolchain config - never assume. Use language features only up to that version.
- Fast verify loop while working, full gate before declaring done:
  - Compile: `./mvnw -q compile` | `./gradlew compileJava`
  - One test: `./mvnw test -Dtest='ClassName#method'` | `./gradlew test --tests 'pkg.Class.method'`
  - Full gate: `./mvnw verify` | `./gradlew check`
- Never claim work is done without running the full gate.

### Language

- Prefer modern idioms at the project's language level: records for DTOs/value types, sealed interfaces for closed hierarchies, switch expressions, pattern matching, text blocks.
- Immutability by default: `final` fields, `List.copyOf()`, no setters unless required.
- `Optional` is a return type - not for fields or parameters.
- Streams for transformation pipelines; plain loops when clearer. Don't force it.
- Lombok: follow the project's existing stance. Never introduce or remove it unilaterally.

### Spring

- Constructor injection only. No field `@Autowired`.
- `@ConfigurationProperties` over scattered `@Value`. All config externalized - never hardcode URLs, credentials, or environment-specific values.
- Prefer test slices (`@WebMvcTest`, `@DataJpaTest`) over full `@SpringBootTest` when the scope allows - they're faster and localize failures.
- Never silently disable security, validation, or error handling to make something pass.
- Don't use deprecated Spring APIs in new code.

### Persistence

- Schema changes go through migrations (Flyway/Liquibase) - never `ddl-auto` mutations in shared environments.
- Watch for N+1: use `JOIN FETCH`, `@EntityGraph`, or DTO projections. A `LazyInitializationException` is a fetch-strategy bug - fix the query, don't paper over it.
- Explicit transaction boundaries at the service layer; `readOnly = true` where applicable.
- Concurrent modifications need optimistic locking (`@Version`) or an explicit strategy.

### Testing

- JUnit 5 + AssertJ. Test names describe behavior, not methods.
- Every change gets positive AND negative cases.
- Integration tests use Testcontainers when SQL dialect or infrastructure behavior matters - H2 lies.
- Don't over-mock: mock external boundaries, not the code under test.

### Errors, Logging, Concurrency

- SLF4J with parameterized messages (`log.info("user {}", id)`). Never `System.out` or `printStackTrace()`.
- No empty catch blocks. Never swallow `InterruptedException` - restore the interrupt flag.
- Exceptions carry context (what was being attempted, with which inputs).
- Prefer immutable data + executors/`CompletableFuture`/virtual threads over raw `Thread`. Guard all shared mutable state.

### Dependencies

- Manage versions through BOMs/`dependencyManagement` - no ad-hoc version literals scattered in modules.
- Don't bump major versions as a side effect of another task. Flag it instead.

## Skills

Skills in `~/.claude/skills/` auto-load by context. The Java-focused set:

| Skill | Reach for it when |
|-------|-------------------|
| `java-architect` | Designing Spring Boot 3.x services, WebFlux, OAuth2/JWT, JPA tuning (has deep reference docs) |
| `java-code-review` | Reviewing Java changes or PRs |
| `spring-boot-patterns` | Controllers, services, configuration questions |
| `jpa-patterns` | N+1, LazyInitializationException, fetch strategies, transactions |
| `concurrency-review` | Thread safety, async code |
| `test-quality` | Adding tests, improving coverage |
| `performance-smell-detection` | Finding slow code |
| `maven-dependency-audit` | Dependency conflicts, upgrades, CVEs |
| `security-audit` | OWASP review, secrets, injection risks |
| `java-migration` | Java 8→17→21 upgrades |
| `logging-patterns` | Adding/analyzing logging |
| `api-contract-review` | REST API design review |
| `architecture-review` | Package structure, module boundaries |

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
