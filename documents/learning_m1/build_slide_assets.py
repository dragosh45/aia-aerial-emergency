"""Create presentation-only SVGs with Arial at consistent final point sizes.

The source diagrams remain untouched for the study documents. All output SVGs
have a 1200-unit width and must be placed at 876pt in the presentation. This
turns the three source sizes below into exactly 16pt, 18pt and 28pt text.
No model, data acquisition or inference code is executed.
"""
from pathlib import Path
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "story_assets"
OUT = HERE / "slide_assets"
SCALE = 876 / 1200
BODY = 16 / SCALE
LABEL = 18 / SCALE
NUMBER = 28 / SCALE
NAVY = "#102c46"
BLUE = "#1576b8"
TEAL = "#008779"
ORANGE = "#d57a18"
MUTED = "#53677a"
NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", NS)
ET.register_namespace("xlink", "http://www.w3.org/1999/xlink")


def tag(name):
    return f"{{{NS}}}{name}"


def text(root, x, y, value, *, bold=False, fill=NAVY, anchor="start"):
    node = ET.SubElement(root, tag("text"), {
        "x": str(x), "y": str(y), "font-family": "Arial",
        "font-size": f"{LABEL if bold else BODY:.8f}",
        "font-weight": "bold" if bold else "normal", "fill": fill,
        "text-anchor": anchor,
    })
    node.text = value
    return node


def box(root, x, y, width, height, color, dashed=False):
    attrs = {
        "x": str(x), "y": str(y), "width": str(width),
        "height": str(height), "rx": "14", "fill": color,
        "fill-opacity": ".055", "stroke": color, "stroke-width": "2",
    }
    if dashed:
        attrs["stroke-dasharray"] = "8 6"
    ET.SubElement(root, tag("rect"), attrs)


def arrow(root, x, y, xx, yy):
    ET.SubElement(root, tag("path"), {
        "d": f"M{x},{y} L{xx},{yy}", "fill": "none", "stroke": MUTED,
        "stroke-width": "2.5", "marker-end": "url(#arrow)",
    })


def replace_line(root, old, lines, *, x=None, y=None, spacing=29):
    """Rewrap an existing label without reducing its type size."""
    node = next(n for n in root.iter(tag("text")) if n.text == old)
    if x is not None:
        node.set("x", str(x))
    if y is not None:
        node.set("y", str(y))
    node.text = lines[0]
    base_y = float(node.get("y"))
    for i, line in enumerate(lines[1:], 1):
        more = ET.SubElement(root, tag("text"), dict(node.attrib))
        more.set("y", str(base_y + i * spacing))
        more.text = line


def code_pipeline(root):
    """Use the available width, with one type size per semantic role."""
    for child in list(root):
        if child.tag != tag("defs"):
            root.remove(child)
    root.set("height", "436")
    root.set("viewBox", "0 0 1200 436")
    ET.SubElement(root, tag("rect"), {"width": "1200", "height": "436", "fill": "white"})
    top = [
        (15, 315, "main.py: main()", ["Read command + config", "Set the random seed"], BLUE),
        (405, 345, 'STEPS["baseline"](cfg)', ["Command → mapped function", "Example: baseline selected"], TEAL),
        (825, 360, "pipeline.step_baseline(cfg)", ["Read split → extract features", "Fit, validate and save model"], BLUE),
    ]
    for x, width, title, body, color in top:
        box(root, x, 10, width, 120, color)
        text(root, x + 14, 43, title, bold=True, fill=color)
        for j, line in enumerate(body):
            text(root, x + 14, 80 + j * 30, line)
    arrow(root, 342, 71, 391, 71)
    arrow(root, 762, 71, 811, 71)
    text(root, 15, 171, "Command responsibilities — one stage per command", bold=True)
    stages = [
        ("download", ["Archive → verified", "images"], BLUE),
        ("check", ["Images → manifest /", "duplicates"], BLUE),
        ("split", ["Groups → train /", "validation / test"], BLUE),
        ("baseline", ["HSV/HOG → fit", "classifiers"], TEAL),
        ("improved", ["RGB batches →", "fine-tune CNN"], ORANGE),
        ("evaluate", ["Chosen models →", "test metrics"], ORANGE),
        ("robustness", ["Fixed corruptions →", "scores"], ORANGE),
        ("gallery", ["Saved errors →", "thumbnails"], ORANGE),
    ]
    for i, (name, body, color) in enumerate(stages):
        x = 15 + (i % 4) * 300
        y = 191 + (i // 4) * 108
        box(root, x, y, 270, 100, color, i >= 4)
        text(root, x + 13, y + 29, name, bold=True, fill=color)
        for j, line in enumerate(body):
            text(root, x + 13, y + 59 + j * 29, line)
    text(root, 15, 426, "Baseline needs the saved check and split outputs; it does not run those stages automatically.")


def adjust_diagram(root, name):
    """Wrap the few labels whose original boxes relied on smaller text."""
    if name == "03_approach_pipeline":
        # Remove unused bottom canvas space, keeping final text sizes intact.
        root.set("height", "455")
        root.set("viewBox", "0 0 1200 455")
    elif name == "02_local_prototype":
        replace_line(root, "Loaded classifier", ["Loaded", "classifier"], y=117, spacing=27)
        for node in root.iter(tag("text")):
            if node.text == "HSV/HOG + SVM":
                node.set("y", "175")
            elif node.text == "or saved CNN":
                node.set("y", "202")
        for node in root.findall(tag("rect")):
            if node.get("x") == "273":
                node.set("x", "268")
                node.set("width", "190")
                node.set("height", "124")
            elif node.get("x") == "754":
                node.set("height", "186")
        replace_line(root, "Model score, not certainty", ["Model score,", "not certainty"], y=192, spacing=27)
    elif name == "12_future_system_scope":
        # The camera's metadata and the alert question need breathing room at
        # the shared presentation size. Make space by shortening the thumbnail.
        for node in root.iter(tag("image")):
            if node.get("x") == "40":
                node.set("height", "85")
        for node in root.iter(tag("text")):
            positions = {
                "RGB frames": 301,
                "Filter repeated": 270,
                "predictions": 299,
                "Prepare alert": 339,
            }
            if node.text in positions:
                node.set("y", str(positions[node.text]))
        replace_line(root, "Capture time + GPS", ["Capture time", "+ GPS"], y=328, spacing=26)
        replace_line(root, "Possible incident?", ["Possible", "incident?"], y=204, spacing=29)


def build():
    OUT.mkdir(exist_ok=True)
    for source in sorted(SOURCE.glob("*.svg")):
        tree = ET.parse(source)
        root = tree.getroot()
        for node in root.iter(tag("text")):
            old_size = float(node.get("font-size", "24"))
            bold = node.get("font-weight") == "bold"
            node.set("font-family", "Arial")
            node.set("font-size", f"{NUMBER if old_size >= 35 else LABEL if bold else BODY:.8f}")
            if node.text:
                node.text = node.text.replace("->", "→")
            if not bold:
                node.set("fill", NAVY)
        if source.stem == "10_code_pipeline":
            code_pipeline(root)
        else:
            adjust_diagram(root, source.stem)
        tree.write(OUT / source.name, encoding="unicode", xml_declaration=False)
        (OUT / source.with_suffix(".typ").name).write_text(
            '#set page(width:876pt,height:auto,margin:0pt)\n'
            f'#image("{source.name}",width:876pt)\n'
        )
    print("Built 12 presentation SVGs: Arial 16pt body, 18pt labels, 28pt large numbers at 876pt width.")


if __name__ == "__main__":
    build()
