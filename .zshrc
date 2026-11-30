export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="agnoster"

plugins=(git docker)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
alias jup="./bin/up.sh"
alias jup-staging="./bin/up-staging.sh"

# PATH

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# GO
export PATH=$PATH:/usr/local/go/bin

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# fnm
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# direnv
eval "$(direnv hook zsh)"

# zsh syntax highlighting
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# allow execution of Zsh from VSCode
[[ "$TERM_PROGRAM" == "vscode" ]] && . "$(code --locate-shell-integration-path zsh)"

autoload -U +X bashcompinit && bashcompinit

# Secrets sourced from ~/.env (never stored in this file): each key is read with
# a sed so the value stays out of the repo and out of git history. Only keys
# listed in env.example are exported here; skills still source ~/.env themselves
# (`set -a; . ~/.env; set +a`) when they run.
export CLOUDFLARE_API_TOKEN="$(sed -n 's/^CLOUDFLARE_API_TOKEN=//p' ~/.env | tr -d "\"'" | tail -1)"

# bottegavisiva.it mailbox (info@bottegavisiva.it, SiteGround app password) -
# read-only IMAP email MCP. OpenCode's background MCP service does not inherit
# shell exports, so that MCP config reads the same key through a
# `passwordCommand` running this same sed against ~/.env; the export below is for
# interactive CLI use only (e.g. `node .../dist/index.js accounts test bottegavisiva`).
export BOTTEGAVISIVA_IMAP_PASSWORD="$(sed -n 's/^BOTTEGAVISIVA_IMAP_PASSWORD=//p' ~/.env | tr -d "\"'" | tail -1)"
