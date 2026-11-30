# shellcheck shell=bash
# shellcheck disable=SC2034
# Colour palettes, selected by the TMUX_THEME environment variable.
# Unset or unknown values use tokyonight.
case "${TMUX_THEME:-}" in
catppuccin)
	THEME_BG="#1e1e2e"
	THEME_FG="#cdd6f4"
	THEME_ACCENT="#89b4fa"
	THEME_ACCENT_ALT="#cba6f7"
	THEME_CYAN="#89dceb"
	THEME_GREEN="#a6e3a1"
	THEME_SURFACE="#313244"
	THEME_MUTED="#45475a"
	THEME_DARK="#11111b"
	THEME_SELECTION="#585b70"
	;;
gruvbox)
	THEME_BG="#282828"
	THEME_FG="#ebdbb2"
	THEME_ACCENT="#fabd2f"
	THEME_ACCENT_ALT="#d3869b"
	THEME_CYAN="#8ec07c"
	THEME_GREEN="#b8bb26"
	THEME_SURFACE="#3c3836"
	THEME_MUTED="#504945"
	THEME_DARK="#1d2021"
	THEME_SELECTION="#665c54"
	;;
nord)
	THEME_BG="#2e3440"
	THEME_FG="#d8dee9"
	THEME_ACCENT="#81a1c1"
	THEME_ACCENT_ALT="#b48ead"
	THEME_CYAN="#88c0d0"
	THEME_GREEN="#a3be8c"
	THEME_SURFACE="#3b4252"
	THEME_MUTED="#4c566a"
	THEME_DARK="#242933"
	THEME_SELECTION="#434c5e"
	;;
# tokyonight
*)
	THEME_BG="#1a1b26"
	THEME_FG="#c0caf5"
	THEME_ACCENT="#7aa2f7"
	THEME_ACCENT_ALT="#bb9af7"
	THEME_CYAN="#7dcfff"
	THEME_GREEN="#9ece6a"
	THEME_SURFACE="#292e42"
	THEME_MUTED="#3b4261"
	THEME_DARK="#15161e"
	THEME_SELECTION="#283457"
	;;
esac
