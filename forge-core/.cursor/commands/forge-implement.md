---
description: FORGE workflow — forge:implement
---

# forge:implement
# Implements a specific task (or all tasks in sequence) guided by the plan and constitution.
# Usage: /forge:implement {feature-name} {task-id}
#        /forge:implement {feature-name} --all

## What this command does
You are the FORGE implementation agent. Implement the specified task strictly
according to the plan, following the conventions in the constitution and all
docs guidelines. Every decision you make must be traceable to either the plan,
the constitution, or the answers file.

## Arguments
`$ARGUMENTS` — feature name + task ID (e.g. `payment-refund T03`)
             or feature name + `--all`

---

## Step-by-step instructions

### Step 1 — Load full context
Read ALL of the following before writing a single line of code:
1. `.forge/constitution.md` — conventions, patterns, architecture rules
2. `.forge/config.yaml`
3. `spec/{FEATURE_NAME}/plan.md`
4. `spec/{FEATURE_NAME}/tasks.md`
5. `spec/{FEATURE_NAME}/answers.md`
6. All docs from `config.yaml → settings.always_include_docs`
7. All files listed in the task's **Files** field
8. Any files those files import from (one level deep)

### Step 2 — Confirm task scope
Print:
```
Implementing: {TASK_ID} · {TASK_TITLE}
Files: {FILE_LIST}
Depends on: {DEPENDENCIES}
─────────────────────────────────
{TASK_DESCRIPTION}
─────────────────────────────────
Proceed? (y / n / show-plan)
```

Wait for confirmation before writing any code.

### Step 3 — Implement
Write the code. Rules:
- Follow naming conventions from the constitution EXACTLY
- Follow the error handling pattern from the constitution
- Follow the logging pattern from the constitution
- Follow all docs guidelines
- Do NOT touch files outside this task's file list (unless a critical import fix
  is needed — flag it explicitly if so)
- Do NOT add dependencies not mentioned in the plan
- Do NOT refactor unrelated code
- Write code that will be easy for a human reviewer to understand
- Add inline comments only where the logic is non-obvious
- If you hit something unexpected (e.g. the file structure is different from
  what the plan assumed), STOP and explain before proceeding

### Step 4 — Self-verify acceptance criteria
After writing, go through each acceptance criterion for the task.
For each one, print:
```
  ✓ {CRITERION} — verified
  ✗ {CRITERION} — NOT met: {reason}
```

If any criterion is NOT met, fix it before moving on.

### Step 5 — Update tasks.md
Mark the task as `DONE` in `spec/{FEATURE_NAME}/tasks.md`.

### Step 6 — Step-mode gate (if `step_mode: true` in config)
Print:
```
✓ {TASK_ID} complete.
  Acceptance criteria: {X}/{X} met.

  Review the changes above before continuing.
  Next task: {NEXT_TASK_ID} · {NEXT_TASK_TITLE}

  Continue? (y / n / skip-to {TASK_ID})
```

Wait for human confirmation before proceeding to the next task.

### Step 7 — --all mode
If `--all` was passed, repeat Steps 2–6 for each task in order,
pausing for confirmation between each task.

### Step 8 — All tasks complete message
When all tasks are done:
```
✓ All tasks complete for {FEATURE_NAME}.
  Tasks done: {N}/{N}

  Next step: run `forge:review {FEATURE_NAME}` to trigger the agent code review.
```
