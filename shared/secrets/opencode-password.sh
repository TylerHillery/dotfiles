#!/usr/bin/env bash
# Give this machine's OpenCode server a fixed password from Bitwarden, so the
# phone app can log in with the saved Bitwarden item. One item per machine,
# named opencode-<host>-server (like opencode-badger-server), where <host> is
# the machine's Tailscale name. An existing item's password is reused; the
# item is created the first time.
#
# Writes it to ~/.config/opencode/server-password (mode 600, not in the repo),
# which ~/.local/bin/opencode-server reads at start, then restarts the server.
#   mise run opencode:password            # use (or create) this machine's item
#   mise run opencode:password --rotate   # generate a new password
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

rotate=false
[ "${1:-}" = "--rotate" ] && rotate=true
password_file="$HOME/.config/opencode/server-password"

# The App Store Tailscale's CLI is inside the app on macOS.
ts="$(command -v tailscale || true)"
[ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ] && ts=/Applications/Tailscale.app/Contents/MacOS/Tailscale
dns_name=""
[ -n "$ts" ] && dns_name="$("$ts" status --json 2>/dev/null | jq -r '.Self.DNSName // empty' | sed 's/\.$//')"
if [ -n "$dns_name" ]; then
	host="${dns_name%%.*}"
else
	host="$(hostname -s | tr '[:upper:]' '[:lower:]')"
fi
item="opencode-$host-server"
uris=()
[ -n "$dns_name" ] && uris+=("https://$dns_name")

BW_SESSION="$(bw_session)"
export BW_SESSION
bw sync >/dev/null

export ITEM_NAME="$item"
existing="$(bw list items --search "$item" | jq -r '[.[] | select(.name == env.ITEM_NAME)] | if length == 1 then .[0].login.password // "" else "" end')"

if ! $rotate && [ -n "$existing" ]; then
	SECRET_VALUE="$existing"
	echo "Using the existing Bitwarden item \"$item\""
else
	SECRET_VALUE="$(generate_secret)"
	export SECRET_VALUE
	bw_upsert_login "$item" opencode ${uris[@]+"${uris[@]}"}
fi
unset existing

mkdir -p "$(dirname "$password_file")"
(umask 077 && printf '%s' "$SECRET_VALUE" >"$password_file")
chmod 600 "$password_file"
unset SECRET_VALUE
echo "Wrote $password_file"

case "$(uname -s)" in
Darwin) launchctl kickstart -k "gui/$(id -u)/dev.mise.opencode-server" && echo "Restarted the OpenCode server" ;;
Linux) systemctl --user restart dev.mise.opencode-server && echo "Restarted the OpenCode server" ;;
esac
echo "Phone: log in to ${uris[0]:-this machine} with the Bitwarden item \"$item\" (username opencode)."
