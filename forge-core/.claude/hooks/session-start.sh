#!/usr/bin/env bash
# .claude/hooks/session-start.sh
# SessionStart hook — fires when a Claude Code session begins or resumes.
# Checks that the constitution exists, prints current FORGE state if mid-cycle,
# and injects any environment context needed by subagents.
#
# Hook config:
# {
#   "SessionStart": [{
#     "hooks": [{ "type": "command", "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/session-start.sh" }]
#   }]
# }

set -euo pipefail

PROJECT_DIR="$CLAUDE_PROJECT_DIR"
CONSTITUTION="$PROJECT_DIR/.forge/constitution.md"
STATE_FILE="$PROJECT_DIR/.claude/memory/forge-state.md"
AUDIT_LOG="$PROJECT_DIR/.claude/audit.log"
SESSION_ID="${CLAUDE_SESSION_ID:-$(date +%s)}"
TIMESTAMP=$(date -u '+%Y-%m-%dT%H:%M:%SZ')

# ── Audit: log session start ──────────────────────────────────────────────────
mkdir -p "$(dirname "$AUDIT_LOG")"
echo "$TIMESTAMP  [$SESSION_ID]  SESSION_START" >> "$AUDIT_LOG"

# ── Constitution check ────────────────────────────────────────────────────────
if [ ! -f "$CONSTITUTION" ]; then
  echo ""
  echo "⚠ FORGE: Constitution not found at .forge/constitution.md"
  echo "  Run /forge-init to scan the codebase and create it."
  echo "  Without the constitution, forge: commands will have no project context."
  echo ""
fi

# ── In-progress cycle state ───────────────────────────────────────────────────
if [ -f "$STATE_FILE" ]; then
  FEATURE=$(grep -E '^Feature:' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/Feature: //' || echo "")
  STAGE=$(grep -E '^Stage:' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/Stage: //' || echo "")
  NEXT=$(grep -E '^Next:' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/Next: //' || echo "")
  BLOCKER=$(grep -E '^Blocker:' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/Blocker: //' || echo "")

  if [ -n "$FEATURE" ] && [ "$STAGE" != "COMPLETE" ]; then
    echo ""
    echo "─────────────────────────────────────────"
    echo "  FORGE: In-progress cycle detected"
    echo "  Feature: $FEATURE"
    echo "  Stage:   $STAGE"
    [ -n "$NEXT" ]    && echo "  Next:    $NEXT"
    [ -n "$BLOCKER" ] && echo "  ⬡ Gate:  $BLOCKER"
    echo "─────────────────────────────────────────"
    echo ""
  fi
fi

# ── .forgeignore check ────────────────────────────────────────────────────────
if [ ! -f "$PROJECT_DIR/.forgeignore" ]; then
  echo "ℹ FORGE: .forgeignore not found. Run install.sh --update to create it."
fi

exit 0
