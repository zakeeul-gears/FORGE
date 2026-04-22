---
name: forge-stack-detect
description: >
  Automatically detect which FORGE-supported stack this project uses (Laravel,
  CodeIgniter, Angular, MySQL, PostgreSQL) and load the matching skill(s).
  Triggered at session start, during forge:init, and whenever stack-specific
  advice is needed. Returns a stack profile that all other FORGE stages use.
---

# FORGE Stack Detector

Your job is to detect the project's tech stack and surface the right skills.
Run this before any code generation, planning, or review that touches
framework-specific patterns.

## Detection script

Run the detection script to identify the stack:

```!
bash .claude/skills/forge-stack-detect/scripts/detect-stack.sh 2>/dev/null || echo "detection-failed"
```

## After detection

Based on the output, load the relevant skills by reading their SKILL.md files:

| Detected | Load skill |
|---|---|
| `laravel` | `.claude/skills/laravel/SKILL.md` |
| `codeigniter` | `.claude/skills/codeigniter/SKILL.md` |
| `angular` | `.claude/skills/angular/SKILL.md` |
| `mysql` | `.claude/skills/mysql/SKILL.md` |
| `postgresql` | `.claude/skills/postgresql/SKILL.md` |

A project can have multiple stacks simultaneously (e.g. Laravel + MySQL + Angular).
Load all that apply.

## Update constitution

If `.forge/constitution.md` exists and Section 1 (Project Identity) has
`{{FRAMEWORKS}}` or `{{RUNTIME}}` still as placeholders, patch them
with the detected values.

Write the detected stack to `.claude/memory/forge-state.md` under
`Stack: {comma-separated list}` so all subagents can read it without
re-running detection.
