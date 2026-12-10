#!/usr/bin/env bash
# Install a personal Rex server (https://www.superlogical.com/rex) that listens
# on this machine's existing Tailscale connection (`tailnet://`), like the
# Windows setup, so Rex for Mac connects directly instead of through
# Tailscale SSH. Rex asks tailscaled who each caller is; only your own
# Tailscale user gets in. Linux has no Rex app yet; this is the server only.
set -euo pipefail

port=7297 # must match linux/systemd/user/rex.service.d/tailnet.conf

if ! command -v tailscale >/dev/null 2>&1 || ! tailscale status >/dev/null 2>&1; then
	echo "Tailscale isn't installed or connected; run mise run bootstrap:tailscale first" >&2
	exit 1
fi

if ! systemctl --user status >/dev/null 2>&1; then
	echo "systemd user services are not available. In WSL, run mise run bootstrap:wsl-conf, then wsl --shutdown from PowerShell." >&2
	exit 1
fi

if ! command -v rex >/dev/null 2>&1; then
	echo "Installing Rex (adds the Rex package repo; needs sudo)..."
	curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh
else
	echo "Rex already installed ($(rex version 2>/dev/null | head -n 1)); re-run the installer to upgrade"
fi

# Starts at boot (rex.socket + lingering). On Linux this takes no server
# flags; those go in a systemd drop-in instead.
rex server install

# The tailnet drop-in is linked into ~/.config/systemd/user/rex.service.d by
# mise.linux.toml [dotfiles].
if [ ! -e "$HOME/.config/systemd/user/rex.service.d/tailnet.conf" ]; then
	echo "The Rex tailnet drop-in isn't linked yet; run mise dot apply first" >&2
	exit 1
fi
systemctl --user daemon-reload

if ! rex server status 2>/dev/null | grep -q '^listener: tailnet'; then
	cat <<EOF

The running server was started without the tailnet listener. Restart it to
pick up the drop-in. This ends the shells in its sessions; session restore
brings the sessions back:
  systemctl --user restart rex.service && rex server status
EOF
fi

rex server status

dns_name="$(tailscale status --json | jq -r '.Self.DNSName' 2>/dev/null | sed 's/\.$//')"
cat <<EOF

On the Mac: Rex > Settings > Remote Hosts, and set this host's URL to
  http://${dns_name:-<host>.<tailnet>.ts.net}:$port
(replacing any ssh:// URL).
EOF
