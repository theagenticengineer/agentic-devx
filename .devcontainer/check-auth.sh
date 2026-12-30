#!/usr/bin/env bash
# check-auth.sh
#
# Runs on every container start (postStartCommand) after link-claude-config.sh.
# Checks authentication status for all CLI tools and prints friendly guidance
# for anything that's missing. Never fails — informational only.

set -euo pipefail

# postStartCommand runs in a non-interactive shell — mise isn't activated.
# Export mise-managed tool paths (node, gt, etc.) so checks can find them.
eval "$(~/.local/bin/mise env 2>/dev/null)" || true

echo ""
echo "=== Authentication check ==="
echo ""

ok=true

# --- GitHub CLI ---
if gh auth status &>/dev/null; then
  echo "[ok] gh: authenticated"
else
  ok=false
  echo "[!!] gh: not authenticated"
  echo "     Run on your HOST (not here): gh auth login"
  echo "     Then rebuild the container."
  echo ""
fi

# --- Graphite CLI ---
if gt auth --token &>/dev/null; then
  echo "[ok] gt: authenticated"
else
  ok=false
  echo "[!!] gt: not authenticated"
  echo "     Run on your HOST (not here): gt auth"
  echo "     Then rebuild the container."
  echo ""
fi

# --- Claude Code ---
# Claude Code on macOS stores OAuth tokens in the system Keychain,
# which can't be forwarded to a Linux container. Auth must happen
# inside the container — the token is then stored in the staging
# mount and persists across rebuilds.
claude_json="${HOME}/.claude.json"
claude_creds="${HOME}/.claude/.credentials.json"
claude_ok=false

if [[ -f "$claude_creds" ]] && [[ -s "$claude_creds" ]]; then
  claude_ok=true
elif [[ -f "$claude_json" ]] && grep -q '"oauthAccount"' "$claude_json" 2>/dev/null; then
  claude_ok=true
fi

if $claude_ok; then
  echo "[ok] claude: authenticated"
else
  ok=false
  echo "[!!] claude: not authenticated"
  echo "     Run HERE (inside the container): claude"
  echo "     Complete the OAuth login. Credentials persist across rebuilds."
  echo ""
fi

# --- uv ---
if command -v uv &>/dev/null; then
  echo "[ok] uv: $(uv --version 2>/dev/null || echo 'installed')"
else
  ok=false
  echo "[!!] uv: not found"
  echo "     devcontainer.json should have the jsburckhardt/devcontainer-features/uv feature"
  echo "     Rebuild the container."
  echo ""
fi

# --- Review skill ---
# link-claude-config.sh links it from the host on every container start.
review_skill="${HOME}/.claude/skills/adversarial-review"
if [[ -f "$review_skill/SKILL.md" ]] && [[ -x "$review_skill/scripts/review-record" ]]; then
  echo "[ok] adversarial-review: skill found"
else
  ok=false
  echo "[!!] adversarial-review: skill or its scripts/review-record missing"
  echo "     Install it on your HOST: ~/.claude/skills/adversarial-review"
  echo "     Then restart the container."
  echo ""
fi

# --- Summary ---
echo ""
if $ok; then
  echo "All tools authenticated. Ready to work!"
else
  echo "Fix the issues above, then you're good to go."
fi
echo ""
