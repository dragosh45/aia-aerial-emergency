"""Main script - AI-based classification of emergency situations from aerial images (AIDER).

Run order (each step reads the outputs of the previous one):
    python main.py download     # 1. download AIDER.zip + MD5 + extract (outside the repo)
    python main.py check        # 2. manifest, corrupted images, exact/near duplicates
    python main.py split        # 3. stratified grouped split 70/15/15 -> results/splits/split.csv
    python main.py baseline     # 4. HSV histograms + HOG + sklearn classifier (val-based choice)
    python main.py improved     # 5. transfer learning MobileNetV3-Small (early stopping on val)
    python main.py evaluate     # 6. FINAL test evaluation, ONCE (both models)
    python main.py robustness   # 7. blur / brightness / JPEG on test
    python main.py gallery      # optional: thumbnails of errors in results/gallery (git-ignored)
    python main.py all          # steps 2-7 in sequence (download excluded)
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from functions import pipeline  # noqa: E402
from functions.utils import load_config, set_seed  # noqa: E402

# Command names -> functions. This mapping does NOT run earlier steps automatically.
STEPS = {
    "download": pipeline.step_download,
    "check": pipeline.step_check,
    "split": pipeline.step_split,
    "baseline": pipeline.step_baseline,
    "improved": pipeline.step_improved,
    "evaluate": pipeline.step_evaluate,
    "robustness": pipeline.step_robustness,
    "gallery": pipeline.step_gallery,
}


def main(argv=None):
    """Parse arguments, fix the seed, run the requested step(s)."""
    # ap = argument parser: defines the terminal inputs; args holds their values.
    ap = argparse.ArgumentParser(description="AIDER emergency classification pipeline")
    ap.add_argument("step", choices=list(STEPS) + ["all"])
    ap.add_argument("--config", default=None, help="path to YAML config (default configs/config.yaml)")
    ap.add_argument("--data-root", default=None, help="override data.data_root")
    ap.add_argument("--force", action="store_true", help="allow re-evaluating the test set (not recommended)")
    args = ap.parse_args(argv)
    # Load configs/config.yaml by default, or the YAML file supplied with --config.
    # It holds data/output paths, seed, split fractions and model hyperparameters.
    # load_config() returns a dict; using one file keeps settings consistent across steps.
    # Example: cfg["baseline"]["image_size"] is 128, cfg["seed"] is 42.
    cfg = load_config(args.config)
    # An explicit CLI data path overrides the value loaded from YAML.
    if args.data_root:
        cfg["data"]["data_root"] = args.data_root
    # A seed starts pseudo-random generators at a repeatable point (here usually 42).
    # It helps repeat splits, initial weights, shuffling and augmentation choices;
    # it is not a quality score or a guarantee of identical results on every machine.
    set_seed(cfg["seed"])  # seed Python, NumPy and PyTorch generators
    # Single-step mode runs ONLY the named step, reading existing prerequisite files.
    # all mode runs check -> split -> baseline -> improved -> evaluate -> robustness.
    # This order follows file dependencies; download and gallery are excluded.
    # For M1 use download/check/split/baseline separately; all includes final test use.
    steps = ["check", "split", "baseline", "improved", "evaluate", "robustness"] if args.step == "all" else [args.step]
    for s in steps:
        print(f"\n===== STEP: {s} =====")
        # Evaluate alone accepts force; it checks TEST_SET_USED.json before inference.
        if s == "evaluate":
            STEPS[s](cfg, force=args.force)
        else:
            # Dispatch the command name to a function in functions/pipeline.py.
            STEPS[s](cfg)


# Direct execution calls main(); importing this module only defines the functions/mapping.
if __name__ == "__main__":
    main()
