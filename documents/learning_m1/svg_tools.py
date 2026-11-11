"""Small SVG drawing helpers; no model execution."""
from pathlib import Path
from html import escape
import textwrap
OUT=Path(__file__).resolve().parent/"assets"
NAVY='#102c46';BLUE='#1576b8';TEAL='#008779';ORANGE='#d57a18';MUTED='#53677a'
class SVG:
 def __init__(self,title,sub='',h=620):
  self.h=h
  self.s=[f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="{h}" viewBox="0 0 1200 {h}">', '<defs><marker id="arr" markerWidth="9" markerHeight="9" refX="8" refY="4" orient="auto"><path d="M0 0 L8 4 L0 8" fill="none" stroke="#53677a" stroke-width="1.5"/></marker></defs>',f'<rect width="1200" height="{h}" fill="white"/>']
  self.text(30,38,title,27,NAVY,weight='bold'); self.text(30,67,sub,17,MUTED)
 def text(self,x,y,txt,size=18,color=NAVY,anchor='start',weight='normal'):
  for i,t in enumerate(txt.split('\n')): self.s.append(f'<text x="{x}" y="{y+i*(size+7)}" font-family="Arial, sans-serif" font-size="{size}" font-weight="{weight}" fill="{color}" text-anchor="{anchor}">{escape(t)}</text>')
 def box(self,x,y,w,h,title,body='',color=BLUE):
  self.s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{color}" fill-opacity="0.07" stroke="{color}" stroke-width="1.6"/>')
  self.text(x+15,y+30,title,19,color,weight='bold')
  if body:
   size=17
   while True:
    lines=[part for line in body.split('\n') for part in textwrap.wrap(line,width=max(15,int((w-30)/(size*.54))))]
    if 59+(len(lines)-1)*(size+7)<h-8 or size<=13:break
    size-=1
   self.text(x+15,y+59,'\n'.join(lines),size)
 def arrow(self,x,y,xx,yy,label=''):
  self.s.append(f'<path d="M{x},{y} L{xx},{yy}" stroke="{MUTED}" stroke-width="2" fill="none" marker-end="url(#arr)"/>')
  if label:self.text((x+xx)/2,(y+yy)/2-10,label,15,MUTED,anchor='middle')
 def save(self,name):
  (OUT/f'{name}.svg').write_text('\n'.join(self.s+['</svg>']))

