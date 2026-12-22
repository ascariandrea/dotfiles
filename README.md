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

`agents/skills/` holds skills for opencode and Claude Code. `agents/install.sh` symlinks
each one into `~/.config/opencode/skills/` (canonical) and `~/.claude/skills/`,
so edits made through either path land in this repo.

The skills are generic: per-machine values and secrets live in `~/.env`
(template: [`env.example`](env.example), `chmod 600`, never committed). Each
skill sources it itself (`set -a; . ~/.env; set +a`); it is not exported from
`.zshrc`.

## agent-delegate

Hands a task to an agent session running in another project folder (`agent-delegate --help`).
`agents/install.sh` installs it together with the skills. Unlike `install.sh` (Fedora, whole
machine) it works on macOS and Linux, needs no sudo and touches only agent files:

```sh
agents/install.sh                 # all skills + agent-delegate
agents/install.sh agent-delegate  # only that skill + agent-delegate
```

Projects and per-machine limits live in `~/.config/agent-delegate/projects.yaml`, seeded from
[`projects.example.yaml`](agents/agent-delegate/projects.example.yaml) and never committed.
