# shellcheck shell=bash
# The tmux-powerline default theme, recoloured. Select with TMUX_THEME.
case "${TMUX_THEME:-}" in #  background  foreground  accent    muted
catppuccin) read -r THEME_BG THEME_FG THEME_ACCENT THEME_MUTED <<<'#1e1e2e #cdd6f4 #89b4fa #45475a' ;;
gruvbox)    read -r THEME_BG THEME_FG THEME_ACCENT THEME_MUTED <<<'#282828 #ebdbb2 #fabd2f #504945' ;;
nord)       read -r THEME_BG THEME_FG THEME_ACCENT THEME_MUTED <<<'#2e3440 #d8dee9 #81a1c1 #4c566a' ;;
*)          read -r THEME_BG THEME_FG THEME_ACCENT THEME_MUTED <<<'#1a1b26 #c0caf5 #7aa2f7 #3b4261' ;; # tokyonight
esac

TMUX_POWERLINE_DEFAULT_BACKGROUND_COLOR=$THEME_BG
TMUX_POWERLINE_DEFAULT_FOREGROUND_COLOR=$THEME_FG
. "$TMUX_POWERLINE_DIR_THEMES/default.sh"

# Segments are "name background foreground [separator]".
__recolor() {
	local -n segments=$1
	local i name separator colors
	for i in "${!segments[@]}"; do
		read -r name _ _ separator <<<"${segments[i]}"
		case $name in
		tmux_session_info | date* | time) colors="$THEME_ACCENT $THEME_BG" ;;
		*) colors="$THEME_MUTED $THEME_FG" ;;
		esac
		segments[i]="$name $colors $separator"
	done
}
__recolor TMUX_POWERLINE_LEFT_STATUS_SEGMENTS
__recolor TMUX_POWERLINE_RIGHT_STATUS_SEGMENTS
