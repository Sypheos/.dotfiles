#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
kanata_dir="${XDG_CONFIG_HOME:-$HOME/.config}/kanata"
kanata_file="$kanata_dir/kanata.kbd"
umbriel_dir="${XDG_CONFIG_HOME:-$HOME/.config}/umbriel"
umbriel_file="$umbriel_dir/config.toml"
service_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
timestamp="$(date +%Y%m%d%H%M%S)"

if ! command -v kanata >/dev/null 2>&1; then
  printf '%s\n' 'kanata is required. Install it with your package manager, then rerun this script.' >&2
  exit 1
fi

mkdir -p "$kanata_dir" "$umbriel_dir" "$service_dir"

if [[ -e "$kanata_file" && ! -L "$kanata_file" ]]; then
  cp -p "$kanata_file" "$kanata_file.backup.$timestamp"
fi
ln -sfn "$root/linux/kanata.kbd" "$kanata_file"

if [[ -e "$umbriel_file" && ! -L "$umbriel_file" ]]; then
  cp -p "$umbriel_file" "$umbriel_file.backup.$timestamp"
fi
ln -sfn "$root/linux/umbriel.toml" "$umbriel_file"

cat > "$service_dir/kanata.service" <<EOF
[Unit]
Description=Unified keyboard layout
After=graphical-session.target

[Service]
ExecStart=$(command -v kanata) --cfg $kanata_file
Restart=on-failure

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now kanata.service
printf 'Kanata and Umbriel configurations linked.\n'
