#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
BW_SESSION="$(bw_session)"
export BW_SESSION
exec fnox exec -- "$@"
