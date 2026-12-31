# shell-prompt-kit

Modular bash prompt with configurable exit code, user, path, and git branch segments.
The prompt is rendered by a `PROMPT_COMMAND` hook and reads `prompt/config.json`.
Set `PROMPT_CONFIG` to use another JSON file.

Segments are opt-in through the `order` key in the config.

## Install

```sh
git clone https://github.com/pac4321/shell-prompt-kit.git ~/.config/shell-prompt
printf '\nPROMPT_ROOT="$HOME/.config/shell-prompt"\nsource "$PROMPT_ROOT/.bashrc"\n' >> ~/.bashrc
```

## Check

```sh
bash tests/run.sh
```
