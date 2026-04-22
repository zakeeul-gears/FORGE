# Security Guidelines
> Pre-existing guideline — read by all FORGE stages, especially forge:plan and forge:review.

---

## Input Validation

- ALL user-supplied input must be validated with Zod before use
- Validation schemas live in `src/{domain}/{domain}.schemas.ts`
- Reject unexpected fields (use `.strict()` in Zod)
- Validate at the controller layer — services receive already-validated data

---

## Authentication & Authorisation

- Every non-public endpoint must use the `authenticate` middleware
- Ownership checks: always verify `resource.userId === req.user.id` before
  returning or modifying user-specific data
- Admin-only routes must use both `authenticate` and `requireRole('admin')`
- Never derive permissions from client-sent data — derive from the session

---

## Secrets & Config

- Never hardcode secrets, API keys, or credentials
- All secrets via environment variables only
- Use `config/env.ts` to load and validate env vars at startup
- Never log secrets or tokens — even in debug mode

---

## Tokens & Cryptography

- Use `crypto.randomBytes(32)` for generating secure random tokens
- Use `crypto.timingSafeEqual()` for comparing tokens — never `===`
- Hash sensitive tokens before DB storage (`bcrypt`, cost factor 12)
- Token expiry must be enforced server-side — do not trust client-supplied expiry

---

## SQL & Queries

- Parameterised queries only — never string concatenation or template literals in SQL
- The ORM's query builder counts as parameterised
- Raw SQL is allowed only in migrations — never in application code

---

## Rate Limiting

- All public unauthenticated endpoints must have rate limiting
- Use the project rate limiter at `src/middleware/rateLimit.ts`
- Limits are configured per-route — check existing limits before setting new ones
- Return `429` with `Retry-After` header

---

## Audit Logging

- The following actions must be audit-logged to `audit_log`:
  - Any authentication event (login, logout, failure)
  - Any credential change (password, email)
  - Any admin action
  - Any data export or bulk read
- Audit log entries must include: `action`, `actor_id` (or null for anon), `ip`, `timestamp`
- Audit logs are append-only — never update or delete entries

---

## PII Handling

- PII fields in DB: `email`, `name`, `phone`, `address` — treat as sensitive
- Do not include PII in error messages returned to clients
- Do not log PII — use user ID in logs instead
- If a feature exports or displays PII, flag it in the plan's security section
