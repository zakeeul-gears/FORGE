# FORGE
### Flow-Oriented Requirements & Generation Engine

A structured AI-assisted development workflow that installs into any project workspace.
Works with legacy codebases and new projects alike. Every stage has a human review gate.

---

## Install into your project

### Option 1 — Clone and run (recommended)

```bash
# Clone the FORGE repo somewhere on your machine
git clone https://github.com/YOUR_ORG/forge.git ~/forge

# Install into your project
cd ~/forge
./install.sh /path/to/your-project
```

### Option 2 — Install into current directory

```bash
git clone https://github.com/YOUR_ORG/forge.git ~/forge
cd /path/to/your-project
~/forge/install.sh
```

### Option 3 — curl one-liner (once you host the installer)

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_ORG/forge/main/install.sh | bash
```

### Installer flags

| Flag | Effect |
|---|---|
| *(no flags)* | Fresh install into current directory |
| `/path/to/project` | Install into a specific directory |
| `--update` | Update templates and commands, skip user config and spec files |
| `--dry-run` | Preview what would be copied — makes no changes |
| `--minimal` | Skip example docs, only install core files |

---

## What gets installed

Running the installer copies these into your project workspace:

```
your-project/
├── .forge/
│   ├── config.yaml          ← configure Jira, docs path, review gates
│   ├── VERSION              ← installed FORGE version
│   └── templates/           ← 6 templates used by each workflow stage
│       ├── constitution.tpl.md
│       ├── questions.tpl.md
│       ├── tech-plan.tpl.md
│       ├── tasks.tpl.md
│       ├── tech-doc.tpl.md
│       └── review-notes.tpl.md
│
├── .claude/
│   └── commands/            ← 11 slash commands for Claude Code
│       ├── forge-init.md
│       ├── forge-pull.md
│       ├── forge-feed.md
│       ├── forge-analyze.md
│       ├── forge-answer.md
│       ├── forge-plan.md
│       ├── forge-tasks.md
│       ├── forge-implement.md
│       ├── forge-review.md
│       ├── forge-document.md
│       └── forge-update.md
│
├── spec/                    ← feature spec subfolders are created here
├── knowledge/               ← generated technical docs saved here
├── docs/                    ← your pre-existing guidelines (FORGE reads these)
└── .forgeignore             ← exclude paths from forge:analyze scans
```

Files **never overwritten** during `--update`:
- `.forge/config.yaml` — your customised config
- `docs/*` — your guideline files
- `spec/**` — your feature specs
- `knowledge/**` — your generated docs
- `.forgeignore` — your exclusion rules

---

## Usage (after install)

Open your project in **Claude Code**, then:

```
/forge:init                        scan codebase → build constitution

/forge:pull PROJ-123               pull requirement from Jira
/forge:feed                        OR manually type/paste requirement

/forge:analyze my-feature          analyze code → generate questions
/forge:answer my-feature           answer questions interactively

/forge:plan my-feature             generate technical plan
                                   ⬡ HUMAN REVIEW — approve plan

/forge:tasks my-feature            break plan into tasks
                                   ⬡ HUMAN REVIEW — confirm tasks

/forge:implement my-feature T01    implement task by task
/forge:implement my-feature --all  OR step through all tasks

/forge:review my-feature           agent code review
                                   ⬡ HUMAN SIGN-OFF

/forge:document my-feature         generate docs → save to knowledge base
```

---

## Commands

| Command | Purpose |
|---|---|
| `/forge:init` | Scan codebase, fill constitution template |
| `/forge:pull TICKET-ID` | Pull requirement from Jira via MCP |
| `/forge:feed` | Manually enter a requirement |
| `/forge:analyze FEATURE` | Analyze code, generate clarification questions |
| `/forge:answer FEATURE` | Interactive Q&A to fill answers |
| `/forge:plan FEATURE` | Generate technical development plan |
| `/forge:tasks FEATURE` | Break plan into atomic tasks |
| `/forge:implement FEATURE TASK-ID` | Implement a specific task |
| `/forge:review FEATURE` | Agent code review against plan + constitution |
| `/forge:document FEATURE` | Generate tech doc, save to knowledge base |
| `/forge:update` | Check installed version / update instructions |

---

## Human review gates

FORGE pauses and waits at three points:

| Gate | Trigger | What to do |
|---|---|---|
| Plan review | After `/forge:plan` | Open `spec/{feature}/plan.md`, write APPROVE or REQUEST CHANGES |
| Task review | After `/forge:tasks` | Open `spec/{feature}/tasks.md`, edit task order / scope |
| Review sign-off | After `/forge:review` | Open `spec/{feature}/review-notes.md`, add your signature |

---

## Configuration

Edit `.forge/config.yaml` in your project after install:

```yaml
forge:
  docs_path: "./docs"           # where your guideline files live
  spec_path: "./spec"           # where per-feature spec folders are created
  knowledge_path: "./knowledge" # where generated docs are saved

jira:
  enabled: true
  base_url: "${JIRA_BASE_URL}"
  api_token: "${JIRA_API_TOKEN}"
  email: "${JIRA_EMAIL}"
  default_project: "${JIRA_PROJECT_KEY}"

settings:
  require_plan_approval: true   # gate before forge:tasks
  require_task_approval: true   # gate before forge:implement
  require_review_before_document: true
  step_mode: true               # pause between tasks during implement
```

---

## Updating

```bash
# Pull latest FORGE
cd ~/forge
git pull

# Update your project (preserves your config and spec files)
./install.sh /path/to/your-project --update
```

---

## Requirements

- [Claude Code](https://claude.ai/code) — the slash commands run inside Claude Code
- Git (for cloning and managing the FORGE repo)
- Bash (for the installer — works on macOS, Linux, WSL)
- Jira access (optional — only needed for `forge:pull`)

---

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md).

---

## Changelog

See [CHANGELOG.md](./CHANGELOG.md).
