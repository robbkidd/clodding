#!/usr/bin/env bats
# Run with: bats check-bash-hook-wiring.bats

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/check-bash-hook-wiring.sh"
  TEST_CONFIG_DIR="$BATS_TEST_TMPDIR/claude-config"
  TEST_PLUGIN_ROOT="$BATS_TEST_TMPDIR/plugin-root"
  mkdir -p "$TEST_CONFIG_DIR/hooks/find-guard" "$TEST_PLUGIN_ROOT/hooks/find-guard"
  touch "$TEST_PLUGIN_ROOT/hooks/find-guard/find-guard.sh"
}

run_check() {
  CLAUDE_CONFIG_DIR="$TEST_CONFIG_DIR" CLAUDE_PLUGIN_ROOT="$TEST_PLUGIN_ROOT" run bash "$SCRIPT"
}

write_settings() {
  cat > "$TEST_CONFIG_DIR/settings.json"
}

link_symlink() {
  ln -sf "$TEST_PLUGIN_ROOT/hooks/find-guard/find-guard.sh" "$TEST_CONFIG_DIR/hooks/find-guard/find-guard.sh"
}

good_settings() {
  write_settings <<'EOF'
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{ "type": "command", "command": "/whatever/find-guard.sh" }]
      }
    ]
  }
}
EOF
}

@test "silent when symlink and settings entry are both correct" {
  link_symlink
  good_settings
  run_check
  [ -z "$output" ]
}

@test "reports a missing symlink" {
  good_settings
  run_check
  [[ "$output" == *"additionalContext"* ]]
  [[ "$output" == *"missing or a dangling symlink"* ]]
}

@test "reports a dangling symlink distinct from a missing one" {
  ln -sf "$TEST_PLUGIN_ROOT/hooks/find-guard/nonexistent.sh" "$TEST_CONFIG_DIR/hooks/find-guard/find-guard.sh"
  good_settings
  run_check
  [[ "$output" == *"missing or a dangling symlink"* ]]
}

@test "reports when settings.json doesn't exist" {
  link_symlink
  run_check
  [[ "$output" == *"no PreToolUse hook with matcher"* ]]
}

@test "reports when settings.json has no PreToolUse key at all" {
  link_symlink
  write_settings <<'EOF'
{ "hooks": {} }
EOF
  run_check
  [[ "$output" == *"no PreToolUse hook with matcher"* ]]
}

@test "reports when PreToolUse exists but has no Bash matcher" {
  link_symlink
  write_settings <<'EOF'
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Edit", "hooks": [{ "type": "command", "command": "branch-guard.sh" }] }
    ]
  }
}
EOF
  run_check
  [[ "$output" == *"no PreToolUse hook with matcher"* ]]
}

@test "reports when a Bash matcher exists but doesn't run find-guard.sh" {
  link_symlink
  write_settings <<'EOF'
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [{ "type": "command", "command": "/some/other/hook.sh" }] }
    ]
  }
}
EOF
  run_check
  [[ "$output" == *"no PreToolUse hook with matcher"* ]]
}

@test "reports both problems at once when symlink and settings entry are both missing" {
  run_check
  [[ "$output" == *"missing or a dangling symlink"* ]]
  [[ "$output" == *"no PreToolUse hook with matcher"* ]]
}

@test "doesn't crash on malformed settings.json" {
  link_symlink
  write_settings <<'EOF'
{ not valid json
EOF
  run_check
  [ "$status" -eq 0 ]
  [[ "$output" == *"no PreToolUse hook with matcher"* ]]
}

@test "exits 0 even when reporting problems" {
  run_check
  [ "$status" -eq 0 ]
}
