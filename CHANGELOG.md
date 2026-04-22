# Changelog

All notable changes to FORGE are documented here.
Format: [version] — date — summary

---

## [1.2.0] — Stack Skills

### Added — Skills (`.claude/skills/`)

Six progressive-disclosure skills auto-loaded by stack detection.
Each skill loads only its `SKILL.md` metadata (~100 tokens) until activated,
then loads resource files only as needed.

- `forge-stack-detect` — runs `detect-stack.sh` at session start; identifies
  Laravel, CodeIgniter, Angular, MySQL, PostgreSQL from project files and writes
  the detected stack to `.claude/memory/forge-state.md`

- `laravel` — Eloquent patterns, service layer, FormRequests, API Resources,
  Pest/PHPUnit testing, job queuing, events, security checklist.
  Resources: `architecture.md`, `eloquent.md`, `api.md`

- `codeigniter` — covers both CI3 and CI4; version auto-detected.
  Controller/model/filter patterns, query builder, ResponseTrait, validation.
  Resources: `ci4-patterns.md`, `ci3-patterns.md`

- `angular` — standalone components (v14+), signals (v16+), services, HTTP
  interceptors, smart/dumb component split, RxJS discipline, testing.
  Resources: `components.md`, `services.md`

- `mysql` — table design, `utf8mb4` enforcement, correct data types (no FLOAT
  for money, no MySQL ENUM), indexing strategy, full-text search, transactions.
  Resources: `schema.md`

- `postgresql` — TIMESTAMPTZ, JSONB, partial indexes, CTEs, window functions,
  full-text with tsvector, keyset pagination, UPSERT, auto-updated_at trigger.
  Resources: `schema.md`

### Updated
- `CLAUDE.md` — stack skills routing table added; subagents instructed to check
  detected stack and load matching skill before any code generation
- `install.sh` — new `[3/7]` section copies all skills with correct permissions;
  `.forgeignore` updated with Laravel/Angular cache paths; VERSION bumped to 1.2.0

---

## [1.1.0] — Subagents + Hooks

### Added — Subagents (`.claude/agents/`)
- `forge-orchestrator` — pipeline coordinator (Opus); never writes code, only delegates
- `forge-analyst` — codebase scanner (Sonnet, isolated context); returns summary not raw files
- `forge-planner` — technical plan generator (Opus, isolated context); pre-flight answer check
- `forge-implementer` — code writer (Sonnet, **forked context**); all noise stays isolated
- `forge-reviewer` — code reviewer (Sonnet, isolated context); honest findings with classification
- `forge-documenter` — doc writer (Sonnet, isolated context); gate-checked, patches constitution

### Added — Hooks (`.claude/hooks/`)
- `secret-scanner.sh` — PreToolUse; blocks writes containing AWS keys, tokens, passwords, etc.
- `sensitive-file-guard.sh` — PreToolUse; blocks edits to .env, credentials, applied migrations, curl|bash
- `audit-logger.sh` — PostToolUse; full activity trail in `.claude/audit.log`
- `forge-pipeline-next.sh` — SubagentStop; prints next pipeline step after each subagent finishes
- `session-start.sh` — SessionStart; constitution check, in-progress state display

### Added
- `.claude/settings.json` — hook wiring, PreToolUse/PostToolUse/SubagentStop/SessionStart, permission allow/deny lists
- `.claude/memory/forge-state.md` — persistent pipeline state across sessions
- `CLAUDE.md` — always-loaded routing rules, subagent delegation table, parallel dispatch rules
- `forge-core/spec/` placeholder directory
- `forge-core/knowledge/` placeholder directory

### Updated
- `install.sh` — copies agents, hooks (chmod +x), memory, settings.json, CLAUDE.md
- `VERSION` — bumped to 1.1.0

---

## [1.0.0] — Initial release

### Added
- `forge:init` — codebase scanner and constitution builder
- `forge:pull` — Jira MCP requirement intake
- `forge:feed` — manual requirement intake
- `forge:analyze` — code analysis and clarification question generation
- `forge:answer` — interactive Q&A session
- `forge:plan` — technical development plan generator
- `forge:tasks` — atomic task decomposition
- `forge:implement` — guided implementation agent
- `forge:review` — agent code review with Critical/Major/Minor classification
- `forge:document` — technical doc generator with knowledge base save
- `forge:update` — version check and update helper
- 6 templates: constitution, questions, tech-plan, tasks, tech-doc, review-notes
- `install.sh` — one-command installer for any project workspace
- `--update`, `--dry-run`, `--minimal` installer flags
- `.forgeignore` support for excluding paths from analysis scans
- 3 example docs guidelines: coding-standards, architecture-decisions, security-guidelines
