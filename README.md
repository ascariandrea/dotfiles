# dotfiles

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/ascariandrea/dotfiles/master/install.sh | bash
```

Or, if already cloned:

```sh
./install.sh
```

## tmux theme

Set `TMUX_THEME` to `tokyonight` (default), `catppuccin`, `gruvbox` or `nord`.

To switch in a running tmux server, then reload with `prefix` + `r`:

```sh
tmux set-environment -g TMUX_THEME gruvbox
```

To keep it, export it in the shell that starts the tmux server:

```sh
export TMUX_THEME=gruvbox
```

## Agent skills

`agents/skills/` holds skills for opencode and Claude Code. `install.sh` symlinks
each one into `~/.config/opencode/skills/` (canonical) and `~/.claude/skills/`,
so edits made through either path land in this repo.

The skills are generic: per-machine values and secrets live in `~/.env`
(template: [`env.example`](env.example), `chmod 600`, never committed). Each
skill sources it itself (`set -a; . ~/.env; set +a`). `.zshrc` exports only the
keys listed in `env.example` that interactive tooling needs, and reads each one
with a `sed` against `~/.env` so no value ends up in the repo.

Note that OpenCode's background MCP service does **not** inherit shell exports:
an MCP that needs a `~/.env` secret reads it itself (e.g. the bottegavisiva
read-only email MCP runs the same `sed` through its `passwordCommand`). The
`.zshrc` export exists for interactive CLI use only.
