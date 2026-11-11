"""Record selected serial calls for one validation-image prediction, without fitting."""
from pathlib import Path
import sys,json
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT))
from functions.predict import Predictor
from PIL import Image
info=json.loads((ROOT/'results_m1/worked_validation_example.json').read_text())
model=Predictor(ROOT/'models_m1/model_baseline.joblib','baseline')
with Image.open(ROOT.parent/'local_data/AIDER'/info['rel_path']) as f:img=f.convert('RGB')
records=[]
def selected(frame):
 f=frame.f_code.co_filename;name=frame.f_code.co_name
 if str(ROOT/'functions')+'/' in f:return True
 return (('/sklearn/pipeline.py' in f and name=='predict_proba') or ('/sklearn/preprocessing/_data.py' in f and name=='transform') or ('/sklearn/svm/_base.py' in f and name=='decision_function'))
def label(frame):
 obj=frame.f_locals.get('self')
 return (type(obj).__name__+'.' if obj is not None else '')+frame.f_code.co_name

def trace(frame,event,arg):
 if event!='call' or not selected(frame):return
 parent=frame.f_back
 while parent is not None and not selected(parent):parent=parent.f_back
 records.append({'sequence':len(records)+1,'caller':label(parent) if parent is not None else 'diagnostic entry','callee':label(frame),'file':frame.f_code.co_filename,'line':frame.f_code.co_firstlineno})
sys.setprofile(trace)
try:result=model.predict(img)
finally:sys.setprofile(None)
output={'scope':'One serial validation-image prediction using the fitted local baseline; no refitting or test data. Intermediate library calls are filtered, so caller is the nearest selected enclosing function.','rel_path':info['rel_path'],'calls':records,'prediction':result}
(ROOT/'results_m1/serial_validation_call_trace.json').write_text(json.dumps(output,indent=2))
print(json.dumps(output,indent=2))
