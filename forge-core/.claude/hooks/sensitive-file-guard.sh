#!/usr/bin/env bash
# .claude/hooks/sensitive-file-guard.sh
# PreToolUse hook — blocks any Write/Edit/Delete to protected sensitive files.
# Protects: .env files, auth files, migration files already applied, etc.
#
# Hook config:
# {
#   "PreToolUse": [{
#     "matcher": "Write|Edit|MultiEdit|Bash",
#     "hooks": [{ "type": "command", "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/sensitive-file-guard.sh" }]
#   }]
# }

set -euo pipefail

INPUT=$(cat)

# Extract file path and command
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
inp = data.get('tool_input', {})
print(inp.get('file_path', inp.get('path', '')))
" 2>/dev/null || echo "")

BASH_CMD=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
if data.get('tool_name') == 'Bash':
    print(data.get('tool_input', {}).get('command', ''))
" 2>/dev/null || echo "")

TOOL=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data.get('tool_name', ''))
" 2>/dev/null || echo "")

deny() {
  local reason="$1"
  python3 -c "
import json
print(json.dumps({
    'hookSpecificOutput': {
        'hookEventName': 'PreToolUse',
        'permissionDecision': 'deny',
        'permissionDecisionReason': '$reason'
    }
}))
"
  exit 2
}

# ── File write/edit guard ─────────────────────────────────────────────────────
if [[ "$TOOL" =~ ^(Write|Edit|MultiEdit)$ ]] && [ -n "$FILE_PATH" ]; then

  # Block: .env files (but allow .env.example and .env.sample)
  if [[ "$FILE_PATH" =~ ^\.env$ ]] || [[ "$FILE_PATH" =~ /\.env$ ]]; then
    deny "FORGE sensitive-file-guard: .env files must not be modified by the agent. Edit manually."
  fi

  # Block: secrets config files
  if [[ "$FILE_PATH" =~ \.(secret|secrets|credentials|keystore)$ ]]; then
    deny "FORGE sensitive-file-guard: credentials files must not be modified by the agent."
  fi

  # Block: SSH keys
  if [[ "$FILE_PATH" =~ (id_rsa|id_ed25519|id_ecdsa)(\.pub)?$ ]]; then
    deny "FORGE sensitive-file-guard: SSH key files must not be modified by the agent."
  fi

  # Block: CI/CD secrets files
  if [[ "$FILE_PATH" =~ (\.github/workflows/.*|\.gitlab-ci\.yml) ]]; then
    # Allow but log — CI files can be changed but need attention
    echo "FORGE: CI/CD file modified: $FILE_PATH" >> "$CLAUDE_PROJECT_DIR/.claude/audit.log" 2>/dev/null || true
    exit 0
  fi

  # Block: database migration files that have already been applied
  # (files matching migration pattern with a timestamp older than 7 days)
  if [[ "$FILE_PATH" =~ migrations/[0-9]{8,} ]]; then
    # Check if file already exists (meaning it may already be applied)
    if [ -f "$CLAUDE_PROJECT_DIR/$FILE_PATH" ]; then
      deny "FORGE sensitive-file-guard: Migration file already exists: $FILE_PATH. Editing applied migrations is dangerous. Create a new migration instead."
    fi
  fi
fi

# ── Bash command guard ────────────────────────────────────────────────────────
if [ "$TOOL" = "Bash" ] && [ -n "$BASH_CMD" ]; then

  # Block: direct .env manipulation
  if echo "$BASH_CMD" | grep -qE '(echo|printf|cat|tee)\s.*>\s*\.env\b'; then
    deny "FORGE sensitive-file-guard: Writing to .env via bash is blocked. Edit the file manually."
  fi

  # Block: export with real-looking secrets in the command
  if echo "$BASH_CMD" | grep -qE 'export\s+\w+(KEY|SECRET|TOKEN|PASSWORD|PASSWD|PWD)\s*=\s*[A-Za-z0-9+/=]{16,}'; then
    deny "FORGE sensitive-file-guard: Exporting secrets in bash commands is blocked. Use .env files."
  fi

  # Block: git credential helpers that store secrets
  if echo "$BASH_CMD" | grep -qE 'git\s+config.*credential'; then
    deny "FORGE sensitive-file-guard: Modifying git credential config is blocked."
  fi

  # Block: curl/wget piped to bash (supply chain risk)
  if echo "$BASH_CMD" | grep -qE '(curl|wget).*\|\s*(bash|sh|zsh)'; then
    deny "FORGE sensitive-file-guard: curl/wget piped to shell is blocked for security reasons. Download the script and review it first."
  fi

  # Block: rm -rf on source directories
  if echo "$BASH_CMD" | grep -qE 'rm\s+-rf\s+(src|lib|app|tests?|packages?)/'; then
    deny "FORGE sensitive-file-guard: rm -rf on source directories is blocked."
  fi
fi

exit 0
