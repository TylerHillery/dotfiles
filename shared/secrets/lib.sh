# shellcheck shell=bash
# Bitwarden helpers for the secrets:* and bw:* mise tasks. Sourced, not run.
#
# Same pattern as the homelab repo: the Bitwarden session from `bw unlock` is
# cached encrypted with your age key (fnox's age provider), so you type the
# master password once per session instead of once per command. Secret values
# only ever travel through environment variables and pipes, never command-line
# arguments, so they don't show up in process listings or shell history.

age_file="$HOME/.config/fnox/age.txt"
local_config="$HOME/.config/dotfiles/fnox.local.toml"

die() {
	echo "$*" >&2
	exit 1
}

require_login() {
	command -v bw >/dev/null || die "bw not found; it's in mise.toml [tools] (bitwarden)"
	if [ "$(bw status | jq -r .status)" = "unauthenticated" ]; then
		die "Bitwarden CLI isn't logged in. Run: bw login"
	fi
}

# Makes sure this machine has an age key and the local fnox config that holds
# the encrypted session. An existing ~/.config/fnox/age.txt is kept. Otherwise
# the key comes from the Bitwarden item fnox-age (the homelab's shared key,
# found in its password, notes or a custom field), or, if that has none, a new
# key is made here; the key only protects the cached session, which unlocking
# again replaces, so a per-machine key is fine too. Needs BW_SESSION.
install_age_key() {
	mkdir -p "$(dirname "$age_file")"
	install -d -m 700 "$(dirname "$local_config")"
	if [ ! -e "$age_file" ]; then
		local tmp
		tmp="$(umask 077 && mktemp "$age_file.XXXXXX")"
		bw sync >/dev/null 2>&1 || true
		bw get item fnox-age 2>/dev/null | jq -r '
			[.login.password, .notes, (.fields // [] | .[].value)]
			| map(select(type == "string") | scan("AGE-SECRET-KEY-(?:PQ-)?1[0-9A-Z]+"))
			| first // empty' >"$tmp" || true
		if [ -s "$tmp" ] && age-keygen -y "$tmp" >/dev/null 2>&1; then
			mv "$tmp" "$age_file"
			echo "Installed the shared age key from the Bitwarden item fnox-age" >&2
		else
			rm -f "$tmp"
			# Classic X25519 key; age 1.4 defaults to post-quantum keys.
			(umask 077 && age-keygen -pq=false -o "$age_file" 2>/dev/null)
			echo "No age key in the Bitwarden item fnox-age; created one for this machine at $age_file" >&2
		fi
	fi
	chmod 600 "$age_file"
	age-keygen -y "$age_file" >/dev/null || die "$age_file isn't a valid age key"
	if [ ! -e "$local_config" ]; then
		(
			umask 077
			printf '%s\n' \
				'#:schema https://fnox.jdx.dev/schema.json' \
				'# Local only (not in the dotfiles repo). bw_session caches BW_SESSION here.' \
				'' \
				'[providers.age]' \
				'type = "age"' \
				"recipients = [\"$(age-keygen -y "$age_file")\"]" \
				'' \
				'[secrets]' >"$local_config"
		)
	fi
}

save_session() {
	[ -e "$local_config" ] || return 0
	printf '%s' "$1" | fnox -c "$local_config" set BW_SESSION --provider age >/dev/null
}

# Prints a working BW_SESSION: the cached one if it still unlocks the vault,
# otherwise it asks for the master password once and caches the new session.
bw_session() {
	require_login
	local session=""
	if [ -e "$local_config" ]; then
		session="$(fnox -c "$local_config" get BW_SESSION 2>/dev/null || true)"
	fi
	if [ -n "$session" ] && [ "$(BW_SESSION="$session" bw status | jq -r .status)" = "unlocked" ]; then
		printf '%s' "$session"
		return
	fi
	echo "Unlocking Bitwarden..." >&2
	session="$(bw unlock --raw)"
	[ -n "$session" ] || die "Unlock failed"
	BW_SESSION="$session" install_age_key
	save_session "$session"
	printf '%s' "$session"
}

# bw_upsert_login NAME [USERNAME [URI...]]
# Creates or updates the Bitwarden login item NAME with the password in
# $SECRET_VALUE (and the username and URIs, if given). Needs BW_SESSION.
bw_upsert_login() {
	local name="$1" username="${2:-}"
	shift 2 || shift $#
	local uris
	uris="$(printf '%s\n' "$@" | jq -R 'select(length > 0) | {match: null, uri: .}' | jq -s .)"
	export ITEM_NAME="$name" ITEM_USERNAME="$username" ITEM_URIS="$uris"

	bw sync >/dev/null
	local matches count
	matches="$(bw list items --search "$name" | jq -c '[.[] | select(.name == env.ITEM_NAME)]')"
	count="$(jq length <<<"$matches")"
	if [ "$count" -gt 1 ]; then
		die "Several Bitwarden items are named \"$name\"; rename or delete the extras first"
	elif [ "$count" -eq 1 ]; then
		jq '.[0]
			| .login.password = env.SECRET_VALUE
			| if env.ITEM_USERNAME != "" then .login.username = env.ITEM_USERNAME else . end
			| if (env.ITEM_URIS | fromjson | length) > 0 then .login.uris = (env.ITEM_URIS | fromjson) else . end' <<<"$matches" |
			bw encode | bw edit item "$(jq -r '.[0].id' <<<"$matches")" >/dev/null
		echo "Updated Bitwarden item \"$name\""
	else
		bw get template item | jq '
			.type = 1 | .name = env.ITEM_NAME | .notes = null
			| .login = {
				username: (if env.ITEM_USERNAME != "" then env.ITEM_USERNAME else null end),
				password: env.SECRET_VALUE,
				uris: (env.ITEM_URIS | fromjson),
				totp: null
			}' | bw encode | bw create item >/dev/null
		echo "Created Bitwarden item \"$name\""
	fi
	bw sync >/dev/null
}

generate_secret() {
	bw generate --uppercase --lowercase --number --length 32
}
