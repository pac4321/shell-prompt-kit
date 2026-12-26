# shellcheck shell=bash

PROMPT_CONFIG="${PROMPT_CONFIG:-${PROMPT_ROOT:-$HOME/.config/shell-prompt}/prompt/config.json}"

# Read a string key from the flat JSON config with a fallback.
__prompt_config_get() {
  local key="$1" fallback="$2" value
  if [[ ! -r "$PROMPT_CONFIG" ]]; then
    printf '%s' "$fallback"
    return 0
  fi
  value="$(sed -n "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$PROMPT_CONFIG" | head -n 1)"
  if [[ -n "$value" ]]; then
    printf '%s' "$value"
  else
    printf '%s' "$fallback"
  fi
}

# Validate the config before building so an empty order fails cleanly.
__prompt_validate_config() {
  local order
  order="$(__prompt_config_get order '')"
  if [[ -z "$order" ]]; then
    printf 'prompt: config order is empty\n' >&2
    return 1
  fi
  return 0
}

__prompt_build() {
  local status="$1" order separator symbol segment out rendered
  local -a parts
  __prompt_validate_config || return 0
  order="$(__prompt_config_get order 'exit,user,path,git')"
  separator="$(__prompt_config_get separator ' ')"
  symbol="$(__prompt_config_get prompt_symbol '$')"
  out=""
  IFS=',' read -r -a parts <<< "$order"
  for segment in "${parts[@]}"; do
    rendered="$(__prompt_segment "$segment" "$status")"
    if [[ -n "$rendered" ]]; then
      if [[ -n "$out" ]]; then
        out+="$separator"
      fi
      out+="$rendered"
    fi
  done
  PS1="${out}${separator}${symbol} "
}

__prompt_update() {
  local status=$?
  __prompt_build "$status"
}

case "${PROMPT_COMMAND:-}" in
  *__prompt_update*) ;;
  "") PROMPT_COMMAND="__prompt_update" ;;
  *) PROMPT_COMMAND="__prompt_update; $PROMPT_COMMAND" ;;
esac

PS2='> '
