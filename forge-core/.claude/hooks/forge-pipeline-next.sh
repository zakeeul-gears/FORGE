#!/usr/bin/env bash
# .claude/hooks/forge-pipeline-next.sh
# SubagentStop hook — fires when any FORGE subagent finishes.
# Reads the current pipeline state and prints the next recommended command
# to the transcript so the human always knows what to do next.
#
# Hook config:
# {
#   "SubagentStop": [{
#     "matcher": "*",
#     "hooks": [{ "type": "command", "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/forge-pipeline-next.sh" }]
#   }]
# }

set -euo pipefail

INPUT=$(cat)
STATE_FILE="$CLAUDE_PROJECT_DIR/.claude/memory/forge-state.md"

# Get the subagent name that just stopped
AGENT_NAME=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data.get('agent_name', ''))
" 2>/dev/null || echo "")

# Only act on FORGE subagents
if [[ ! "$AGENT_NAME" =~ ^forge- ]]; then
  exit 0
fi

# Read current state if it exists
FEATURE=""
STAGE=""
if [ -f "$STATE_FILE" ]; then
  FEATURE=$(grep -E '^Feature:' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/Feature: //' || echo "")
  STAGE=$(grep -E '^Stage:' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/Stage: //' || echo "")
fi

# Determine next step based on which subagent just finished
NEXT_COMMAND=""
NEXT_NOTE=""

case "$AGENT_NAME" in
  forge-analyst)
    NEXT_COMMAND="/forge-answer $FEATURE"
    NEXT_NOTE="Answer the clarification questions in spec/$FEATURE/questions.md"
    ;;
  forge-planner)
    NEXT_COMMAND="Review spec/$FEATURE/plan.md"
    NEXT_NOTE="⬡ HUMAN GATE: Open plan.md and write APPROVE or REQUEST CHANGES in the Human Review section"
    ;;
  forge-implementer)
    # Check if all tasks are done
    TASKS_FILE="$CLAUDE_PROJECT_DIR/spec/$FEATURE/tasks.md"
    REMAINING=0
    if [ -f "$TASKS_FILE" ]; then
      REMAINING=$(grep -c 'Status: TODO\|Status: IN_PROGRESS' "$TASKS_FILE" 2>/dev/null || echo 0)
    fi
    if [ "$REMAINING" -gt 0 ]; then
      NEXT_TASK=$(grep -A1 'Status: TODO' "$TASKS_FILE" 2>/dev/null | grep '^###' | head -1 | sed 's/### //' || echo "next task")
      NEXT_COMMAND="/forge-implement $FEATURE $NEXT_TASK"
      NEXT_NOTE="$REMAINING task(s) remaining. Continue with the next task."
    else
      NEXT_COMMAND="/forge-review $FEATURE"
      NEXT_NOTE="All tasks complete. Trigger the agent code review."
    fi
    ;;
  forge-reviewer)
    NEXT_COMMAND="Review spec/$FEATURE/review-notes.md"
    NEXT_NOTE="⬡ HUMAN GATE: Sign off in review-notes.md, then run /forge-document $FEATURE"
    ;;
  forge-documenter)
    NEXT_COMMAND="✓ FORGE cycle complete"
    NEXT_NOTE="Technical doc saved to knowledge/$FEATURE.md. Ready for next feature."
    ;;
esac

# Print to transcript
if [ -n "$NEXT_COMMAND" ]; then
  echo ""
  echo "─────────────────────────────────────────"
  echo "  FORGE pipeline — $AGENT_NAME finished"
  echo ""
  echo "  Next: $NEXT_COMMAND"
  [ -n "$NEXT_NOTE" ] && echo "  Note: $NEXT_NOTE"
  echo "─────────────────────────────────────────"
  echo ""
fi

exit 0
