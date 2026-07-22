#!/usr/bin/env bash
#
# Prints which claude.ai account the CURRENT Claude Code config dir is logged into.
# Run it in a terminal to confirm that terminal's profile is what you expect.
#
# Usage:
#   ./whoami-claude.sh                       # inspects $CLAUDE_CONFIG_DIR (or ~/.claude)
#   CLAUDE_CONFIG_DIR=~/.claude-work ./whoami-claude.sh
#
set -euo pipefail

CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
echo "config dir: $CONFIG_DIR"

# The active account lives in .claude.json (either inside the config dir, or at ~/.claude.json for the default)
for candidate in "$CONFIG_DIR/.claude.json" "$HOME/.claude.json"; do
  if [ -f "$candidate" ]; then
    email="$(python3 -c "import json,sys; print(json.load(open('$candidate')).get('oauthAccount',{}).get('emailAddress','(not logged in)'))" 2>/dev/null || echo '(could not read)')"
    org="$(python3 -c "import json,sys; print(json.load(open('$candidate')).get('oauthAccount',{}).get('organizationName',''))" 2>/dev/null || echo '')"
    echo "account:    $email"
    [ -n "$org" ] && echo "org:        $org"
    exit 0
  fi
done

echo "account:    (no .claude.json found — this profile hasn't been logged in yet; run 'claude' here and /login)"
