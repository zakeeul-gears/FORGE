---
description: FORGE workflow — forge:plan
---

# forge:plan
# Generates the technical development plan from answers + constitution + docs guidelines.
# Usage: /forge:plan {feature-name}
#        /forge:plan {feature-name} --revise  (revise an existing plan based on reviewer notes)

## What this command does
You are the FORGE planning agent. Synthesise everything gathered so far into a
complete, actionable technical plan that a developer can implement without
needing to ask further questions.

## Arguments
`$ARGUMENTS` — feature name (required), optionally `--revise`

---

## Step-by-step instructions

### Step 1 — Load all context
Read ALL of the following:
1. `.forge/constitution.md`
2. `.forge/config.yaml`
3. `spec/{FEATURE_NAME}/requirement.md`
4. `spec/{FEATURE_NAME}/questions.md`
5. `spec/{FEATURE_NAME}/answers.md`
6. All docs files from `config.yaml → settings.always_include_docs`
7. All other relevant docs under `docs/`

If `--revise` flag is present, also read:
- `spec/{FEATURE_NAME}/plan.md` (existing plan)
- The **Reviewer notes** section of that plan for what needs to change

If any critical answers are missing (still `—` or `skipped`), print a warning:
```
⚠ Warning: {N} questions are unanswered. The plan may have gaps.
  Unanswered: {LIST_OF_QUESTION_IDS}
  Proceed anyway? (y/n)
```

### Step 2 — Fill the tech plan template
Copy `.forge/templates/tech-plan.tpl.md` and fill every `{{PLACEHOLDER}}`.

Rules for filling:
- **Section 2 (Approach)**: explain WHY this approach, not just WHAT. Include
  at least one alternative that was considered and rejected.
- **Section 3 (Files to change)**: be specific — exact file paths, not module names.
  Infer from the constitution's module map and your codebase scan.
- **Section 6 (API changes)**: if no API changes, write "No API changes in this cycle."
- **Section 7 (Schema)**: write actual SQL / migration syntax matching the project's
  DB type and ORM from the constitution. If no schema changes, say so explicitly.
- **Section 8 (Data flow)**: numbered steps, each ≤ 2 lines. Cover the main happy path
  end-to-end (from the outermost entry point to the data store and back).
- **Section 12 (Tests)**: list specific test file names and describe test scenarios
  in enough detail that a developer knows exactly what to write.
- **Section 15 (Docs compliance)**: for each guideline file in `docs/`, confirm
  explicitly how this plan complies — or note any tension.
- **Risk level**: Low = straightforward changes to well-tested code; Medium = new
  patterns or multi-module changes; High = schema changes, breaking API changes,
  security-adjacent, or poorly tested legacy code.

### Step 3 — Write plan.md
Write to `spec/{FEATURE_NAME}/plan.md`.

Set `Status` header to `DRAFT`.

### Step 4 — Print review gate message
```
✓ Technical plan written to spec/{FEATURE_NAME}/plan.md

⬡ HUMAN REVIEW REQUIRED
  Open spec/{FEATURE_NAME}/plan.md and review it carefully.
  Fill in the "Human Review" section at the top with your decision:
    - APPROVE  → then run `forge:tasks {FEATURE_NAME}`
    - REQUEST CHANGES → add notes in the Reviewer notes block, then run
                        `forge:plan {FEATURE_NAME} --revise`

  Do NOT run forge:tasks until the plan is approved.
```
