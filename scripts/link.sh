#!/usr/bin/env bash
# Symlink every skill in skills/<category>/<name> into each agent skills dir, and
# every subagent in skills/<category>/<name>/subagents/*.md into the sibling
# agents dir (~/.claude/skills -> ~/.claude/agents).
# Safe to re-run: existing symlinks are refreshed, real files and directories are left alone.
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
targets=("${@:-$HOME/.claude/skills}")

link_into() {
  local source="$1" dest="$2"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    echo "skip  $dest (real file or directory, move or delete it first)"
    return
  fi
  ln -sfn "$source" "$dest"
  echo "link  $dest -> $source"
}

prune_dead_links() {
  for link in "$1"/*; do
    if [ -L "$link" ] && [[ "$(readlink "$link")" == "$repo"/* ]] && [ ! -e "$link" ]; then
      rm "$link"; echo "prune $link"
    fi
  done
}

for target in "${targets[@]}"; do
  mkdir -p "$target"
  for skill in "$repo"/skills/*/*/; do
    link_into "${skill%/}" "$target/$(basename "$skill")"
  done
  prune_dead_links "$target"

  agents_dir="$(dirname "$target")/agents"
  mkdir -p "$agents_dir"
  for agent in "$repo"/skills/*/*/subagents/*.md; do
    [ -e "$agent" ] || continue
    link_into "$agent" "$agents_dir/$(basename "$agent")"
  done
  prune_dead_links "$agents_dir"
done
