#!/usr/bin/env bats
# Run with: bats branch-guard.bats

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/branch-guard.sh"
  REPO="$(mktemp -d)"
}

teardown() {
  rm -rf "$REPO"
}

run_guard() {
  local path="$1" payload
  payload=$(jq -n --arg p "$path" '{tool_input: {file_path: $p}}')
  run bash -c 'printf "%s" "$1" | "$2"' _ "$payload" "$SCRIPT"
}

init_repo() {
  local branch="${1:-main}"
  git -C "$REPO" init -q -b "$branch"
  git -C "$REPO" config user.email test@example.com
  git -C "$REPO" config user.name test
  echo hi > "$REPO/seed.txt"
  git -C "$REPO" add seed.txt
  git -C "$REPO" commit -q -m seed
}

set_default_branch() {
  local name="$1"
  git -C "$REPO" symbolic-ref refs/remotes/origin/HEAD "refs/remotes/origin/$name"
}

@test "allows edits outside any git repo" {
  local file="$BATS_TEST_TMPDIR/loose.txt"
  touch "$file"
  run_guard "$file"
  [ -z "$output" ]
}

@test "allows edits on a non-default branch" {
  init_repo main
  git -C "$REPO" checkout -q -b robb.some-work
  run_guard "$REPO/seed.txt"
  [ -z "$output" ]
}

@test "denies edits on main with no origin configured (defaults to main)" {
  init_repo main
  run_guard "$REPO/seed.txt"
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "denies edits on the actual default branch from origin/HEAD" {
  init_repo trunk
  set_default_branch trunk
  run_guard "$REPO/seed.txt"
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "allows edits when current branch differs from origin's default" {
  init_repo main
  set_default_branch trunk
  run_guard "$REPO/seed.txt"
  [ -z "$output" ]
}

@test "allows edits in detached HEAD state" {
  init_repo main
  git -C "$REPO" checkout -q --detach HEAD
  run_guard "$REPO/seed.txt"
  [ -z "$output" ]
}

@test "denies a Write to a file that doesn't exist yet, on main" {
  init_repo main
  run_guard "$REPO/brand-new-file.txt"
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "walks up through nonexistent nested directories to find the repo" {
  init_repo main
  run_guard "$REPO/a/b/c/new.txt"
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "passes through when tool_input.file_path is missing" {
  run bash -c 'printf "%s" "{}" | "$1"' _ "$SCRIPT"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exits 0 even when denying" {
  init_repo main
  run_guard "$REPO/seed.txt"
  [ "$status" -eq 0 ]
}

@test "allows edits under ./tmp on the default branch" {
  init_repo main
  mkdir -p "$REPO/tmp"
  run_guard "$REPO/tmp/scratch.md"
  [ -z "$output" ]
}
