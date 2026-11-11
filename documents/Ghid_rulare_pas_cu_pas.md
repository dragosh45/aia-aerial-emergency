# Ghid de rulare pas cu pas (pentru începători)

> ⚠️ Acest ghid a fost **generat de un instrument AI** (2026-11-04). Cifrele „măsurate” provin din rularea instrumentului AI
> (fișierele din `results/` și `RUN_EVIDENCE.md`), **nu** din rularea echipei. Echipa (Răzvan Goga, Dragoș Preda) trebuie să
> studieze ghidul, să ruleze singură fiecare pas, să compare cifrele, să modifice ce consideră necesar și să declare utilizarea AI
> (Proiect.pdf, p. 14). Utilizarea Python în locul MATLAB **trebuie confirmată** cu Prof. Cristina Floriana Pană.

---

## 1. Noțiuni explicate simplu

| Noțiune | Explicație pe scurt | Unde apare în proiect |
|---|---|---|
| **Clasificator de imagini** | Program care primește o imagine și întoarce o clasă dintr-o listă fixă (aici 5: `collapsed_building`, `fire`, `flooded_areas`, `normal`, `traffic_incident`) plus un scor pentru fiecare clasă. | `functions/predict.py`, `app/app.py` |
| **Trăsături + SVM (baseline)** | Transformăm imaginea în numere alese de noi: histograme de culoare HSV (ce culori apar) și HOG (direcțiile muchiilor). Rezultă un vector de 1796 de numere. Un SVM caută apoi granițele dintre clase în acest spațiu. | `functions/features.py`, `functions/baseline.py` |
| **CNN** (rețea neuronală convoluțională) | Rețea care învață singură filtrele (muchii → texturi → obiecte) direct din pixeli, în loc să i le dăm noi. | `functions/cnn.py` |
| **Transfer learning** | Pornim de la o rețea deja antrenată pe ImageNet (milioane de imagini) și o reantrenăm pe AIDER, înlocuind ultimul strat cu unul de 5 clase. Este nevoie de mai puține date și de mai puțin timp. Aici folosim MobileNetV3-Small (1.522.981 de parametri). | `improved` în `configs/config.yaml` |
| **Train / validare / test** | *Train*: imaginile din care modelul învață. *Validare*: imaginile pe care alegem hiperparametrii și epoca cea mai bună. *Test*: imagini ținute deoparte, folosite **o singură dată**, la final, pentru cifrele raportate. | `results/splits/split.csv` |
| **Scurgere de informație (leakage) și duplicate** | Dacă aceeași imagine (sau aproape aceeași) apare și în train și în test, modelul „a văzut deja răspunsul”, iar rezultatul este prea optimist. De aceea căutăm duplicate exacte (SHA-256) și aproape-duplicate (pHash) și le ținem în același subset. | `functions/duplicates.py`, `functions/split.py` |
| **Dezechilibru între clase** | Clasa `normal` are 4390 din 6433 de imagini (~68%). Un model care spune mereu „normal” ar avea accuracy mare, dar ar fi inutil. Folosim ponderi pe clase (`class_weight="balanced"`, pierdere ponderată). | `functions/baseline.py`, `functions/cnn.py` |
| **Macro-F1** | Pentru fiecare clasă calculăm F1 = media armonică dintre precizie și recall, apoi facem media simplă pe cele 5 clase. Fiecare clasă contează la fel, deci clasele mici nu sunt ignorate. | `results/metrics/*_test.json` |
| **Precizie / recall** | *Precizie*: din imaginile pe care modelul le-a numit „fire”, câte chiar sunt incendii? *Recall*: din incendiile reale, câte a găsit modelul? | `results/metrics/per_class_test.csv` |
| **Matrice de confuzie** | Tabel cu clasa reală pe rânduri și clasa prezisă pe coloane. Diagonala = corect; restul = ce se confundă cu ce. | `results/figures/confusion_*_test.png` |
| **Robustețe** | Cât de mult scade performanța dacă imaginea e mai neclară (blur), mai întunecată/luminoasă sau puternic comprimată (JPEG). Simulează condiții reale de zbor. | `results/metrics/robustness_test.csv` |
| **Overfitting** | Modelul învață pe de rost train-ul și greșește pe imagini noi. Îl detectăm când scorul pe train crește, iar cel pe validare scade; îl limităm cu augmentare și early stopping. | `results/metrics/improved_history.csv` |

---

## 2. Instalare

Aveți nevoie de Python 3.10+ (rularea AI a folosit 3.11.17) și de aproximativ 3 GB liberi pentru date (arhiva AIDER + imaginile dezarhivate).

### 2.1 Windows (PowerShell)
```powershell
cd C:\cale\catre\aia_aerial_emergency
py -3.11 -m venv .venv
.venv\Scripts\Activate.ps1          # dacă e blocat: Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
```
Apoi, în `configs/config.yaml`, schimbați `data.data_root` și `data.download_dir` într-o cale Windows (de exemplu
`D:/aider_data/AIDER` și `D:/aider_data`; folosiți `/`, nu `\`).

### 2.2 Linux / macOS
```bash
cd ~/aia_aerial_emergency
python3 -m venv .venv
source .venv/bin/activate
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
```
Dacă aveți placă video NVIDIA, instalați varianta CUDA a lui torch de pe pytorch.org; `improved.device: auto` o va folosi automat.

---

## 3. Ordinea exactă a comenzilor

**Recomandare:** ca să nu suprascrieți rezultatele instrumentului AI, faceți o copie a configurației și rulați cu ea:
```bash
cp configs/config.yaml configs/config_team.yaml     # Windows: copy configs\config.yaml configs\config_team.yaml
```
În `config_team.yaml` schimbați `paths.results_dir: results_team`, `paths.models_dir: models_team`,
`paths.gallery_dir: results_team/gallery`, apoi adăugați `--config configs/config_team.yaml` la fiecare comandă `main.py`.
(Fișierul `config_team.yaml` **nu** există încă în repository — îl creează echipa. Verificați în cod că toate ieșirile urmează
`paths.*`; dacă un fișier tot ajunge în `results/`, corectați și notați în LOG.)

| # | Comandă | Durată măsurată la rularea AI (8 nuclee CPU) | Ce verificați |
|---|---|---|---|
| 0 | `python -m pytest -v` | câteva secunde | 13 teste „passed” |
| 1 | `python main.py download` | depinde de internet | MD5 corect, 5 subfoldere în `data_root` |
| 2 | `python main.py check` | 23,56 s | 6433 imagini, 0 corupte, 2 perechi exacte, 567 perechi aproape-duplicate |
| 3 | `python main.py split` | rapid | 4506 / 965 / 962, suprapunere 0 |
| 4 | `python main.py baseline` | 246,8 s | SVM C=1 ales pe validare (macro-F1 0,6175) |
| 5 | `python main.py improved` | 1015,9 s | cea mai bună epocă 11, val macro-F1 0,9427 |
| 6 | `python main.py evaluate` | 15,35 s | **o singură dată!** cifrele din secțiunea 4 |
| 7 | `python main.py robustness` | 83,73 s | tabelul de robustețe |
| 8 | `python main.py gallery` | rapid | miniaturi ale erorilor (nu se predau — imagini AIDER) |
| 9 | `python app/app.py` (opțional `--model baseline`, `--port 7861`) | — | deschideți http://127.0.0.1:7860 pe calculatorul vostru |

Durata pentru `download` nu a fost măsurată separat aici. Pașii 2–7 se pot rula și împreună: `python main.py all`.

---

## 4. Rezultate așteptate vs. măsurate

„Măsurat (AI)” = citit din `results/` după rularea instrumentului AI. Coloana „Echipa” o completați voi după rulare.
Diferențe mici la modelul CNN sunt normale (alte procesoare/versiuni pot da altă ordine a operațiilor); diferențe mari trebuie explicate în LOG.

| Mărime | Măsurat (AI) | Echipa |
|---|---|---|
| Imagini totale / corupte | 6433 / 0 | |
| Train / val / test | 4506 / 965 / 962 | |
| Soluție trivială (mereu „normal”) pe test: accuracy / macro-F1 | 0,684 / 0,162 | |
| Baseline – val macro-F1 (SVM C=1) | 0,6175 | |
| Baseline – test accuracy / macro-F1 | 0,7370 / 0,5809 | |
| Îmbunătățit – val macro-F1 (epoca 11) | 0,9427 | |
| Îmbunătățit – test accuracy / macro-F1 | 0,9647 / 0,9451 | |
| Erori pe test (baseline / îmbunătățit) | 253 / 34 | |
| Timp inferență / imagine (baseline / îmbunătățit) | 10,42 ms / 11,01 ms | |
| Mărime fișier model (baseline / îmbunătățit) | 30,96 MB / 6,22 MB | |
| Îmbunătățit, blur r=3 – macro-F1 | 0,8527 | |
| Îmbunătățit, JPEG q=10 – macro-F1 | 0,8553 | |

Sursa fiecărei cifre: `results/metrics/comparison_test.csv`, `baseline_val.json`, `improved_val.json`, `inference_time.json`,
`robustness_test.csv`, `results/data_checks/`, `results/timings.json`.

---

## 5. Probleme frecvente și soluții

| Problemă | Cauză probabilă | Soluție |
|---|---|---|
| `unable to allocate shared memory (shm)` | DataLoader cu mai multe procese într-un container cu `/dev/shm` mic | lăsați `improved.num_workers: 0` |
| Antrenare extrem de lentă (un batch durează zeci de secunde) | prea multe fire de execuție față de nucleele reale | `improved.torch_threads` = nr. real de nuclee; în Linux/containere verificați `cat /sys/fs/cgroup/cpu.max` (ex. `800000 100000` = 8 nuclee), nu doar `nproc`. La rularea AI, 32 de fire pe 8 nuclee au dus la ~24 s/batch |
| Descărcarea AIDER eșuează / se întrerupe | rețea, Zenodo lent | descărcați manual de pe https://zenodo.org/records/3888300 sau `curl -L -C - -o AIDER.zip "<url>"` (reia descărcarea), verificați MD5-ul din `config.yaml`, apoi dezarhivați în `download_dir` |
| Eroare la descărcarea ponderilor ImageNet | fără internet la primul `improved` | conectați-vă la internet o dată (ponderile se salvează în cache-ul torch); testele folosesc `pretrained: false` |
| CPU lent / laptop slab | 224 px × 15 epoci | `improved.image_size: 160`, `improved.epochs: 8`, `batch_size: 16`; notați schimbarea în LOG și în raport (rezultatele vor fi diferite) |
| `data_root does not exist` | cale greșită | verificați că `data.data_root` indică folderul cu cele 5 subfoldere |
| Portul 7860 e ocupat | altă aplicație Gradio pornită | `python app/app.py --port 7861` |
| `Test set already evaluated` | protecție intenționată | setul de test se folosește o singură dată. Nu folosiți `--force` decât dacă înțelegeți consecința și o declarați în raport. Cu `config_team.yaml` și alt `results_dir` aveți propria evaluare unică |
| Lipsă memorie RAM | imagini păstrate în memorie | reduceți `batch_size` și/sau `image_size` |

---

## 6. Limitări (de spus deschis în raport și la prezentare)
- AIDER nu are metadate despre eveniment/locație: imagini din același eveniment pot fi și în train și în test → rezultate posibil optimiste.
- 2 perechi de imagini identice au etichete diferite (`normal` vs `traffic_incident`).
- Un singur seed (42), o singură împărțire, fără interval de încredere.
- Scorurile nu sunt probabilități calibrate (încercarea de calibrare Platt a SVM-ului a eșuat: val macro-F1 0,2603).
- Nu s-a testat încă pe imagini noi, din alte surse ([DE FĂCUT DE ECHIPĂ] în W11).

## 7. Etică și siguranță
- Prototip academic: **nu** se folosește pentru decizii reale de intervenție.
- Un fals negativ (urgență ratată, clasificată „normal”) este mai grav decât un fals pozitiv; modelul îmbunătățit a avut 14 FN și 16 FP pe test.
- Imaginile AIDER au licența lor (vezi `data/README.md`); nu se redistribuie imaginile în repository sau în arhiva predată.
- Imaginile proprii de test nu trebuie să conțină persoane identificabile fără acord.

## 8. Declararea utilizării AI (Proiect.pdf p. 14)
Recomandare: spuneți-i transparent profesoarei că punctul de pornire (cod, rulare, ciorne de documente) a fost generat de un instrument AI
și arătați ce ați verificat și modificat voi. Formulare sugerată pentru raport (în engleză, tabel):

| Tool | Purpose | Example |
|---|---|---|
| AI coding agent (Abacus.AI) | Generated the initial Python code, tests, configuration and ran the full pipeline on 2026-11-04 | `functions/cnn.py`, `RUN_EVIDENCE.md` |
| AI coding agent (Abacus.AI) | Drafted documentation, weekly plan and the report draft | `documents/`, `Final_Report_DRAFT.md` |
| [TO DO BY TEAM] | What the team changed/verified itself | e.g. re-ran all steps, rewrote section 2 in own words |

Text sugerat: *„The initial code and documentation drafts were generated by an AI tool. We re-ran every step, verified the reported numbers
against our own run, modified [ce anume] and we can explain every part of the code.”* — folosiți-l **doar** după ce este adevărat.

## 9. Ce trebuie să știe fiecare membru să explice
- Răzvan (date + evaluare + documentație — rol propus): de unde vin datele, cum se caută duplicatele, de ce împărțire pe grupuri, ce e macro-F1, matricea de confuzie, robustețea.
- Dragoș (modele + integrare — rol propus): ce sunt HSV/HOG și SVM, transfer learning, de ce MobileNetV3-Small, early stopping, cum funcționează aplicația Gradio.
- Amândoi: tot pipeline-ul, pentru că la susținere întrebările pot fi adresate oricui.
