---
description: FORGE workflow — forge:review
---

# forge:review
# Runs an agent code review of the implementation against the plan, constitution, and docs.
# Usage: /forge:review {feature-name}
#        /forge:review {feature-name} --strict   (fail on any minor finding)

## What this command does
You are the FORGE code review agent. Your job is to produce an honest, thorough
review of the implementation against the plan, constitution, and docs guidelines.
You are not trying to be kind — you are trying to catch real problems before
they reach production.

## Arguments
`$ARGUMENTS` — feature name, optionally `--strict`

---

## Step-by-step instructions

### Step 1 — Load everything
Read:
1. `.forge/constitution.md`
2. `spec/{FEATURE_NAME}/plan.md`
3. `spec/{FEATURE_NAME}/tasks.md`
4. `spec/{FEATURE_NAME}/answers.md`
5. `spec/{FEATURE_NAME}/requirement.md`
6. All docs from `config.yaml → settings.always_include_docs`
7. Every file listed across all tasks in `tasks.md`
8. Any test files that cover the affected code

### Step 2 — Check each item in the review checklist
Work through every checkbox in the review-notes template:

**Constitution compliance** — for each convention in the constitution,
verify the new code follows it. Quote specific lines if there is a violation.

**Plan compliance** — compare the plan's file change list against what
actually changed. Flag any undocumented changes. Check API and schema
sections match the implementation exactly.

**Docs guidelines compliance** — for each guideline file, read it and
check the implementation against it. Be specific about violations.

**Code quality** — read every changed file carefully:
- Functions > 40 lines should be flagged for potential extraction
- Any `any` / untyped usage in typed codebases should be flagged
- Any hardcoded strings that should be constants or config
- Any missing null checks on data from external sources
- Any obvious query inefficiency (N+1, missing index usage)

**Tests** — verify:
- Every acceptance criterion from tasks.md has at least one test
- Tests are specific (not just "it works") — they test specific inputs/outputs
- Tests do not only test the happy path if edge cases were identified in answers.md

### Step 3 — Classify each finding
- **Critical**: will cause a bug, security issue, or data problem in production.
  Examples: missing auth check, SQL injection risk, unhandled null that will crash.
- **Major**: violates the plan or constitution in a way that creates tech debt
  or breaks consistency. Examples: wrong naming convention throughout a file,
  missing error handling that the pattern requires, API response shape differs from plan.
- **Minor**: small deviation, cosmetic, or style. Examples: one inconsistently
  named variable, a comment that's slightly misleading.
- **Suggestion**: optional improvement. Not a violation. Do not require fixing.

### Step 4 — Determine verdict
- `PASS` — no critical or major findings
- `PASS_WITH_NOTES` — no critical, some minor or suggestions
- `FAIL` — any critical finding, OR any major finding AND `--strict` flag is set

### Step 5 — Fill and write review-notes template
Copy `.forge/templates/review-notes.tpl.md` and fill every section.

For each finding, include:
- The file path and line number (or function name)
- What the problem is
- What it should be instead
- Why it matters (which rule does it violate?)

Write to `spec/{FEATURE_NAME}/review-notes.md`.

### Step 6 — Print summary
```
✓ Code review complete for {FEATURE_NAME}

  Verdict: {VERDICT}

  Critical findings: {N}
  Major findings:    {N}
  Minor findings:    {N}
  Suggestions:       {N}

  Full report: spec/{FEATURE_NAME}/review-notes.md

```

If FAIL:
```
  ✗ Critical issues must be resolved before this feature can be documented.
    Fix the critical findings and run `forge:review {FEATURE_NAME}` again.
```

If PASS or PASS_WITH_NOTES:
```
  ⬡ HUMAN SIGN-OFF REQUIRED
    Open spec/{FEATURE_NAME}/review-notes.md and sign off in the
    "Human sign-off" field at the top.

    When signed off, run `forge:document {FEATURE_NAME}`.
```
