#!/usr/bin/env bash
# Applies the theme colours to the tmux options that tmux-powerline does not manage.
. "$(dirname "${BASH_SOURCE[0]}")/colors.sh"

tmux set -g pane-border-style "fg=$TMUX_THEME_MUTED"
tmux set -g pane-active-border-style "fg=$TMUX_THEME_ACCENT"
tmux set -g mode-style "bg=$TMUX_THEME_SELECTION,fg=$TMUX_THEME_FG"
tmux set -g menu-selected-style "bg=$TMUX_THEME_SELECTION,fg=$TMUX_THEME_FG"
tmux set -g display-panes-colour "$TMUX_THEME_MUTED"
tmux set -g display-panes-active-colour "$TMUX_THEME_ACCENT"
tmux set -g clock-mode-colour "$TMUX_THEME_ACCENT"
