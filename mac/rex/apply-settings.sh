#!/usr/bin/env bash
# Apply Rex app settings that init.lua can't set yet.
#
# Rex stores its Settings window in ~/Library/Preferences/com.superlogical.rex.plist.
# `rex.set` in init.lua only knows resume rules today; once Rex supports these
# settings there, move them into init.lua and delete this script.
#
# Rex must be quit first, or it may overwrite these values when it exits.
set -euo pipefail

domain="com.superlogical.rex"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if pgrep -xq Rex; then
	echo "Rex is running; quit it and run this again to apply settings" >&2
	exit 1
fi

# Terminal
defaults write "$domain" Workspace.terminalFontName -string "JetBrainsMono Nerd Font Mono"
defaults write "$domain" Workspace.terminalFontPointSize -float 16
defaults write "$domain" Workspace.terminalCopyOnSelect -bool true
defaults write "$domain" Workspace.terminalCursorBlinkIntervalMilliseconds -int 0
defaults write "$domain" Workspace.terminalAllowsLigatures -bool false

# Panes: compact spacing, no headers
defaults write "$domain" Workspace.paneDensity -string compact
defaults write "$domain" Workspace.paneHeaderVisibility -string never
defaults write "$domain" Workspace.showsPaneHeaders -bool false

# Theme: One Half Dark, imported from Ghostty. custom-themes.json is Rex's own
# export of Workspace.customThemes; darkThemeID points at the id inside it.
defaults write "$domain" Workspace.customThemes -data "$(xxd -p "$script_dir/custom-themes.json" | tr -d '\n')"
defaults write "$domain" Workspace.darkThemeID -string "custom-E0B95551-071A-4737-B155-8B619D648D1E"

echo "Applied Rex settings"
