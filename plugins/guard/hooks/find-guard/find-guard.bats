#!/usr/bin/env bats
# Run with: bats find-guard.bats

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/find-guard.sh"
}

run_guard() {
  local cmd="$1" payload
  payload=$(jq -n --arg c "$cmd" '{tool_input: {command: $c}}')
  run bash -c 'printf "%s" "$1" | "$2"' _ "$payload" "$SCRIPT"
}

@test "denies find rooted at /" {
  run_guard 'find / -name "*.go"'
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "denies find / chained after another command" {
  run_guard 'echo hi; find / -iname foo'
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "denies find / after a pipe" {
  run_guard 'true | find / -iname foo'
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "denies double-quoted root path" {
  run_guard 'find "/" -name foo'
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "denies single-quoted root path" {
  run_guard "find '/' -name foo"
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "denies find / with leading whitespace" {
  run_guard '   find / -name foo'
  [[ "$output" == *'"permissionDecision": "deny"'* ]]
}

@test "allows find scoped to a real directory" {
  run_guard 'find /Users/robbkidd -name "*.go"'
  [ -z "$output" ]
}

@test "allows find scoped to a directory that starts with /v" {
  run_guard 'find /var/log -name "*.log"'
  [ -z "$output" ]
}

@test "allows unrelated commands" {
  run_guard 'go env GOMODCACHE'
  [ -z "$output" ]
}

@test "does not false-positive on find-prefixed words" {
  run_guard 'findsomething / -name foo'
  [ -z "$output" ]
}

@test "passes through when tool_input.command is missing" {
  run bash -c 'printf "%s" "{}" | "$1"' _ "$SCRIPT"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exits 0 even when denying" {
  run_guard 'find / -name foo'
  [ "$status" -eq 0 ]
}
