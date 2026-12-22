#!/usr/bin/env bash
# Agent tooling only (skills + agent-delegate), for macOS and Linux. Touches nothing else: no shell, git or tmux
# config, no sudo. Safe to rerun.
#
#   agents/install.sh                  every skill in agents/skills/ + agent-delegate
#   agents/install.sh SKILL [SKILL...] only these skills + agent-delegate
#
# Everything is symlinked, so edits land in this repo. A real file or folder in the way is moved to
# ~/.local/state/dotfiles-backup/<stamp>/ first (outside the skills folders, where it would load as a duplicate).
set -euo pipefail
AGENTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.local/state/dotfiles-backup/agents-$(date +%Y%m%d%H%M%S)"

link() { # link <target> <destination>
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    local saved="$BACKUP/${2#"$HOME"/}"
    mkdir -p "$(dirname "$saved")"
    mv "$2" "$saved"
    echo "backed up $2 -> $saved"
  fi
  mkdir -p "$(dirname "$2")"
  ln -sfn "$1" "$2"
}

command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }
if ! python3 -I -c 'import yaml' 2>/dev/null && ! command -v uv >/dev/null; then
  echo "agent-delegate needs PyYAML for python3 (python3-pyyaml) or uv" >&2
  exit 1
fi

if [ $# -eq 0 ]; then
  for s in "$AGENTS"/skills/*/; do set -- "$@" "$(basename "$s")"; done
fi
for n in "$@"; do
  [ -f "$AGENTS/skills/$n/SKILL.md" ] || { echo "unknown skill: $n" >&2; exit 1; }
done
# opencode's folder is canonical; ~/.claude/skills points at it
for n in "$@"; do
  link "$AGENTS/skills/$n" "$HOME/.config/opencode/skills/$n"
  link "../../.config/opencode/skills/$n" "$HOME/.claude/skills/$n"
done

link "$AGENTS/agent-delegate/edit-guard" "$HOME/.local/share/agent-delegate/edit-guard"
link "$AGENTS/agent-delegate/hooks" "$HOME/.local/share/agent-delegate/hooks"
link "$AGENTS/agent-delegate/agent-delegate" "$HOME/.local/bin/agent-delegate"

# The project list is per machine (paths, clients, extra limits) and never committed: seeded once.
conf="$HOME/.config/agent-delegate/projects.yaml"
if [ ! -f "$conf" ]; then
  mkdir -p "$(dirname "$conf")"
  cp "$AGENTS/agent-delegate/projects.example.yaml" "$conf"
  echo "edit $conf, then run: agent-delegate agents"
fi
"$HOME/.local/bin/agent-delegate" agents
