"""Create full execution and concept diagrams using actual local function names."""
from svg_tools import SVG,NAVY,BLUE,TEAL,ORANGE,MUTED

s=SVG('11 / main.py: complete control flow','One invocation reads settings, builds a list of steps, then dispatches each selected function.',1090)
items=[('1. Direct execution','python main.py ... -> __main__ -> main(argv=None)'),('2. Define accepted inputs','ArgumentParser + add_argument(): step, config, data-root, force'),('3. Parse supplied values','parse_args(argv) -> args; argv=None means read terminal arguments'),('4. Load one configuration','load_config(args.config) -> YAML -> resolve_paths() -> cfg dict'),('5. Apply override and seed','If --data-root was supplied: replace cfg.data.data_root; set_seed(cfg.seed)')]
for i,(title,body) in enumerate(items):
 y=100+i*118;s.box(30,y,1140,88,title,body)
 if i<4:s.arrow(600,y+88,600,y+118)
s.arrow(600,660,600,700)
s.box(30,710,550,120,'Single-step mode: e.g. baseline','steps = [args.step]\nRuns only step_baseline(cfg)\nReads split.csv; does not call check or split.',ORANGE)
s.box(620,710,550,120,'all mode: six sequential steps','steps = check, split, baseline, improved,\nevaluate, robustness (download excluded)\nBaseline/improved share split, not trained weights.',TEAL)
s.box(30,900,1140,120,'6. for s in steps -> STEPS[s](cfg) -> return / next step','evaluate is dispatched with force=args.force; others receive cfg only.\nEach function writes its outputs. An uncaught error stops the command; later steps do not run.\nThe Gradio app has a separate entry point: python app/app.py; it is not an all-mode step.',MUTED)
s.arrow(300,830,300,900);s.arrow(900,830,900,900);s.save('11_main_run_modes')
s=SVG('12 / Full-run example: why stages have this order','Illustrative commands for a fresh output directory; they were NOT executed to create this guide.',1080)
rows=[('download --config ...','cfg URL + MD5 + download_dir','download.py -> AIDER.zip -> class folders'),('check --config ...','Original images under data_root','manifest.py + duplicates.py -> manifest.csv'),('split --config ...','manifest rows + cluster IDs','split.py -> split.csv + overlap report'),('baseline --config ...','split.csv + original train/val images','features.py + baseline.py -> .joblib + val JSON'),('improved --config ...','Same split.csv + train/val images','datasets.py + cnn.py -> .pt + validation history'),('evaluate --config ...','Both chosen models + test images','metrics.py -> test comparison + guard file'),('robustness --config ...','Saved models + same test images','Perturb -> predict -> robustness_test.csv'),('gallery --config ... (optional)','misclassified_test.csv + original images','load_rgb() -> thumbnails of errors')]
for i,(cmd,inp,out) in enumerate(rows):
 y=110+i*105;s.box(25,y,320,85,cmd,'python main.py '+cmd.split(' ')[0],BLUE)
 s.box(390,y,340,85,'Needs',inp,ORANGE);s.box(775,y,400,85,'Calls -> produces',out,TEAL)
 s.arrow(345,y+42,390,y+42);s.arrow(730,y+42,775,y+42)
s.text(30,990,'M1 stops after baseline. all = rows 2-7. It does not download data, create a gallery or start the app.',19,BLUE,weight='bold')
s.text(30,1025,'Logical dependency: baseline and improved both need split; improved does not require the baseline model.',18,MUTED)
s.save('12_full_run_example')
s=SVG('13 / Configuration and seeds: settings are inputs to the code','Default configs/config.yaml OR --config configs/config_study.yaml -> cfg: nested Python dict.',830)
configs=[('data + paths','Image location, archive URL/MD5;\nresults/models/gallery destinations','download; check; every step writing files'),('split + duplicates','70/15/remainder; pHash threshold 4;\nwhole duplicate clusters stay together','step_check -> step_split'),('baseline','128px; HSV/HOG settings; n_jobs;\nfive model/C candidates','step_baseline -> features + classifiers'),('improved + evaluation','MobileNet; 224px; lr, epochs, batch;\ndevice/threads; timing image count','step_improved -> cnn; evaluate/robustness'),('seed: 42','Initial point for pseudo-random choices;\nsame seed helps repeat their sequence','set_seed -> Python, NumPy, PyTorch')]
for i,(name,body,consumer) in enumerate(configs):
 y=110+i*125;s.box(25,y,550,105,name,body,BLUE);s.box(650,y,525,105,'Who uses this?',consumer,TEAL);s.arrow(575,y+53,650,y+53)
s.text(30,780,'A seed controls randomness, not accuracy. A config records settings, not trained weights or image data.',19,MUTED)
s.save('13_config_and_seed')
# Step diagrams: actual helper calls grouped into readable stages, with input/output reasons.
def step_diagram(num,name,why,inputs,steps,outputs,dependency):
 s=SVG(f'{num} / pipeline.step_{name}(): what runs and why',why,860)
 s.box(25,100,1150,90,'Read / require',inputs,MUTED)
 for i,(title,body,reason) in enumerate(steps):
  row,col=divmod(i,2);x=25+col*600;y=260+row*210
  s.box(x,y,550,165,title,body+'\nWHY: '+reason, BLUE if col==0 else TEAL)
  if col==0:s.arrow(x+550,y+80,x+600,y+80)
  if col==1 and i<len(steps)-1:
   s.arrow(900,y+165,900,y+185);s.arrow(900,y+185,300,y+185);s.arrow(300,y+185,300,y+210)
 s.arrow(600,190,600,225);s.arrow(600,225,300,225);s.arrow(300,225,300,260)
 s.box(25,700,1150,105,'Write / return',outputs+'\n'+dependency,ORANGE)
 s.save(f'{num:02d}_step_{name}')
step_diagram(14,'download','Obtain the original images before any image-processing stage.',
 'cfg.data: url, md5, download_dir. data_root must point to the extracted class folders.',[
 ('_logger(cfg, "download")','get_logger() opens a step log.','keep the command evidence'),
 ('download_and_extract(...)','mkdir destination; md5_file(existing archive).','reuse only a matching archive'),
 ('urlretrieve() + md5_file()','If needed, download with at most two attempts.','check bytes against expected MD5'),
 ('ZipFile.extractall(dest)','Extract image class folders under download_dir.','check needs real image files')],
 'AIDER.zip + extracted class folders; download log. This does not change cfg.data.data_root.',
 'No manifest or model is created here. Next: check.')
step_diagram(15,'check','Describe file integrity and duplicate groups before splitting.',
 'Original class folders; cfg.data.image_extensions; cfg.duplicates pHash size and threshold.',[
 ('set_seed(); environment_info()','Write software/hardware details; _p() selects outputs.','make the run traceable'),
 ('manifest.build_manifest()','find_class_dirs -> check_image + sha256_file per file.','record label, size, readability, exact hash'),
 ('find_duplicate_clusters()','compute_phashes -> near_duplicate_pairs -> UnionFind.','keep related images together later'),
 ('duplicate_summary(); save_json()','Merge cluster fields back into manifest; save tables.','give split stable metadata, not just counts')],
 'manifest.csv; duplicate_pairs.csv; corrupted_images.csv; data_summary.json; environment.json; timings.',
 'Next: split reads manifest.csv; corrupted rows are excluded from splitting.')
step_diagram(16,'split','Build one shared partition for model training, selection and final evaluation.',
 'manifest.csv with readable flags, labels, SHA-256 and duplicate cluster IDs; cfg.split and seed.',[
 ('pd.read_csv(manifest); filter readable','Load metadata, not image pixels.','exclude unreadable files'),
 ('grouped_stratified_split()','Majority label per cluster -> seeded shuffle -> assign.','approximate class balance; no split clusters'),
 ('split_table(); check_no_leakage()','Count per class; compare path/hash/cluster sets.','detect direct overlap between subsets'),
 ('save_json(); plot_class_distribution()','Write report and chart; raise if overlap is detected.','inspect and reuse the partition')],
 'split.csv (relative paths + labels + hashes + clusters + subset); split_table.csv; split_report.json; chart.',
 'Next: baseline and improved both read the same split.csv; they are sibling training branches.')
step_diagram(17,'baseline','Learn a classical reference model and choose settings on validation only.',
 'split.csv + train/validation image files; cfg.baseline candidate list and feature settings.',[
 ('_load_split(); feature_params(); _paths()','Select train/val rows and rebuild full image paths.','keep labels and images aligned'),
 ('features.extract_many() -> _one()','load_rgb -> extract_features -> NumPy Xtr / Xva.','convert pixels to fixed-length descriptors'),
 ('baseline.select_and_train()','make_classifier -> fit train -> predict val -> F1.','compare five fresh fitted pipelines fairly'),
 ('save_baseline(); compute_metrics()','Save winning fitted object and detailed val metrics.','reuse the model and explain its errors')],
 'model_baseline.joblib; baseline_val.json (selected, candidates, val_metrics, feature_dim, time).',
 'Does not call check/split automatically. Does not use test rows or fit a CNN.')
step_diagram(18,'improved','Fine-tune a pretrained CNN; select its weights by validation performance.',
 'split.csv + train/validation image files; cfg.improved; ImageNet weights on first pretrained construction.',[
 ('set_seed(); get_device(); _load_split()','Set torch threads; choose CPU/CUDA; read classes.','establish repeatable setup'),
 ('datasets.make_loader(train / val)','AerialDataset -> transforms -> DataLoader batches.','feed tensors and labels to the CNN'),
 ('cnn.build_model(); cnn.train_model()','New 5-class head; AdamW -> CE -> backward -> step.','adapt ImageNet weights to AIDER'),
 ('save_cnn(); plot_history()','Restore best val state; save state_dict and history.','keep best validation epoch, not merely last')],
 'model_improved.pt; improved_val.json; improved_history.csv; training-curve PNG; timings.',
 'Needs split, not model_baseline.joblib. Both models are needed before evaluate.')
step_diagram(19,'evaluate','Compare the already chosen models on the same held-out test partition.',
 'Both saved model files + split.csv + test images; guard file checked before inference.',[
 ('Check TEST_SET_USED.json; _load_split()','Unless force, stop if previously evaluated. Select test rows.','protect final evaluation from accidental reuse'),
 ('_baseline_test_probs(); _cnn_test_probs()','Load models; preprocess test images; predict scores.','make predictions without fitting'),
 ('compute_metrics(); plot_confusion()','argmax -> true vs predicted; record wrong paths.','report scores and inspect class confusions'),
 ('_time_inference(); save_json()','Time load/preprocess/predict per image; write guard.','compare latency and record test use')],
 'Both test JSONs; comparison/per-class/error CSVs; confusion PNGs; inference_time.json; guard; timings.',
 'robustness can reuse the chosen models. gallery uses the error CSV created here.')
step_diagram(20,'robustness','Measure sensitivity to fixed image changes without training again.',
 'Saved models + split.csv + original test images; blur radii, brightness factors, JPEG quality settings.',[
 ('_load_split(); build conditions','Clean plus blur, brightness and JPEG variants.','use the same test identities per condition'),
 ('transforms.corruption_fn(condition,param)','Return a PIL -> PIL corruption function.','simulate image degradation before descriptors/tensors'),
 ('_baseline_test_probs(); _cnn_test_probs()','Apply corruption -> preprocess -> predict -> metrics.','measure robustness of the saved models'),
 ('Subtract clean metric; to_csv()','acc_drop and macro_f1_drop = clean minus perturbed.','quantify change against each model baseline')],
 'robustness_test.csv; log; timing. No new model checkpoint or training updates.',
 'Uses test images again for fixed analysis; do not select/tune models from these test results.')
step_diagram(21,'gallery','Turn saved errors into small images a human can inspect.',
 'misclassified_test.csv from evaluate + the original images under data_root; gallery output path.',[
 ('pd.read_csv(error list); groupby model','Select up to 40 error rows per model.','organise the two models separately'),
 ('load_rgb(data_root / rel_path)','Read the original image from disk.','CSV paths alone cannot display pixels'),
 ('Image.thumbnail((128,128))','Preserve aspect ratio within the thumbnail limit.','keep a lightweight visual gallery'),
 ('Image.save(JPEG quality=80)','Filename records true class and predicted class.','let you inspect and discuss individual mistakes')],
 'Small JPEGs under results/gallery/<model>/; function returns the gallery path.',
 'Does not run a model, compute new metrics or download missing originals.')
s=SVG('22 / SVM: library algorithm -> fitted pipeline -> five class scores','SVM is the method. sklearn.svm.SVC implements classification; SoftmaxSVC extends that Python class.',880)
s.box(25,105,550,145,'Training: learn from examples','Xtr [4506,1796] + ytr [4506]\nStandardScaler.fit learns column mean/std.\nSoftmaxSVC.fit learns RBF decision boundaries.\nSupport vectors help define these boundaries.',BLUE)
s.box(625,105,550,145,'Why use it as a baseline?','Works with fixed numerical descriptors.\nTests how much colour and edges can explain.\nUses a different approach from a learned CNN.\nIt is a reference, not a guaranteed best method.',TEAL)
s.box(25,340,350,145,'One new image','extract_features -> [1796]\nscaler.transform uses saved\ntraining mean/std.\nDo not fit the scaler again.',ORANGE)
s.box(425,340,350,145,'SVC multiclass internals','5 classes -> 10 pairwise models\nfire vs normal, fire vs flood, ...\ndecision_function_shape="ovr"\naggregates into 5 class scores.',BLUE)
s.box(825,340,350,145,'Choose and display','predict: argmax(scores)\nclasses_[index] -> label\npredict_proba: softmax(scores)\n-> 5 UI values summing to 1.',TEAL)
s.arrow(375,410,425,410);s.arrow(775,410,825,410)
s.box(25,590,1150,175,'Toy score example (not a recorded AIDER prediction)','Class order: collapsed, fire, flood, normal, traffic. Scores [-1.0, 2.0, -0.5, 0.8, -0.8].\nargmax is index 1 -> fire. Softmax gives approximately [0.033, 0.669, 0.055, 0.202, 0.041].\nThe winning class stays fire because softmax preserves ordering. A normalised score is not calibration.\nPlatt calibration would learn another mapping from labelled calibration data; this wrapper does not.',MUTED)
s.save('22_svm_and_scores')
s=SVG('23 / Candidate selection: what does the five-row table mean?','Each row is a freshly trained Pipeline with one algorithm and one C value; test images are unused.',850)
s.box(25,105,1150,115,'Start from the same data','Xtr/ytr = training descriptors and true labels; Xva/yva = validation descriptors and true labels.\nCandidate settings come from cfg.baseline.candidates. best starts as None; table starts empty.',MUTED)
rows=[('1','Logistic regression C=0.01','0.5274','First fitted pipeline becomes best'),('2','Logistic regression C=0.1','0.5139','Lower score -> keep first object'),('3','Logistic regression C=1','0.4972','Lower score -> keep first object'),('4','RBF-SVM C=1','0.6175','Higher score -> replace best object'),('5','RBF-SVM C=10','0.5777','Lower score -> keep RBF-SVM C=1')]
for i,(n,cand,f1,action) in enumerate(rows):
 y=270+i*80;s.box(25,y,500,64,n+' / '+cand,'',ORANGE if i==3 else BLUE)
 s.text(555,y+30,f1,23,TEAL,weight='bold');s.text(700,y+30,action,18)
s.box(25,720,1150,90,'Return best[0], best[1], table','best[0] is the fitted scaler+classifier object; best[1] records its settings/score. Save that object.',TEAL)
s.save('23_candidate_selection')
s=SVG('24 / Macro-F1: combine five class-specific scores','All numbers below are recomputed from saved baseline VALIDATION counts, not new inference.',750)
s.box(25,100,550,165,'One class: fire','True fire = 78; predicted fire = 64; correct fire = 37.\nRecall = 37/78 = 0.4744\nPrecision = 37/64 = 0.5781\nF1 = 2*37/(78+64) = 0.5211',ORANGE)
s.box(625,100,550,165,'What the metric asks','Precision: when we say fire, how often are we right?\nRecall: of the real fires, how many did we find?\nF1 balances precision and recall for ONE class.\nMacro then averages across ALL classes equally.',BLUE)
s.box(25,360,1150,150,'Five validation F1 values -> one selection score','collapsed: 0.5846; fire: 0.5211; flooded: 0.5541; normal: 0.8668; traffic: 0.5612\nMacro-F1 = (0.5846 + 0.5211 + 0.5541 + 0.8668 + 0.5612) / 5 = 0.6175\nThis is not 61.75% of images correct. Accuracy is 740/965 = 0.7668.',TEAL)
s.box(25,590,1150,105,'Reading "logistic regression C=0.01 / validation macro-F1 0.5274"','Train that classifier on Xtr/ytr; predict the 965 validation images; calculate F1 per class; average.\n0.5274 is its validation score. C=0.01 is its regularisation setting, not a score or a probability.',MUTED)
s.save('24_macro_f1')
print('Built full main/config/example flow, eight step diagrams and SVM/candidate/metric diagrams.')
s=SVG('25 / SVM intuition: labelled vectors shape a decision boundary','Conceptual 2D sketch only: not the fitted AIDER model, and not measured predictions.',720)
# Axes for a toy descriptor space; the real vector has 1796 coordinates.
s.arrow(90,565,690,565);s.arrow(90,565,90,135)
s.text(300,610,'Feature 1: colour summary',22)
s.text(30,115,'Feature 2: edge summary',20)
s.s.append('<ellipse cx="380" cy="350" rx="180" ry="135" fill="#d57a18" fill-opacity="0.04" stroke="#102c46" stroke-width="3"/>')
inside=[(310,310),(380,380),(450,300),(340,410),(470,380),(260,350)]
outside=[(160,220),(590,260),(590,480),(240,500),(180,400),(470,160),(360,180)]
for x,y in inside:s.s.append(f'<circle cx="{x}" cy="{y}" r="9" fill="{ORANGE}"/>')
for x,y in outside:s.s.append(f'<rect x="{x-8}" y="{y-8}" width="16" height="16" fill="{BLUE}"/>')
for x,y in [(260,350),(340,410),(360,180)]:s.s.append(f'<circle cx="{x}" cy="{y}" r="17" stroke="{TEAL}" stroke-width="2" fill="none"/>')
s.text(720,155,'Training observations',23,NAVY,weight='bold')
s.text(720,195,'Orange dots: one class\nBlue squares: another class\nCoordinates are descriptor values,\nnot image positions.',19)
s.text(720,335,'What fitting does',23,NAVY,weight='bold')
s.text(720,375,'Learns how to separate labels.\nRBF permits nonlinear boundaries.\nSome training vectors support\nthe learned boundary (green rings).',19)
s.text(720,515,'A new vector',23,NAVY,weight='bold')
s.text(720,555,'Its side of the boundary informs\nthe decision. Five-class SVC\ncombines ten pairwise comparisons.',19)
s.text(30,680,'This sketch illustrates the idea; actual support vectors/boundaries are not extracted or plotted here.',19,MUTED)
s.save('25_svm_geometry')
