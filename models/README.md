# models/ – modele antrenate

| Fișier | Ce conține | Cum se obține |
|---|---|---|
| `model_baseline.joblib` | Pipeline scikit-learn (StandardScaler + clasificator ales pe validare) + lista claselor + parametrii trăsăturilor (histograme HSV + HOG) | `python main.py baseline` |
| `model_improved.pt` | `state_dict` MobileNetV3-Small (inițializat cu ponderi ImageNet, reantrenat pe AIDER) + arhitectură, clase, dimensiune imagine | `python main.py improved` |

- Modelele sunt păstrate în repository doar dacă au < 50 MB fiecare (dimensiunile reale: vezi `results/metrics/inference_time.json`, câmpul `model_file_mb`).
- Încărcare: `functions/baseline.py::load_baseline`, `functions/cnn.py::load_cnn` (nu necesită descărcarea ponderilor ImageNet).
- Modelele au fost antrenate de instrumentul AI pe 2026-11-04 (vezi `RUN_EVIDENCE.md`). Studenții trebuie să le **reantreneze** și să verifice rezultatele pe calculatorul propriu.
- Ordinea claselor (indice → nume) este alfabetică: `collapsed_building, fire, flooded_areas, normal, traffic_incident`.
- **Nu** se folosesc pentru decizii operaționale reale.
