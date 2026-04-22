# Architecture Decisions
> Pre-existing guideline — read by all FORGE stages.
> Add new decisions here as they are made. Never delete old entries.

---

## ADR-001 · Module structure

**Decision:** All business logic lives in `src/{domain}/` folders.
Each domain folder contains: `{domain}.controller.ts`, `{domain}.service.ts`,
`{domain}.repository.ts` (if DB access needed), and `{domain}.types.ts`.

**Rationale:** Keeps related code together. Makes it easy to find all code
related to a feature. Avoids a flat `services/` folder that grows unmanageable.

**Consequences:** New features must follow this structure. Cross-domain imports
must go through public interfaces, not reach into another domain's internals.

---

## ADR-002 · Database access

**Decision:** All DB access goes through repository classes. No raw queries
in service or controller files.

**Rationale:** Testability — repositories can be mocked in service tests.
Centralises query logic.

**Consequences:** Every new DB-touching feature needs a repository file.
Repositories are the only layer allowed to import from the ORM.

---

## ADR-003 · API response shape

**Decision:** All API responses follow this envelope:
```json
// Success
{ "data": { ... }, "meta": { ... } }

// Error
{ "error": "error_code", "message": "Human readable", "details": [...] }
```

**Rationale:** Consistent shape makes client-side handling predictable.

**Consequences:** All controllers must use the response helpers in
`src/lib/response.ts` — never return raw objects.

---

## ADR-004 · Authentication

**Decision:** Session auth uses JWT (access token 15min, refresh token 7 days).
Short-lived one-time tokens (password reset, email verification) use opaque
bcrypt-hashed tokens stored in the DB — NOT JWTs.

**Rationale:** Opaque tokens can be invalidated server-side. JWTs cannot without
a denylist. For single-use flows, the DB overhead is acceptable.

**Consequences:** Any new "one-time link" feature must use opaque tokens, not JWTs.
