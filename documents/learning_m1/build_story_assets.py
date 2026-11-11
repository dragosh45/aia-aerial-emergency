"""Original SVG diagrams for the problem -> approach -> data -> models narrative.
Read saved images/counts only; no model inference, fitting, network, or test use.
"""
from pathlib import Path
from html import escape
import base64,json

HERE=Path(__file__).resolve().parent
OUT=HERE/'story_assets';OUT.mkdir(exist_ok=True)
NAVY='#102c46';BLUE='#1576b8';TEAL='#008779';ORANGE='#d57a18';MUTED='#53677a'
class Diagram:
 def __init__(self,height):
  self.height=height
  self.s=['<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1200" height="'+str(height)+'" viewBox="0 0 1200 '+str(height)+'">', '<defs><marker id="arrow" markerWidth="9" markerHeight="9" refX="8" refY="4" orient="auto"><path d="M0 0 L8 4 L0 8" fill="none" stroke="'+MUTED+'" stroke-width="1.8"/></marker></defs>', '<rect width="1200" height="'+str(height)+'" fill="white"/>']
 def text(self,x,y,lines,size=24,colour=NAVY,bold=False,anchor='start'):
  for i,t in enumerate(lines.split('\n')):
   self.s.append(f'<text x="{x}" y="{y+i*(size+8)}" font-family="Arial, sans-serif" font-size="{size}" fill="{colour}" font-weight="'+('bold' if bold else 'normal')+f'" text-anchor="{anchor}">{escape(t)}</text>')
 def box(self,x,y,w,h,colour=BLUE,dashed=False,fill=None):
  self.s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="14" fill="{fill or colour}" fill-opacity="'+('1' if fill else '.055')+f'" stroke="{colour}" stroke-width="2"'+(' stroke-dasharray="8 6"' if dashed else '')+'/>')
 def arrow(self,x,y,xx,yy,dashed=False):
  self.s.append(f'<path d="M{x},{y} L{xx},{yy}" fill="none" stroke="{MUTED}" stroke-width="2.5" marker-end="url(#arrow)"'+(' stroke-dasharray="8 6"' if dashed else '')+'/>')
 def path(self,d,colour=BLUE,width=3,fill='none'):
  self.s.append(f'<path d="{d}" stroke="{colour}" stroke-width="{width}" fill="{fill}" stroke-linecap="round" stroke-linejoin="round"/>')
 def photo(self,path,x,y,w,h):
  suffix=path.suffix.lower();mime='image/png' if suffix=='.png' else 'image/jpeg'
  data=base64.b64encode(path.read_bytes()).decode()
  self.s.append(f'<image x="{x}" y="{y}" width="{w}" height="{h}" preserveAspectRatio="xMidYMid slice" xlink:href="data:{mime};base64,{data}"/>')
 def circle(self,x,y,r,colour=BLUE,fill='white',width=3):
  self.s.append(f'<circle cx="{x}" cy="{y}" r="{r}" stroke="{colour}" stroke-width="{width}" fill="{fill}"/>')
 def drone(self,x,y,scale=1):
  self.s.append(f'<g transform="translate({x},{y}) scale({scale})">')
  self.path('M-12,-9 L-54,-28 M12,-9 L54,-28 M-12,9 L-54,28 M12,9 L54,28',BLUE,7)
  for xx in [-57,57]:
   for yy in [-29,29]:
    self.circle(xx,yy,25,BLUE,'#edf6fb',3);self.path(f'M{xx-17},{yy} L{xx+17},{yy}',BLUE,4)
  self.box(-18,-16,36,32,TEAL,fill='#edf8f6');self.circle(0,26,7,TEAL,'white',3)
  self.s.append('</g>')
 def human(self,x,y,scale=1):
  self.s.append(f'<g transform="translate({x},{y}) scale({scale})">');self.circle(0,-27,21,TEAL,'#ecf7f4',3)
  self.path('M-42,50 L-42,28 Q-42,3 0,3 Q42,3 42,28 L42,50 Z',TEAL,3,'#ecf7f4');self.s.append('</g>')
 def server(self,x,y):
  for j in range(3):
   self.box(x-46,y+j*28,92,22,BLUE,fill='#edf6fb');self.circle(x-32,y+11+j*28,3,TEAL,TEAL,1);self.path(f'M{x-16},{y+11+j*28} L{x+31},{y+11+j*28}',BLUE,2)
 def save(self,name):
  (OUT/(name+'.svg')).write_text('\n'.join(self.s+['</svg>']))

# Intended application: logical information flow, not a deployed hardware topology.
d=Diagram(405)
d.drone(103,53,.8);d.path('M59,91 L23,141 L187,141 L145,91',BLUE,1.5,'#edf6fb')
d.photo(HERE/'run_assets/scene_fire.jpg',18,145,174,160)
d.text(105,332,'One RGB image',23,bold=True,anchor='middle')
d.text(105,363,'Drone / camera',20,MUTED,anchor='middle')
d.arrow(203,230,254,230)
d.text(372,57,'Five possible scenes',24,bold=True,anchor='middle')
labels=['Collapsed building','Fire','Flooded area','Normal scene','Traffic incident']
for j,label in enumerate(labels):
 y=83+j*53;colour=TEAL if j==1 else BLUE;d.box(263,y,218,43,colour,fill='#e6f5ef' if j==1 else '#f1f6fb');d.text(372,y+29,label,23,colour,j==1,'middle')
d.text(372,374,'Choose one class',21,MUTED,anchor='middle');d.arrow(491,230,537,230)
d.box(548,166,170,132,TEAL);d.text(633,201,'Prediction',25,TEAL,True,'middle');d.text(633,241,'e.g. fire',27,bold=True,anchor='middle');d.text(633,276,'+ model scores',21,MUTED,anchor='middle')
d.arrow(729,230,779,230);d.server(871,138);d.text(871,266,'Operator server',23,bold=True,anchor='middle');d.text(871,299,'/ workstation',23,bold=True,anchor='middle');d.arrow(972,230,1022,230)
d.human(1113,195,1.1);d.text(1113,299,'Human review',23,TEAL,True,'middle');d.text(1113,334,'Interpret + decide',20,MUTED,anchor='middle')
d.save('01_drone_to_review')

# The actual software is one local Python/Gradio process with upload and return.
d=Diagram(320)
d.photo(HERE/'visual_assets/fire_128.png',15,48,155,155);d.text(104,234,'Operator selects',21,bold=True,anchor='middle');d.text(104,263,'a saved image',21,bold=True,anchor='middle')
d.arrow(185,126,238,126)
d.box(250,36,423,186,BLUE);d.text(461,71,'Local Python server on the laptop',24,BLUE,True,'middle')
d.box(273,91,180,103,TEAL);d.text(363,123,'Loaded classifier',22,TEAL,True,'middle');d.text(363,154,'HSV/HOG + SVM',20,anchor='middle');d.text(363,181,'or saved CNN',20,anchor='middle')
d.arrow(461,142,495,142);d.text(579,123,'Predict once',23,bold=True,anchor='middle');d.text(579,162,'label + scores',22,anchor='middle')
d.arrow(687,126,741,126)
d.box(754,52,230,163,TEAL);d.text(869,86,'Browser result',24,TEAL,True,'middle');d.text(869,127,'Predicted: fire',24,bold=True,anchor='middle');d.text(869,164,'Score: 0.671',23,anchor='middle');d.text(869,195,'Model score, not certainty',15,MUTED,anchor='middle')
d.arrow(997,126,1040,126);d.human(1113,123,.8);d.text(1113,221,'Human review',23,TEAL,True,'middle')
d.text(600,306,'Gradio: image input + Classify button + returned label, scores and warning.',21,MUTED,anchor='middle')
d.save('02_local_prototype')

# Shared preparation and two alternative training routes.
d=Diagram(470)
for x,title,body,w in [(12,'1 · Acquire','AIDER archive',200),(255,'2 · Check','Readable + duplicates',245),(545,'3 · Split','Train / validation / test',300)]:
 d.box(x,22,w,91,BLUE);d.text(x+16,57,title,25,BLUE,True);d.text(x+16,91,body,22)
d.arrow(217,68,243,68);d.arrow(506,68,535,68)
d.text(1180,47,'DATA',20,TEAL,True,'end')
d.arrow(696,124,696,153)
d.box(15,170,380,119,BLUE);d.text(32,205,'Baseline: fixed HSV + HOG',24,BLUE,True);d.text(32,240,'Fit scaler + SVM classifier',21);d.text(32,272,'4,506 training images',21,MUTED)
d.box(435,170,380,119,ORANGE,True);d.text(452,205,'CNN: MobileNetV3-Small',24,ORANGE,True);d.text(452,240,'ImageNet start -> AIDER fine-tuning',21);d.text(452,272,'Local training reproduction planned',20,MUTED)
d.path('M696,148 L205,148 L205,164',MUTED,2);d.path('M696,148 L624,148 L624,164',MUTED,2)
d.box(875,170,310,119,TEAL);d.text(892,205,'Choose on validation',24,TEAL,True);d.text(892,240,'965 images · macro-F1',23);d.text(892,272,'Same split for both models',20,MUTED)
d.arrow(824,230,863,230)
# The baseline and CNN are alternatives. Route baseline output around the CNN.
d.path('M205,291 L205,330 L850,330 L850,263',MUTED,2)
d.arrow(850,263,864,263)
d.box(15,354,800,94,TEAL);d.text(33,390,'Use a saved model',25,TEAL,True);d.text(33,426,'RGB -> preprocessing -> model scores -> Gradio -> human review',22)
d.box(875,354,310,94,ORANGE,True);d.text(892,389,'Final test: 962 images',24,ORANGE,True);d.text(892,425,'After choosing the models',21)
d.arrow(1030,299,1030,343,True)
d.save('03_approach_pipeline')

# Provenance and what the project actually reads.
d=Diagram(300)
d.box(15,30,330,225,BLUE);d.text(33,69,'Published AIDER dataset',25,BLUE,True);d.text(33,108,'Christos Kyrkou · 2020',23);d.text(33,145,'Online aerial imagery',24,bold=True);d.text(33,182,'Images, video frames, news',22);d.text(33,223,'Available through Zenodo',22,MUTED)
d.arrow(358,143,403,143)
d.box(415,30,345,225,TEAL);d.text(433,69,'AIDER.zip -> five folders',25,TEAL,True);d.text(433,111,'collapsed_building   fire',22);d.text(433,146,'flooded_areas   normal',22);d.text(433,181,'traffic_incident',22);d.text(433,224,'Folder name = target label',22,MUTED)
d.arrow(773,143,818,143)
d.box(830,30,355,225,ORANGE);d.text(848,69,'Our local check',25,ORANGE,True);d.text(848,111,'6,433 readable RGB images',24,bold=True);d.text(848,148,'Manifest: path, label, size, hash',21);d.text(848,184,'Then make our grouped split',22);d.text(848,224,'Images have varied dimensions',21,MUTED)
d.text(18,292,'We use the published images and labels; the demonstration is based on saved image files.',22,MUTED)
d.save('04_data_origin')

# Visual split is also a precise explanation of held-out test.
d=Diagram(310)
counts=[4506,965,962];starts=[15,480,835];widths=[430,320,350];cols=[BLUE,ORANGE,TEAL]
for x,w,c,n,title,body in zip(starts,widths,cols,counts,['TRAIN','VALIDATION','HELD-OUT TEST'],['Learn scaler + classifier','Choose model and settings','Final check after choices']):
 d.box(x,24,w,183,c);d.text(x+20,62,title,25,c,True);d.text(x+20,109,format(n,','),40,c,True);d.text(x+20,151,body,22);d.text(x+20,186,'Images stay in this subset',19,MUTED)
d.text(15,256,'Duplicate clusters stay together: no path, exact-hash or cluster overlap across subsets.',23,bold=True)
d.text(15,295,'Held-out = set aside from fitting and selection. This local run has not evaluated the 962 test images.',22,MUTED)
d.save('05_split_roles')

# Model comparison using visual assets without fabricating learned activations.
d=Diagram(370)
d.box(15,20,560,328,BLUE);d.text(36,58,'BASELINE · fixed image measurements',25,BLUE,True)
d.photo(HERE/'visual_assets/fire_128.png',36,90,105,105);d.arrow(154,140,189,140)
d.text(206,118,'HSV: colour proportions',23);d.text(206,155,'HOG: edge directions',23);d.text(206,191,'1796 numbers -> scaler -> SVM',22)
d.text(36,249,'Learns: column statistics + class boundaries',23,bold=True);d.text(36,287,'Training reproduced locally',25,TEAL,True);d.text(36,325,'Simple reference model for comparison',21,MUTED)
d.box(625,20,560,328,ORANGE);d.text(646,58,'CNN · learned visual measurements',25,ORANGE,True)
d.photo(HERE/'visual_assets/fire_128.png',646,90,105,105);d.arrow(764,140,799,140)
d.text(817,118,'Convolutional feature maps',23);d.text(817,155,'Pooling -> five-class head',23);d.text(817,191,'MobileNetV3-Small',23,bold=True)
d.text(646,249,'Learns: filters + classifier weights',23,bold=True);d.text(646,287,'Supplied trained checkpoint available',24,ORANGE,True);d.text(646,325,'Local use so far: inference illustration',21,MUTED)
d.save('06_two_models')

# Training: independent fit->validate loops, then retain the actual fitted winner.
d=Diagram(360)
d.box(15,42,255,127,BLUE);d.text(35,80,'Training data',27,BLUE,True);d.text(35,121,'X: [4506,1796]',25);d.text(35,154,'y: 4506 scene labels',22)
d.arrow(282,106,332,106)
d.box(345,26,475,160,TEAL);d.text(365,64,'Fresh scaler + classifier',23,TEAL,True);d.text(365,104,'fit: learn train-column means / stds',23);d.text(365,142,'fit: learn boundaries from features + labels',22);d.text(365,175,'Three logistic settings; two RBF-SVM settings',20,MUTED)
d.arrow(831,106,877,106)
d.box(890,42,295,127,ORANGE);d.text(910,80,'Validation data',26,ORANGE,True);d.text(910,121,'Predict 965 images',24);d.text(910,154,'Compare with true labels',21)
d.arrow(1037,182,1037,218)
d.box(345,231,840,103,TEAL);d.text(365,270,'Five validation macro-F1 scores -> keep the best fitted pipeline',25,TEAL,True);d.text(365,310,'Selected: RBF-SVM C=1. Test images never enter this selection loop.',23)
d.text(20,276,'Fixed HSV/HOG',23,bold=True);d.text(20,310,'No descriptor learning',21,MUTED)
d.save('07_baseline_training')

# CNN transfer-learning steps, separated from inference with an existing checkpoint.
d=Diagram(335)
for x,w,title,lines,c in [(15,340,'1 · Start from ImageNet','Pretrained visual weights\nMobileNetV3-Small',BLUE),(430,340,'2 · Adapt for AIDER','Replace final 1000-class layer\nwith a new 5-class layer',ORANGE),(845,340,'3 · Fine-tune all layers','Batches -> loss -> gradients\nUpdate weights; validate',TEAL)]:
 d.box(x,30,w,180,c);d.text(x+18,73,title,25,c,True);d.text(x+18,122,lines,22)
d.arrow(365,120,418,120);d.arrow(780,120,833,120)
d.text(18,261,'Keep the best validation epoch; compare selected models on the same test set afterwards.',24,bold=True)
d.text(18,309,'Local run: one inference with the supplied CNN. AIDER CNN retraining is planned.',22,MUTED)
d.save('08_cnn_training')

d=Diagram(100)
labels=['Collapsed 511','Fire 521','Flood 526','Normal 4390','Traffic 485']
counts=[511,521,526,4390,485]
colours=[BLUE,ORANGE,'#5788a5',TEAL,'#9a708f']
x=12
for label,n,c in zip(labels,counts,colours):
 w=1176*n/6433
 d.s.append(f'<rect x="{x}" y="12" width="{w}" height="34" fill="{c}"/>');x+=w
for i,(label,c) in enumerate(zip(labels,colours)):
 d.text(12+i*238,83,label,24,c,True)
d.save('09_class_balance')


# Code dispatch and the responsibilities of all eight pipeline commands.
d=Diagram(445)
for x,w,title,lines,c in [(15,310,'main.py: main()','Read command + config\nSet the random seed',BLUE),(405,335,'STEPS["baseline"](cfg)','Command -> mapped function\nExample: baseline selected',TEAL),(820,365,'pipeline.step_baseline(cfg)','Read split -> extract features\nFit, validate and save model',BLUE)]:
 d.box(x,18,w,118,c);d.text(x+15,50,title,24,c,True);d.text(x+15,85,lines,22)
d.arrow(337,78,392,78);d.arrow(752,78,807,78)
d.text(15,177,'Command responsibilities (each command runs one stage)',23,bold=True)
stages=[('download','Archive -> verified images',BLUE),('check','Images -> manifest / duplicates',BLUE),('split','Groups -> train / val / test',BLUE),('baseline','HSV/HOG -> fit classifiers',TEAL),('improved','RGB batches -> fine-tune CNN',ORANGE),('evaluate','Chosen models -> test metrics',ORANGE),('robustness','Fixed corruptions -> scores',ORANGE),('gallery','Saved errors -> thumbnails',ORANGE)]
for i,(name,body,c) in enumerate(stages):
 x=15+(i%4)*300;y=199+(i//4)*110
 d.box(x,y,270,100,c,i>=4);d.text(x+13,y+31,name,25,c,True)
 # Two lines keep the command descriptions legible at presentation size.
 words=body.split();lines=[];line=''
 for word in words:
  if len(line+' '+word)>24:lines.append(line);line=word
  else:line=(line+' '+word).strip()
 if line:lines.append(line)
 d.text(x+13,y+59,'\n'.join(lines),19)
d.text(15,438,'baseline does not run check or split automatically. Those saved inputs must already exist.',21,MUTED)
d.save('10_code_pipeline')

# Audience-facing use case: roles and information, without implementation tools.
d=Diagram(275)
d.photo(HERE/'run_assets/scene_fire.jpg',55,27,165,165)
d.text(137,227,'Aerial camera image',23,bold=True,anchor='middle')
d.arrow(252,116,305,116)
d.box(320,41,290,159,BLUE);d.text(465,84,'Scene classifier',28,BLUE,True,'middle');d.text(465,131,'Choose one of five',24,anchor='middle');d.text(465,169,'scene categories',24,anchor='middle')
d.arrow(625,116,703,116)
d.box(718,41,233,159,TEAL);d.text(834,85,'Scene prediction',25,TEAL,True,'middle');d.text(834,137,'e.g. fire',30,bold=True,anchor='middle');d.text(834,176,'+ class scores',22,MUTED,anchor='middle')
d.arrow(966,116,1020,116);d.human(1102,115,.9);d.text(1102,211,'Human operator',23,TEAL,True,'middle');d.text(1102,244,'Review and decide',21,MUTED,anchor='middle')
d.save('11_scene_review')


# Full future system, with the present recognition contribution highlighted.
d=Diagram(410)
d.box(15,35,200,325,ORANGE,True);d.text(115,74,'Drone camera',25,ORANGE,True,'middle')
d.drone(115,133,.72);d.photo(HERE/'run_assets/scene_fire.jpg',40,190,150,108)
d.text(115,325,'RGB frames',23,bold=True,anchor='middle');d.text(115,351,'Capture time + GPS',18,MUTED,anchor='middle')
d.arrow(226,208,254,208)
d.box(265,35,310,325,ORANGE,True);d.text(420,75,'Onboard Raspberry Pi',25,ORANGE,True,'middle');d.text(420,108,'Possible future execution host',19,MUTED,anchor='middle')
d.box(285,150,270,128,TEAL);d.text(420,189,'Scene classifier',27,TEAL,True,'middle');d.text(420,222,'OUR CONTRIBUTION',21,TEAL,True,'middle');d.text(420,259,'Class + scores',24,bold=True,anchor='middle')
d.text(420,326,'Deployment would need',21,MUTED,anchor='middle');d.text(420,352,'hardware testing',21,MUTED,anchor='middle')
d.arrow(586,208,614,208)
d.box(625,35,225,325,ORANGE,True);d.text(737,75,'Alert logic',26,ORANGE,True,'middle')
d.path('M737,108 L701,166 L773,166 Z',ORANGE,3,'#fff4e7');d.text(737,153,'!',29,ORANGE,True,'middle')
d.text(737,209,'Possible incident?',23,bold=True,anchor='middle');d.text(737,252,'Filter repeated',22,anchor='middle');d.text(737,282,'predictions',22,anchor='middle');d.text(737,326,'Prepare alert',23,ORANGE,True,'middle')
d.arrow(862,208,889,208)
d.box(900,35,285,325,ORANGE,True);d.text(1042,75,'Operator service',25,ORANGE,True,'middle')
d.server(980,112);d.human(1135,148,.65);d.arrow(1038,148,1093,148)
d.text(1042,235,'Incident + time + GPS',22,bold=True,anchor='middle');d.text(1042,269,'Image for confirmation',22,anchor='middle');d.text(1042,314,'Human reviews',23,TEAL,True,'middle');d.text(1042,345,'and decides',22,TEAL,True,'middle')
d.text(15,402,'Teal: our semester contribution. Dashed orange: possible future integration.',21,MUTED)
d.save('12_future_system_scope')

for p in OUT.glob('*.svg'):
 p.with_suffix('.typ').write_text('#set page(width:1200pt,height:auto,margin:0pt)\n#image("'+p.name+'",width:1200pt)\n')
print('Built twelve problem, pipeline, data and model SVG diagrams from saved evidence.')
