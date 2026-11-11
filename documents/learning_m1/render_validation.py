"""Render saved baseline validation metrics as SVG; never loads or runs models."""
import argparse,json
from pathlib import Path
from html import escape

def render(results):
    data=json.loads((results/'metrics/baseline_val.json').read_text())['val_metrics']
    names=list(data['per_class']);cm=data['confusion_matrix'];mx=max(map(max,cm))
    out=results/'figures/baseline_validation_study.svg';out.parent.mkdir(parents=True,exist_ok=True)
    parts=['<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="660" viewBox="0 0 1200 660">','<rect width="1200" height="660" fill="white"/>']
    def text(x,y,s,size=18):parts.append(f'<text x="{x}" y="{y}" font-family="Arial" font-size="{size}" fill="#102c46">{escape(str(s))}</text>')
    text(30,40,f'Baseline validation / n={data["n"]}',28)
    text(30,75,'Rows: true classes. Columns: predicted classes. Source: saved baseline_val.json.')
    for j,n in enumerate(names):text(300+j*140,120,n.replace('_',' ')[:15],14)
    for i,row in enumerate(cm):
        text(30,170+i*85,names[i],17)
        for j,n in enumerate(row):
            x,y=300+j*140,135+i*85
            parts.append(f'<rect x="{x}" y="{y}" width="138" height="83" fill="#1576b8" fill-opacity="{.05+.65*n/mx}"/>')
            text(x+55,y+50,n,23)
    text(30,610,f'Accuracy {data["accuracy"]:.4f} | Macro-F1 {data["macro_f1"]:.4f} | No new inference performed.',22)
    parts.append('</svg>');out.write_text('\n'.join(parts));return out

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--results',type=Path,required=True)
    print(render(ap.parse_args().results))
