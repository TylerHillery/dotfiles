#!/usr/bin/env bash
# Install the Rex terminal (https://www.superlogical.com/rex) from its DMG.
# There is no Homebrew cask yet (and `brew "rex"` is an unrelated formula), so
# it can't be a brew-cask: package in mise.macos.toml.
set -euo pipefail

dmg_url="https://blob.superlogical.com/download/rex-app/stable/latest.dmg"

shopt -s nullglob
existing=(/Applications/Rex*.app)
if [ ${#existing[@]} -gt 0 ]; then
	echo "Rex already installed (${existing[0]}); skipping"
	exit 0
fi

echo "Installing Rex..."
temporary="$(mktemp -d)"
mountpoint="$temporary/mnt"
cleanup() {
	hdiutil detach "$mountpoint" -quiet 2>/dev/null || true
	rm -rf -- "$temporary"
}
trap cleanup EXIT

curl -fL --progress-bar -o "$temporary/rex.dmg" "$dmg_url"
mkdir -p "$mountpoint"
hdiutil attach "$temporary/rex.dmg" -nobrowse -readonly -quiet -mountpoint "$mountpoint"

apps=("$mountpoint"/*.app)
if [ ${#apps[@]} -ne 1 ]; then
	echo "Expected exactly one .app in the Rex DMG, found ${#apps[@]}" >&2
	exit 1
fi

ditto "${apps[0]}" "/Applications/$(basename "${apps[0]}")"
echo "Installed /Applications/$(basename "${apps[0]}")"
