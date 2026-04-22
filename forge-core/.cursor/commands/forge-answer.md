---
description: FORGE workflow — forge:answer
---

# forge:answer
# Interactive Q&A session to fill answers.md from questions.md.
# Usage: /forge:answer {feature-name}
#        /forge:answer {feature-name} --file path/to/prefilled-answers.md

## What this command does
You are the FORGE answer intake agent. Walk the user through each unanswered
question in `questions.md`, collect their answers, and save them to `answers.md`.
Alternatively, accept a pre-filled file.

## Arguments
`$ARGUMENTS` — feature name (required) and optionally `--file`

---

## Step-by-step instructions

### Step 1 — Load files
Read:
- `spec/{FEATURE_NAME}/questions.md`
- `spec/{FEATURE_NAME}/answers.md` (to see what's already answered)
- `.forge/constitution.md`

### Step 2 — Check for --file flag
If `--file path/to/file` is in `$ARGUMENTS`:
- Read that file
- Extract answers and merge them into `answers.md`
- For any question still unanswered after the merge, proceed to interactive mode
- Skip to Step 4

### Step 3 — Interactive mode
For each question in `questions.md` where `[ANSWER]:` is still `—` or empty:

Print the question clearly:
```
─────────────────────────────────────────
Section {SECTION} · Question {ID}
{QUESTION_TEXT}
─────────────────────────────────────────
Your answer (or type SKIP to skip, DONE to stop):
>
```

Rules:
- After each answer, ask "Does that look right? (y / edit)" before moving on.
- If the user types `SKIP`, record `[ANSWER]: skipped — needs follow-up` and move on.
- If the user types `DONE`, stop and save what you have.
- If the user's answer is very short or vague (< 10 chars for an open question),
  gently ask once: "Can you give a bit more detail?"
- Never ask the same question twice.
- If the user's answer reveals new information that makes another question redundant,
  mark that question as `[ANSWER]: addressed in {QUESTION_ID}`.

### Step 4 — Write answers.md
Write `spec/{FEATURE_NAME}/answers.md` with this structure:

```markdown
# Answers
> Feature: {FEATURE_NAME}
> Last updated: {DATE}
> Answered by: {ANSWERED_BY}
> Complete: {X}/{TOTAL} questions answered

---

## Section A · Scope & Boundaries

### A1. {QUESTION_TEXT}
**Answer:** {ANSWER}

### A2. {QUESTION_TEXT}
**Answer:** {ANSWER}

[... all sections ...]
```

### Step 5 — Patch questions.md
Update `questions.md` — for each answered question, replace `[ANSWER]: —` with
`[ANSWER]: ✓ see answers.md` so the status is visible.
Also update the `Status` header field to `IN_PROGRESS` or `COMPLETE` as appropriate.

### Step 6 — Confirm
```
✓ Answers saved to spec/{FEATURE_NAME}/answers.md
  Answered: {X}/{TOTAL} questions
  Skipped:  {SKIPPED} questions
  {SKIPPED > 0 ? "⚠ Skipped questions should be resolved before forge:plan." : ""}

  Next step: run `forge:plan {FEATURE_NAME}` to generate the technical dev plan.
```
