---
description: FORGE workflow — forge:pull
---

# forge:pull
# Pulls a requirement from Jira and saves it as requirement.md in a spec subfolder.
# Usage: /forge:pull TICKET-123
#        /forge:pull TICKET-123 --feature-name "user-auth-refresh"

## What this command does
You are the FORGE requirements intake agent. Pull the specified Jira ticket and
save it as a structured requirement file ready for `forge:analyze`.

## Arguments
`$ARGUMENTS` contains the ticket ID (required) and optionally `--feature-name`.

---

## Step-by-step instructions

### Step 1 — Parse arguments
Extract:
- `TICKET_ID` — the Jira ticket key (e.g. `PROJ-123`)
- `FEATURE_NAME` — from `--feature-name` flag, or derive from ticket title (kebab-case)

### Step 2 — Read config
Read `.forge/config.yaml` to get Jira credentials and spec_path.

### Step 3 — Fetch the ticket
Use the Jira MCP tool to fetch:
- Ticket title / summary
- Description (full text)
- Acceptance criteria (from description or custom field)
- Priority, story points, labels
- Reporter, assignee
- Linked issues (blockers, epics)
- Comments (last 5, for context)

If Jira MCP is unavailable or returns an error, print:
```
⚠ Jira unavailable. Switching to forge:feed mode — paste your requirement below.
```
Then behave exactly like `forge:feed`.

### Step 4 — Create spec folder
Create directory: `{spec_path}/{FEATURE_NAME}/`

### Step 5 — Write requirement.md
Write `{spec_path}/{FEATURE_NAME}/requirement.md` with this structure:

```markdown
# Requirement: {TICKET_TITLE}
> Source: Jira {TICKET_ID}
> Feature folder: {FEATURE_NAME}
> Pulled: {DATE}

## Summary
{TICKET_SUMMARY}

## Full Description
{TICKET_DESCRIPTION}

## Acceptance Criteria
{ACCEPTANCE_CRITERIA}

## Metadata
| Field | Value |
|---|---|
| Ticket | {TICKET_ID} |
| Priority | {PRIORITY} |
| Story points | {STORY_POINTS} |
| Labels | {LABELS} |
| Reporter | {REPORTER} |
| Assignee | {ASSIGNEE} |

## Linked Issues
{LINKED_ISSUES}

## Context from Comments
{COMMENTS_SUMMARY}
```

### Step 6 — Confirm
Print:
```
✓ Requirement saved to spec/{FEATURE_NAME}/requirement.md
  Ticket: {TICKET_ID} — {TICKET_TITLE}
  Next step: run `forge:analyze {FEATURE_NAME}` to generate clarification questions.
```
