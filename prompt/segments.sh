# shellcheck shell=bash

# Color helpers wrap prompt escapes in non-printing markers.
__prompt_color() {
  local code="$1"
  printf '\[\e[%sm\]' "$code"
}

__prompt_reset() {
  printf '\[\e[0m\]'
}

# Exit segment hides success unless configured otherwise.
__prompt_exit_segment() {
  local status="$1"
  local ok_color fail_color show_zero
  ok_color="$(__prompt_config_get color_exit_ok 32)"
  fail_color="$(__prompt_config_get color_exit_fail 31)"
  show_zero="$(__prompt_config_get show_exit_zero false)"
  if (( status == 0 )); then
    if [[ "$show_zero" == "true" ]]; then
      printf '%s0%s' "$(__prompt_color "$ok_color")" "$(__prompt_reset)"
    fi
  else
    printf '%s%s%s' "$(__prompt_color "$fail_color")" "$status" "$(__prompt_reset)"
  fi
}

# User and host segments use bash prompt escapes.
__prompt_user_segment() {
  local color
  color="$(__prompt_config_get color_user 36)"
  printf '%s\u%s' "$(__prompt_color "$color")" "$(__prompt_reset)"
}

__prompt_host_segment() {
  local color
  color="$(__prompt_config_get color_host 35)"
  printf '%s\h%s' "$(__prompt_color "$color")" "$(__prompt_reset)"
}

# Path segment lets bash handle home shortening.
__prompt_path_segment() {
  local color
  color="$(__prompt_config_get color_path 34)"
  printf '%s\w%s' "$(__prompt_color "$color")" "$(__prompt_reset)"
}

# Git segment trims long branch names and falls back to short SHA.
__prompt_git_segment() {
  local color branch max
  color="$(__prompt_config_get color_git 33)"
  max="$(__prompt_config_get git_branch_max 24)"
  if ! command -v git >/dev/null 2>&1; then
    return 0
  fi
  branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" || return 0
  if [[ "$branch" == "HEAD" ]]; then
    branch="$(git rev-parse --short HEAD 2>/dev/null)" || return 0
  fi
  if (( ${#branch} > max )); then
    branch="${branch:0:max-1}~"
  fi
  printf '%s%s%s' "$(__prompt_color "$color")" "$branch" "$(__prompt_reset)"
}

# Time segment is opt-in through the order key.
__prompt_time_segment() {
  local color
  color="$(__prompt_config_get color_time 90)"
  printf '%s\t%s' "$(__prompt_color "$color")" "$(__prompt_reset)"
}

__prompt_segment() {
  local name="$1" status="$2"
  case "$name" in
    exit) __prompt_exit_segment "$status" ;;
    user) __prompt_user_segment ;;
    host) __prompt_host_segment ;;
    path) __prompt_path_segment ;;
    git) __prompt_git_segment ;;
    time) __prompt_time_segment ;;
  esac
}
