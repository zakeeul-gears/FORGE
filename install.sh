#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# FORGE installer v1.2.0
# Copies the FORGE workflow files into any project workspace.
# Supports Claude Code (.claude/) and Cursor (.cursor/).
#
# Usage:
#   ./install.sh                         # install into current directory
#   ./install.sh /path/to/your/project   # install into a specific path
#   ./install.sh --update                # update templates/skills, preserve user files
#   ./install.sh --dry-run               # preview without making changes
#   ./install.sh --minimal               # skip example docs
#   ./install.sh --editor cursor         # Cursor only
#   ./install.sh --editor claude         # Claude Code only
#   ./install.sh --editor both           # both (default)
# ─────────────────────────────────────────────────────────────────────────────

set -euo pipefail

# ── Colours ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Defaults ──────────────────────────────────────────────────────────────────
FORGE_REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORGE_CORE_DIR="$FORGE_REPO_DIR/forge-core"
TARGET_DIR="$(pwd)"
DRY_RUN=false
UPDATE_MODE=false
MINIMAL=false
EDITOR_TARGET="both"

# ── Argument parsing ──────────────────────────────────────────────────────────
args=("$@")
i=0
while [ $i -lt ${#args[@]} ]; do
  arg="${args[$i]}"
  case $arg in
    --dry-run)   DRY_RUN=true ;;
    --update)    UPDATE_MODE=true ;;
    --minimal)   MINIMAL=true ;;
    --editor)    i=$((i+1)); EDITOR_TARGET="${args[$i]}" ;;
    --editor=*)  EDITOR_TARGET="${arg#*=}" ;;
    --help|-h)
      echo "Usage: ./install.sh [target-dir] [options]"
      echo ""
      echo "  target-dir            Project workspace path (default: current directory)"
      echo "  --editor <target>     both | claude | cursor  (default: both)"
      echo "  --update              Update templates/skills/commands, preserve user files"
      echo "  --dry-run             Preview without making changes"
      echo "  --minimal             Skip example docs guidelines"
      echo "  --help                Show this help"
      exit 0
      ;;
    -*) echo -e "${RED}Unknown option: $arg${RESET}"; exit 1 ;;
    *)  TARGET_DIR="$arg" ;;
  esac
  i=$((i+1))
done

if [[ ! "$EDITOR_TARGET" =~ ^(both|claude|cursor)$ ]]; then
  echo -e "${RED}✗ Invalid --editor value: '$EDITOR_TARGET'  (use: both | claude | cursor)${RESET}"
  exit 1
fi

# ── Banner ────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${CYAN}  ███████╗ ██████╗ ██████╗  ██████╗ ███████╗${RESET}"
echo -e "${BOLD}${CYAN}  ██╔════╝██╔═══██╗██╔══██╗██╔════╝ ██╔════╝${RESET}"
echo -e "${BOLD}${CYAN}  █████╗  ██║   ██║██████╔╝██║  ███╗█████╗  ${RESET}"
echo -e "${BOLD}${CYAN}  ██╔══╝  ██║   ██║██╔══██╗██║   ██║██╔══╝  ${RESET}"
echo -e "${BOLD}${CYAN}  ██║     ╚██████╔╝██║  ██║╚██████╔╝███████╗${RESET}"
echo -e "${BOLD}${CYAN}  ╚═╝      ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚══════╝${RESET}"
echo ""
echo -e "${BOLD}  Flow-Oriented Requirements & Generation Engine${RESET}"
echo -e "  Installer v$(cat "$FORGE_REPO_DIR/VERSION" 2>/dev/null || echo '1.2.0')"
echo ""

# ── Validation ────────────────────────────────────────────────────────────────
if [ ! -d "$FORGE_CORE_DIR" ]; then
  echo -e "${RED}✗ Cannot find forge-core/ at: $FORGE_CORE_DIR${RESET}"
  echo "  Run install.sh from the FORGE repo root."
  exit 1
fi

if [ ! -d "$TARGET_DIR" ]; then
  echo -e "${RED}✗ Target directory does not exist: $TARGET_DIR${RESET}"
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
EDITOR_LABEL="Claude Code + Cursor"
[ "$EDITOR_TARGET" = "claude" ] && EDITOR_LABEL="Claude Code only"
[ "$EDITOR_TARGET" = "cursor" ] && EDITOR_LABEL="Cursor only"

echo -e "  ${BOLD}Target:${RESET}   $TARGET_DIR"
echo -e "  ${BOLD}Editors:${RESET}  $EDITOR_LABEL"
echo -e "  ${BOLD}Mode:${RESET}     $([ "$UPDATE_MODE" = true ] && echo 'Update (preserve user files)' || echo 'Fresh install')"
echo -e "  ${BOLD}Dry run:${RESET}  $DRY_RUN"
echo -e "  ${BOLD}Minimal:${RESET}  $MINIMAL"
echo ""

# ── Helpers ───────────────────────────────────────────────────────────────────
copy_file() {
  local src="$1" dest="$2" label="${3:-}" skip_if_exists="${4:-false}"
  if [ "$skip_if_exists" = true ] && [ -f "$dest" ]; then
    echo -e "  ${YELLOW}  ↷ skipped (exists)${RESET}  $label"
    return
  fi
  if [ "$DRY_RUN" = true ]; then
    echo -e "  ${CYAN}  [dry-run] would copy${RESET}  $label"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  echo -e "  ${GREEN}  ✓${RESET}  $label"
}

copy_dir_contents() {
  local src_dir="$1" dest_dir="$2" label_prefix="$3" skip_if_exists="${4:-false}"
  for f in "$src_dir"/*; do
    [ -f "$f" ] || continue
    local filename; filename="$(basename "$f")"
    copy_file "$f" "$dest_dir/$filename" "$label_prefix/$filename" "$skip_if_exists"
  done
}

copy_skill() {
  # Recursively copies a skill directory (SKILL.md + scripts/ + resources/)
  local skill_name="$1"
  local src="$FORGE_CORE_DIR/.claude/skills/$skill_name"
  local dest="$TARGET_DIR/.claude/skills/$skill_name"

  [ -d "$src" ] || return

  # SKILL.md — always update (skills are not user-edited)
  copy_file "$src/SKILL.md" "$dest/SKILL.md" ".claude/skills/$skill_name/SKILL.md"

  # scripts/ — copy all, make executable
  if [ -d "$src/scripts" ]; then
    for f in "$src/scripts"/*; do
      [ -f "$f" ] || continue
      local fname; fname="$(basename "$f")"
      copy_file "$f" "$dest/scripts/$fname" ".claude/skills/$skill_name/scripts/$fname"
      [ "$DRY_RUN" = false ] && chmod +x "$dest/scripts/$fname"
    done
  fi

  # resources/ — copy all
  if [ -d "$src/resources" ]; then
    for f in "$src/resources"/*; do
      [ -f "$f" ] || continue
      local fname; fname="$(basename "$f")"
      copy_file "$f" "$dest/resources/$fname" ".claude/skills/$skill_name/resources/$fname"
    done
  fi
}

# ── [1/7] FORGE core (.forge/) ───────────────────────────────────────────────
echo -e "${BOLD}  [1/7] FORGE core (.forge/)${RESET}"

copy_dir_contents \
  "$FORGE_CORE_DIR/.forge/templates" \
  "$TARGET_DIR/.forge/templates" \
  ".forge/templates"

copy_file \
  "$FORGE_CORE_DIR/.forge/config.yaml" \
  "$TARGET_DIR/.forge/config.yaml" \
  ".forge/config.yaml" \
  "$UPDATE_MODE"    # never overwrite on --update (user may have customised)

echo ""

# ── [2/7] Claude Code (.claude/) ────────────────────────────────────────────
echo -e "${BOLD}  [2/7] Claude Code (.claude/)${RESET}"

if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "claude" ]]; then

  copy_dir_contents \
    "$FORGE_CORE_DIR/.claude/commands" \
    "$TARGET_DIR/.claude/commands" \
    ".claude/commands"

  copy_dir_contents \
    "$FORGE_CORE_DIR/.claude/agents" \
    "$TARGET_DIR/.claude/agents" \
    ".claude/agents"

  for f in "$FORGE_CORE_DIR/.claude/hooks"/*.sh; do
    [ -f "$f" ] || continue
    filename="$(basename "$f")"
    copy_file "$f" "$TARGET_DIR/.claude/hooks/$filename" ".claude/hooks/$filename"
    [ "$DRY_RUN" = false ] && chmod +x "$TARGET_DIR/.claude/hooks/$filename"
  done

  copy_dir_contents \
    "$FORGE_CORE_DIR/.claude/memory" \
    "$TARGET_DIR/.claude/memory" \
    ".claude/memory"

  copy_file \
    "$FORGE_CORE_DIR/.claude/settings.json" \
    "$TARGET_DIR/.claude/settings.json" \
    ".claude/settings.json" \
    "$UPDATE_MODE"

  copy_file \
    "$FORGE_CORE_DIR/CLAUDE.md" \
    "$TARGET_DIR/CLAUDE.md" \
    "CLAUDE.md" \
    "$UPDATE_MODE"

else
  echo -e "  ${YELLOW}  ↷ skipped${RESET}  (--editor $EDITOR_TARGET)"
fi

echo ""

# ── [3/7] Skills (.claude/skills/) ───────────────────────────────────────────
echo -e "${BOLD}  [3/7] Stack skills (.claude/skills/)${RESET}"

if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "claude" ]]; then
  copy_skill "forge-stack-detect"
  copy_skill "laravel"
  copy_skill "codeigniter"
  copy_skill "angular"
  copy_skill "mysql"
  copy_skill "postgresql"
else
  echo -e "  ${YELLOW}  ↷ skipped${RESET}  (--editor $EDITOR_TARGET)"
fi

echo ""

# ── [4/7] Cursor (.cursor/) ──────────────────────────────────────────────────
echo -e "${BOLD}  [4/7] Cursor (.cursor/)${RESET}"

if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "cursor" ]]; then
  copy_dir_contents \
    "$FORGE_CORE_DIR/.cursor/commands" \
    "$TARGET_DIR/.cursor/commands" \
    ".cursor/commands"

  copy_dir_contents \
    "$FORGE_CORE_DIR/.cursor/rules" \
    "$TARGET_DIR/.cursor/rules" \
    ".cursor/rules"
else
  echo -e "  ${YELLOW}  ↷ skipped${RESET}  (--editor $EDITOR_TARGET)"
fi

echo ""

# ── [5/7] Workspace skeleton ──────────────────────────────────────────────────
echo -e "${BOLD}  [5/7] Workspace folders${RESET}"

if [ "$DRY_RUN" = false ]; then
  mkdir -p "$TARGET_DIR/spec"
  mkdir -p "$TARGET_DIR/knowledge"
fi

echo -e "  ${GREEN}  ✓${RESET}  spec/"
echo -e "  ${GREEN}  ✓${RESET}  knowledge/"
echo ""

# ── [6/7] Docs guidelines ────────────────────────────────────────────────────
echo -e "${BOLD}  [6/7] Docs guidelines (docs/)${RESET}"

if [ "$MINIMAL" = true ]; then
  echo -e "  ${YELLOW}  ↷ skipped (--minimal)${RESET}"
else
  copy_file "$FORGE_CORE_DIR/docs/coding-standards.md"       "$TARGET_DIR/docs/coding-standards.md"       "docs/coding-standards.md"       "true"
  copy_file "$FORGE_CORE_DIR/docs/architecture-decisions.md" "$TARGET_DIR/docs/architecture-decisions.md" "docs/architecture-decisions.md" "true"
  copy_file "$FORGE_CORE_DIR/docs/security-guidelines.md"    "$TARGET_DIR/docs/security-guidelines.md"    "docs/security-guidelines.md"    "true"
fi

echo ""

# ── [7/7] Git helpers ────────────────────────────────────────────────────────
echo -e "${BOLD}  [7/7] Git helpers${RESET}"

FORGEIGNORE_DEST="$TARGET_DIR/.forgeignore"
if [ ! -f "$FORGEIGNORE_DEST" ] || [ "$UPDATE_MODE" = false ]; then
  if [ "$DRY_RUN" = false ]; then
    cat > "$FORGEIGNORE_DEST" << 'EOF'
# .forgeignore — paths excluded from forge:analyze codebase scans
# Same syntax as .gitignore

node_modules/
vendor/
.git/
dist/
build/
*.lock
*.log
coverage/
.env
.env.*
__pycache__/
*.pyc
*.class
target/
bootstrap/cache/
storage/
public/storage/
.angular/cache/
EOF
  fi
  echo -e "  ${GREEN}  ✓${RESET}  .forgeignore"
else
  echo -e "  ${YELLOW}  ↷ skipped (exists)${RESET}  .forgeignore"
fi

GITIGNORE_PATH="$TARGET_DIR/.gitignore"
if [ -f "$GITIGNORE_PATH" ]; then
  if ! grep -q "# FORGE" "$GITIGNORE_PATH" 2>/dev/null; then
    if [ "$DRY_RUN" = false ]; then
      cat >> "$GITIGNORE_PATH" << 'EOF'

# FORGE — uncomment to keep generated artifacts out of git
# spec/
# knowledge/
# .forge/constitution.md
# .claude/audit.log
EOF
    fi
    echo -e "  ${GREEN}  ✓${RESET}  .gitignore — FORGE section added"
  else
    echo -e "  ${YELLOW}  ↷ skipped${RESET}  .gitignore already has FORGE section"
  fi
else
  echo -e "  ${YELLOW}  ℹ no .gitignore found${RESET} — skipping gitignore update"
fi

echo ""

# ── Version stamp ─────────────────────────────────────────────────────────────
FORGE_VERSION=$(cat "$FORGE_REPO_DIR/VERSION" 2>/dev/null || echo "1.2.0")
if [ "$DRY_RUN" = false ]; then
  mkdir -p "$TARGET_DIR/.forge"
  echo "$FORGE_VERSION" > "$TARGET_DIR/.forge/VERSION"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo -e "${BOLD}${GREEN}  ✓ FORGE v${FORGE_VERSION} installed!${RESET}"
echo ""
echo -e "  Installed to: ${BOLD}$TARGET_DIR${RESET}"
echo ""
echo -e "  ${BOLD}Added to your workspace:${RESET}"
echo ""
echo "    .forge/"
echo "    ├── config.yaml        ← Jira, docs path, gate settings"
echo "    ├── VERSION"
echo "    └── templates/         ← 6 templates (constitution, questions, plan,"
echo "                               tasks, tech-doc, review-notes)"
echo ""

if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "claude" ]]; then
  echo "    .claude/"
  echo "    ├── commands/          ← 11 slash commands"
  echo "    ├── agents/            ← 6 subagents (orchestrator, analyst, planner,"
  echo "    │                          implementer, reviewer, documenter)"
  echo "    ├── hooks/             ← 5 hooks (secret-scanner, sensitive-file-guard,"
  echo "    │                          audit-logger, pipeline-next, session-start)"
  echo "    ├── skills/            ← 6 stack skills (auto-loaded by detection)"
  echo "    │   ├── forge-stack-detect/   ← auto-identifies your stack"
  echo "    │   ├── laravel/       ← Eloquent, services, FormRequests, Pest"
  echo "    │   ├── codeigniter/   ← CI3 + CI4 patterns, query builder"
  echo "    │   ├── angular/       ← standalone components, signals, RxJS"
  echo "    │   ├── mysql/         ← schema, indexes, query patterns"
  echo "    │   └── postgresql/    ← JSONB, CTEs, partial indexes"
  echo "    ├── memory/            ← pipeline state + skill memory"
  echo "    ├── settings.json      ← hook wiring + file permissions"
  echo "    └── ..."
  echo "    CLAUDE.md              ← always-loaded routing + stack rules"
  echo ""
fi

if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "cursor" ]]; then
  echo "    .cursor/"
  echo "    ├── commands/          ← 11 Cursor slash commands"
  echo "    └── rules/forge.mdc   ← auto-loaded project rules"
  echo ""
fi

echo "    spec/                  ← per-feature spec subfolders"
echo "    knowledge/             ← generated technical docs"
echo "    docs/                  ← your guidelines (FORGE reads these)"
echo "    .forgeignore           ← paths excluded from analysis scans"
echo ""
echo -e "  ${BOLD}Next steps:${RESET}"
echo ""
echo "    1. Edit .forge/config.yaml"
echo "       — set docs_path to your guidelines folder"
echo "       — add Jira credentials if using forge-pull"
echo ""

if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "claude" ]]; then
  echo "    2a. Claude Code → open project → /forge-init"
  echo "        (stack is auto-detected; matching skills load automatically)"
fi
if [[ "$EDITOR_TARGET" == "both" || "$EDITOR_TARGET" == "cursor" ]]; then
  echo "    2b. Cursor → open project → Agent input → / → forge-init"
fi

echo ""
echo -e "  ${CYAN}https://github.com/YOUR_ORG/forge${RESET}"
echo ""
