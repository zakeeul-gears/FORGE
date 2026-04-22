#!/usr/bin/env bash
# .claude/skills/forge-stack-detect/scripts/detect-stack.sh
# Detects Laravel, CodeIgniter, Angular, MySQL, PostgreSQL from project files.
# Outputs JSON: { "frameworks": [], "databases": [], "runtime": "" }

set -euo pipefail
PROJECT="${CLAUDE_PROJECT_DIR:-.}"

FRAMEWORKS=()
DATABASES=()
RUNTIME=""

# ── Laravel ────────────────────────────────────────────────────────────────────
if [ -f "$PROJECT/artisan" ] && [ -f "$PROJECT/composer.json" ]; then
  if grep -q '"laravel/framework"' "$PROJECT/composer.json" 2>/dev/null; then
    FRAMEWORKS+=("laravel")
    RUNTIME="php"
    # Detect Laravel version
    LARAVEL_VER=$(grep '"laravel/framework"' "$PROJECT/composer.json" | grep -oE '[0-9]+\.[0-9x*]+' | head -1 || echo "unknown")
    echo "laravel_version=$LARAVEL_VER"
  fi
fi

# ── CodeIgniter ────────────────────────────────────────────────────────────────
if [ -f "$PROJECT/composer.json" ]; then
  if grep -q '"codeigniter4/framework"\|"codeigniter/framework"' "$PROJECT/composer.json" 2>/dev/null; then
    FRAMEWORKS+=("codeigniter")
    RUNTIME="php"
    CI_VER=$(grep -E '"codeigniter' "$PROJECT/composer.json" | grep -oE '[0-9]+\.[0-9x*]+' | head -1 || echo "unknown")
    echo "codeigniter_version=$CI_VER"
  fi
fi

# Legacy CI3 detection (no composer)
if [ -d "$PROJECT/system" ] && [ -f "$PROJECT/index.php" ]; then
  if grep -q 'CodeIgniter' "$PROJECT/index.php" 2>/dev/null; then
    FRAMEWORKS+=("codeigniter")
    RUNTIME="php"
    echo "codeigniter_version=3.x"
  fi
fi

# ── Angular ────────────────────────────────────────────────────────────────────
if [ -f "$PROJECT/angular.json" ] || [ -f "$PROJECT/.angular-cli.json" ]; then
  FRAMEWORKS+=("angular")
  RUNTIME="${RUNTIME:-node}"
  NG_VER=$(grep -m1 '"@angular/core"' "$PROJECT/package.json" 2>/dev/null | grep -oE '[0-9]+' | head -1 || echo "unknown")
  echo "angular_version=$NG_VER"
fi

# ── MySQL ──────────────────────────────────────────────────────────────────────
MYSQL_FOUND=false

# Check .env files
for env_file in "$PROJECT/.env" "$PROJECT/.env.example" "$PROJECT/.env.local" "$PROJECT/src/environments/environment.ts"; do
  if [ -f "$env_file" ]; then
    if grep -qiE 'DB_CONNECTION.*mysql|DB_DRIVER.*mysql|mysql://' "$env_file" 2>/dev/null; then
      MYSQL_FOUND=true
    fi
  fi
done

# Check config files
if grep -qiE '"mysql"\|pdo_mysql' "$PROJECT/config/database.php" 2>/dev/null; then
  MYSQL_FOUND=true
fi

# Check docker-compose
if [ -f "$PROJECT/docker-compose.yml" ] || [ -f "$PROJECT/docker-compose.yaml" ]; then
  if grep -qi 'mysql\|mariadb' "$PROJECT/docker-compose.yml" "$PROJECT/docker-compose.yaml" 2>/dev/null; then
    MYSQL_FOUND=true
  fi
fi

$MYSQL_FOUND && DATABASES+=("mysql")

# ── PostgreSQL ─────────────────────────────────────────────────────────────────
PGSQL_FOUND=false

for env_file in "$PROJECT/.env" "$PROJECT/.env.example" "$PROJECT/.env.local"; do
  if [ -f "$env_file" ]; then
    if grep -qiE 'DB_CONNECTION.*pgsql|DB_CONNECTION.*postgres|postgres://' "$env_file" 2>/dev/null; then
      PGSQL_FOUND=true
    fi
  fi
done

if grep -qiE '"pgsql"\|pdo_pgsql' "$PROJECT/config/database.php" 2>/dev/null; then
  PGSQL_FOUND=true
fi

if [ -f "$PROJECT/docker-compose.yml" ] || [ -f "$PROJECT/docker-compose.yaml" ]; then
  if grep -qi 'postgres\|postgresql' "$PROJECT/docker-compose.yml" "$PROJECT/docker-compose.yaml" 2>/dev/null; then
    PGSQL_FOUND=true
  fi
fi

$PGSQL_FOUND && DATABASES+=("postgresql")

# ── Output ──────────────────────────────────────────────────────────────────────
# Frameworks
IFS=','; echo "frameworks=${FRAMEWORKS[*]:-none}"
echo "databases=${DATABASES[*]:-none}"
echo "runtime=${RUNTIME:-unknown}"

# Human-readable summary
echo ""
echo "--- Stack Summary ---"
[ ${#FRAMEWORKS[@]} -gt 0 ] && echo "Frameworks: ${FRAMEWORKS[*]}" || echo "Frameworks: none detected"
[ ${#DATABASES[@]} -gt 0 ] && echo "Databases:  ${DATABASES[*]}"  || echo "Databases:  none detected"
[ -n "$RUNTIME" ]          && echo "Runtime:    $RUNTIME"
