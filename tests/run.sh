#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PROMPT_ROOT="$ROOT"
export PROMPT_CONFIG="$ROOT/prompt/config.json"

# shellcheck source=/dev/null
source "$ROOT/prompt/segments.sh"
# shellcheck source=/dev/null
source "$ROOT/prompt/render.sh"

fail() {
  printf 'fail: %s\n' "$1" >&2
  exit 1
}

assert_contains() {
  local haystack="$1" needle="$2" label="$3"
  case "$haystack" in
    *"$needle"*) ;;
    *) fail "$label: missing $needle" ;;
  esac
}

assert_contains "$(__prompt_config_get order '')" "exit" "config order"
assert_contains "$(__prompt_config_get git_branch_max 0)" "24" "config branch limit"
assert_contains "$(__prompt_config_get color_git 0)" "33" "config git color"

exit_zero="$(__prompt_exit_segment 0)"
[[ -z "$exit_zero" ]] || fail "zero exit should be hidden by default"

exit_fail="$(__prompt_exit_segment 7)"
assert_contains "$exit_fail" "7" "exit segment"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git -C "$tmp" init -q
git -C "$tmp" symbolic-ref HEAD refs/heads/feature/demo
branch="$(
  cd "$tmp"
  __prompt_git_segment
)"
assert_contains "$branch" "feature/demo" "git segment"

host="$(__prompt_host_segment)"
[[ -n "$host" ]] || fail "host segment"

time_segment="$(__prompt_time_segment)"
[[ -n "$time_segment" ]] || fail "time segment"

__prompt_validate_config || fail "config validation"

__prompt_build 0
assert_contains "$PS1" '$' "prompt symbol"

PROMPT_CONFIG="$ROOT/prompt/missing.json"
assert_contains "$(__prompt_config_get order 'exit')" "exit" "config fallback"
printf 'ok\n'
