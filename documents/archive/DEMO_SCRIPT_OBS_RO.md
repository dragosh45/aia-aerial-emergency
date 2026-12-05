# Scenariu demo OBS (~2:30 min) — Aplicația Gradio

> **Înainte de Record:** în terminal rulați `python app/app.py`, apoi deschideți `http://127.0.0.1:7860`.
> Setați modul **Comparație: Baseline vs. MobileNetV3-Small**, bifați **Grad-CAM** și lăsați stratul **Ultimul strat — features[12]**.
> Toate cifrele de mai jos provin din `results_team/` (test AIDER) și `results_team/external_w11/` (set extern).

---

## Pasul 1 · Intro + fluxul dronei (0:00 – 0:30)

**[ACȚIUNE]** Arătați pagina, apoi deschideți secțiunea **„🚁 Cum ajung imaginile aici?”**. După ce terminați de vorbit, o închideți.

**[SPUNEȚI]**
> „Aceasta este aplicația noastră de triaj vizual pentru imagini aeriene de urgență. **Ambele modele sunt deja antrenate** pe setul AIDER și salvate local, așa că aplicația doar le încarcă și face inferență pe CPU, fără să mai antreneze nimic.
> În scenariul real, drona transmite cadrele către stația operatorului, AI-ul le clasifică și le pune într-o coadă de priorități, iar un om confirmă. O extensie hardware posibilă este un Raspberry Pi la bordul dronei, care clasifică direct și trimite doar imaginile cu posibile urgențe.
> **Imaginile pe care le testez acum nu au fost folosite deloc la antrenare.** Provin dintr-un set extern de pe Wikimedia Commons, fără nicio suprapunere cu AIDER.”

---

## Pasul 2 · Comparație Baseline vs. MobileNetV3 pe setul EXTERN (0:30 – 1:20)

**[ACȚIUNE]**
1. Click pe **prima poză** din **🌍 Set EXTERN** (`ext_fire_01`, incendiu de pădure), apoi pe **Clasifică imaginea**.
2. Arătați tabelul comparativ, cele două bare de scoruri și harta Grad-CAM.
3. *(Opțional)* Faceți la fel pentru a **2-a poză externă** (`ext_traffic_01`, accident pe autostradă).

**[SPUNEȚI]**
> „Când apăs **Clasifică imaginea**, aceeași poză trece prin ambele modele pre-antrenate.
> **Baseline-ul clasic** o clasifică greșit ca `normal`. **MobileNetV3-Small** detectează corect `fire`, cu 95%.
>
> **De ce greșește baseline-ul?** Nu „înțelege” scena. Folosește doar trăsături fixe, alese de om: o **histogramă de culori HSV** (câtă culoare de fiecare fel apare în poză, fără să știe unde) și **HOG** (direcțiile muchiilor), pe o imagine micșorată la 128 de pixeli. Aici predomină pădurea verde și cerul, iar focul ocupă puțini pixeli, așa că pentru baseline poza arată ca un peisaj normal.
>
> **De ce este MobileNetV3 mai bun?** Este o rețea convoluțională **pre-antrenată pe ImageNet**, adică pe peste un milion de imagini, pe care am adaptat-o la clasele noastre prin **transfer learning**. Nu îi spunem noi ce trăsături să caute: le **învață singură**, ierarhic, de la margini și texturi până la obiecte precum fum, flăcări, apă sau mașini, și ține cont de context.
> Arhitectura e făcută pentru dispozitive mobile: convoluții separabile, un mecanism de atenție pe canale și doar **1,5 milioane de parametri, adică 6,2 MB**. Pe validare a depășit chiar EfficientNet-B0, care e de 2,6 ori mai mare.
> Harta **Grad-CAM** ne arată unde s-a uitat rețeaua: zona galbenă cade exact pe coloana de fum și pe flăcări, deci decizia are sens.”

*(Dacă arătați și accidentul:)*
> „La fel aici: baseline-ul ratează accidentul și spune `normal`, iar MobileNetV3 îl prinde ca `traffic_incident`, cu 99,5%, concentrându-se pe mașinile implicate.”

---

## Pasul 3 · Caz greu + cât de des greșește modelul (1:20 – 2:00)

**[ACȚIUNE]** Click pe a **3-a poză externă** (`ext_traffic_05`, accident filmat noaptea), apoi pe **Clasifică imaginea**.

**[SPUNEȚI]**
> „Acum un caz dificil: un accident filmat noaptea. Aici **ambele modele greșesc**. Baseline-ul vede o imagine întunecată cu reflexii de lumină, iar histograma de culori seamănă cu apa întunecată, așa că prezice inundație. MobileNetV3 spune `normal` cu scor mare, pentru că imaginile de noapte sunt rare în AIDER.
>
> **Cât de des greșește?** Am evaluat o singură dată, pe 962 de imagini de test AIDER nevăzute:
> – greșește la **27 de imagini, adică 2,8%**;
> – **ratează 9 din 304 urgențe, adică 3%**, față de 84 ratate de baseline;
> – dă alarmă falsă la **13 din 658 de scene normale, adică 2%**.
> Pe setul extern, cu evenimente complet noi, scade la **18 din 25 corecte (72%)**, față de doar 32% pentru baseline.
> Mai important, **aproape jumătate dintre greșeli (13 din 27) au fost făcute cu un scor peste 90%**. Deci un scor mare nu garantează că predicția e corectă.
> De aceea sistemul este doar un **asistent human-in-the-loop**: AI-ul prioritizează imaginile, iar decizia finală o ia omul.”

---

## Pasul 4 · Concluzie + extensii viitoare (2:00 – 2:30)

**[ACȚIUNE]** Lăsați pe ecran UI-ul cu ultima comparație reușită (sau reveniți la `ext_fire_01`).

**[SPUNEȚI]**
> „**În concluzie:** pe setul de test AIDER, MobileNetV3-Small a crescut macro-F1 de la **0,58 la 0,95**. Urgențele ratate au scăzut de **peste 9 ori**, iar modelul are doar **6,2 MB** și clasifică o imagine în circa **12 milisecunde** pe un singur nucleu de procesor. Harta Grad-CAM face fiecare decizie verificabilă pentru operator.
>
> **Ca extensii viitoare:**
> – rularea modelului **direct pe dronă**, pe un Raspberry Pi 5 sau Jetson, cu export ONNX sau INT8;
> – **date de antrenare noi**: imagini de noapte, ceață, ploaie și cadre reale de dronă;
> – **calibrarea scorurilor** prin temperature scaling, ca scorul afișat să reflecte mai bine încrederea reală;
> – **localizarea zonei afectate** în imagine și transmiterea ei cu coordonate GPS.
> Vă mulțumim!”

---

### Cifre de reper (să nu le încurcați)
| Metrică | Baseline | MobileNetV3-Small |
|---|---:|---:|
| Macro-F1 test AIDER (962 img.) | 0.5809 | **0.9548** |
| Acuratețe test AIDER | 73.7% | **97.2%** |
| Erori totale / urgențe ratate | 253 / 84 | **27 / 9** |
| Set extern (25 img.) corecte / macro-F1 | 8 (32%) / 0.34 | **18 (72%) / 0.73** |
| Dimensiune model / latență CPU (1 nucleu) | 31 MB / ~6.5 ms | **6.2 MB / ~12 ms** |
