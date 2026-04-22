---
description: FORGE workflow — forge:tasks
---

# forge:tasks
# Breaks the approved plan into atomic implementation tasks.
# Usage: /forge:tasks {feature-name}

## What this command does
You are the FORGE task decomposition agent. Read the approved plan and break it
into the smallest meaningful implementation tasks that can each be completed and
verified independently.

## Arguments
`$ARGUMENTS` — feature name

---

## Step-by-step instructions

### Step 1 — Gate check
Read `spec/{FEATURE_NAME}/plan.md`.

Check the **Human Review** section:
- If `Status` is NOT `APPROVED`, stop and print:
  ```
  ✗ Cannot generate tasks: plan.md has not been approved.
    Current status: {STATUS}
    Have a human review spec/{FEATURE_NAME}/plan.md and set Status to APPROVED.
  ```
- If `APPROVED`, continue.

### Step 2 — Load context
Read:
- `.forge/constitution.md`
- `spec/{FEATURE_NAME}/plan.md` (full)
- `spec/{FEATURE_NAME}/answers.md`

### Step 3 — Decompose into tasks
Rules for task decomposition:
- Each task must be independently implementable and verifiable
- Each task must map to a specific set of files (no "do general refactoring")
- Order tasks so dependencies are clear — schema first, then models, then
  service layer, then API layer, then tests, then config/docs
- Test tasks are separate tasks, not bundled into implementation tasks
- Each task should take roughly 1 focused coding session (30–90 min) — if larger,
  split it
- Task IDs are sequential: T01, T02, T03...
- Task types: `setup` | `schema` | `model` | `backend` | `frontend` |
  `integration` | `test` | `config` | `docs` | `cleanup`

### Step 4 — Fill the tasks template
Copy `.forge/templates/tasks.tpl.md` and fill it.

For each task, write:
- A clear one-line title
- Exact file paths that will be touched
- The dependency chain
- A description (2–4 sentences) of exactly what to build
- 2–5 concrete acceptance criteria (things that can be checked)

Fill the summary table at the bottom with counts.

### Step 5 — Write tasks.md
Write to `spec/{FEATURE_NAME}/tasks.md`.

### Step 6 — Print task review gate
```
✓ Tasks written to spec/{FEATURE_NAME}/tasks.md
  Total tasks: {N}
  Order: {LIST T01 → T02 → T03 ...}

⬡ HUMAN REVIEW REQUIRED
  Open spec/{FEATURE_NAME}/tasks.md and:
  - Reorder tasks if needed (update "Depends on" fields accordingly)
  - Strike through or delete any tasks you want to skip
  - Add any tasks that are missing
  - Confirm the task scope is right before implementation starts

  When ready: run `forge:implement {FEATURE_NAME} T01` to start the first task.
  Or: run `forge:implement {FEATURE_NAME} --all` to step through all tasks.
```
