#!/usr/bin/env bash
# Item: opencode-<host>-server, <host> = Tailscale name. --rotate makes a new password.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

rotate=false
[ "${1:-}" = "--rotate" ] && rotate=true
password_file="$HOME/.config/opencode/server-password"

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
item_json="$(bw list items --search "$item" | jq -c '[.[] | select(.name == env.ITEM_NAME)] | if length == 1 then .[0] else {} end')"
existing="$(jq -r '.login.password // ""' <<<"$item_json")"
saved_uri="$(jq -r '.login.uris[0].uri // ""' <<<"$item_json")"
unset item_json

if ! $rotate && [ -n "$existing" ]; then
	SECRET_VALUE="$existing"
	echo "Using the existing Bitwarden item \"$item\""
else
	SECRET_VALUE="$(generate_secret)"
	export SECRET_VALUE
	# Keep an existing item's URLs (WSL's is the Caddy hostname, not ts.net).
	[ -n "$existing" ] && uris=()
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
echo "Phone: log in to ${saved_uri:-${uris[0]:-this machine}} with the Bitwarden item \"$item\" (username opencode)."
