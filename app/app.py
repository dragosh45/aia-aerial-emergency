"""Local Gradio demo: upload an aerial image -> predicted class + scores. Academic prototype, NOT for operational use.

Run from the project root:  python app/app.py [--model baseline] [--port 7860]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from functions.predict import WARNING_TEXT, Predictor  # noqa: E402

MODEL_FILES = {"improved": ROOT / "models" / "model_improved.pt", "baseline": ROOT / "models" / "model_baseline.joblib"}


def build_demo(kind: str = "improved"):
    """Create the Gradio Blocks interface around a Predictor."""
    import gradio as gr

    pred = Predictor(MODEL_FILES[kind], kind)

    def run(img):
        if img is None:
            return {}, "Incarcati o imagine."
        r = pred.predict(img)
        return r["probabilities"], f"Clasa prezisa: **{r['label']}** (scor model {r['score']:.2f})\n\n⚠️ {WARNING_TEXT}"

    with gr.Blocks(title="AIDER - clasificare situatii de urgenta (demo academic)") as demo:
        gr.Markdown(f"## Clasificare situatii de urgenta din imagini aeriene - model: `{kind}`\n\n"
                    f"<span style='color:#b00020'><b>⚠️ {WARNING_TEXT}</b></span>")
        with gr.Row():
            inp = gr.Image(type="pil", label="Imagine aeriana")
            with gr.Column():
                out = gr.Label(num_top_classes=len(pred.classes), label="Scoruri pe clase (nu sunt certitudini)")
                txt = gr.Markdown()
        gr.Button("Clasifica").click(run, inp, [out, txt])
    return demo


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", choices=list(MODEL_FILES), default="improved")
    ap.add_argument("--port", type=int, default=7860)
    a = ap.parse_args()
    build_demo(a.model).launch(server_name="127.0.0.1", server_port=a.port)
