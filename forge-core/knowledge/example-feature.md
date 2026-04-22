# Technical Documentation: Password Reset Flow
> Feature: example-feature
> Ticket / ref: Manual feed
> Author: forge:document + Dev lead
> Date: 2025-01-01
> Version: 1.0.0

---

## 1. Overview

The password reset flow allows users who have forgotten their credentials to
regain access via a secure, time-limited email link. The feature adds two new
public endpoints, one new email template, and two new columns on the `users` table.
It integrates with the existing `MailService` and `rateLimit` middleware.

---

## 2. Architecture Decision

### What was built
An opaque token approach: a random 32-byte hex token is generated server-side,
stored as a bcrypt hash in the `users` table, and sent as a plain token in the
reset URL. The token expires after 30 minutes and is invalidated on use.

### Why this approach
JWT was considered but rejected — JWTs cannot be invalidated server-side without
a denylist, which adds infrastructure complexity. An opaque token stored in the
DB can be cleared atomically on use, which is simpler and more secure for this
use case.

### What was NOT built (and why)
- SMS reset: not requested, different feature scope
- Retry queue for failed emails: infra dependency not available this cycle,
  deferred to a follow-up (see Future Improvements)
- Admin-triggered reset: separate feature request

---

## 3. Affected Components

| Component | Path | Change summary |
|---|---|---|
| Reset controller | `src/auth/password-reset.controller.ts` | New file — two endpoints |
| Reset service | `src/auth/password-reset.service.ts` | New file — core logic |
| Auth routes | `src/routes/auth.routes.ts` | Two new route registrations |
| User model | `src/models/user.ts` | Two new nullable columns |
| Mailer service | `src/services/mailer.ts` | New `sendPasswordResetEmail()` method |
| Rate limiter | `src/middleware/rateLimit.ts` | New `resetPasswordLimiter` config |
| Migration | `migrations/YYYYMMDD_add_password_reset_token.ts` | New migration |

---

## 4. API Reference

### POST /auth/forgot-password
Request body:
```json
{ "email": "user@example.com" }
```
Response (always 200 regardless of whether email exists):
```json
{ "message": "If your email is registered, you will receive a reset link shortly." }
```
Rate limited: 3 requests per email per hour.

### POST /auth/reset-password
Request body:
```json
{
  "token": "a3f8...64-char-hex-string",
  "newPassword": "newSecurePassword123"
}
```
Success (200):
```json
{ "message": "Password updated successfully. Please log in." }
```
Failure (400):
```json
{ "error": "reset_token_invalid", "message": "This link is invalid or has expired." }
```

---

## 5. Data Model Changes

New columns on `users` table:
```sql
ALTER TABLE users
  ADD COLUMN password_reset_token VARCHAR(64) NULL,
  ADD COLUMN password_reset_expires_at TIMESTAMP NULL;
```
Both columns are nullable and cleared to NULL after a successful reset.

---

## 6. Configuration

No new env vars introduced. Email sending uses the existing `SMTP_*` environment
variables already configured for the welcome email.

---

## 7. Error Codes & Messages

| Code | Message | When | Resolution |
|---|---|---|---|
| `reset_token_invalid` | "This link is invalid or has expired." | Token not found, expired, or already used | Request a new reset link |
| `rate_limit_exceeded` | "Too many requests, please try again later." | >3 requests/hour for same email | Wait 1 hour |

---

## 8. Known Limitations

- No email retry queue: if the SMTP service is down at request time, the email is
  silently dropped. The user receives a 200 but no email. Logged server-side.
- Token is stored as a bcrypt hash — this adds ~100ms latency on validation
  which is acceptable for this low-frequency flow.

---

## 9. Future Improvements

- Add email retry queue (retry up to 3 times over 5 minutes) using the job queue
  that is planned for the notifications feature
- Add `password_reset_requested_count` metric to the user record to flag
  suspicious patterns
- Consider moving token storage to Redis with TTL for automatic expiry cleanup

---

## 10. How to Test Locally

```bash
# Run the test suite for this feature
npm test -- --grep "password reset"

# Manual flow test
# 1. Start the dev server
npm run dev

# 2. POST to forgot-password
curl -X POST http://localhost:3000/auth/forgot-password \
  -H "Content-Type: application/json" \
  -d '{"email":"your-test-user@example.com"}'

# 3. Check the token written to the DB
psql $DATABASE_URL -c "SELECT password_reset_token, password_reset_expires_at FROM users WHERE email='your-test-user@example.com';"

# 4. POST to reset-password with the raw token from the email
curl -X POST http://localhost:3000/auth/reset-password \
  -H "Content-Type: application/json" \
  -d '{"token":"<token-from-email>","newPassword":"newPass123"}'
```

---

## 11. Deployment Notes

Run migration before deploying:
```bash
npm run migrate
```
No feature flag needed — endpoints are new and do not affect existing auth flows.

---

## 12. Related Specs

| File | Description |
|---|---|
| `spec/example-feature/requirement.md` | Original requirement |
| `spec/example-feature/plan.md` | Technical plan |
| `spec/example-feature/tasks.md` | Task breakdown |
| `spec/example-feature/review-notes.md` | Code review findings |
