#!/bin/bash

set -euo pipefail

plugin_dir="$HOME/.config/tmux/plugins"

for plugin in tmux-resurrect tmux-continuum; do
  if [[ -d $plugin_dir/$plugin ]]; then
    continue
  fi
  git clone --depth 1 "https://github.com/tmux-plugins/${plugin}" "$plugin_dir/$plugin"
done

echo "✅ box: tmux plugins installed"
