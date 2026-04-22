#!/usr/bin/env bash
# .claude/hooks/secret-scanner.sh
# PreToolUse hook — runs before every Write or Edit tool call.
# Scans the content being written for secrets, API keys, and credentials.
# Exit 2 = block the operation and give Claude feedback to fix.
# Exit 0 = allow.
#
# Hook config (goes in .claude/settings.json):
# {
#   "PreToolUse": [{
#     "matcher": "Write|Edit|MultiEdit",
#     "hooks": [{ "type": "command", "command": "bash $CLAUDE_PROJECT_DIR/.claude/hooks/secret-scanner.sh" }]
#   }]
# }

set -euo pipefail

INPUT=$(cat)

# Extract the content being written
CONTENT=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
tool = data.get('tool_name', '')
inp = data.get('tool_input', {})
if tool == 'Write':
    print(inp.get('content', ''))
elif tool in ('Edit', 'MultiEdit'):
    edits = inp.get('edits', [inp])
    for e in edits:
        print(e.get('new_content', e.get('new_str', '')))
" 2>/dev/null || echo "")

# Extract the file path being written
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
inp = data.get('tool_input', {})
print(inp.get('file_path', inp.get('path', '')))
" 2>/dev/null || echo "")

# ── Skip non-code files ───────────────────────────────────────────────────────
# Allow writing to spec/, knowledge/, .forge/ — those are docs, not code
if [[ "$FILE_PATH" =~ ^(spec/|knowledge/|\.forge/|docs/) ]]; then
  exit 0
fi

# Allow .env.example files (they're supposed to have placeholder keys)
if [[ "$FILE_PATH" =~ \.env\.example$ ]] || [[ "$FILE_PATH" =~ \.env\.sample$ ]]; then
  exit 0
fi

# ── Secret patterns ───────────────────────────────────────────────────────────
VIOLATIONS=""

check_pattern() {
  local label="$1"
  local pattern="$2"
  if echo "$CONTENT" | grep -qE "$pattern"; then
    VIOLATIONS="${VIOLATIONS}\n  - ${label}"
  fi
}

# AWS credentials
check_pattern "AWS Access Key"       'AKIA[0-9A-Z]{16}'
check_pattern "AWS Secret Key"       'aws_secret_access_key\s*=\s*[A-Za-z0-9/+=]{40}'
check_pattern "AWS Session Token"    'aws_session_token\s*='

# Generic API keys / tokens
check_pattern "Generic API key"      '(api[_-]?key|apikey)\s*[=:]\s*["\x27][A-Za-z0-9_\-]{16,}'
check_pattern "Bearer token"         'Bearer\s+[A-Za-z0-9\-._~+/]+=*'
check_pattern "Authorization header" '(Authorization|X-Api-Key)\s*:\s*[^\s]{8,}'

# Database connection strings
check_pattern "Postgres URL"         'postgres(ql)?://[^:]+:[^@]+@'
check_pattern "MySQL URL"            'mysql://[^:]+:[^@]+@'
check_pattern "MongoDB URL"          'mongodb(\+srv)?://[^:]+:[^@]+@'
check_pattern "Redis URL with auth"  'redis://:[^@]+@'

# Private keys
check_pattern "PEM private key"      '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----'
check_pattern "PGP private key"      '-----BEGIN PGP PRIVATE KEY BLOCK-----'

# Common service tokens
check_pattern "GitHub token"         '(ghp_|gho_|ghu_|ghs_|ghr_)[A-Za-z0-9]{36}'
check_pattern "Slack token"          'xox[baprs]-[0-9A-Za-z\-]+'
check_pattern "Stripe key"           'sk_(live|test)_[A-Za-z0-9]{24,}'
check_pattern "Twilio account SID"   'AC[a-fA-F0-9]{32}'
check_pattern "Sendgrid API key"     'SG\.[A-Za-z0-9\-_]{22}\.[A-Za-z0-9\-_]{43}'
check_pattern "Google API key"       'AIza[0-9A-Za-z_\-]{35}'
check_pattern "JWT with content"     'eyJ[A-Za-z0-9_-]+\.eyJ[A-Za-z0-9_-]+\.'

# Passwords in config/code
check_pattern "Hardcoded password"   '(password|passwd|pwd)\s*=\s*["\x27][^"\x27$\{]{4,}'
check_pattern "Hardcoded secret"     '(secret|client_secret)\s*=\s*["\x27][^"\x27$\{]{8,}'

# ── Block if violations found ─────────────────────────────────────────────────
if [ -n "$VIOLATIONS" ]; then
  python3 -c "
import json, sys
violations = '''$VIOLATIONS'''
print(json.dumps({
    'hookSpecificOutput': {
        'hookEventName': 'PreToolUse',
        'permissionDecision': 'deny',
        'permissionDecisionReason': (
            'FORGE secret-scanner blocked this write.\\n'
            'Potential secrets detected in content being written to: $FILE_PATH\\n'
            'Patterns matched:' + violations + '\\n\\n'
            'Fix: Use environment variables or config references instead of hardcoded values.\\n'
            'e.g. process.env.API_KEY instead of the literal key value.\\n'
            'If this is a false positive, move the value to .env.example with a placeholder.'
        )
    }
}))
"
  exit 2
fi

exit 0
