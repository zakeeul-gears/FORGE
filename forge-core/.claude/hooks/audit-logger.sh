#!/usr/bin/env bash
# .claude/hooks/audit-logger.sh
# PostToolUse hook — logs every file write, edit, bash command, and subagent
# action to .claude/audit.log. Provides a full activity trail for the session.
#
# Hook config:
# {
#   "PostToolUse": [{
#     "matcher": "*",
#     "hooks": [{ "type": "command", "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/audit-logger.sh" }]
#   }]
# }

set -euo pipefail

INPUT=$(cat)
AUDIT_LOG="$CLAUDE_PROJECT_DIR/.claude/audit.log"
TIMESTAMP=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
SESSION_ID="${CLAUDE_SESSION_ID:-unknown-session}"

# Parse tool info
TOOL_NAME=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data.get('tool_name', 'unknown'))
" 2>/dev/null || echo "unknown")

# Build log entry based on tool type
LOG_ENTRY=""

case "$TOOL_NAME" in
  Write)
    FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data.get('tool_input', {}).get('file_path', '?'))
" 2>/dev/null || echo "?")
    LINES=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
content = data.get('tool_response', {}).get('result', '')
print(str(content).count('\n'))
" 2>/dev/null || echo "?")
    LOG_ENTRY="WRITE   $FILE_PATH  (~${LINES} lines)"
    ;;

  Edit|MultiEdit)
    FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
inp = data.get('tool_input', {})
print(inp.get('file_path', inp.get('path', '?')))
" 2>/dev/null || echo "?")
    LOG_ENTRY="EDIT    $FILE_PATH"
    ;;

  Bash)
    CMD=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
cmd = data.get('tool_input', {}).get('command', '?')
# Truncate long commands
print(cmd[:120] + ('...' if len(cmd) > 120 else ''))
" 2>/dev/null || echo "?")
    LOG_ENTRY="BASH    $CMD"
    ;;

  Read|Glob|Grep)
    # Only log reads of sensitive-looking files
    TARGET=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
inp = data.get('tool_input', {})
print(inp.get('file_path', inp.get('pattern', inp.get('path', ''))))
" 2>/dev/null || echo "")
    if [[ "$TARGET" =~ (auth|secret|credential|password|token|\.env) ]]; then
      LOG_ENTRY="READ    $TARGET  [sensitive]"
    fi
    # Skip logging normal reads
    [ -z "$LOG_ENTRY" ] && exit 0
    ;;

  *)
    LOG_ENTRY="TOOL    $TOOL_NAME"
    ;;
esac

# Write to audit log
mkdir -p "$(dirname "$AUDIT_LOG")"
printf '%s  [%s]  %s\n' "$TIMESTAMP" "$SESSION_ID" "$LOG_ENTRY" >> "$AUDIT_LOG"

exit 0
