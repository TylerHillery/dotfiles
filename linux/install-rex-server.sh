#!/usr/bin/env bash
# Install a personal Rex server (https://www.superlogical.com/rex) so Rex for
# Mac can connect to this machine with `ssh://<host>` (Settings > Remote Hosts).
# Linux has no Rex app yet; this is the server only.
set -euo pipefail

if ! command -v rex >/dev/null 2>&1; then
	echo "Installing Rex (adds the Rex package repo; needs sudo)..."
	curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh
else
	echo "Rex already installed ($(rex version 2>/dev/null | head -n 1)); re-run the installer to upgrade"
fi

if ! systemctl --user status >/dev/null 2>&1; then
	echo "systemd user services are not available. In WSL, run mise run bootstrap:wsl-conf, then wsl --shutdown from PowerShell." >&2
	exit 1
fi

# Start the personal server at boot.
rex server install

# Keep it (and its sessions) running while no one is logged in.
if [ "$(loginctl show-user "$USER" --property=Linger --value 2>/dev/null)" != "yes" ]; then
	sudo loginctl enable-linger "$USER"
fi

rex server status
