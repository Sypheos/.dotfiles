#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
karabiner_dir="$HOME/.config/karabiner"

mkdir -p "$karabiner_dir"
if [[ -e "$karabiner_dir/karabiner.json" && ! -L "$karabiner_dir/karabiner.json" ]]; then
  cp -p "$karabiner_dir/karabiner.json" "$karabiner_dir/karabiner.json.backup.$(date +%Y%m%d%H%M%S)"
fi
ln -sfn "$root/macos/karabiner.json" "$karabiner_dir/karabiner.json"
ln -sfn "$root/macos/aerospace.toml" "$HOME/.aerospace.toml"

printf '%s\n' 'Keyboard configurations linked. Grant Karabiner and AeroSpace Accessibility/Input Monitoring permissions if prompted.'
