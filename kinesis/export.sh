#!/usr/bin/env bash
# Back up the Kinesis Advantage360 Pro keymap from the keyboard over USB.
#
# Clique stores the keymap on the keyboard only and has no export, but it
# speaks ZMK Studio's RPC protocol, so this reads the same data with
# zmk-studio-api (https://github.com/srwi/zmk-studio-api). Read-only: it only
# calls get/list functions; nothing is written to the keyboard.
#
# Writes kinesis/backup/*.pb (raw protobuf replies: the exact keymap, layout
# and behaviors) and kinesis/keymap.md (a readable table of every layer).
# Device info is skipped: it holds the serial number and this repo is public.
#
# Before running: plug the keyboard in by USB, close Clique (it holds the
# serial port), and unlock the keyboard if Studio asks.
#   bash kinesis/export.sh [serial-port]
# Needs uv and protoc (brew install protobuf).
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
port="${1:-$(ls /dev/cu.usbmodem* /dev/ttyACM* 2>/dev/null | head -n 1 || true)}"
if [[ -z $port ]]; then
	echo "No keyboard serial port found; plug it in by USB or pass the port" >&2
	exit 1
fi

backup="$dir/backup"
rm -rf "$backup"
mkdir -p "$backup/behaviors"

echo "Reading keymap from $port..."
uvx --from zmk-studio-api python -I - "$port" "$backup" <<'EOF'
import sys, pathlib
import zmk_studio_api as zmk

port, out = sys.argv[1], pathlib.Path(sys.argv[2])
client = zmk.StudioClient.open_serial(port)
lock = client.get_lock_state()
if "UNLOCKED" not in str(lock):
    sys.exit(f"Keyboard is locked ({lock}); press the Studio unlock key and re-run")
(out / "keymap.pb").write_bytes(client.get_keymap_bytes())
(out / "physical-layouts.pb").write_bytes(client.get_physical_layouts_bytes())
for behavior_id in client.list_all_behaviors():
    (out / "behaviors" / f"{behavior_id}.pb").write_bytes(client.get_behavior_details_bytes(behavior_id))
EOF

# Decode with ZMK Studio's message definitions.
proto="$(mktemp -d)"
trap 'rm -rf "$proto"' EXIT
mkdir -p "$proto/zmk"
for f in keymap behaviors core meta; do
	curl -fsSL "https://raw.githubusercontent.com/zmkfirmware/zmk-studio-messages/main/proto/zmk/$f.proto" -o "$proto/zmk/$f.proto"
done
decode() { protoc -I"$proto" "$proto"/zmk/*.proto --decode="$1"; }

text="$(mktemp -d)"
trap 'rm -rf "$proto" "$text"' EXIT
decode zmk.keymap.Keymap <"$backup/keymap.pb" >"$text/keymap.txt"
decode zmk.keymap.PhysicalLayouts <"$backup/physical-layouts.pb" >"$text/physical-layouts.txt"
for f in "$backup"/behaviors/*.pb; do
	decode zmk.behaviors.GetBehaviorDetailsResponse <"$f"
	echo
done >"$text/behaviors.txt"

python3 -I "$dir/render.py" "$text" >"$dir/keymap.md"
echo "Wrote $backup and $dir/keymap.md"
