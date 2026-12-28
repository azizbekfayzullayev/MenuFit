"""Build MenuFit Studio XML with the Python 3.9+ standard library.

Run from any directory:
    python tools/build.py
"""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
DIST.mkdir(exist_ok=True)


def item(parent, kind, name):
    obj = ET.SubElement(parent, "Item", {"class": kind, "referent": f"RBX{len(list(parent_root.iter('Item')))}"})
    props = ET.SubElement(obj, "Properties")
    ET.SubElement(props, "string", name="Name").text = name
    return obj, props


def prop(props, kind, name, value):
    ET.SubElement(props, kind, name=name).text = str(value)


def dim(props, name, xs, xo, ys, yo):
    out = ET.SubElement(props, "UDim2", name=name)
    for tag, value in zip(("XS", "XO", "YS", "YO"), (xs, xo, ys, yo)):
        ET.SubElement(out, tag).text = str(value)


def save(filename):
    ET.indent(parent_root)
    # Start with the root tag so Roblox file readers can detect the XML format.
    ET.ElementTree(parent_root).write(DIST / filename, encoding="utf-8", xml_declaration=False)


parent_root = ET.Element("roblox", version="4")
script, props = item(parent_root, "Script", "MenuFit")
prop(props, "ProtectedString", "Source", (ROOT / "src/MenuFit.lua").read_text(encoding="utf-8"))
_, props = item(script, "ModuleScript", "Fit")
prop(props, "ProtectedString", "Source", (ROOT / "src/Fit.lua").read_text(encoding="utf-8"))
save("MenuFit.rbxmx")

parent_root = ET.Element("roblox", version="4")
item(parent_root, "Workspace", "Workspace")
starter, _ = item(parent_root, "StarterGui", "StarterGui")
for name, labels in [
    ("Shop", [("Buy", "Purchase all upgrades", 0, 35), ("Back", "Back", 0, 220)]),
    ("Settings", [("Language", "Language settings", 0.18, 0), ("Wrapped", "Help", 0, 120)]),
    ("Inventory", [("Title", "Inventory", 0, 220), ("Hidden", "Inventory item", 0, 10)])
]:
    screen, props = item(starter, "ScreenGui", name)
    prop(props, "bool", "IgnoreGuiInset", "true")
    for index, (label, caption, scale, offset) in enumerate(labels):
        _, p = item(screen, "TextButton" if label == "Buy" else "TextLabel", label)
        prop(p, "string", "Text", caption)
        prop(p, "float", "TextSize", 18)
        prop(p, "token", "Font", 3)  # SourceSans
        prop(p, "bool", "TextWrapped", str(label == "Wrapped").lower())
        prop(p, "bool", "Visible", str(label != "Hidden").lower())
        dim(p, "Size", scale, offset, 0, 40)
        y = {"Shop": 20, "Settings": 140, "Inventory": 260}[name] + 48 * index
        dim(p, "Position", 0, 12, 0, y)
save("MenuFit-Demo.rbxlx")
