#!/usr/bin/env bash
set -euo pipefail

if ! command -v systemctl >/dev/null 2>&1; then
	echo "systemctl not found; cannot install user service"
	exit 1
fi

if ! systemctl --user status >/dev/null 2>&1; then
	echo "systemd user services are not available. In WSL, run mise run bootstrap:wsl-conf, then wsl --shutdown from PowerShell."
	exit 1
fi

# The unit is linked into ~/.config/systemd/user by mise.linux.toml [dotfiles].
if [ ! -e "$HOME/.config/systemd/user/opencode-server.service" ]; then
	echo "opencode-server.service isn't linked yet; run mise dot apply first" >&2
	exit 1
fi

systemctl --user daemon-reload
systemctl --user enable --now opencode-server.service

echo "OpenCode server is running on http://127.0.0.1:4096"
echo "Expose it over Tailscale with:"
echo "  tailscale serve --bg --https=443 http://127.0.0.1:4096"
echo "If that is denied, run once:"
echo "  sudo tailscale set --operator=$USER"
