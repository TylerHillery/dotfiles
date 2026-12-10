#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
bw_session >/dev/null
echo "Bitwarden unlocked"
