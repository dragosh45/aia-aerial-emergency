"""Compatibility entry point: rebuild the current illustrated English decks.

The legacy ten-slide generator has been superseded. Numerical evidence must
already exist; this command does not fit a model or infer on test images.
"""
from pathlib import Path
import runpy
runpy.run_path(str(Path(__file__).with_name('build_visual_decks.py')), run_name='__main__')
