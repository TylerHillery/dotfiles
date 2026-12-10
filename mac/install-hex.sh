#!/usr/bin/env bash
# Install Hex dictation (https://anoma.ly/hex/) and its `hex` CLI with Homebrew.
# It isn't a brew-cask: package in mise.macos.toml because its tap publishes no
# API metadata, and mise needs Ruby 3 (macOS ships 2.6) to read the tap's cask
# file. Homebrew links `hex` from inside the app onto PATH.
set -euo pipefail

eval "$(/opt/homebrew/bin/brew shellenv)"

if brew list --cask hex >/dev/null 2>&1; then
	echo "Hex already installed; skipping"
	exit 0
fi

echo "Installing Hex..."
brew install --cask anomalyco/tap/hex
