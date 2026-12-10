#!/usr/bin/env bash
# Apply the Rex theme. The other Rex settings are declared in mise.macos.toml
# ([bootstrap.settings.macos.defaults."com.superlogical.rex"]); the theme is
# binary plist data, which mise can't declare.
#
# Rex must be quit first, or it may overwrite these values when it exits.
set -euo pipefail

domain="com.superlogical.rex"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

theme_id="custom-E0B95551-071A-4737-B155-8B619D648D1E"
themes_hex="$(xxd -p "$script_dir/custom-themes.json" | tr -d '\n')"
# Skip when Rex already has this theme (and can stay open). Rex re-serializes
# the JSON, so compare it parsed rather than byte for byte. plutil can't
# address the key because its name contains a dot, hence Python.
theme_applied() {
	[ "$(defaults read "$domain" Workspace.darkThemeID 2>/dev/null || true)" = "$theme_id" ] &&
		defaults export "$domain" - 2>/dev/null | /usr/bin/python3 -I -c '
import json, plistlib, sys
current = plistlib.loads(sys.stdin.buffer.read()).get("Workspace.customThemes", b"")
with open(sys.argv[1], "rb") as f:
    sys.exit(0 if current and json.loads(current) == json.load(f) else 1)
' "$script_dir/custom-themes.json" 2>/dev/null
}
if theme_applied; then
	echo "Rex theme already applied"
	exit 0
fi

if pgrep -xq Rex; then
	echo "Rex is running; quit it and run this again to apply settings" >&2
	exit 1
fi

# Theme: One Half Dark, imported from Ghostty. custom-themes.json is Rex's own
# export of Workspace.customThemes; darkThemeID points at the id inside it.
defaults write "$domain" Workspace.customThemes -data "$themes_hex"
defaults write "$domain" Workspace.darkThemeID -string "$theme_id"

echo "Applied the Rex theme"
