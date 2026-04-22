---
description: FORGE workflow — forge:update
---

# forge:update
# Updates FORGE templates and commands from the upstream repo.
# Usage: /forge:update
#        /forge:update --check   (check for updates without applying)

## What this command does
You are the FORGE update agent. Check if the installed FORGE version is behind
the upstream repo, then apply updates safely without overwriting user data.

## Arguments
`$ARGUMENTS` — optionally `--check`

---

## Step-by-step instructions

### Step 1 — Read current version
Read `.forge/VERSION` to get the installed version.

### Step 2 — Check for updates
Look for a `FORGE_REPO` entry in `.forge/config.yaml`.
If present, tell the user:
```
To update FORGE, run the installer from your FORGE repo:

  cd /path/to/forge-repo
  ./install.sh /path/to/your-project --update

Or pull the latest FORGE repo first then run the installer:

  cd /path/to/forge-repo
  git pull
  ./install.sh /path/to/your-project --update
```

If `FORGE_REPO` is not set in config, print:
```
ℹ FORGE_REPO not configured in .forge/config.yaml
  Set it to enable update checks:

  forge:
    repo: https://github.com/YOUR_ORG/forge

  Then re-run /forge:update
```

### Step 3 — If --check only
Print the current version and exit without making changes.
```
Current FORGE version: {VERSION}
To update: run ./install.sh --update from your FORGE repo.
```
