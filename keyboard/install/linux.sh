#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
umbriel_dir="${XDG_CONFIG_HOME:-$HOME/.config}/umbriel"
umbriel_file="$umbriel_dir/config.toml"
timestamp="$(date +%Y%m%d%H%M%S)"

mkdir -p "$umbriel_dir"

if [[ -e "$umbriel_file" && ! -L "$umbriel_file" ]]; then
  cp -p "$umbriel_file" "$umbriel_file.backup.$timestamp"
fi
ln -sfn "$root/linux/umbriel.toml" "$umbriel_file"

printf 'Umbriel configuration linked.\n'
