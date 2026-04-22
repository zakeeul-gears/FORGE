# Coding Standards
> Pre-existing guideline — read by all FORGE stages.
> Update this file to reflect your team's actual standards.

## Naming Conventions

### Files
- Source files: `kebab-case.ts` (e.g. `password-reset.service.ts`)
- Test files: `kebab-case.test.ts` (co-located with source)
- Migration files: `YYYYMMDD_description.ts`

### Functions and methods
- `camelCase` for all functions and methods
- Async functions must be named with a verb: `getUser`, `createToken`, `sendEmail`
- Boolean returning functions must start with `is`, `has`, or `can`: `isExpired()`, `hasPermission()`

### Classes
- `PascalCase` for all classes
- Services: `{Domain}Service` (e.g. `PasswordResetService`)
- Controllers: `{Domain}Controller`
- Repositories: `{Domain}Repository`

### Constants
- `SCREAMING_SNAKE_CASE` for module-level constants
- `camelCase` for local constants inside functions

### Database
- Table names: `snake_case` plural (e.g. `users`, `audit_logs`)
- Column names: `snake_case`
- Foreign keys: `{table_singular}_id` (e.g. `user_id`)
- Boolean columns: `is_{name}` or `has_{name}`

---

## Error Handling

- All service methods must return typed results, not throw exceptions for business logic errors
- Use a `Result<T, E>` pattern or explicit `{ data, error }` return shape
- Only throw for truly unexpected/unrecoverable errors
- All thrown errors must be caught at the controller layer and mapped to HTTP responses
- Never expose internal error messages to API consumers — use error codes

---

## Logging

- Use the project logger (`import { logger } from '@/lib/logger'`)
- Log levels: `error` for failures, `warn` for degraded states, `info` for significant events, `debug` for development
- Always include structured context: `logger.info('reset_requested', { userId, ip })`
- Never log passwords, tokens, or PII

---

## Testing

- Minimum 80% coverage for new service files
- Test file must be co-located: `src/auth/password-reset.service.test.ts`
- Use descriptive test names: `it('returns 400 when token is expired')` not `it('works')`
- Mock external dependencies (mailer, DB) — do not hit real services in unit tests
- Integration tests go in `tests/integration/`

---

## Security

- All user input must be validated before use (use the project's Zod schemas)
- Parameterised queries only — no string concatenation in SQL
- Timing-safe comparison for all token/secret validation (`crypto.timingSafeEqual`)
- Sensitive operations must be audit-logged
- Rate limiting required on all public unauthenticated endpoints
