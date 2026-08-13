#!/usr/bin/env bash
# PreToolUse guard: refuse `find /` (root-anchored find) on the Bash tool.
# Forces figuring out a narrower starting point instead of scanning the
# whole filesystem. Silent (exit 0) for anything else.
set -uo pipefail

input=$(cat)

command=$(jq -r '.tool_input.command // empty' <<<"$input")
[ -z "$command" ] && exit 0

if grep -Eq '(^|[;&|]) *find +"?'\''?/ *("?'\''?)?( |$)' <<<"$command"; then
  jq -n '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: "Blocked: find rooted at / scans the whole filesystem. Narrow the starting path first — e.g. go env GOMODCACHE, npm root, git rev-parse --show-toplevel, or ask the user where to look."
    }
  }'
  exit 0
fi

exit 0
