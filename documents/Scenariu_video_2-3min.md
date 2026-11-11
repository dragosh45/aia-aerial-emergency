# Scenariu video 2–3 minute (livrabil W13)

> ## ⛔ VIDEO NEPRODUS — de filmat de echipă cu aplicația reală
> `documents/Demo.mp4` **nu există**. Instrumentul AI nu poate filma. Echipa înregistrează ecranul (OBS Studio / Xbox Game Bar pe Windows / SimpleScreenRecorder pe Linux)
> cu aplicația pornită pe laptopul propriu și cu vocea membrilor. Folosiți doar imagini AIDER (cu citare) sau imagini proprii legale, fără persoane identificabile.

| # | Timp | Cadru (ce se vede) | Text vorbit (propunere) | Cine |
|---|---|---|---|---|
| 1 | 0:00–0:15 | Slide titlu: temă, echipă, disciplină | „Suntem Răzvan Goga și Dragoș Preda. Proiectul nostru clasifică automat situații de urgență din imagini aeriene.” | Răzvan |
| 2 | 0:15–0:35 | 3–4 imagini AIDER (câte o clasă) | „După un dezastru, dronele produc sute de imagini. Vrem să ajutăm operatorul să vadă primele imaginile cu posibile urgențe: clădiri prăbușite, incendii, inundații, accidente.” | Răzvan |
| 3 | 0:35–0:55 | `class_distribution.png` + tabelul de împărțire | „Am folosit setul public AIDER, 6433 de imagini, din care 68% normale. Am eliminat scurgerile între antrenare și test grupând duplicatele.” | Răzvan |
| 4 | 0:55–1:15 | Schema: baseline vs. MobileNetV3-Small | „Am comparat un model clasic, cu trăsături de culoare și formă și SVM, cu o rețea preantrenată MobileNetV3-Small adaptată prin transfer learning.” | Dragoș |
| 5 | 1:15–1:40 | Terminal: `python app/app.py`; browser cu interfața | „Aplicația rulează local. Încărcăm o imagine…” (încărcare imagine incendiu) „…și vedem clasa prezisă și scorurile.” | Dragoș |
| 6 | 1:40–2:00 | Încă 2 imagini (inundație, normal) + un caz greșit | „Modelul greșește și el – aici un accident este văzut ca scenă normală. De aceea decizia rămâne la operator.” | Dragoș |
| 7 | 2:00–2:25 | Tabelul comparativ + matricea de confuzie (cifrele **echipei**) | „Pe același set de test, macro-F1 a crescut de la [valoarea baseline] la [valoarea modelului îmbunătățit].” | Răzvan |
| 8 | 2:25–2:45 | Slide limite + avertisment | „Limite: imagini de pe internet, fără metadate de eveniment, scoruri necalibrate. Este un prototip academic.” | Răzvan |
| 9 | 2:45–3:00 | Slide final: declarația AI, mulțumiri | „Am folosit un instrument AI pentru codul de pornire, declarat în raport; noi l-am verificat, rerulat și extins.” | Dragoș |

## Listă de verificare înainte de predare
- [ ] Durata 2:00–3:00; rezoluție ≥ 1280×720; sunet clar.
- [ ] Cifrele spuse/afișate = cifrele din raportul final.
- [ ] Fără date personale; sursele imaginilor menționate.
- [ ] Salvat ca `documents/Demo.mp4` și încărcat pe e-learning.
