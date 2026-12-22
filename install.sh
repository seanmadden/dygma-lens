#!/bin/sh
# Installs dygma-lens for the current user and starts it.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
install -Dm755 "$here/dygma-lens" "$HOME/.local/bin/dygma-lens"
install -Dm644 "$here/dygma-lens.service" "$config/systemd/user/dygma-lens.service"
[ -e "$config/dygma-lens/config.toml" ] ||
  install -Dm644 "$here/config.example.toml" "$config/dygma-lens/config.toml"
systemctl --user daemon-reload
systemctl --user enable dygma-lens.service
systemctl --user restart dygma-lens.service
echo "dygma-lens is running. Change layers on the keyboard to see it."
