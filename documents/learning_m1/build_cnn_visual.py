"""Inspect two actual intermediate activations of the supplied CNN, on one validation image.
Inference only. No training, metrics, test images, or model-file changes.
"""
from pathlib import Path
import hashlib, json, sys
import numpy as np
import torch
from PIL import Image, ImageDraw, ImageFont

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
sys.path.insert(0,str(ROOT))
from functions.cnn import load_cnn
from functions.transforms import eval_transform

torch.set_num_threads(4)
path=ROOT/'models/model_improved.pt'
before=hashlib.sha256(path.read_bytes()).hexdigest()
model,meta=load_cnn(path)
source=json.loads((HERE/'visual_assets/pixel_evidence.json').read_text())['source']
im=Image.open(ROOT.parent/'local_data/AIDER'/source).convert('RGB')
x=eval_transform(meta['image_size'])(im).unsqueeze(0)
captured={}
def hook(name):
    def capture(module,args,out):
        captured[name]=out.detach().cpu().clone()
    return capture
handles=[model.features[0].register_forward_hook(hook('features.0')),
         model.features[-1].register_forward_hook(hook('features.12'))]
with torch.no_grad():
    logits=model(x); scores=logits.softmax(1)[0].tolist()
for h in handles:h.remove()
assert before==hashlib.sha256(path.read_bytes()).hexdigest()
fontpath='/System/Library/Fonts/Supplemental/Arial.ttf'
def font(size):return ImageFont.truetype(fontpath,size)
canvas=Image.new('RGB',(1500,790),'white');d=ImageDraw.Draw(canvas)
navy='#102c46';muted='#53677a'
d.text((20,10),'Actual MobileNetV3-Small feature responses',font=font(36),fill=navy)
d.text((20,62),'Supplied AIDER checkpoint; one validation-image forward pass; no training or test evaluation.',font=font(22),fill=muted)
canvas.paste(im.resize((285,285)),(20,165))
d.text((20,112),'RGB input -> [1,3,224,224]',font=font(23),fill=navy)
d.text((20,473),'fire/fire_image0009.jpg',font=font(20),fill=muted)
d.text((20,511),'Resize -> tensor ->',font=font(22),fill=navy)
d.text((20,545),'ImageNet normalisation',font=font(22),fill=navy)
d.text((20,603),'Then a forward pass through',font=font(20),fill=muted)
d.text((20,632),'all MobileNet feature blocks.',font=font(20),fill=muted)
evidence={'source':source,'split':'validation','model_path':'models/model_improved.pt','model_sha256':before,
          'scope':'one inference using supplied CNN; not a locally retrained CNN or new test metric',
          'input_shape':list(x.shape),'logits':logits[0].tolist(),'classes':meta['classes'],'scores':scores,'layers':{}}
for left,(name,t) in zip([365,935],captured.items()):
    a=t[0].numpy()
    evidence['layers'][name]={'shape':list(t.shape),'shown_channels':[0,1,2,3],
                            'ranges':[[float(c.min()),float(c.max())] for c in a[:4]]}
    d.text((left,112),name+'  '+str(list(t.shape)),font=font(23),fill=navy)
    for k in range(4):
        raw=a[k];lo=float(raw.min());hi=float(raw.max())
        v=(raw-lo)/max(hi-lo,1e-12)
        rgb=np.stack([245-220*v,249-140*v,253-75*v],axis=-1).astype('uint8')
        heat=Image.fromarray(rgb).resize((225,225),Image.Resampling.NEAREST)
        xx=left+(k%2)*260;yy=165+(k//2)*280
        canvas.paste(heat,(xx,yy));d.rectangle((xx,yy,xx+225,yy+225),outline='#b5cad8',width=1)
        d.text((xx,yy+230),f'ch {k}  [{lo:.2f}, {hi:.2f}]',font=font(18),fill=muted)
d.text((20,744),'Each tile has its own min-max colour scale. These are filter responses, not class masks or explanations of causality.',font=font(23),fill=muted)
canvas.save(HERE/'visual_assets/cnn_feature_responses.png')
(HERE/'visual_assets/cnn_activation_evidence.json').write_text(json.dumps(evidence,indent=2))
print(json.dumps({k:v['shape'] for k,v in evidence['layers'].items()}))
