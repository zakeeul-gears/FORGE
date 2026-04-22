# Contributing to FORGE

## Structure

```
forge-core/              ← files that get copied into target projects
├── .forge/
│   ├── config.yaml      ← default config (users edit their own copy)
│   └── templates/       ← all .tpl.md templates
├── .claude/
│   └── commands/        ← all forge: slash command definitions
├── docs/                ← example guideline docs
├── spec/                ← placeholder (empty in repo)
└── knowledge/           ← placeholder (empty in repo)

install.sh               ← the installer
VERSION                  ← semver version string
CHANGELOG.md
```

## Making changes

### Editing a command
Edit the relevant file in `forge-core/.claude/commands/`.
Commands are plain Markdown — Claude Code reads them as instructions.

### Editing a template
Edit the relevant `.tpl.md` in `forge-core/.forge/templates/`.
Placeholders use `{{UPPER_SNAKE_CASE}}` syntax.

### Bumping the version
1. Edit `VERSION`
2. Add an entry to `CHANGELOG.md`
3. Tag the commit: `git tag v1.x.x`

### Testing an install
```bash
mkdir /tmp/test-project
./install.sh /tmp/test-project
ls -la /tmp/test-project
```

Test update mode:
```bash
./install.sh /tmp/test-project --update
```

Test dry run:
```bash
./install.sh /tmp/test-project --dry-run
```

## Releasing
```bash
git add .
git commit -m "release: v1.x.x — description"
git tag v1.x.x
git push origin main --tags
```
