# shellcheck shell=bash

PROMPT_ROOT="${PROMPT_ROOT:-$HOME/.config/shell-prompt}"

if [[ -r "$PROMPT_ROOT/prompt/segments.sh" ]]; then
  # shellcheck source=/dev/null
  source "$PROMPT_ROOT/prompt/segments.sh"
fi

if [[ -r "$PROMPT_ROOT/prompt/render.sh" ]]; then
  # shellcheck source=/dev/null
  source "$PROMPT_ROOT/prompt/render.sh"
fi
