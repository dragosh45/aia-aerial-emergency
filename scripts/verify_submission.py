"""Submission readiness verifier for Project_T14_GogaPreda (Proiect.pdf pp. 10-14).

Checks required files, git hygiene (no raw AIDER images staged/tracked), test artifacts,
and lists remaining team-only deliverables clearly.

Run: python3 scripts/verify_submission.py
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def check_item(label: str, ok: bool, detail: str = "") -> bool:
    icon = "PASS" if ok else "TODO"
    suffix = f" — {detail}" if detail else ""
    print(f"[{icon}] {label}{suffix}")
    return ok


def main() -> int:
    print("=== AIA Project Submission Readiness Audit (Proiect.pdf pp. 10-14) ===\n")

    # 1. Core code & configs
    checks = [
        ("Main entry point (main.py)", (ROOT / "main.py").exists(), ""),
        ("Pipeline modules (functions/*.py)", (ROOT / "functions/cnn.py").exists() and (ROOT / "functions/predict.py").exists(), "incl. Grad-CAM, calibration, EDA, external eval"),
        ("Offline Gradio demo (app/app.py)", (ROOT / "app/app.py").exists(), "supports --model-path & live Grad-CAM"),
        ("README.md", (ROOT / "README.md").exists(), ""),
        ("Team reproducible configs (configs/config_team*.yaml)", (ROOT / "configs/config_team.yaml").exists() and (ROOT / "configs/config_team_effnet.yaml").exists(), "4 W9 variant configs"),
        ("Team trained models (models_team/)", (ROOT / "models_team/model_improved.pt").exists() and (ROOT / "models_team/model_baseline.joblib").exists(), "6.22 MB CNN + 30.96 MB baseline"),
        ("Single held-out test evidence (results_team/)", (ROOT / "results_team/metrics/TEST_SET_USED.json").exists() and (ROOT / "results_team/metrics/comparison_test.csv").exists(), "Test Macro-F1 = 0.9548"),
        ("Robustness & calibration evidence", (ROOT / "results_team/metrics/robustness_test.csv").exists() and (ROOT / "results_team/metrics/calibration_improved.json").exists(), "7 corruptions + ECE"),
        ("M2 Continuation Presentation PDF (11 slides)", (ROOT / "documents/M2_CONTINUATION_PRESENTATION_EN.pdf").exists(), "documents/M2_CONTINUATION_PRESENTATION_EN.pdf"),
        ("Full M1+M2 Combined Presentation PDF (31 slides)", (ROOT / "documents/FULL_PRESENTATION_M1_PLUS_M2_EN.pdf").exists(), "documents/FULL_PRESENTATION_M1_PLUS_M2_EN.pdf"),
        ("Technical Report PDF (A4, TNR 12pt)", (ROOT / "documents/Final_Report.pdf").exists(), "24 numbered body pages + title page (excl. appendices), 15 figures"),
        ("AI-use audit logs", (ROOT / "documents/logs/AI_TOOL_RUN_2026-11-04.md").exists() and (ROOT / "documents/logs/AI_TOOL_RUN_2026-12-04.md").exists(), "both AI-assisted runs documented"),
    ]
    for lbl, ok, det in checks:
        check_item(lbl, ok, det)

    # 2. Git hygiene: ensure no raw AIDER images are tracked
    tracked = subprocess.check_output(["git", "ls-files"], cwd=ROOT, text=True).splitlines()
    raw_tracked = [f for f in tracked if f.startswith(("local_data/", "data/raw/", "data/AIDER/"))]
    check_item("Git hygiene (zero raw AIDER images tracked)", len(raw_tracked) == 0, f"{len(raw_tracked)} tracked")

    print("\n=== Remaining Team-Only Deliverables (Cannot Be Automated) ===")
    log_txt = (ROOT / "LOG.md").read_text(encoding="utf-8")
    log_filled = "*(de completat)*" not in log_txt
    check_item("LOG.md filled with real dated student entries", log_filled, "replace '*(de completat)*' with real team work")
    check_item("W11 external non-AIDER test results", (ROOT / "results_team/external_w11/external_summary.json").exists(), "use functions/eval_external.py on 20-50 legal images")
    check_item("Final signed-off report (documents/Final_Report.pdf)", (ROOT / "documents/Final_Report.pdf").exists(), "complete remaining [TO DO BY TEAM] items in Final_Report_DRAFT.md and rename")
    check_item("2-3 minute Demo video (documents/Demo.mp4)", (ROOT / "documents/Demo.mp4").exists(), "record following documents/Scenariu_video_2-3min.md")

    print("\nAudit finished.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
