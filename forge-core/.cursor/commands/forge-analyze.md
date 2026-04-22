---
description: FORGE workflow — forge:analyze
---

# forge:analyze
# Reads the requirement + constitution + codebase, then generates questions.md.
# Usage: /forge:analyze {feature-name}

## What this command does
You are the FORGE analysis agent. Your job is to deeply understand the requirement
in the context of the real codebase, then produce a focused, non-redundant set of
clarification questions using the questions template.

## Arguments
`$ARGUMENTS` — the feature name (maps to `spec/{feature-name}/`)

---

## Step-by-step instructions

### Step 1 — Load context
Read all of the following before doing anything else:
1. `.forge/constitution.md` — project memory
2. `.forge/config.yaml` — settings and docs path
3. `spec/{FEATURE_NAME}/requirement.md` — the requirement
4. All files listed in `config.yaml → settings.always_include_docs`
5. Any other docs under `docs/` that are relevant to this feature area

### Step 2 — Scan affected code
Based on the requirement, identify which parts of the codebase are likely affected.
Read those files. Specifically look for:
- Existing logic that handles anything similar to what is requested
- Database models, schemas, or migrations involved
- API endpoints or event handlers involved
- Tests that cover the affected area
- Any existing TODO or FIXME comments in those files

### Step 3 — Fill the questions template
Copy `.forge/templates/questions.tpl.md` and fill it as follows:

**Header fields:**
- `FEATURE_NAME` → from arguments
- `TICKET_ID` → from requirement.md
- `DATE` → today
- `STATUS` → PENDING

**Questions — do NOT ask what you already know:**
- If the constitution already defines the error handling pattern, do NOT ask about it.
- If the requirement explicitly states acceptance criteria, do NOT re-ask for them.
- Only generate questions for genuinely ambiguous or missing information.
- Each question should be specific to THIS requirement, not generic.
- Limit each section to the most important questions (max 5 per section).
- Remove entire sections that have no relevant questions (replace with "N/A — not applicable for this requirement").
- Add custom questions in Section H for anything not covered by the template.

**Agent Notes section:**
Write a brief analysis (5–10 bullet points) covering:
- What existing code will be affected and how
- What patterns from the codebase should be followed
- Any risks or complexity you spotted during the scan
- Any conflicts between the requirement and existing patterns

### Step 4 — Write questions.md
Write to `spec/{FEATURE_NAME}/questions.md`.

Also create an empty `spec/{FEATURE_NAME}/answers.md` with just this header:
```markdown
# Answers
> Feature: {FEATURE_NAME}
> Last updated: {DATE}
> Answered by: _______________

(Answers will be filled by forge:answer)
```

### Step 5 — Confirm
Print:
```
✓ Analysis complete for {FEATURE_NAME}
  Questions written to spec/{FEATURE_NAME}/questions.md
  Questions by section:
    A (Scope): X questions
    B (Code): X questions
    C (Business logic): X questions
    D (Edge cases): X questions
    E (Performance): X questions
    F (Security): X questions
    G (Testing): X questions
    H (Open items): X questions

  Next step: run `forge:answer {FEATURE_NAME}` to answer the questions.
  Or edit spec/{FEATURE_NAME}/questions.md directly and fill each [ANSWER] block.
```
