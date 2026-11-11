"""Build the local-run companion PDF from already recorded evidence; does not run ML."""
from pathlib import Path
import re,subprocess,json
from svg_tools import SVG,BLUE,TEAL,MUTED
H=Path(__file__).resolve().parent
text=(H/'08_LOCAL_RUN_WALKTHROUGH_EN.md').read_text()

tracefile=H.parents[1]/'results_m1/serial_validation_call_trace.json'
if tracefile.exists():
 trace=json.loads(tracefile.read_text())
 reasons={'Predictor.predict':'Return chosen label, score and output dictionary.', 'Predictor.predict_proba':'Convert image to baseline numerical inputs.', 'extract_features':'Calculate fixed HSV/HOG descriptors.', 'Pipeline.predict_proba':'Apply stored preprocessing and classifier in order.', 'StandardScaler.transform':'Use train-fitted column mean/std.', 'SoftmaxSVC.predict_proba':'Normalise SVM decision scores for display.', 'SoftmaxSVC.decision_function':'Aggregate pairwise evidence into five class scores.'}
 rows=['| Order | Selected enclosing caller | Function entered |','|---|---|---|']
 for r in trace['calls']:rows.append('| '+str(r['sequence'])+' | '+r['caller']+' | '+r['callee']+' |')
 section='\n'.join(['# 11. Observed calls for this exact validation image {#observed-calls}','','A serial runtime tracer recorded the following selected function entries while Predictor.predict processed '+trace['rel_path']+'. It did not fit a model or use test images. Library/decorator frames are filtered; caller means the nearest selected enclosing function, not every intermediate Python frame.','',*rows,'','![Observed function-entry sequence and the purpose of each call.](run_assets/observed_prediction_calls.svg)','','Full trace: results_m1/serial_validation_call_trace.json. The output label and scores agree with the independently inspected fitted pipeline.','','The raw check/split/baseline cProfile files are also retained as diagnostics. Threaded image work and joblib generator continuations make some parent/call-count attribution incomplete; those profile counts are not used here as an authoritative full call graph. Training diagrams are checked against source and generated artifacts.','',''])
 a=text.index('# 11. Observed code calls:') if '# 11. Observed code calls:' in text else text.index('# 11. Observed calls for this exact')
 b=text.index('# 12. What was generated',a);text=text[:a]+section+text[b:]
 chart=SVG('M1 / Observed serial validation prediction calls','Runtime trace of fire/fire_image0009.jpg; selected function entries, with intermediate frames filtered.',1030)
 for i,r in enumerate(trace['calls']):
  y=105+i*120;chart.box(25,y,550,88,str(r['sequence'])+' / '+r['callee'],'Nearest selected caller: '+r['caller'],BLUE)
  chart.box(650,y,525,88,'Why this call?',reasons.get(r['callee'],'Process this image.'),TEAL);chart.arrow(575,y+44,650,y+44)
  if i<6:chart.arrow(300,y+88,300,y+120)
 chart.text(30,995,'The recorded result is fire with display score 0.670967. No fitting or parameter update occurs here.',18,MUTED)
 chart.save('observed_prediction_calls');(H/'assets/observed_prediction_calls.svg').replace(H/'run_assets/observed_prediction_calls.svg')

# Keep long terminal commands readable inside A4 code blocks.
for stage in ['check','split','baseline']:
 old=f'.venv/bin/python -m cProfile -o results_m1/{stage}_calls.prof main.py {stage} --config configs/config_m1.yaml'
 text=text.replace(old,f'.venv/bin/python -m cProfile -o results_m1/{stage}_calls.prof '+chr(92)+'\n  main.py '+stage+' --config configs/config_m1.yaml')
# Direct-call table labels are short; full module paths remain in JSON evidence.
a=text.index('# 11. Observed');b=text.index('# 12. What was generated',a)
part=re.sub(r'functions/[A-Za-z_]+\.py:', '',text[a:b]);text=text[:a]+part+text[b:]
(H/'08_LOCAL_RUN_WALKTHROUGH_EN.md').write_text(text)
out=H/'build/local_run.typ'
subprocess.run(['pandoc','08_LOCAL_RUN_WALKTHROUGH_EN.md','--standalone','--to','typst','--metadata-file','pdf_meta.yaml','--toc','--toc-depth','1','--include-in-header','guide_style.typ','--output','build/local_run.typ'],cwd=H,check=True)
s=out.read_text().replace('image("run_assets/','image("../run_assets/').replace('image("../../results_m1/','image("../../../results_m1/')
out.write_text(s)
subprocess.run(['typst','compile','--root',str(H.parents[1]),str(out),str(H/'LOCAL_RUN_WALKTHROUGH_EN.pdf')],cwd=H,check=True)
for p in (H/'run_assets').glob('*.svg'):
 p.with_suffix('.typ').write_text(f'#set page(width:1200pt,height:auto,margin:0pt)\n#image("{p.name}",width:1200pt)\n')
 subprocess.run(['typst','compile','--format','png','--ppi','100',str(p.with_suffix('.typ')),str(p.with_suffix('.png'))],check=True,cwd=H)
print('Built LOCAL_RUN_WALKTHROUGH_EN.pdf and run-specific PNG diagrams from recorded evidence.')
