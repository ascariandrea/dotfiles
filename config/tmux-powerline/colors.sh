# shellcheck shell=bash
# Tokyo Night defaults. Set any TMUX_THEME_* variable in the environment to override.
: "${TMUX_THEME_BG:=#1a1b26}" # status bar background
: "${TMUX_THEME_FG:=#c0caf5}" # default text
: "${TMUX_THEME_ACCENT:=#7aa2f7}" # session, active tab, date/time, active pane border
: "${TMUX_THEME_ACCENT_ALT:=#bb9af7}" # hostname
: "${TMUX_THEME_CYAN:=#7dcfff}" # weather, working directory text
: "${TMUX_THEME_GREEN:=#9ece6a}" # battery, git branch text
: "${TMUX_THEME_SURFACE:=#292e42}" # git branch and directory background
: "${TMUX_THEME_MUTED:=#3b4261}" # IP and load background, inactive pane border
: "${TMUX_THEME_DARK:=#15161e}" # text on bright blocks
: "${TMUX_THEME_SELECTION:=#283457}" # copy mode and menu selection
