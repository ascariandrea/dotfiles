# shellcheck shell=bash
# tmux-powerline user config. Unset options fall back to the plugin defaults.

# Two status lines: one for the window list, one for the left/right segments.
export TMUX_POWERLINE_STATUS_VISIBILITY="2"
# 0: windows on the first (upper) line, segments on the second.
export TMUX_POWERLINE_WINDOW_STATUS_LINE=0
# Left-align the window list.
export TMUX_POWERLINE_STATUS_JUSTIFICATION="left"
# Colour theme, loaded from the user themes directory.
export TMUX_POWERLINE_THEME="tokyonight"
export TMUX_POWERLINE_DIR_USER_THEMES="${XDG_CONFIG_HOME:-$HOME/.config}/tmux-powerline/themes"
