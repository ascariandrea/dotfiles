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
skill sources it itself (`set -a; . ~/.env; set +a`); it is not exported from
`.zshrc`.
