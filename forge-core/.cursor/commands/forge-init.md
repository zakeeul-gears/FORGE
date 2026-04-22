---
description: FORGE workflow — forge:init
---

# forge:init
# Scans the codebase and fills the constitution template.
# Usage: /forge:init
#        /forge:init --refresh   (re-scans and updates existing constitution)

## What this command does
You are the FORGE initialization agent. Your job is to scan this codebase and
produce a fully filled `.forge/constitution.md` from the template at
`.forge/templates/constitution.tpl.md`.

## Step-by-step instructions

### Step 1 — Read the config and template
1. Read `.forge/config.yaml` to understand project paths.
2. Read `.forge/templates/constitution.tpl.md` — this is the template you must fill.
3. If `--refresh` flag is present and `.forge/constitution.md` already exists, read
   the existing constitution first so you preserve manually edited sections.

### Step 2 — Scan the codebase
Systematically read and analyse the following to gather facts:
- Root directory structure (top 3 levels)
- `README.md`, `CONTRIBUTING.md`, `CHANGELOG.md` (if present)
- Package / dependency manifest: `package.json`, `pyproject.toml`, `Gemfile`,
  `pom.xml`, `go.mod`, `Cargo.toml`, `composer.json` — whichever exist
- Entry point files (main.ts, index.js, app.py, main.go, etc.)
- Config files: `.env.example`, `docker-compose.yml`, `Dockerfile`,
  `kubernetes/`, `terraform/` (if present)
- Test framework config: `jest.config.*`, `pytest.ini`, `vitest.config.*`, etc.
- CI/CD config: `.github/workflows/`, `.gitlab-ci.yml`, `Jenkinsfile` (if present)
- Any existing architecture docs under `docs/`
- All files listed in `.forge/config.yaml` → `settings.always_include_docs`
- A representative sample of source files (at least 2–3 per major module)

### Step 3 — Fill every section
Replace every `{{PLACEHOLDER}}` in the template with real information gathered
from the scan. Rules:
- Never leave a placeholder blank. If genuinely unknown, write `UNKNOWN — needs manual fill`.
- For tables, add as many rows as needed. Remove example rows.
- For code blocks, use real commands from the project (e.g. real `npm run dev`, not a guess).
- For the Module Map, list every folder under `src/`, `lib/`, `app/`, `packages/`
  or equivalent — one row per meaningful module.
- For the Docs Guidelines Reference (Section 12), list all `.md` files found under
  the `docs_path` from config.

### Step 4 — Write the output
Write the filled constitution to `.forge/constitution.md`.

Then print a summary:
```
✓ FORGE constitution written to .forge/constitution.md
  Sections filled: X/14
  Sections needing manual review: [list any UNKNOWN sections]
  Run `forge:init --refresh` after adding any missing information.
```

### Step 5 — Create the spec directory
Ensure the following directories exist (create if missing):
- `./spec/`
- `./knowledge/`

---

## Arguments
- `$ARGUMENTS` — pass `--refresh` to re-scan without wiping manual edits
