"""Local Gradio demo: aerial emergency classification with MobileNetV3-Small, Baseline (HSV+HOG+SVM),
side-by-side comparison mode, live Grad-CAM explainability, and unseen test/external examples.

Run from the project root:
  python app/app.py [--model improved|baseline] [--model-path path/to/checkpoint] [--port 7860]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from functions.predict import Predictor  # noqa: E402

DEFAULT_FILENAMES = {"improved": "model_improved.pt", "baseline": "model_baseline.joblib"}

MODE_CNN = "MobileNetV3-Small (CNN + Grad-CAM)"
MODE_BASE = "Baseline Clasic (HSV + HOG + SVM)"
MODE_COMPARE = "Comparație: Baseline vs. MobileNetV3-Small"

CLASS_LABELS_RO = {
    "collapsed_building": "Clădire prăbușită (collapsed_building)",
    "fire": "Incendiu (fire)",
    "flooded_areas": "Zonă inundată (flooded_areas)",
    "traffic_incident": "Incident rutier (traffic_incident)",
    "normal": "Scenă normală (normal)",
}

# Grad-CAM layer choices for MobileNetV3-Small (index in model.features, spatial size at 224 px input)
CAM_LAYERS = {
    "Ultimul strat — features[12] (7×7, 576 canale) · semantic, recomandat": [-1],
    "Strat intermediar — features[8] (14×14, 48 canale) · părți de obiecte": [8],
    "Strat timpuriu — features[3] (28×28, 24 canale) · margini și texturi": [3],
    "Toate cele 3 straturi (comparativ: timpuriu → intermediar → final)": [3, 8, -1],
}
CAM_DEFAULT = next(iter(CAM_LAYERS))
CAM_SHORT = {3: "features[3] | 28x28 | margini / texturi", 8: "features[8] | 14x14 | parti de obiecte", -1: "features[-1] | 7x7 | semantic (final)"}

HEADER_MD = (
    "## 🚁 Clasificare Situații de Urgență din Imagini Aeriene\n"
    "Modele **pre-antrenate** local pe AIDER (`models_team/`) · Asistent de triaj vizual cu "
    "**revizuire umană (Human-in-the-Loop)** și explicabilitate **Grad-CAM**.\n\n"
    "👉 Selectați o imagine din exemplele de mai jos (sau încărcați una nouă), alegeți modul de rulare "
    "și apăsați **Clasifică imaginea**."
)

DRONE_MD = (
    "**Flux operațional propus:** 🚁 Dronă (cameră RGB) → 📡 transmisie imagini → 🧠 clasificare AI → "
    "📋 coadă de priorități → 👤 operator uman confirmă / respinge.\n\n"
    "- **Varianta A — stație la sol (ce rulăm acum):** drona transmite imaginile prin legătura radio/video, "
    "iar laptopul operatorului le clasifică local cu această aplicație.\n"
    "- **Varianta B — la bordul dronei (extensie hardware posibilă):** un **Raspberry Pi 5** (sau Jetson Orin Nano) "
    "montat pe dronă rulează MobileNetV3-Small (**6.2 MB**, aprox. **12 ms/imagine** pe un singur nucleu CPU, măsurat pe laptop) "
    "și trimite operatorului **doar imaginile marcate ca posibile urgențe** (+ coordonate GPS), economisind bandă "
    "și timp de inspecție. Imaginile *normal* sunt doar arhivate.\n\n"
    "_Varianta B este o extensie propusă (neimplementată încă pe hardware real); în ambele variante, "
    "zborul rămâne controlat de autopilotul certificat, iar AI-ul are rol strict consultativ._"
)

GRADCAM_MD = (
    "**Ce este Grad-CAM?** Gradient-weighted Class Activation Mapping arată *unde s-a uitat* rețeaua când a ales clasa: "
    "calculăm gradientul scorului clasei prezise față de hărțile de activare ale unui strat convoluțional, "
    "ponderăm fiecare canal cu media gradientului său și suprapunem rezultatul peste imagine. "
    "🟡 Galben/alb = influență mare · 🟣 Mov/negru = influență mică. "
    "Straturile **timpurii** văd margini și texturi (hartă fină), iar **ultimul strat** combină tot și este cel mai "
    "specific clasei (hartă grosieră 7×7, dar cea mai relevantă pentru decizie)."
)


def resolve_model_path(kind: str, model_path: str | None = None) -> Path:
    """Use explicit --model-path if supplied; otherwise prefer models_team/ and fall back to models/."""
    if model_path:
        return Path(model_path).expanduser().resolve()
    fname = DEFAULT_FILENAMES[kind]
    team_path = ROOT / "models_team" / fname
    if team_path.exists():
        return team_path
    return ROOT / "models" / fname


def _rel(path: Path) -> str:
    return str(path.relative_to(ROOT)) if path.is_relative_to(ROOT) else str(path)


def _external_examples() -> list[list[str]]:
    """3 unseen external Wikimedia Commons aerial images (0% overlap with AIDER)."""
    ext_dir = ROOT / "local_data" / "external_w11_final"
    picks = [
        "ext_fire_01.jpg",       # Wildfire: Baseline misses (normal), MobileNetV3 catches (fire 95.3%)
        "ext_traffic_01.jpg",    # Highway crash: Baseline misses (normal), MobileNetV3 catches (traffic 99.5%)
        "ext_traffic_05.jpg",    # Night CCTV crash: hard OOD failure case -> proves need for human review
    ]
    return [[str(ext_dir / p)] for p in picks if (ext_dir / p).exists()]


def _aider_test_examples() -> list[list[str]]:
    """5 unseen held-out AIDER test images (1 per class; never seen during training)."""
    aider_dir = ROOT / "local_data" / "AIDER"
    test_picks = [
        "collapsed_building/collapsed_building_image0015.jpg",
        "fire/fire_image0014.jpg",
        "flooded_areas/flood_image0003.jpg",
        "traffic_incident/traffic_incident_image0026.jpg",
        "normal/normal_image0001.jpg",
    ]
    found = [[str(aider_dir / p)] for p in test_picks if (aider_dir / p).exists()]
    if found:
        return found
    # Fallback to bundled run_assets if raw local_data/AIDER is absent
    run_assets = ROOT / "documents" / "learning_m1" / "run_assets"
    fallback = [
        "scene_collapsed_building.jpg",
        "scene_fire.jpg",
        "scene_flooded_areas.jpg",
        "scene_traffic_incident.jpg",
        "scene_normal.jpg",
    ]
    return [[str(run_assets / n)] for n in fallback if (run_assets / n).exists()]


def _human_review_note(label: str) -> str:
    nice = CLASS_LABELS_RO.get(label, label)
    if label == "normal":
        return (
            f"🛡️ **Revizuire umană (Human-in-the-Loop):** AI-ul prezice **{nice}** "
            "(fără urgență detectată), însă imaginea rămâne disponibilă pentru verificarea operatorului."
        )
    return (
        f"🛡️ **Revizuire umană (Human-in-the-Loop):** AI-ul prezice următorul incident: **{nice}** — "
        "imaginea este prioritizată și necesită **revizuire și confirmare de către un operator uman**."
    )


def _gradcam_image(pred_cnn, img, cam_choice: str):
    """Return a single Grad-CAM overlay, or a labelled side-by-side strip for several layers."""
    from PIL import Image, ImageDraw

    layers = CAM_LAYERS.get(cam_choice, [12])
    cams = [pred_cnn.explain_gradcam(img, layer_idx=i) for i in layers]
    if len(cams) == 1:
        return cams[0]
    h = 320
    tiles = []
    for i, cam in zip(layers, cams):
        w = max(1, int(cam.width * h / cam.height))
        tile = cam.resize((w, h))
        canvas = Image.new("RGB", (w, h + 26), (24, 24, 27))
        canvas.paste(tile, (0, 26))
        ImageDraw.Draw(canvas).text((6, 6), CAM_SHORT[i], fill=(255, 255, 255))
        tiles.append(canvas)
    gap = 8
    strip = Image.new("RGB", (sum(t.width for t in tiles) + gap * (len(tiles) - 1), h + 26), (24, 24, 27))
    x = 0
    for t in tiles:
        strip.paste(t, (x, 0))
        x += t.width + gap
    return strip


def build_demo(kind: str = "improved", model_path: str | None = None):
    """Create the compact Gradio Blocks UI supporting CNN, Baseline, and side-by-side comparison."""
    import gradio as gr

    cnn_path = resolve_model_path("improved", model_path if kind == "improved" else None)
    base_path = resolve_model_path("baseline", model_path if kind == "baseline" else None)

    pred_cnn = Predictor(cnn_path, "improved") if cnn_path.exists() else None
    pred_base = Predictor(base_path, "baseline") if base_path.exists() else None

    if pred_cnn is None and pred_base is None:
        raise FileNotFoundError(f"Nu am găsit checkpoint-uri în {cnn_path} sau {base_path}.")

    available_modes: list[str] = []
    if pred_cnn is not None:
        available_modes.append(MODE_CNN)
    if pred_base is not None:
        available_modes.append(MODE_BASE)
    if pred_cnn is not None and pred_base is not None:
        available_modes.append(MODE_COMPARE)

    default_mode = MODE_CNN if (kind == "improved" and pred_cnn is not None) else available_modes[0]
    n_classes = len((pred_cnn or pred_base).classes)

    def run(img, mode: str, show_gradcam: bool, cam_choice: str):
        if img is None:
            return (
                "⚠️ Nicio imagine selectată — alegeți un exemplu din stânga sau încărcați o imagine.",
                gr.update(value={}, label="Scoruri pe clase"),
                gr.update(value={}, visible=False),
                gr.update(value=None, visible=(mode != MODE_BASE)),
            )

        if mode == MODE_COMPARE and pred_cnn is not None and pred_base is not None:
            r_base = pred_base.predict(img)
            r_cnn = pred_cnn.predict(img)
            cam_img = _gradcam_image(pred_cnn, img, cam_choice) if show_gradcam else None
            summary = (
                "### ⚖️ Comparație directă: Baseline Clasic vs. MobileNetV3-Small\n"
                "| Model pre-antrenat | Checkpoint | Incident prezis | Scor | Latență CPU |\n"
                "|---|---|---|---:|---:|\n"
                f"| **Baseline (HSV + HOG + SVM)** | `{_rel(base_path)}` | `{r_base['label']}` | `{r_base['score']*100:.1f}%` | `{r_base['latency_ms']:.1f} ms` |\n"
                f"| **MobileNetV3-Small (CNN)** | `{_rel(cnn_path)}` | **`{r_cnn['label']}`** | **`{r_cnn['score']*100:.1f}%`** | `{r_cnn['latency_ms']:.1f} ms` |\n\n"
                f"{_human_review_note(r_cnn['label'])}"
            )
            return (
                summary,
                gr.update(value=r_cnn["probabilities"], label="MobileNetV3-Small (CNN) — Scoruri pe clase"),
                gr.update(value=r_base["probabilities"], label="Baseline Clasic (HSV+HOG+SVM) — Scoruri pe clase", visible=True),
                gr.update(value=cam_img, visible=True),
            )

        if mode == MODE_BASE and pred_base is not None:
            r = pred_base.predict(img)
            nice = CLASS_LABELS_RO.get(r["label"], r["label"])
            summary = (
                f"### 🤖 Predicție AI: {nice}\n"
                f"**Model activ:** Baseline Clasic (`HSV + HOG + RBF-SVM`, pre-antrenat) · "
                f"**Checkpoint:** `{_rel(base_path)}`\n\n"
                f"**Scor:** `{r['score']*100:.1f}%` · **Latență CPU:** `{r['latency_ms']:.1f} ms`\n\n"
                f"{_human_review_note(r['label'])}"
            )
            return (
                summary,
                gr.update(value=r["probabilities"], label="Baseline Clasic (HSV+HOG+SVM) — Scoruri pe clase"),
                gr.update(value={}, visible=False),
                gr.update(value=None, visible=False),
            )

        # Default: MobileNetV3-Small CNN
        assert pred_cnn is not None
        r = pred_cnn.predict(img)
        cam_img = _gradcam_image(pred_cnn, img, cam_choice) if show_gradcam else None
        nice = CLASS_LABELS_RO.get(r["label"], r["label"])
        summary = (
            f"### 🤖 Predicție AI: {nice}\n"
            f"**Model activ:** `MobileNetV3-Small` (CNN Transfer Learning, pre-antrenat) · "
            f"**Checkpoint:** `{_rel(cnn_path)}`\n\n"
            f"**Scor softmax:** `{r['score']*100:.1f}%` · **Latență CPU:** `{r['latency_ms']:.1f} ms`\n\n"
            f"{_human_review_note(r['label'])}"
        )
        return (
            summary,
            gr.update(value=r["probabilities"], label="MobileNetV3-Small (CNN) — Scoruri pe clase"),
            gr.update(value={}, visible=False),
            gr.update(value=cam_img, visible=True),
        )

    with gr.Blocks(title="AIDER — Clasificare Situații de Urgență (Demo)") as demo:
        gr.Markdown(HEADER_MD)
        with gr.Accordion("🚁 Cum ajung imaginile aici? Drona → clasificare → operator (și extensia Raspberry Pi la bord)", open=False):
            gr.Markdown(DRONE_MD)

        with gr.Row():
            # Left column: input + controls + examples tightly packed (no dead space)
            with gr.Column(scale=5):
                inp = gr.Image(type="pil", label="Imagine aeriană de analizat (RGB) — cadru primit de la dronă", height=280)
                mode_radio = gr.Radio(
                    choices=available_modes,
                    value=default_mode,
                    label="Mod de rulare / Model pre-antrenat",
                )
                with gr.Row():
                    cam_chk = gr.Checkbox(
                        value=True,
                        label="Afișează harta Grad-CAM",
                        scale=1,
                    )
                    cam_layer = gr.Dropdown(
                        choices=list(CAM_LAYERS),
                        value=CAM_DEFAULT,
                        label="Strat convoluțional pentru Grad-CAM",
                        scale=3,
                    )
                btn = gr.Button("Clasifică imaginea", variant="primary")

                ext_examples = _external_examples()
                if ext_examples:
                    gr.Examples(
                        examples=ext_examples,
                        inputs=[inp],
                        label="🌍 Set EXTERN Wikimedia Commons (3 imagini nevăzute — 0% suprapunere cu AIDER)",
                    )

                aider_examples = _aider_test_examples()
                if aider_examples:
                    gr.Examples(
                        examples=aider_examples,
                        inputs=[inp],
                        label="🧪 Set TEST AIDER (5 imagini nevăzute în antrenare — câte una per clasă)",
                    )

            # Right column: clear prediction card + probability bars + Grad-CAM
            with gr.Column(scale=6):
                txt = gr.Markdown("")
                with gr.Row():
                    out_main = gr.Label(num_top_classes=n_classes, label="Scoruri pe clase")
                    out_base = gr.Label(
                        num_top_classes=n_classes,
                        label="Baseline Clasic (HSV+HOG+SVM) — Scoruri pe clase",
                        visible=False,
                    )
                cam_out = gr.Image(
                    type="pil",
                    label="Grad-CAM — unde s-a uitat MobileNetV3-Small ca să decidă (galben = influență mare)",
                    height=300,
                )
                with gr.Accordion("ℹ️ Ce înseamnă harta Grad-CAM și straturile?", open=False):
                    gr.Markdown(GRADCAM_MD)

        btn.click(run, [inp, mode_radio, cam_chk, cam_layer], [txt, out_main, out_base, cam_out])
    return demo


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", choices=list(DEFAULT_FILENAMES), default="improved")
    ap.add_argument("--model-path", default=None, help="Optional explicit checkpoint path (e.g. models_team/model_improved.pt)")
    ap.add_argument("--port", type=int, default=7860)
    a = ap.parse_args()
    build_demo(a.model, a.model_path).launch(server_name="127.0.0.1", server_port=a.port)
