#!/usr/bin/env bash
# Applies the theme colours to the tmux options that tmux-powerline does not manage.
. "$(dirname "${BASH_SOURCE[0]}")/colors.sh"

tmux set -g pane-border-style "fg=$THEME_MUTED"
tmux set -g pane-active-border-style "fg=$THEME_ACCENT"
tmux set -g mode-style "bg=$THEME_SELECTION,fg=$THEME_FG"
tmux set -g menu-selected-style "bg=$THEME_SELECTION,fg=$THEME_FG"
tmux set -g display-panes-colour "$THEME_MUTED"
tmux set -g display-panes-active-colour "$THEME_ACCENT"
tmux set -g clock-mode-colour "$THEME_ACCENT"
