#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/kanata"
config_file="$config_dir/kanata.kbd"
service_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

if ! command -v kanata >/dev/null 2>&1; then
  printf '%s\n' 'kanata is required. Install it with your Arch package manager or AUR helper, then rerun this script.' >&2
  exit 1
fi

mkdir -p "$config_dir" "$service_dir"
if [[ -e "$config_file" && ! -L "$config_file" ]]; then
  cp -p "$config_file" "$config_file.backup.$(date +%Y%m%d%H%M%S)"
fi
ln -sfn "$root/linux/kanata.kbd" "$config_file"

cat > "$service_dir/kanata.service" <<EOF
[Unit]
Description=Unified keyboard layout
After=graphical-session.target

[Service]
ExecStart=$(command -v kanata) --cfg $config_file
Restart=on-failure

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now kanata.service
printf 'Kanata is active. Import linux/kde-shortcuts.md in KDE System Settings.\n'
