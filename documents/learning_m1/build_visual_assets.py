"""Build numerical teaching figures from validation images and the fitted local baseline.
No fitting, held-out test evaluation, or CNN results are generated.
"""
from pathlib import Path
import json,sys,base64,io,colorsys,csv
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageOps
from skimage.feature import hog
from skimage import exposure
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[1];OUT=HERE/'visual_assets';OUT.mkdir(exist_ok=True)
sys.path.insert(0,str(ROOT))
from functions.features import extract_features
from functions.baseline import load_baseline
from svg_tools import SVG,NAVY,BLUE,TEAL,ORANGE,MUTED
model=load_baseline(ROOT/'models_m1/model_baseline.joblib');pipe=model['pipeline'];scaler=pipe.named_steps['scaler'];svm=pipe.named_steps['clf'];classes=model['classes'];DATA=ROOT.parent/'local_data/AIDER'
with (ROOT/'results_m1/splits/split.csv').open() as f:rows=list(csv.DictReader(f))
def dataurl(im):
 buf=io.BytesIO();im.save(buf,format='PNG');return 'data:image/png;base64,'+base64.b64encode(buf.getvalue()).decode()
def savefig(s,name):
 s.save(name);(HERE/'assets'/f'{name}.svg').replace(OUT/f'{name}.svg')
def col(h,s,v):return '#'+''.join(f'{int(round(c*255)):02x}' for c in colorsys.hsv_to_rgb(h,s,v))
records=[]
for c in classes:
 row=next(r for r in rows if r['label']==c and r['split']=='val')
 with Image.open(DATA/row['rel_path']) as im:im=im.convert('RGB')
 small=im.resize((128,128),Image.Resampling.BILINEAR);rgb=np.asarray(small);hsv=np.asarray(small.convert('HSV'));gray=np.asarray(small.convert('L'),dtype=np.float32)/255
 hv,vis=hog(gray,orientations=9,pixels_per_cell=(16,16),cells_per_block=(2,2),block_norm='L2-Hys',feature_vector=True,visualize=True)
 # Only the teaching drawing is contrast-rescaled; the HOG descriptor is unchanged.
 positive=vis[vis>0]
 upper=float(np.quantile(positive,.99)) if len(positive) else 1.0
 vis=np.uint8(np.sqrt(np.clip(vis/max(upper,1e-12),0,1))*255)
 x=extract_features(im,**model['feature_params']);z=scaler.transform(x[None]);scores=svm.decision_function(z)[0];prob=pipe.predict_proba(x[None])[0]
 hists=[];counts=[]
 for ch,b in enumerate([16,8,8]):
  count,_=np.histogram(hsv[:,:,ch],bins=b,range=(0,256));counts.append(count.tolist());hists.append((count/count.sum()).tolist())
 assert np.allclose(x[:32],np.concatenate(hists).astype('float32'))
 records.append({'label':c,'rel_path':row['rel_path'],'split':'val','size':list(im.size),'rgb':base64.b64encode(rgb.tobytes()).decode(),'hsv':base64.b64encode(hsv.tobytes()).decode(),'image':dataurl(small),'gray':dataurl(small.convert('L')),'hog':dataurl(Image.fromarray(vis)),'histograms':hists,'counts':counts,'feature_first8':x[:8].astype(float).tolist(),'scaled_first8':z[0,:8].astype(float).tolist(),'decision_scores':scores.tolist(),'display_scores':prob.tolist(),'prediction':classes[int(prob.argmax())]})
 if c=='fire':fire=(im,small,rgb,hsv,x,z,scores,prob,hists,counts,vis,row)
im,small,rgb,hsv,x,z,scores,prob,hists,counts,vis,row=fire
# Select visible pixel examples by numerical criteria, not assumed object labels.
def coord(mask):
 ys,xs=np.where(mask)
 if not len(xs):raise ValueError('No suitable pixel')
 j=len(xs)//2;return int(xs[j]),int(ys[j])
selected=[coord((hsv[:,:,0]<40)&(hsv[:,:,1]>170)&(hsv[:,:,2]>180)),coord((hsv[:,:,1]<60)&(hsv[:,:,2]>60)&(hsv[:,:,2]<180)),coord(hsv[:,:,2]<40)]
pixels=[]
for tag,(px,py) in zip(['A','B','C'],selected):
 vals=list(map(int,hsv[py,px]));rr=list(map(int,rgb[py,px]));bins=[min(b-1,int(vals[ch]*b//256)) for ch,b in enumerate([16,8,8])]
 pixels.append({'tag':tag,'x':px,'y':py,'rgb':rr,'hsv':vals,'bins_zero_based':bins,'bin_ranges_inclusive':[[i*(256//b),(i+1)*(256//b)-1] for i,b in zip(bins,[16,8,8])]})
# Mark the exact resized-pixel coordinates on a nearest-neighbour zoom.
zoom=small.resize((512,512),Image.Resampling.NEAREST);d=ImageDraw.Draw(zoom);font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',24)
for p in pixels:
 cx,cy=p['x']*4+2,p['y']*4+2;d.ellipse((cx-9,cy-9,cx+9,cy+9),outline='white',width=3);tx=min(475,max(4,cx+10));ty=min(480,max(2,cy-24));d.rectangle((tx,ty,tx+25,ty+29),fill='white');d.text((tx+3,ty),p['tag'],fill=NAVY,font=font)
zoom.save(OUT/'fire_pixel_locations.png');small.save(OUT/'fire_128.png');Image.fromarray(vis).save(OUT/'fire_hog.png')
# Meaning of H/S/V: controlled swatches, clearly separate from measured pixels.
s=SVG('HSV: three different questions about one pixel','Controlled colour examples: vary one property while holding the other two fixed.',580)
for y,title,sub,vals in [(125,'Hue: which colour family?','Change H; hold saturation and value fixed.',[(i/12,.9,.9) for i in range(12)]),(275,'Saturation: colourful or grey?','Change S; hold orange hue and value fixed.',[(.075,i/11,.8) for i in range(12)]),(425,'Value: dark or bright?','Change V; hold hue and saturation fixed.',[(.075,.9,i/11) for i in range(12)])]:
 s.text(25,y,title,23,NAVY,weight='bold');s.text(25,y+32,sub,17,MUTED)
 for i,(hh,ss,vv) in enumerate(vals):s.s.append(f'<rect x="{630+i*44}" y="{y-20}" width="44" height="74" fill="{col(hh,ss,vv)}"/>')
s.text(25,555,'This project uses HSV (Value), not HSL (Lightness). With very low saturation, hue is not visually meaningful.',19,MUTED)
savefig(s,'hsv_meaning')
# Exact pixel -> bins, using project's 0..256 range rather than approximate hue degrees.
s=SVG('One pixel contributes to three histograms','Measured resized validation image: '+row['rel_path']+' | bin indices below are zero-based.',675)
for j,p in enumerate(pixels):
 y=115+j*165;colour='#'+''.join(f'{v:02x}' for v in p['rgb']);s.s.append(f'<rect x="25" y="{y}" width="95" height="95" rx="8" fill="{colour}" stroke="#53677a"/>')
 s.text(145,y+25,f"{p['tag']}: pixel ({p['x']},{p['y']})",22,NAVY,weight='bold');s.text(145,y+58,'RGB '+str(p['rgb'])+' -> HSV '+str(p['hsv']),18)
 for ch,name in enumerate(['H','S','V']):
  idx=p['bins_zero_based'][ch];lo,hi=p['bin_ranges_inclusive'][ch];s.text(650,y+20+ch*30,f'{name}={p["hsv"][ch]} -> bin {idx} [{lo}..{hi}] adds 1 count',19,BLUE if ch==0 else TEAL)
s.text(25,645,'These bins describe colour, not disaster labels. The whole-image classifier is applied later.',20,ORANGE,weight='bold')
savefig(s,'pixels_to_bins')
# Whole-image histograms with real counts and one selected pixel's bin highlighted.
s=SVG('16384 resized pixels -> 32 colour features','128 x 128 image; counts / 16384 = proportions. One histogram per HSV channel.',675)
for ch,(label,bn) in enumerate(zip(['H: colour family (16 bins)','S: saturation (8 bins)','V: value (8 bins)'],[16,8,8])):
 top=115+ch*170;s.text(25,top+25,label,21,NAVY,weight='bold');s.text(25,top+58,'Each channel histogram sums to 1.',17,MUTED)
 left=455;ww=700/bn;mx=max(hists[ch]);sel=pixels[0]['bins_zero_based'][ch]
 for k,f in enumerate(hists[ch]):
  ht=f/mx*95;fill=col((k+.5)/16,.85,.85) if ch==0 else (TEAL if ch==1 else MUTED)
  s.s.append(f'<rect x="{left+k*ww}" y="{top+100-ht}" width="{ww-4}" height="{ht}" fill="{fill}"/>')
  if k==sel:s.s.append(f'<rect x="{left+k*ww-2}" y="{top-12}" width="{ww}" height="118" fill="none" stroke="{ORANGE}" stroke-width="3"/>')
  s.text(left+k*ww+(ww-4)/2,top+126,str(k),13,MUTED,anchor='middle')
s.text(25,642,'Outlined bin receives pixel A. A contributes 1/16384 = 0.00006104 to each of the three histograms.',19,ORANGE)
savefig(s,'hsv_histograms')
# One HOG cell and overlapping local blocks, with actual image and orientation summary.
grid=small.convert('L').convert('RGB').resize((512,512),Image.Resampling.NEAREST);gd=ImageDraw.Draw(grid)
for t in range(0,513,64):gd.line((t,0,t,512),fill='#b9d4e8',width=1);gd.line((0,t,512,t),fill='#b9d4e8',width=1)
cellx,celly=pixels[0]['x']//16,pixels[0]['y']//16;bx,by=min(cellx,6),min(celly,6)
gd.rectangle((bx*64,by*64,(bx+2)*64,(by+2)*64),outline='#ef8e23',width=6);grid.save(OUT/'hog_cell_block.png')
s=SVG('From edges to local orientation summaries','HOG uses brightness changes. A cell is 16 x 16 pixels; one block normalises 2 x 2 cells.',690)
s.box(25,120,350,145,'Grayscale -> gradients','Measure direction and strength\nof nearby brightness changes.\nEdges are patterns, not object labels.',BLUE)
s.box(425,120,350,145,'Cells -> 9 direction bins','Within each cell, accumulate\ngradient strengths by direction.\nUnsigned angles span 0..180 degrees.',TEAL)
s.box(825,120,350,145,'Overlapping blocks','Normalise neighbouring 2 x 2 cells.\nMove by one cell to share context.\nL2-Hys reduces contrast sensitivity.',ORANGE)
s.arrow(375,190,425,190);s.arrow(775,190,825,190)
s.box(25,380,1150,155,'Why 1764 edge values?','128/16 = 8 cells along each axis; 2-cell blocks fit at 7 positions.\n7 x 7 blocks x 2 x 2 cells x 9 directions = 1764 values. Add 32 HSV values -> 1796 features.\nThe last classifier sees these numbers; no individual HOG cell receives a disaster label.',MUTED)
s.text(25,625,'The HOG picture shows local gradient patterns; it is not a CNN activation map or a segmentation result.',19,MUTED)
savefig(s,'hog_process')
# Actual end-to-end one-image story with explicitly marked fitted operations.
s=SVG('Where does the disaster classification happen?','Measured validation example, same fitted model as the recorded local run.',690)
items=[(25,'RGB pixels','Resize 128 x 128\nNo class prediction yet.'),(325,'Fixed descriptors','HSV 32 + HOG 1764\nOne 1796-value vector.'),(625,'Stored scaling','Use train mean/std\nNo refitting on this image.'),(925,'Fitted SVM','Five decision scores\nargmax -> fire.')]
for xx,title,body in items:s.box(xx,130,250,130,title,body,BLUE if xx<625 else TEAL)
for xx in [275,575,875]:s.arrow(xx,195,xx+50,195)
s.box(25,370,550,155,'What training learned','The scaler stores train-column statistics.\nThe SVM stores support vectors and coefficients\nthat define category boundaries in feature space.\nHue and edge rules themselves were not learned.',ORANGE)
s.box(625,370,550,155,'Recorded output for this whole image','True class: fire; predicted class: fire\nNormalised display score: '+f'{float(prob[1]):.6f}'+'\nSelecting another pixel only explains the input.\nIt does not alter this image or its prediction.',TEAL)
s.text(25,625,'An RBF-SVM is not a neural network. CNN Explainer visualises a different CNN, not this fitted SVM.',19,MUTED)
savefig(s,'classification_story')
# UI / PEAS illustrations are conceptual code-connected views, not fabricated screenshots.
s=SVG('What does "local Gradio browser" mean?','Gradio is a Python UI library; the browser is the screen, while Python runs the classifier.',630)
s.box(25,125,350,145,'1. User in a browser','Open localhost:7860 on this laptop.\nUpload an RGB photo; click Classify.\nBrowser sends image to local Python.',BLUE)
s.box(425,125,350,145,'2. Python callback','app.run(img) -> Predictor.predict(img)\nFeatures -> fitted scaler -> SVM scores\nReturn a label, scores and warning.',TEAL)
s.box(825,125,350,145,'3. Result on screen','Gradio updates output components.\nOperator reads the class and scores.\nThe score is not an external alarm.',ORANGE)
s.arrow(375,195,425,195);s.arrow(775,195,825,195)
s.box(25,385,1150,125,'Existing implementation and current model selection','The app supports baseline or improved via --model; its default file paths point to models/, not models_m1/.\nThis is a conceptual view of the existing code, not a claim we added drone streaming or remote notifications.',MUTED)
savefig(s,'gradio_route')
(OUT/'pixel_evidence.json').write_text(json.dumps({'source':row['rel_path'],'coordinate_space':'128x128 bilinear-resized RGB image used by baseline','pixels':pixels,'hist_counts':counts,'histograms':hists,'hsv_feature_check':'first 32 descriptor values equal concatenated histograms','scope':'five first validation examples only; no fitting or held-out test inference'},indent=2))
(OUT/'explorer_data.json').write_text(json.dumps({'classes':classes,'examples':records,'pixels':pixels},separators=(',',':')))
print('Built measured HSV/pixel/HOG/SVM teaching assets and five-example explorer data.')
