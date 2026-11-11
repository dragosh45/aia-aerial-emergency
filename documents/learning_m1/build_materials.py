"""Build learning figures/inventory from saved files. Does not import or run ML code.
Run: python3 documents/learning_m1/build_materials.py
PDFs: ./build_pdfs.sh (requires pandoc and typst).
"""
from pathlib import Path
from html import escape
import ast,csv,json,hashlib
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
OUT=HERE/'assets'; OUT.mkdir(exist_ok=True)
from svg_tools import SVG,NAVY,BLUE,TEAL,ORANGE,MUTED

s=SVG('01 / Code flow: command -> pipeline step -> specialised functions','Arrows show function calls; files under results/ connect separate command invocations.',660)
s.box(30,105,300,105,'main.py: main(argv)','argparse -> load_config()\nSTEPS[step](cfg)')
s.box(395,105,360,105,'pipeline.py: step_baseline(cfg)','load split -> features -> fit/select\n-> save model + validation metrics')
s.arrow(330,157,395,157)
s.box(845,105,325,105,'app/app.py: build_demo()','Separate entry point\nPredictor -> saved model',TEAL)
s.box(30,285,270,115,'Check','manifest.build_manifest()\nduplicates: SHA-256 + pHash\n-> manifest.csv')
s.box(325,285,260,115,'Split','split.grouped_stratified_split()\ncheck_no_leakage()\n-> split.csv')
s.box(610,285,260,115,'Baseline','features.extract_many()\nbaseline.select_and_train()\n-> model_baseline.joblib',ORANGE)
s.box(895,285,275,115,'Improved (later)','datasets.make_loader()\ncnn.build_model/train_model()\n-> model_improved.pt',TEAL)
for x in [300,585,870]:s.arrow(x,340,x+25,340)
s.text(30,455,'M1: understand and reproduce check, split and baseline; explain validation results.',21,BLUE,weight='bold')
s.box(30,490,1140,115,'Final evaluation and robustness (later)','evaluate: both saved models -> same held-out test -> metrics.py -> confusion matrices / CSV / JSON\nrobustness: applies fixed image corruptions, then inference; it does not train the models.',MUTED)
s.save('01_code_flow')
s=SVG('02 / Baseline: how one command becomes a trained classifier','python main.py baseline --config configs/config_study.yaml',720)
s.box(25,100,350,100,'pipeline.step_baseline(cfg)','split.csv -> train and val DataFrames\n_paths(): data_root / rel_path')
s.box(425,100,350,100,'features.extract_many(paths)','_one() -> load_rgb() -> extract_features()\njoblib parallelises image processing')
s.arrow(375,150,425,150)
s.box(825,100,350,100,'NumPy arrays','Xtr [4506,1796], ytr [4506]\nXva [965,1796], yva [965]',TEAL)
s.arrow(775,150,825,150)
s.box(25,285,350,140,'baseline.select_and_train()','For each of five candidates:\nmake_classifier().fit(Xtr,ytr)\npredict(Xva) -> macro-F1\nKeep the highest validation score',ORANGE)
s.box(425,285,350,140,'sklearn Pipeline','StandardScaler.fit: train mean/std\nSVM.fit: train decision boundaries\nValidation: transform + predict\nNo fitting on validation images',ORANGE)
s.arrow(375,350,425,350)
s.arrow(1000,200,1000,240);s.arrow(1000,240,200,240);s.arrow(200,240,200,285)
s.box(825,285,350,140,'Selected fitted object','StandardScaler + SoftmaxSVC\nRBF kernel, C=1\nAlready fitted on train only\nNo final train+val refit',TEAL)
s.arrow(775,350,825,350)
s.box(25,510,550,125,'save_baseline() -> model_baseline.joblib','dict: pipeline, classes, feature_params\nThe saved model does not contain the original images.',TEAL)
s.box(625,510,550,125,'compute_metrics() -> baseline_val.json','selected candidate + candidate scores + validation metrics\nAlso: feature dimension and total training time',BLUE)
s.arrow(995,425,995,475);s.arrow(995,475,300,475);s.arrow(300,475,300,510);s.arrow(995,475,900,510)
s.save('02_baseline_calls')
s=SVG('03 / Data model: files on disk and Python objects','A folder label, a CSV row, a feature vector and a trained model are different objects.',750)
s.box(25,100,350,115,'Image files (outside project)','AIDER/fire/fire_imageXXXX.jpg\nJPEG bytes -> PIL.Image RGB\nOriginal resolution varies')
s.box(425,100,350,115,'manifest.csv -> pd.DataFrame','rel_path, label, size_bytes, sha256\nreadable, width, height, mode, error\nphash, cluster_id, cluster_size')
s.arrow(375,157,425,157)
s.box(825,100,350,115,'split.csv -> pd.DataFrame','rel_path, label, sha256\ncluster_id, cluster_size, split\nOne row per readable image',TEAL)
s.arrow(775,157,825,157)
s.box(25,305,350,135,'cfg: dict (from YAML)','data: root, URL, checksum\npaths: results, models, gallery\nbaseline/improved: hyperparameters\nseed, split, evaluation, robustness',MUTED)
s.box(425,305,350,135,'classes: list[str] -> label ID','0 collapsed_building; 1 fire\n2 flooded_areas; 3 normal\n4 traffic_incident\nImage pixels do not encode this ID',ORANGE)
s.box(825,305,350,135,'Training representations','Baseline: X ndarray [N,1796]\nCNN: Dataset -> DataLoader\nBatch x Tensor [B,3,224,224]\ny Tensor [B] of integer labels',TEAL)
s.arrow(1000,215,1000,305);s.arrow(775,370,825,370)
s.box(25,540,550,115,'Baseline bundle: dict in .joblib','pipeline: fitted StandardScaler + classifier\nclasses: ordered names; feature_params: preprocessing recipe',ORANGE)
s.box(625,540,550,115,'CNN checkpoint: dict in .pt','state_dict: named learned tensors and buffers\narch, classes, image_size: reconstruction metadata',TEAL)
s.arrow(1000,440,900,540);s.arrow(1000,475,300,475);s.arrow(300,475,300,540)
s.save('03_data_model')
s=SVG('04 / Image -> numbers -> prediction','The baseline uses fixed descriptors. The CNN learns its visual features.',670)
s.box(30,110,250,120,'JPEG -> PIL.Image','RGB image: H x W x 3\nPixel values: integers 0..255\nLabel comes from folder')
s.box(350,110,360,120,'Baseline: 128 x 128 RGB','HSV histograms: 16 + 8 + 8 = 32\nGrayscale HOG: 1764\nConcatenate -> float32 [1796]',ORANGE)
s.box(800,110,370,120,'Fitted scaler -> RBF-SVM','Batch X: [N,1796]\nDecision scores: [N,5]\nargmax -> class ID -> class name',ORANGE)
s.arrow(280,165,350,165);s.arrow(710,165,800,165)
s.box(350,335,360,140,'CNN preprocessing: 224 x 224','Resize -> optional train augmentation\nToTensor: [3,224,224] float32\nDivide by 255, then normalise\nBatch: [B,3,224,224]',TEAL)
s.box(800,335,370,140,'MobileNetV3-Small','Learned feature maps -> pool -> head\nLogits: [B,5]\nCE(logits,y): training loss\nSoftmax + argmax: inference',TEAL)
s.arrow(160,230,160,405);s.arrow(160,405,350,405);s.arrow(710,405,800,405)
s.text(30,540,'y: [B] integer class IDs, e.g. fire = 1. Labels are targets, never an input image channel.',20,NAVY)
s.text(30,580,'Implementation detail: make_loader caches resized PIL images; eval_transform resizes again.',18,MUTED)
s.text(30,610,'The demo directly resizes the original PIL image. Do not assume bit-for-bit identical preprocessing.',18,MUTED)
s.save('04_image_to_numbers')
s=SVG('05 / Transfer learning: what is transferred and what changes','Implemented in cnn.build_model() and cnn.train_model(); full network fine-tuning.',720)
s.box(25,105,350,145,'Before: ImageNet model','MobileNetV3-Small architecture\nPretrained visual-layer weights\nOriginal classifier: 1000 outputs\nLoaded by torchvision')
s.box(425,105,350,145,'Replace the last layer','m.classifier[3] = nn.Linear(...)\nSame input width: 1024\nNew output width: 5\nNew head starts randomly',ORANGE)
s.box(825,105,350,145,'Fine-tune on AIDER','AdamW(model.parameters(), ...)\nAll layers can change\nWeighted cross-entropy\nNo frozen feature extractor',TEAL)
s.arrow(375,170,425,170);s.arrow(775,170,825,170)
s.box(25,340,250,120,'Forward pass','x [B,3,224,224]\nmodel(x) -> logits [B,5]\nCompare with labels y')
s.box(325,340,250,120,'Loss','CrossEntropyLoss\nClass-frequency weights\nOne scalar for this batch',ORANGE)
s.box(625,340,250,120,'Backpropagation','loss.backward()\nCompute gradients\nNo weight update yet',ORANGE)
s.box(925,340,250,120,'Update weights','opt.step()\nAdamW changes weights\nRepeat for next batch',TEAL)
for a,b in [(275,325),(575,625),(875,925)]:s.arrow(a,400,b,400)
s.box(25,540,1150,115,'After each epoch: validate without weight updates','predict_loader(): model.eval() + torch.no_grad() -> validation macro-F1 -> keep best state_dict\nAfter 4 consecutive non-improving epochs: stop; restore best validation weights and save checkpoint.',MUTED)
s.save('05_transfer_learning')
s=SVG('06 / Inference: a saved model answers a new image','python app/app.py --model baseline   OR   python app/app.py --model improved',600)
s.box(25,105,350,110,'Startup: build_demo(kind)','Predictor(model_path,kind)\nLoad bundle/checkpoint once\nNo fit(), backward() or step()')
s.box(425,105,350,110,'User uploads a PIL image','Gradio button -> run(img)\npred.predict(img)\n-> predict_proba(img)')
s.box(825,105,350,110,'Preprocess + model','Baseline: extract_features -> pipeline\nCNN: eval_transform -> model\nFive normalised scores')
s.arrow(375,160,425,160);s.arrow(775,160,825,160)
s.box(25,335,550,145,'Predictor.predict(): Python dict','label: class name\nscore: largest model score\nprobabilities: {class_name: score} (API field name)\nwarning: academic-prototype text',TEAL)
s.box(625,335,550,145,'Gradio output -> human interpretation','Predicted class + five scores + warning\nA score of 0.95 is not a guarantee of correctness.\nRepeated inference on one image is not training.\nNo automatic emergency action is implemented.',MUTED)
s.arrow(1000,215,1000,275);s.arrow(1000,275,300,275);s.arrow(300,275,300,335);s.arrow(575,405,625,405)
s.save('06_inference')
summary=json.loads((ROOT/'results/data_checks/data_summary.json').read_text())
s=SVG('AIDER / Five classes, 6433 RGB images','Source: saved manifest and data_summary.json; the full image dataset is not bundled here.',520)
for i,(name,n) in enumerate(summary['class_folders'].items()):
 y=115+i*64;s.text(30,y+23,name.replace('_',' '),22)
 s.s.append(f'<rect x="305" y="{y}" width="{n/4390*740:.1f}" height="34" rx="4" fill="{TEAL if name=="normal" else BLUE}"/>');s.text(1070,y+24,str(n),23,weight='bold')
s.text(30,470,'Normal: 68.2% of all images. Report metrics that give every class equal weight.',21,MUTED)
s.save('07_class_counts')
v=json.loads((ROOT/'results/metrics/baseline_val.json').read_text());cm=v['val_metrics']['confusion_matrix']
names=['Collapsed','Fire','Flooded','Normal','Traffic']
s=SVG('Baseline / Validation confusion matrix (965 images)','Rows = true class; columns = predicted class. Values read from baseline_val.json.',660)
ox,oy,cell=330,150,80
for j,n in enumerate(names):s.text(ox+j*cell+40,oy-20,n,18,anchor='middle')
for i,row in enumerate(cm):
 s.text(ox-20,oy+i*cell+48,names[i],18,anchor='end')
 for j,n in enumerate(row):
  s.s.append(f'<rect x="{ox+j*cell}" y="{oy+i*cell}" width="{cell}" height="{cell}" fill="{BLUE}" fill-opacity="{.06+.94*n/566}" stroke="white" stroke-width="2"/>')
  s.text(ox+j*cell+40,oy+i*cell+48,str(n),24,'white' if n>280 else NAVY,anchor='middle',weight='bold')
s.text(800,220,'Accuracy: 0.7668',25,BLUE,weight='bold');s.text(800,265,'Macro-F1: 0.6175',25,TEAL,weight='bold')
s.text(800,340,'Example: fire row',22,weight='bold');s.text(800,380,'37 of 78 fires found\n20 fires predicted normal\nFire recall = 37/78 = 0.474',20)
s.text(30,610,'Recorded reference run: 4 Nov 2026. Local reproduction is still pending.',19,MUTED)
s.save('08_baseline_validation')
s=SVG('09 / Why the descriptor has 1796 numbers','A feature vector summarises the image. Its entries are not class probabilities.',660)
s.box(25,105,340,145,'HSV: colour proportions','H: hue (colour family), 16 bins\nS: saturation (colour intensity), 8\nV: brightness, 8\nTotal = 32 values',ORANGE)
s.box(430,105,340,145,'HOG: edge orientations','128 x 128 grayscale image\n16 x 16 px/cell -> 8 x 8 cells\n2 x 2 cells/block -> 7 x 7 blocks\n9 orientation bins/cell',BLUE)
s.box(835,105,340,145,'Concatenate descriptors','HSV: 32 numbers\nHOG: 7 x 7 x 2 x 2 x 9 = 1764\nFinal vector: 32 + 1764 = 1796\nFeature values -> StandardScaler',TEAL)
s.arrow(365,180,430,180);s.arrow(770,180,835,180)
for i in range(9):
 for j in range(9):
  if i<8 and j<8:s.s.append(f'<rect x="{470+i*25}" y="{330+j*25}" width="25" height="25" fill="{BLUE}" fill-opacity="{.25 if i<2 and j<2 else .04}" stroke="{BLUE}" stroke-width="0.7"/>')
s.text(30,370,'Colour loses spatial layout:\na red patch in two corners\ncan yield similar histograms.\nHOG adds local edge patterns.',19)
s.text(800,370,'Highlighted: one 2 x 2 block.\nMove one cell: blocks overlap.\n7 positions along each axis.\nEach block gives 4 x 9 values.',19)
s.text(30,610,'Neither HSV nor HOG learns which features identify a fire; the SVM learns the class boundaries.',19,MUTED)
s.save('09_hsv_hog')
# Inventory of original project files; descriptions are English study material.
desc={
'main.py':'CLI entry point: parse inputs, load settings, seed generators and dispatch stages.',
'README.md':'Original overview, installation instructions, commands and reference results.',
'LOG.md':'Original team log; weekly activity fields are still templates.',
'RUN_EVIDENCE.md':'Provenance, environment, commands, timing and failed attempts of the supplied run.',
'requirements.txt':'Python dependencies and minimum version constraints.',
'.gitignore':'Excludes raw data, caches and generated galleries from version control.',
'configs/config.yaml':'Default data/output paths, seed, split, feature settings and model hyperparameters.',
'app/app.py':'Separate local Gradio entry point; loads a saved model and classifies uploaded images.',
'data/README.md':'Original AIDER source, class descriptions, citations and dataset limitations.',
'data/download_aider.py':'Alternative CLI entry for downloading and verifying the dataset archive.',
'models/README.md':'Describes saved artifacts, metadata and alphabetical class order.',
'models/model_baseline.joblib':'Fitted sklearn scaler/classifier plus classes and HSV/HOG feature settings.',
'models/model_improved.pt':'CNN state_dict plus architecture, class names and image-size metadata.',
'functions/__init__.py':'Marks functions as a Python package.',
'functions/utils.py':'Read YAML, resolve output paths, seed generators, write JSON/logs and capture environment.',
'functions/download.py':'Download AIDER.zip, check its MD5 and extract class folders.',
'functions/manifest.py':'Scan images for paths, labels, dimensions, readability and exact file hashes.',
'functions/duplicates.py':'Compute exact/perceptual matches and join them into union-find clusters.',
'functions/split.py':'Assign whole clusters to subsets and check overlaps; approximate class stratification.',
'functions/features.py':'PIL image -> HSV histograms and HOG -> 1796-value NumPy descriptor.',
'functions/baseline.py':'Create fresh scaler/classifier candidates, fit on train and select using validation F1.',
'functions/cnn.py':'Construct MobileNet/EfficientNet, fine-tune, validate and save/restore model weights.',
'functions/datasets.py':'Paths -> PIL images -> tensor/label pairs -> PyTorch DataLoader batches.',
'functions/transforms.py':'Train-only augmentation; evaluation resize/normalisation; robustness corruptions.',
'functions/metrics.py':'Accuracy, macro-F1, per-class metrics and saved plots.',
'functions/pipeline.py':'Orchestrate each stage and persist its artifacts under configured output directories.',
'functions/predict.py':'Predictor loads a fitted model and returns class, scores and warning for one image.',
'functions/synthetic.py':'Create artificial images for tests; these are not AIDER observations.',
'documents/report/build_pdf.py':'Build the original report through pandoc and Playwright/Chromium.',
'documents/report/make_figures.py':'Create original report figures from saved experiment metrics.',
'documents/report/report.css':'HTML/PDF styles for the original technical report.',
}
def description(p):
 n=p.relative_to(ROOT).as_posix()
 if n in desc:return desc[n]
 if n.startswith('results/gallery/'):return 'Saved error thumbnail; filename gives true and predicted classes.'
 if n.startswith('documents/logs/W'):return 'Original weekly plan and blank fields for actual team activity.'
 if n.startswith('results/logs/attempt1/'):return 'Evidence of an earlier or unsuccessful attempt, not final selected results.'
 if n.startswith('results/logs/'):return 'Stage log; stdout variants also contain terminal output/timings.'
 if n.startswith('results/metrics/'):return 'Saved validation/test metrics, history or guard; data rather than executable code.'
 if n.startswith('results/data_checks/'):return 'Saved image-integrity scan, manifest or duplicate analysis.'
 if n.startswith('results/splits/'):return 'Saved subset assignments, class counts or overlap verification.'
 if p.suffix=='.png':return 'Saved data exploration, model evaluation or report figure.'
 if 'Final_Report_DRAFT' in n:return 'Original English technical-report draft with team placeholders.'
 if n.startswith('tests/'):return 'pytest fixture/test for units or end-to-end synthetic-data plumbing.'
 if n.startswith('documents/'):return 'Original requirement matrix, plan, study note or presentation outline.'
 if n=='results/pytest_output.txt':return 'Saved original test output: 13 passed; not a new test run.'
 if n=='results/environment.json':return 'Software versions and hardware recorded for the supplied run.'
 if n=='results/timings.json':return 'Recorded wall-clock stage timings of the supplied run.'
 if p.name=='.DS_Store':return 'macOS filesystem metadata, unrelated to classification.'
 return 'Auxiliary original project artifact.'
files=sorted(p for p in ROOT.rglob('*') if p.is_file() and HERE not in p.parents and not {'__pycache__','.venv','.pytest_cache','results_m1','models_m1'} & set(p.parts))
with (HERE/'FILE_INVENTORY.csv').open('w') as f:
 w=csv.writer(f);w.writerow(['path','bytes','purpose']);w.writerows((p.relative_to(ROOT),p.stat().st_size,description(p)) for p in files)
lines=['# File and folder map','', 'One or two lines per source module. Every original artifact is listed in `FILE_INVENTORY.csv`.', '', '```text','aia_aerial_emergency/','├── main.py + configs/    command dispatch + settings','├── data/                 source notes/downloader, not the complete image dataset','├── functions/            preparation, features, models, metrics and orchestration','├── models/               fitted model bundles/checkpoints','├── app/                  separate local Gradio interface','├── results/              saved reference artifacts and evidence','├── tests/                unit and synthetic pipeline tests','└── documents/            original plans/report + this English learning package','```','','## Source files: what and why','','| File | Responsibility / reason |','|---|---|']
for n,d in desc.items():lines.append(f'| `{n}` | {d} |')
lines+=['','## Function navigation','','Line numbers are generated from the currently annotated code. `Class.method` denotes an instance method. They are navigation aids, not the execution order. Start with main flow in the learning guide.','','| Module | Function / class | Line |','|---|---|---|']
for p in [ROOT/'main.py',*sorted((ROOT/'functions').glob('*.py')),ROOT/'app/app.py']:
 for node in ast.parse(p.read_text()).body:
  if isinstance(node,(ast.FunctionDef,ast.ClassDef)):
   lines.append(f'| `{p.relative_to(ROOT)}` | `{node.name}` | {node.lineno} |')
   if isinstance(node,ast.ClassDef):
    for m in node.body:
     if isinstance(m,ast.FunctionDef):lines.append(f'| `{p.relative_to(ROOT)}` | `{node.name}.{m.name}` | {m.lineno} |')
lines+=['','## Original documents and generated results','','| Group | Role |','|---|---|','| `documents/00_*`, `01_*` | Compliance matrix and W1–W14 plan; plans are not proof of completed work. |','| `W01_*`, `W02_*`, `W03_*` | Original team sheet, problem background and specification/PEAS draft. |','| `M1_*`, `M2_*`, `W14_*`, `Scenariu_video_*` | Original milestone/defence/video outlines. |','| `documents/logs/W01.md` … `W14.md` | Fourteen weekly templates, not recorded execution evidence. |','| `documents/logs/AI_TOOL_RUN_*` | Attribution of the original AI-tool reference run, distinct from team work. |','| `results/data_checks/` | 6433-row manifest; 569 duplicate pairs; empty corrupted-images table; summary JSON. |','| `results/splits/` | 6433 subset assignments, count table and zero-overlap report. |','| `results/metrics/` | Model selection, histories, validation/test metrics, errors, robustness, timing and test-use guard. |','| `results/figures/`, `documents/report/figures/` | Original report charts; test confusion matrices differ from validation matrices. |','| `results/gallery/` | 40 baseline and 34 improved error thumbnails, not the full dataset. |','| `results/logs/` | Stage logs; attempt1 retains earlier unsuccessful attempts. |','','The outer report PDF and two confusion PNGs are identical copies of their project versions. `AIA_*_Ghid.pdf` is the original Romanian guide/plan. `.obsidian/` is vault configuration. Original colleague-supplied documents are not rewritten here; this package is the English explanation of them.']
(HERE/'01_FILE_MAP_EN.md').write_text('\n'.join(lines)+'\n')

# Consistency checks that require only saved artifacts (no model execution).
def rows(p):
 with p.open() as f:return list(csv.DictReader(f))
manifest=rows(ROOT/'results/data_checks/manifest.csv');split=rows(ROOT/'results/splits/split.csv')
assert len(manifest)==len(split)==6433
assert {x:sum(r['split']==x for r in split) for x in ['train','val','test']}=={'train':4506,'val':965,'test':962}
for col in ['rel_path','sha256','cluster_id']:
 sets={x:{r[col] for r in split if r['split']==x} for x in ['train','val','test']}
 assert not (sets['train']&sets['val'] or sets['train']&sets['test'] or sets['val']&sets['test'])
for model in ['baseline']:
 m=v['val_metrics'];cm=m['confusion_matrix'];n=sum(map(sum,cm));acc=sum(cm[i][i] for i in range(5))/n
 fs=[2*cm[i][i]/(sum(cm[i])+sum(row[i] for row in cm)) for i in range(5)]
 assert abs(acc-m['accuracy'])<1e-12 and abs(sum(fs)/5-m['macro_f1'])<1e-12
report={'checks':'saved CSV/JSON consistency; no training, test evaluation or dependency installation', 'manifest_rows':len(manifest),'split_rows':len(split),'split_overlap':0,'validation_accuracy_recomputed':acc,'validation_macro_f1_recomputed':sum(fs)/5,'original_files_in_inventory':len(files)}
(HERE/'build/artifact_checks.json').write_text(json.dumps(report,indent=2))
print('Built 9 original SVG figures, file map, inventory and saved-artifact consistency checks.')
