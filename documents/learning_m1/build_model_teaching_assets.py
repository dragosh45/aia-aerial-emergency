"""Build slide diagrams from saved histogram and CNN illustration evidence.

No model is loaded or executed. CNN tiles are cropped viewports of the already
recorded illustration, preserving its real filter-response pixels. Every SVG is
1200 units wide: place at 876 pt for Arial 16 pt body and 18 pt labels.
"""
from pathlib import Path
from html import escape
import base64
import colorsys
import json
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
OUT = HERE / "model_slide_assets"
SCALE = 876 / 1200
BODY = 16 / SCALE
LABEL = 18 / SCALE
NAVY = "#102c46"
BLUE = "#1576b8"
TEAL = "#008779"
ORANGE = "#d57a18"
MUTED = "#53677a"


class Figure:
    def __init__(self, height):
        self.height = height
        self.parts = [
            f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1200" height="{height}" viewBox="0 0 1200 {height}">',
            '<defs><marker id="arrow" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><path d="M0,0 L7,4 L0,8" fill="none" stroke="'+MUTED+'" stroke-width="1.6"/></marker></defs>',
            f'<rect width="1200" height="{height}" fill="white"/>',
        ]

    def text(self, x, y, value, *, bold=False, color=NAVY, anchor="start", size=None):
        size = size if size is not None else LABEL if bold else BODY
        self.parts.append(f'<text x="{x}" y="{y}" font-family="Arial" font-size="{size:.8f}" font-weight="{"bold" if bold else "normal"}" fill="{color}" text-anchor="{anchor}">{escape(value)}</text>')

    def rect(self, x, y, w, h, fill, stroke=None, radius=0, width=1):
        self.parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}" stroke="{stroke or fill}" stroke-width="{width}"/>')

    def box(self, x, y, w, h, color=BLUE):
        fill = {BLUE: "#f1f7fb", TEAL: "#eff8f6", ORANGE: "#fcf7f0"}[color]
        self.rect(x, y, w, h, fill, color, 12, 1.6)

    def arrow(self, x, y, xx, yy):
        self.parts.append(f'<path d="M{x},{y} L{xx},{yy}" fill="none" stroke="{MUTED}" stroke-width="2.3" marker-end="url(#arrow)"/>')

    def image(self, path, x, y, w, h):
        data = base64.b64encode(path.read_bytes()).decode()
        self.parts.append(f'<image x="{x}" y="{y}" width="{w}" height="{h}" preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{data}"/>')

    def save(self, name):
        (OUT / (name + ".svg")).write_text("\n".join(self.parts + ["</svg>"]))
        (OUT / (name + ".typ")).write_text('#set page(width:876pt,height:auto,margin:0pt)\n#image("'+name+'.svg",width:876pt)\n')


def histograms():
    evidence = json.loads((HERE / "visual_assets/pixel_evidence.json").read_text())
    assert all(sum(row) == 16384 for row in evidence["hist_counts"])
    assert evidence["pixels"][0]["bins_zero_based"] == [2, 6, 7]
    f = Figure(340)
    f.text(410, 25, "Share of image pixels · same 0–50% scale in every row")
    for row, (title, subtitle, values, selected) in enumerate(zip(
        ["H · colour family", "S · saturation", "V · brightness"],
        ["16 bins", "8 bins", "8 bins"],
        evidence["histograms"], [2, 6, 7],
    )):
        top = 42 + row * 98
        base = top + 58
        f.text(15, top + 25, title, bold=True, color=BLUE if row == 0 else TEAL if row == 1 else NAVY)
        f.text(15, top + 55, subtitle)
        f.text(330, top + 9, "50%", anchor="end")
        f.text(330, base + 6, "0%", anchor="end")
        f.parts.append(f'<path d="M350,{top} H1185 M350,{base} H1185" stroke="#d7e2ea" stroke-width="1"/>')
        step = 835 / len(values)
        for i, value in enumerate(values):
            x = 350 + i * step
            height = value / 0.5 * 58
            if row == 0:
                color = "#" + "".join(f"{round(c * 255):02x}" for c in colorsys.hsv_to_rgb((i + .5) / 16, .85, .85))
            else:
                color = TEAL if row == 1 else MUTED
            # Zero counts remain zero; no minimum-height decoration distorts the data.
            f.rect(x + 2, base - height, step - 4, height, color)
            f.text(x + step / 2, base + 27, str(i), anchor="middle")
            if i == selected:
                f.rect(x + 1, top - 4, step - 2, 66, "none", ORANGE, width=2.5)
    f.save("01_hsv_histograms")


def svm_prediction():
    f = Figure(340)
    specs = [
        (12, 175, "RGB image", BLUE),
        (207, 250, "Fixed features", BLUE),
        (477, 225, "Stored scaler", TEAL),
        (722, 260, "Fitted RBF-SVM", TEAL),
        (1002, 185, "Prediction", TEAL),
    ]
    for x, w, title, color in specs:
        f.box(x, 15, w, 205, color)
        f.text(x + 13, 48, title, bold=True, color=color)
    f.image(HERE / "visual_assets/fire_128.png", 36, 70, 128, 128)
    for x, lines in [
        (220, ["HSV: 32", "HOG: 1764", "One 1796-value", "feature vector"]),
        (490, ["Training means", "+ std. deviations", "Transform only", "No refitting"]),
        (735, ["Learned boundaries", "Five decision scores", "Pick the largest", "score: argmax"]),
        (1015, ["Whole image:", "fire", "Display score:", "0.671"]),
    ]:
        for j, value in enumerate(lines):
            f.text(x, 91 + j * 33, value, bold=(x == 1015 and j == 1), color=TEAL if x == 1015 and j == 1 else NAVY)
    for x in [187, 457, 702, 982]:
        f.arrow(x + 3, 122, x + 17, 122)
    f.box(12, 239, 570, 87, ORANGE)
    f.text(27, 270, "What training stored", bold=True, color=ORANGE)
    f.text(27, 306, "Scaler statistics + SVM support vectors and coefficients.")
    f.box(612, 239, 575, 87, TEAL)
    f.text(627, 270, "What stays fixed", bold=True, color=TEAL)
    f.text(627, 306, "Fixed HSV/HOG rules measure colour and edges.")
    f.save("02_svm_prediction")


def cnn_feature_maps():
    evidence = json.loads((HERE / "visual_assets/cnn_activation_evidence.json").read_text())
    assert evidence["layers"]["features.0"]["shape"] == [1, 16, 112, 112]
    assert evidence["layers"]["features.12"]["shape"] == [1, 576, 7, 7]
    f = Figure(365)
    data = base64.b64encode((HERE / "visual_assets/cnn_feature_responses.png").read_bytes()).decode()
    f.parts.append(f'<defs><image id="recorded-cnn" width="1500" height="790" xlink:href="data:image/png;base64,{data}"/></defs>')

    def crop(x, y, width, height, sx, sy, sw, sh):
        f.parts.append(f'<svg x="{x}" y="{y}" width="{width}" height="{height}" viewBox="{sx} {sy} {sw} {sh}" overflow="hidden"><use xlink:href="#recorded-cnn"/></svg>')

    f.text(18, 29, "RGB input", bold=True, color=BLUE)
    f.text(18, 60, "224 × 224 pixels")
    crop(18, 105, 180, 180, 20, 165, 285, 285)
    f.text(18, 318, "Resize + normalise")
    f.arrow(211, 186, 248, 186)
    for left, source_x, title, shape in [
        (270, 365, "Early features", "16 channels · 112 × 112"),
        (630, 935, "Late features", "576 channels · 7 × 7"),
    ]:
        f.text(left, 29, title, bold=True, color=TEAL)
        f.text(left, 60, shape)
        for k in range(4):
            xx = left + (k % 2) * 140
            yy = 81 + (k // 2) * 145
            sx = source_x + (k % 2) * 260
            sy = 165 + (k // 2) * 280
            crop(xx, yy, 110, 110, sx, sy, 225, 225)
            f.text(xx + 55, yy + 132, "ch " + str(k), anchor="middle")
    f.arrow(555, 186, 611, 186)
    f.arrow(912, 186, 946, 186)
    f.box(958, 92, 230, 210, TEAL)
    f.text(973, 125, "Pooling + head", bold=True, color=TEAL)
    for j, line in enumerate(["Combine maps", "into five scores", "and choose", "a scene class."]):
        f.text(973, 167 + j * 34, line)
    f.save("03_cnn_feature_maps")


def cnn_training_steps():
    """Reuse the existing three-step recipe without its repeated footer prose."""
    ns = "http://www.w3.org/2000/svg"
    ET.register_namespace("", ns)
    tree = ET.parse(HERE / "slide_assets/08_cnn_training.svg")
    root = tree.getroot()
    root.set("height", "200")
    root.set("viewBox", "0 20 1200 200")
    for node in list(root):
        if node.tag == f"{{{ns}}}text" and float(node.get("y", "0")) > 220:
            root.remove(node)
    tree.write(OUT / "04_cnn_training_steps.svg", encoding="unicode")
    (OUT / "04_cnn_training_steps.typ").write_text('#set page(width:876pt,height:auto,margin:0pt)\n#image("04_cnn_training_steps.svg",width:876pt)\n')


def baseline_comparison():
    """Plot the five saved validation candidates on an honest 0–1 axis."""
    result = json.loads((HERE.parents[1] / "results_m1/metrics/baseline_val.json").read_text())
    rows = result["candidates"]
    selected = result["selected"]
    metrics = result["val_metrics"]
    assert len(rows) == 5 and selected["model"] == "svm_rbf" and selected["C"] == 1
    assert abs(max(row["val_macro_f1"] for row in rows) - metrics["macro_f1"]) < 1e-12
    f = Figure(350)
    plot_x, plot_width = 355, 475
    f.text(15, 30, "Linear classifier", bold=True, color=BLUE)
    f.text(plot_x, 30, "Validation macro-F1", bold=True)
    f.text(15, 192, "Nonlinear classifier", bold=True, color=ORANGE)
    for value in [0, .25, .5, .75, 1]:
        x = plot_x + plot_width * value
        f.parts.append(f'<path d="M{x},45 V286" fill="none" stroke="#d7e2ea" stroke-width="1"/>')
        f.text(x, 311, f"{value:g}", anchor="middle")
    f.parts.append(f'<path d="M{plot_x},286 H{plot_x+plot_width}" stroke="{MUTED}" stroke-width="1"/>')
    for row, y in zip(rows, [51, 92, 133, 211, 252]):
        is_winner = row["model"] == selected["model"] and row["C"] == selected["C"]
        color = TEAL if is_winner else BLUE if row["model"] == "logreg" else ORANGE
        label = ("Logistic regression" if row["model"] == "logreg" else "RBF-SVM") + f" · C={row['C']:g}"
        value = row["val_macro_f1"]
        f.text(15, y + 20, label, color=TEAL if is_winner else NAVY, bold=is_winner)
        f.rect(plot_x, y, plot_width * value, 25, color)
        f.text(plot_x + plot_width * value + 11, y + 20, f"{value:.4f}", bold=is_winner, color=TEAL if is_winner else NAVY)
    f.box(900, 28, 287, 258, TEAL)
    f.text(916, 62, "Selected baseline", bold=True, color=TEAL)
    f.text(916, 96, "RBF-SVM · C=1")
    f.text(916, 148, f"{metrics['macro_f1']:.4f}", bold=True, color=TEAL, size=28/SCALE)
    f.text(916, 180, "Validation macro-F1")
    f.text(916, 233, f"{100*metrics['accuracy']:.2f}%", bold=True, color=TEAL, size=28/SCALE)
    f.text(916, 265, "Validation accuracy")
    f.text(15, 342, "Logistic regression predicts classes, not continuous values.")
    f.save("05_baseline_comparison")


def build():
    OUT.mkdir(exist_ok=True)
    histograms()
    svm_prediction()
    cnn_feature_maps()
    cnn_training_steps()
    baseline_comparison()
    print("Built five model-teaching figures from saved evidence; no model execution.")


if __name__ == "__main__":
    build()
