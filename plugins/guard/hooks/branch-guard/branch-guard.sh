#!/usr/bin/env bash
# PreToolUse guard: refuse file edits while the target file's repo sits on its
# default branch, so work starts on a branch instead of arriving there at commit
# time. Silent (exit 0) for non-git paths and for any repo already on a branch.
set -uo pipefail

input=$(cat)

path=$(jq -r '.tool_input.file_path // empty' <<<"$input")
[ -z "$path" ] && exit 0

# The file may not exist yet (Write), so walk up to a directory that does.
dir=$(dirname "$path")
while [ ! -d "$dir" ] && [ "$dir" != "/" ] && [ -n "$dir" ]; do
  dir=$(dirname "$dir")
done

repo=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0

branch=$(git -C "$repo" branch --show-current 2>/dev/null)
[ -z "$branch" ] && exit 0

default=$(git -C "$repo" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')
default=${default:-main}

[ "$branch" != "$default" ] && exit 0

# Scratch work under ./tmp is throwaway and usually gitignored; don't gate it.
# Canonicalize both sides — $repo is symlink-resolved by git, $path isn't.
real_dir=$(cd "$dir" && pwd -P)
real_path="$real_dir${path#"$dir"}"
[[ "$real_path" == "$repo"/tmp/* ]] && exit 0

jq -n --arg b "$branch" --arg r "$repo" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: "On \($b) in \($r). Create a working branch first (robb.<description>), then retry the edit."
  }
}'
