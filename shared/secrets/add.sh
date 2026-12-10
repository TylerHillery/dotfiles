#!/usr/bin/env bash
# mise run secrets:add NAME [--generate] [--username USER] [--uri URL]...
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

name="" username="" generate=false uris=()
while [ $# -gt 0 ]; do
	case "$1" in
	--generate) generate=true ;;
	--username) username="${2:?--username needs a value}" && shift ;;
	--uri) uris+=("${2:?--uri needs a value}") && shift ;;
	-*) die "Unknown option $1" ;;
	*)
		[ -z "$name" ] || die "Only one NAME, please"
		name="$1"
		;;
	esac
	shift
done
[ -n "$name" ] || die "Usage: mise run secrets:add NAME [--generate] [--username USER] [--uri URL]..."
case "$name" in */*) die "Item names can't contain / (fnox reads NAME/field)" ;; esac

BW_SESSION="$(bw_session)"
export BW_SESSION

if $generate; then
	SECRET_VALUE="$(generate_secret)"
else
	read -rsp "Value for $name (hidden): " SECRET_VALUE
	echo
	read -rsp "Again: " confirm
	echo
	[ "$SECRET_VALUE" = "$confirm" ] || die "Values didn't match"
	unset confirm
fi
[ -n "$SECRET_VALUE" ] || die "Empty value"
export SECRET_VALUE

bw_upsert_login "$name" "$username" ${uris[@]+"${uris[@]}"}
