# Project Constitution
> Filled by `forge:init`. This is the persistent memory for all FORGE cycles.
> Do not edit manually unless doing a deliberate `forge:init --refresh`.
> Last updated: {{DATE}}

---

## 1. Project Identity

| Field | Value |
|---|---|
| Project name | {{PROJECT_NAME}} |
| Repository | {{REPO_URL}} |
| Primary language(s) | {{LANGUAGES}} |
| Framework(s) | {{FRAMEWORKS}} |
| Runtime / platform | {{RUNTIME}} |
| Package manager | {{PACKAGE_MANAGER}} |

---

## 2. Architecture Overview

### Style
> e.g. Monolith, Modular Monolith, Microservices, Serverless, MVC, Hexagonal, Event-Driven
{{ARCHITECTURE_STYLE}}

### High-Level Diagram (text)
> Describe the main layers / services in plain text. e.g. Client → API Gateway → Service Layer → DB
```
{{ARCHITECTURE_DIAGRAM}}
```

### Entry Points
| Name | Path | Purpose |
|---|---|---|
{{ENTRY_POINTS}}

---

## 3. Module Map

> List every major module / package / bounded context. One row per module.

| Module | Path | Responsibility | Key dependencies |
|---|---|---|---|
{{MODULE_MAP}}

---

## 4. Data Layer

| Store | Type | ORM / Driver | Notes |
|---|---|---|---|
{{DATA_STORES}}

### Schema location
{{SCHEMA_LOCATION}}

### Migration strategy
{{MIGRATION_STRATEGY}}

---

## 5. API Contracts

### Style
> REST / GraphQL / gRPC / tRPC / other
{{API_STYLE}}

### Base URLs
| Environment | URL |
|---|---|
{{API_BASE_URLS}}

### Auth mechanism
{{AUTH_MECHANISM}}

### Versioning strategy
{{API_VERSIONING}}

---

## 6. Coding Conventions

### Naming
- Files: {{FILE_NAMING}} (e.g. kebab-case, PascalCase)
- Functions: {{FUNCTION_NAMING}}
- Classes: {{CLASS_NAMING}}
- Constants: {{CONSTANT_NAMING}}
- Database columns: {{DB_NAMING}}

### Structure rules
{{STRUCTURE_RULES}}

### Comment / documentation style
{{COMMENT_STYLE}}

### Error handling pattern
{{ERROR_HANDLING_PATTERN}}

### Logging pattern
{{LOGGING_PATTERN}}

---

## 7. Testing Strategy

| Layer | Framework | Location | Coverage target |
|---|---|---|---|
{{TEST_LAYERS}}

### Test naming convention
{{TEST_NAMING}}

### Mocking approach
{{MOCKING_APPROACH}}

### How to run tests
```bash
{{TEST_RUN_COMMAND}}
```

---

## 8. Build & Deployment

### Local dev setup
```bash
{{LOCAL_DEV_COMMAND}}
```

### Build command
```bash
{{BUILD_COMMAND}}
```

### Environments
| Env | Branch | Deploy method | URL |
|---|---|---|---|
{{ENVIRONMENTS}}

### CI/CD platform
{{CICD_PLATFORM}}

### Feature flags / config system
{{FEATURE_FLAGS}}

---

## 9. Known Constraints & Legacy Debt

> List things the AI must be careful about — legacy patterns, deprecated modules,
> areas with no test coverage, performance-sensitive paths, known bugs to avoid disturbing.

{{KNOWN_CONSTRAINTS}}

---

## 10. Integration Points

| System | Type | Direction | Notes |
|---|---|---|---|
{{INTEGRATIONS}}

---

## 11. Security Notes

> Auth model, data classification, PII handling, rate limiting, anything the agent
> must consider before modifying security-adjacent code.

{{SECURITY_NOTES}}

---

## 12. Docs Guidelines Reference

> Paths to pre-existing guidelines under /docs that all FORGE stages must respect.

{{DOCS_GUIDELINES_PATHS}}

---

## 13. Glossary

> Project-specific terms, abbreviations, domain language.

| Term | Meaning |
|---|---|
{{GLOSSARY}}

---

## 14. Constitution Changelog

| Date | Changed by | Summary |
|---|---|---|
| {{DATE}} | forge:init | Initial generation |
