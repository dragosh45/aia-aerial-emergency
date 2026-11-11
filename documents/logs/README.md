# documents/logs/ – jurnalele săptămânale

| Fișier | Conținut |
|---|---|
| `W01.md` … `W14.md` | planul fiecărei săptămâni + câmpuri **goale** de completat după execuție |
| `AI_TOOL_RUN_2026-11-04.md` | **singura** execuție reală de până acum – făcută de **instrumentul AI**, nu de studenți |

## Cum se completează
1. La finalul fiecărei ședințe de lucru, fiecare membru completează rândul său: activitate, dată, ore.
2. Copiați **exact** comenzile rulate și indicați fișierele/capturile care dovedesc rezultatul.
3. Scrieți și ce nu a mers (probleme) și ce ați decis – sunt utile pentru raport (§8) și pentru întrebări la susținere.
4. Rezumați săptămâna într-un rând în `LOG.md` (rădăcina repo-ului).
5. Faceți commit cu mesaj clar, de ex. `W05: split + EDA (Razvan), review transforms (Dragos)`.
6. Dacă ați folosit un instrument AI în săptămâna respectivă, notați-l (instrument, scop, exemplu) – necesar pentru tabelul de declarare (p. 14).

---

## EXEMPLU (fictiv, doar ca model de completare — NU se predă)

> ⚠️ Intrarea de mai jos este **inventată** doar pentru a arăta nivelul de detaliu dorit. Nu descrie activitate reală și **nu se copiază** în jurnalele predate.

| Câmp | Răzvan Goga (EXEMPLU FICTIV) | Dragoș Preda (EXEMPLU FICTIV) |
|---|---|---|
| Activitate efectivă | a rulat `split`, a verificat scurgerile, a scris scriptul EDA | a citit `split.py`/`transforms.py`, review la scriptul EDA |
| Dată (zi efectivă) | *ziua X* | *ziua X* |
| Timp lucrat (h) | *3* | *2* |

**Comenzi rulate (EXEMPLU):**
```
python main.py split --config configs/config_team.yaml
python functions/eda_extra.py --config configs/config_team.yaml
```
**Dovezi (EXEMPLU):** `results_team/splits/split_table.csv`, `results_team/figures/examples_grid.png`, commit `abc1234`.
**Rezultate vs. așteptate (EXEMPLU):** împărțirea coincide cu cea de referință (comanda de comparație a afișat `True`).
**Probleme (EXEMPLU):** imaginile foarte mari (5184 px) încarcă lent grila → redimensionare la 128 px înainte de afișare.
**Decizii (EXEMPLU):** păstrăm seed 42 pentru toate rulările principale; seed 7 doar ca variantă în W9.
**Utilizare AI în săptămână (EXEMPLU):** asistent AI – explicarea funcției `grouped_stratified_split` – „ce face union-find aici?”.
**Pași următori (EXEMPLU):** W6 – rularea baseline-ului și analiza matricei de confuzie pe validare.
