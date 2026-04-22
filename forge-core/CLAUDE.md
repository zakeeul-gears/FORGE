# FORGE Project Rules
> This file is automatically loaded by Claude Code at session start.
> It is the entry point — not the full constitution.
> The full project memory lives in .forge/constitution.md.

---

## ⚡ First thing every session

Read `.forge/constitution.md` before doing anything else.
If it doesn't exist, tell the user to run `/forge-init`.

---

## What FORGE is

A structured AI development pipeline. Every feature moves through:
`Requirement → Analysis → Q&A → Plan → Tasks → Implementation → Review → Docs`

Human review gates live at: Plan approval, Task approval, Review sign-off.
**Never skip a gate.**

---

## Subagent routing

The FORGE pipeline uses specialist subagents. Route as follows:

| When running... | Delegate to... |
|---|---|
| `/forge-analyze` | `forge-analyst` subagent |
| `/forge-plan` | `forge-planner` subagent |
| `/forge-implement` | `forge-implementer` subagent (forked context) |
| `/forge-review` | `forge-reviewer` subagent |
| `/forge-document` | `forge-documenter` subagent |

The `forge-orchestrator` subagent coordinates the full pipeline automatically.

**The main session is the coordinator — it does not write code or do deep analysis.**
All heavy lifting is in subagents. They return summaries, not raw output.

---

## Domain parallel patterns

When a feature spans multiple independent domains, spawn parallel subagents:
- **Schema subagent**: schema + migration work
- **Backend subagent**: service + API layer
- **Test subagent**: test files for completed backend work

Only parallelize when tasks have no dependencies between them.

---

## Context discipline

- Keep the main context clean — delegate noisy work to subagents
- The implementer subagent runs in a **forked context** (all test runs, diffs, and iterations stay there)
- The analyst subagent reads all the files — it returns only a summary to main context
- Load only the spec files relevant to the current feature

---

## Code generation rules (always enforced)

1. Follow naming conventions from `.forge/constitution.md` Section 6 exactly
2. Use the error handling pattern from the constitution
3. Use the logging pattern from the constitution
4. Never touch files outside the current task's file list
5. Never add dependencies not in the current plan
6. Never refactor unrelated code
7. Always write or update tests alongside logic changes
8. Never hardcode secrets — use environment variables
9. Parameterised queries only — no string-concatenated SQL
10. Flag any conflict with these rules before proceeding

---

## Docs guidelines

All files under `docs/` (configured in `.forge/config.yaml`) are mandatory
reading before planning or writing any code. They take precedence over
general best practices.

---

## Spec folder structure

```
spec/{feature}/
├── requirement.md   ← original requirement (never edit)
├── questions.md     ← clarification questions
├── answers.md       ← your answers
├── plan.md          ← approved technical plan
├── tasks.md         ← task breakdown
├── review-notes.md  ← code review findings
└── tech-doc.md      ← generated documentation
```

---

## Hooks active in this project

| Hook | Trigger | What it does |
|---|---|---|
| `session-start.sh` | Session start | Checks constitution, shows in-progress state |
| `secret-scanner.sh` | Before Write/Edit | Blocks writes containing secrets/API keys |
| `sensitive-file-guard.sh` | Before Write/Edit/Bash | Blocks edits to .env, credentials, applied migrations |
| `audit-logger.sh` | After every tool | Logs all file changes and commands to `.claude/audit.log` |
| `forge-pipeline-next.sh` | After each subagent | Prints the next recommended pipeline step |

---

## Stack-specific skills (auto-loaded)

At session start and during `forge:init`, the `forge-stack-detect` skill runs
automatically to identify the project stack and load the matching skills.

| Detected stack | Skill loaded | What it provides |
|---|---|---|
| Laravel | `.claude/skills/laravel/` | Eloquent, services, FormRequests, Pest tests, API resources |
| CodeIgniter | `.claude/skills/codeigniter/` | CI3 + CI4 patterns, query builder, filters, validation |
| Angular | `.claude/skills/angular/` | Standalone components, signals, services, interceptors, testing |
| MySQL | `.claude/skills/mysql/` | Schema design, indexing, query patterns, migration rules |
| PostgreSQL | `.claude/skills/postgresql/` | JSONB, CTEs, partial indexes, window functions, full-text |

Skills use **progressive disclosure** — only the `SKILL.md` metadata loads initially (~100 tokens).
Full instructions and resource files load only when relevant to the current task.

All subagents (`forge-analyst`, `forge-planner`, `forge-implementer`, `forge-reviewer`) must:
1. Check `.claude/memory/forge-state.md` for the detected stack
2. Read the relevant skill's `SKILL.md` before generating any code
3. Load additional resource files (`resources/*.md`) only as needed

## Routing rules

```
## Subagent Routing
When forge:analyze is called → spawn forge-analyst in isolated context
When forge:plan is called → spawn forge-planner in isolated context  
When forge:implement is called → spawn forge-implementer in FORKED context
When forge:review is called → spawn forge-reviewer in isolated context
When forge:document is called → spawn forge-documenter in isolated context

## Parallel dispatch (safe to parallelize)
Schema tasks + Test scaffold tasks → parallel
Multiple independent backend tasks → parallel (max 3 concurrent)
Analysis + Docs guidelines loading → parallel

## Always sequential
Plan → Human gate → Tasks → Human gate → Implement → Review → Human gate → Document
```
