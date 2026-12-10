#!/usr/bin/env bash
# Unlock Bitwarden once and cache the session (age-encrypted), so the other
# secrets tasks don't ask for the master password again until it's locked.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
bw_session >/dev/null
echo "Bitwarden unlocked"
