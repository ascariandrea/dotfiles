# dotfiles

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/ascariandrea/dotfiles/master/install.sh | bash
```

Or, if already cloned:

```sh
./install.sh
```

## tmux colours

The status bar uses a Tokyo Night theme. Each colour is an environment variable;
unset ones keep the default.

| Variable | Default | Used for |
| --- | --- | --- |
| `TMUX_THEME_BG` | `#1a1b26` | status bar background |
| `TMUX_THEME_FG` | `#c0caf5` | default text |
| `TMUX_THEME_ACCENT` | `#7aa2f7` | session, active tab, date/time, active pane border |
| `TMUX_THEME_ACCENT_ALT` | `#bb9af7` | hostname |
| `TMUX_THEME_CYAN` | `#7dcfff` | weather, working directory text |
| `TMUX_THEME_GREEN` | `#9ece6a` | battery, git branch text |
| `TMUX_THEME_SURFACE` | `#292e42` | git branch and directory background |
| `TMUX_THEME_MUTED` | `#3b4261` | IP and load background, inactive pane border |
| `TMUX_THEME_DARK` | `#15161e` | text on bright blocks |
| `TMUX_THEME_SELECTION` | `#283457` | copy mode and menu selection |

Change a colour in a running tmux server, then reload with `prefix` + `r`:

```sh
tmux set-environment -g TMUX_THEME_ACCENT '#ff9e64'
```

Remove the override with `tmux set-environment -gu TMUX_THEME_ACCENT` and reload.
To keep an override, export it in the shell that starts the tmux server:

```sh
export TMUX_THEME_ACCENT='#ff9e64'
```

## Agent skills

`agents/skills/` holds skills for opencode and Claude Code. `install.sh` symlinks
each one into `~/.config/opencode/skills/` (canonical) and `~/.claude/skills/`,
so edits made through either path land in this repo.

The skills are generic: per-machine values and secrets live in `~/.env`
(template: [`env.example`](env.example), `chmod 600`, never committed). Each
skill sources it itself (`set -a; . ~/.env; set +a`); it is not exported from
`.zshrc`.
