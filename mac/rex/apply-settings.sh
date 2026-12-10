#!/usr/bin/env bash
# Apply the Rex theme. The other Rex settings are declared in mise.macos.toml
# ([bootstrap.settings.macos.defaults."com.superlogical.rex"]); the theme is
# binary plist data, which mise can't declare.
#
# Rex must be quit first, or it may overwrite these values when it exits.
set -euo pipefail

domain="com.superlogical.rex"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if pgrep -xq Rex; then
	echo "Rex is running; quit it and run this again to apply settings" >&2
	exit 1
fi

# Theme: One Half Dark, imported from Ghostty. custom-themes.json is Rex's own
# export of Workspace.customThemes; darkThemeID points at the id inside it.
defaults write "$domain" Workspace.customThemes -data "$(xxd -p "$script_dir/custom-themes.json" | tr -d '\n')"
defaults write "$domain" Workspace.darkThemeID -string "custom-E0B95551-071A-4737-B155-8B619D648D1E"

echo "Applied the Rex theme"
