# data/ – setul de date AIDER

**Imaginile NU sunt incluse în acest repository** și nu trebuie redistribuite. Se descarcă local cu scriptul de mai jos.

## Sursa
- **AIDER** (Aerial Image Dataset for Emergency Response applications), Zenodo: https://zenodo.org/records/3888300
- DOI: 10.5281/zenodo.3888300 · fișier `AIDER.zip` (275 701 096 octeți) · MD5 `1ad4eb02ed156e8dfa19986ff382e58b`
- Licență pe Zenodo: **CC BY 4.0** (atribuire obligatorie). Pagina GitHub a autorilor (ckyrkou/AIDER) menționează utilizare academică.

## Descărcare
```bash
python data/download_aider.py          # sau: python main.py download
```
Scriptul descarcă în `data.download_dir` din `configs/config.yaml` (implicit `/home/ubuntu/aider_data`, în afara proiectului),
verifică MD5 (maxim 2 încercări) și dezarhivează. Apoi setați `data.data_root` la folderul care conține subfolderele de clase.

## Structura reală (verificată la 2026-11-04 de instrumentul AI)
```
AIDER/
  collapsed_building/   511 imagini
  fire/                 521
  flooded_areas/        526
  normal/              4390
  traffic_incident/     485      total 6433 (toate .jpg, 0 corupte)
```

## Limitări cunoscute
- Nu există metadate despre eveniment / zbor / locație → **independența pe eveniment între train/val/test nu poate fi verificată**.
  Proiectul grupează doar duplicatele exacte și aproape-duplicatele (pHash), astfel încât un cluster să ajungă într-un singur subset.
- 2 perechi de imagini identice (SHA-256) apar în două clase diferite (`normal` și `traffic_incident`) – vezi `results/data_checks/duplicate_pairs.csv`.

## Citare (IEEE)
[1] C. Kyrkou and T. Theocharides, "EmergencyNet: Efficient aerial image classification for drone-based emergency monitoring using atrous convolutional feature fusion," *IEEE J. Sel. Topics Appl. Earth Observ. Remote Sens.*, vol. 13, pp. 1687–1699, 2020, doi: 10.1109/JSTARS.2020.2969809.
[2] C. Kyrkou and T. Theocharides, "Deep-learning-based aerial image classification for emergency response applications using unmanned aerial vehicles," in *Proc. IEEE/CVF CVPR Workshops*, 2019, pp. 517–525, doi: 10.1109/CVPRW.2019.00077.
