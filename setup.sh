#!/usr/bin/env bash
#
# Adds isolated Claude Code account aliases to your shell config.
# Idempotent: safe to run more than once (won't duplicate).
#
# Usage:
#   ./setup.sh                       # default: claude-work + claude-me
#   ./setup.sh clientA clientB ...   # custom profile names (creates claude-<name> each)
#
set -euo pipefail

# Pick the shell rc file
if [ -n "${ZSH_VERSION:-}" ] || [ "$(basename "${SHELL:-}")" = "zsh" ]; then
  RC="$HOME/.zshrc"
else
  RC="$HOME/.bashrc"
fi
touch "$RC"

# Default profiles if none passed
if [ "$#" -eq 0 ]; then
  set -- work me
fi

MARKER="# --- Claude Code isolated-account aliases (claude-multi-account) ---"

added=0
# Add the section marker once
if ! grep -qF "$MARKER" "$RC"; then
  printf '\n%s\n' "$MARKER" >> "$RC"
fi

for name in "$@"; do
  alias_name="claude-${name}"
  dir="\$HOME/.claude-${name}"
  line="alias ${alias_name}='CLAUDE_CONFIG_DIR=\"${dir}\" claude'"
  if grep -qF "alias ${alias_name}=" "$RC"; then
    echo "• ${alias_name} already present — skipping"
  else
    echo "$line" >> "$RC"
    mkdir -p "$HOME/.claude-${name}"
    echo "✓ added ${alias_name}  (config dir: ~/.claude-${name})"
    added=$((added+1))
  fi
done

echo ""
echo "Done. ${added} alias(es) added to ${RC}."
echo "Next:"
echo "  1) source ${RC}      # or open a new terminal"
echo "  2) claude-${1}       # first run prompts /login into that profile"
echo "  3) verify isolation with ./whoami-claude.sh (see README)"
