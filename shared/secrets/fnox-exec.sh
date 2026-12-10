#!/usr/bin/env bash
# Run a command with the secrets fnox.toml names, read from Bitwarden.
#   mise run fnox:exec -- printenv OPENCODE_SERVER_PASSWORD
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
BW_SESSION="$(bw_session)"
export BW_SESSION
exec fnox exec -- "$@"
