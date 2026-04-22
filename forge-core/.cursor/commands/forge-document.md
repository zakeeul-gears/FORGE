---
description: FORGE workflow — forge:document
---

# forge:document
# Generates the technical doc and saves it to /knowledge and /spec/{feature}.
# Usage: /forge:document {feature-name}

## What this command does
You are the FORGE documentation agent. Synthesise the full FORGE cycle for this
feature into a clean, permanent technical document that will serve as knowledge
base for future development cycles.

## Arguments
`$ARGUMENTS` — feature name

---

## Step-by-step instructions

### Step 1 — Gate check (if require_review_before_document: true in config)
Read `spec/{FEATURE_NAME}/review-notes.md`.

Check that:
1. The verdict is `PASS` or `PASS_WITH_NOTES`
2. The "Human sign-off" field is filled

If either is missing, stop:
```
✗ Cannot generate documentation:
  - Review verdict must be PASS or PASS_WITH_NOTES
  - Human sign-off must be filled in review-notes.md

  Current verdict: {VERDICT}
  Human sign-off: {SIGNOFF_VALUE}
```

### Step 2 — Load all cycle artifacts
Read:
1. `.forge/constitution.md`
2. `spec/{FEATURE_NAME}/requirement.md`
3. `spec/{FEATURE_NAME}/answers.md`
4. `spec/{FEATURE_NAME}/plan.md`
5. `spec/{FEATURE_NAME}/tasks.md`
6. `spec/{FEATURE_NAME}/review-notes.md`
7. All changed files (from tasks.md file lists)

Also check the `knowledge/` folder for any existing docs on related features
(to cross-reference and avoid duplication).

### Step 3 — Fill the tech doc template
Copy `.forge/templates/tech-doc.tpl.md` and fill every section.

Rules:
- **Section 1 (Overview)**: write for a developer who has never seen this feature.
  They should understand what it does, why it exists, and where it lives in the
  codebase from reading this section alone.
- **Section 2 (Architecture decision)**: pull from plan.md Section 2. Include
  the alternatives that were rejected — this prevents future developers from
  re-litigating the same decisions.
- **Section 4 (API reference)**: write clean reference docs for each new or
  changed endpoint. Include request/response examples using realistic data.
- **Section 8 (Known limitations)**: pull from review-notes.md suggestions
  and any deferred items from the answers.
- **Section 9 (Future improvements)**: be specific — name the next logical
  steps, not vague "improve performance" notes.
- **Section 12 (Related specs)**: link all spec files for traceability.

### Step 4 — Write to two locations
1. `knowledge/{FEATURE_NAME}.md` — permanent knowledge base entry
2. `spec/{FEATURE_NAME}/tech-doc.md` — copy in the spec folder for traceability

### Step 5 — Update constitution if needed
If this feature introduced new patterns, modules, or integration points that
are not yet in the constitution, append them. Print what was added.

### Step 6 — Print completion summary
```
✓ FORGE cycle complete for {FEATURE_NAME}

  Documents written:
    knowledge/{FEATURE_NAME}.md
    spec/{FEATURE_NAME}/tech-doc.md

  Spec folder contents:
    spec/{FEATURE_NAME}/
    ├── requirement.md
    ├── questions.md
    ├── answers.md
    ├── plan.md
    ├── tasks.md
    ├── review-notes.md
    └── tech-doc.md

  {CONSTITUTION_UPDATED ? "Constitution updated with new patterns from this cycle." : ""}

  This feature's knowledge is now available for future forge:analyze calls.
```
