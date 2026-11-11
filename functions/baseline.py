"""Baseline model: handcrafted features + scikit-learn classifier (class_weight='balanced'), chosen on validation macro-F1."""
from __future__ import annotations

import time

import joblib
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import f1_score
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC


# SVC comes from sklearn.svm; this subclass changes score display/prediction, not SVM fitting.
class SoftmaxSVC(SVC):
    """Class-balanced RBF-SVM whose predict_proba is a softmax over the one-vs-rest decision scores.

    The scores are NOT calibrated probabilities. A first attempt with CalibratedClassifierCV (Platt scaling) on
    this imbalanced data pushed almost all predictions to the majority class (val macro-F1 ~0.25, see
    RUN_EVIDENCE.md), so predictions here keep the balanced SVM decision (argmax of the decision function).
    """

    def predict_proba(self, X):
        # LEARNING: five SVM decision scores per image, not five calibrated probabilities.
        d = self.decision_function(X)
        d = d - d.max(axis=1, keepdims=True)
        e = np.exp(d)
        return e / e.sum(axis=1, keepdims=True)

    def predict(self, X):
        # argmax returns the index of the largest of the five aggregated class scores.
        return self.classes_[np.argmax(self.decision_function(X), axis=1)]


def make_classifier(model: str, C: float, seed: int = 42) -> Pipeline:
    """StandardScaler + LogisticRegression or RBF-SVM, both with balanced class weights."""
    if model == "logreg":
        clf = LogisticRegression(C=C, max_iter=3000, class_weight="balanced", random_state=seed)
    elif model == "svm_rbf":
        clf = SoftmaxSVC(C=C, kernel="rbf", gamma="scale", class_weight="balanced", random_state=seed)
    else:
        raise ValueError(f"Unknown baseline model {model}")
    # During fit(), StandardScaler learns mean/std ONLY from training features.
    return Pipeline([("scaler", StandardScaler()), ("clf", clf)])


def select_and_train(Xtr, ytr, Xva, yva, candidates: list[dict], seed: int = 42, logger=None):
    """Train each candidate on train, score macro-F1 on val; return (best pipeline, best cfg, table)."""
    table, best = [], None
    # candidates is the five {model,C} settings from cfg["baseline"]["candidates"].
    # Each iteration creates a fresh fitted Pipeline; the best tuple keeps that object.
    for cand in candidates:
        t0 = time.perf_counter()
        # fit learns the scaler statistics and the classifier from training data.
        pipe = make_classifier(cand["model"], float(cand["C"]), seed).fit(Xtr, ytr)
        # Validation predictions are used to compare candidates; fit is not called on Xva.
        f1 = f1_score(yva, pipe.predict(Xva), average="macro")
        row = {**cand, "val_macro_f1": float(f1), "fit_seconds": round(time.perf_counter() - t0, 2)}
        table.append(row)
        if logger:
            logger.info(f"baseline candidate {cand}: val macro-F1={f1:.4f} ({row['fit_seconds']} s)")
        # First candidate becomes best. Later candidates replace it ONLY if val F1 rises.
        # Saving best preserves its learned scaler and classifier, not just a score.
        if best is None or f1 > best[1]["val_macro_f1"]:
            best = (pipe, row)
    return best[0], best[1], table


def save_baseline(pipe, classes, params, path) -> None:
    """Persist the pipeline together with class names and feature parameters."""
    joblib.dump({"pipeline": pipe, "classes": classes, "feature_params": params}, path, compress=3)


def load_baseline(path) -> dict:
    """Load a saved baseline bundle."""
    return joblib.load(path)


def predict_proba(pipe, X) -> np.ndarray:
    """Class probabilities from the fitted pipeline."""
    return pipe.predict_proba(X)
