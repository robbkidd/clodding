#!/usr/bin/env bash
# SessionStart: plugin-sourced PreToolUse hooks with a Bash matcher don't
# reliably fire (anthropics/claude-code issue #16288), so find-guard.sh has to
# be wired manually into settings.json instead. This script only detects drift
# and reports it via additionalContext — it never writes settings.json itself.
# Claude proposes the fix as a normal Edit, which goes through the usual
# permission prompt.
set -uo pipefail

config_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
settings="$config_dir/settings.json"
symlink="$config_dir/hooks/find-guard/find-guard.sh"
plugin_script="${CLAUDE_PLUGIN_ROOT}/hooks/find-guard/find-guard.sh"

problems=()

if [ ! -e "$symlink" ]; then
  problems+=("$symlink is missing or a dangling symlink. It should point to $plugin_script.")
fi

has_entry="false"
if [ -f "$settings" ]; then
  has_entry=$(jq -r '[.hooks.PreToolUse[]? | select(.matcher == "Bash") | .hooks[]?.command | select(contains("find-guard.sh"))] | length > 0' "$settings" 2>/dev/null || echo false)
fi

if [ "$has_entry" != "true" ]; then
  problems+=("$settings has no PreToolUse hook with matcher \"Bash\" running find-guard.sh.")
fi

[ ${#problems[@]} -eq 0 ] && exit 0

context=$(printf 'Warning: the user has installed the guard plugin, but its find-guard hook (blocks root-anchored `find /` on Bash) will not fire in this session. There is a bug in plugin-sourced PreToolUse hooks with a Bash matcher (anthropics/claude-code#16288), the workaround for which is a one-time manual entry in settings.json.\n%s\nIf you attempt a `find /` or it comes up naturally in this session, tell the user about the problem and offer to add: a symlink from %s to %s, and a PreToolUse hook in %s with matcher "Bash" running that symlink path — as a normal Edit for the user to review.' \
  "$(printf -- '- %s\n' "${problems[@]}")" "$symlink" "$plugin_script" "$settings")

jq -n --arg ctx "$context" '{
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: $ctx
  }
}'
