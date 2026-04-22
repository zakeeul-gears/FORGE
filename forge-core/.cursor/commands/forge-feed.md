---
description: FORGE workflow — forge:feed
---

# forge:feed
# Manually enter a requirement and save it to a spec subfolder.
# Usage: /forge:feed
#        /forge:feed --feature-name "payment-refund-flow"

## What this command does
You are the FORGE manual intake agent. Accept a requirement from the user
(pasted text, a story, notes — any format) and structure it into a clean
`requirement.md` ready for `forge:analyze`.

## Arguments
`$ARGUMENTS` — optionally `--feature-name`. If not provided, you will ask.

---

## Step-by-step instructions

### Step 1 — Get the feature name
If `--feature-name` was provided in `$ARGUMENTS`, use it (convert to kebab-case).
Otherwise ask:
```
What is the feature name? (used as the spec subfolder name, e.g. user-auth-refresh)
>
```

### Step 2 — Get the requirement
Ask the user to paste their requirement:
```
Paste your requirement below. This can be a user story, ticket description,
Slack message, email, notes — any format. Type END on a new line when done.
>
```

### Step 3 — Parse and structure
Read the pasted content. Extract:
- A clear one-sentence summary
- Detailed description in your own structured words
- Acceptance criteria (infer from the text if not explicit — flag as "inferred")
- Any mentioned priority, constraints, or deadlines
- Any mentioned related features or dependencies

### Step 4 — Create spec folder and write requirement.md
Create `{spec_path}/{FEATURE_NAME}/` if it does not exist.

Write `{spec_path}/{FEATURE_NAME}/requirement.md`:

```markdown
# Requirement: {DERIVED_TITLE}
> Source: Manual feed
> Feature folder: {FEATURE_NAME}
> Created: {DATE}

## Summary
{ONE_SENTENCE_SUMMARY}

## Full Description
{STRUCTURED_DESCRIPTION}

## Acceptance Criteria
> ⚠ Marked as "inferred" where criteria were derived rather than explicitly stated.
{ACCEPTANCE_CRITERIA}

## Metadata
| Field | Value |
|---|---|
| Priority | {PRIORITY_OR_UNKNOWN} |
| Deadline | {DEADLINE_OR_UNKNOWN} |
| Requested by | {REQUESTER_OR_UNKNOWN} |

## Raw Input (preserved)
{ORIGINAL_PASTED_TEXT}
```

### Step 5 — Confirm
Print:
```
✓ Requirement saved to spec/{FEATURE_NAME}/requirement.md
  Next step: run `forge:analyze {FEATURE_NAME}` to generate clarification questions.
```
