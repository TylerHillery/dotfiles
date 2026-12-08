"""Render protoc --decode text of a ZMK Studio keymap into readable Markdown."""
import re, sys
from pathlib import Path

d = Path(sys.argv[1])

def blocks(text, tag):
    """Split top-level `tag { ... }` blocks from protoc text output."""
    out, depth, cur = [], 0, None
    for line in text.splitlines():
        s = line.strip()
        if depth == 0 and s == f"{tag} {{":
            cur, depth = [], 1
            continue
        if cur is not None:
            depth += s.endswith("{") - (s == "}")
            if depth == 0:
                out.append(cur); cur = None
            else:
                cur.append(line)
    return out

behaviors = {}
for chunk in (d / "behaviors.txt").read_text().split("\n\n"):
    m_id = re.search(r"^id: (\d+)", chunk, re.M)
    m_name = re.search(r'^display_name: "(.*)"', chunk, re.M)
    if m_id and m_name:
        behaviors[int(m_id.group(1))] = m_name.group(1)

KEYS = {**{4 + i: chr(65 + i) for i in range(26)},
        **{30 + i: str((i + 1) % 10) for i in range(10)},
        40: "Enter", 41: "Esc", 42: "Backspace", 43: "Tab", 44: "Space", 45: "-", 46: "=",
        47: "[", 48: "]", 49: "\\", 50: "#", 51: ";", 52: "'", 53: "`", 54: ",", 55: ".", 56: "/",
        57: "CapsLock", **{58 + i: f"F{i + 1}" for i in range(12)}, 70: "PrintScreen",
        71: "ScrollLock", 72: "Pause", 73: "Insert", 74: "Home", 75: "PageUp", 76: "Delete",
        77: "End", 78: "PageDown", 79: "Right", 80: "Left", 81: "Down", 82: "Up", 83: "NumLock",
        84: "KP/", 85: "KP*", 86: "KP-", 87: "KP+", 88: "KPEnter",
        **{89 + i: f"KP{(i + 1) % 10}" for i in range(10)}, 99: "KP.", 100: "NonUS\\",
        101: "Menu", 103: "KP=", **{104 + i: f"F{13 + i}" for i in range(12)},
        224: "LCtrl", 225: "LShift", 226: "LAlt", 227: "LGui", 228: "RCtrl", 229: "RShift",
        230: "RAlt", 231: "RGui"}
CONSUMER = {0xB5: "NextTrack", 0xB6: "PrevTrack", 0xB7: "Stop", 0xCD: "PlayPause", 0xE2: "Mute",
            0xE9: "VolUp", 0xEA: "VolDown", 0x6F: "BrightUp", 0x70: "BrightDown"}
MODS = ["LCtrl", "LShift", "LAlt", "LGui", "RCtrl", "RShift", "RAlt", "RGui"]

def usage(v):
    mods = [MODS[i] for i in range(8) if (v >> 24) & (1 << i)]
    page, uid = (v >> 16) & 0xFF, v & 0xFFFF
    name = (KEYS.get(uid) if page == 7 else CONSUMER.get(uid) if page == 12 else None) \
        or f"0x{page:02x}/0x{uid:02x}"
    return "+".join(mods + [name])

def code(s):
    return f"`` {s} ``" if "`" in s else f"`{s}`"

def describe(b, layer_names):
    bid, p1, p2 = (int(b.get(k, 0)) for k in ("behavior_id", "param1", "param2"))
    name = behaviors.get(bid, f"behavior {bid}")
    layer = lambda n: layer_names[n] if n < len(layer_names) else f"layer {n}"
    if name == "Key Press": return f"{code(usage(p1))}"
    if name in ("Momentary Layer", "To Layer", "Toggle Layer", "Sticky Layer"):
        return f"{name}({layer(p1)})"
    if name == "Layer-Tap": return f"Layer-Tap(hold {layer(p1)}, tap {code(usage(p2))})"
    if name in ("Mod-Tap", "HOMEROW_MODS"): return f"{name}(hold {code(usage(p1))}, tap {code(usage(p2))})"
    if name == "Sticky Key": return f"Sticky Key({code(usage(p1))})"
    params = ", ".join(str(p) for p in (p1, p2) if p)
    return f"{name}({params})" if params else name

def fields(lines):
    return dict(re.match(r"\s*(\w+): (.*)", l).groups() for l in lines if re.match(r"\s*\w+: ", l))

keymap = (d / "keymap.txt").read_text()
layers = blocks(keymap, "layers")
layer_names = [re.search(r'name: "(.*)"', "\n".join(l)).group(1) for l in layers]

layout = blocks((d / "physical-layouts.txt").read_text(), "layouts")[0]
positions = []
for k in blocks("\n".join(l[2:] for l in layout), "keys"):
    f = fields(k); positions.append((int(f.get("x", 0)), int(f.get("y", 0))))

out = ["# Kinesis Advantage360 Pro keymap", "",
       "Generated from the keyboard by kinesis/export.sh. Lists each layer's bound keys",
       "(skipping Transparent and None), with key position and physical x,y in",
       "hundredths of a key unit.", ""]
for name, lines in zip(layer_names, layers):
    rows = []
    for i, bl in enumerate(blocks("\n".join(l[2:] for l in lines), "bindings")):
        f = fields(bl)
        if behaviors.get(int(f.get("behavior_id", 0))) in ("Transparent", "None"):
            continue
        x, y = positions[i] if i < len(positions) else ("?", "?")
        rows.append((y, x, i, describe(f, layer_names)))
    out += [f"## {name}", "", "| pos | x,y | binding |", "| --- | --- | --- |"]
    out += [f"| {i} | {x},{y} | {desc} |" for y, x, i, desc in sorted(rows, key=lambda r: (r[0], r[1]))]
    out.append("")
print("\n".join(out))
