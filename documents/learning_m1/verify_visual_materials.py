"""Check generated documents and recorded browser evidence; no ML execution.
Run with the local Python installation containing PyMuPDF.
"""
from pathlib import Path
import hashlib,html,json,re,xml.etree.ElementTree as ET
import pymupdf
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[1]
report={'scope':'documentation, numerical illustration evidence and local browser interaction checks; no training or test inference'}
report['pdfs']={}
for name,expected in [('M1_PRESENTATION_EN',20),('VISUAL_EXPLAINER_EN',13),('M1_SPEAKER_NOTES_EN',None),('AIDER_LEARNING_GUIDE_EN',None),('DIAGRAM_ATLAS_EN',None),('EXECUTION_STATUS_EN',None)]:
    doc=pymupdf.open(HERE/(name+'.pdf'));outside=[];broken=[]
    for n,page in enumerate(doc):
        r=page.rect
        outside.extend([{'page':n+1,'word':w[4]} for w in page.get_text('words') if w[0]<-.5 or w[1]<-.5 or w[2]>r.width+.5 or w[3]>r.height+.5])
        broken.extend([n+1 for l in page.get_links() if l.get('kind')==pymupdf.LINK_GOTO and l.get('page',-1)<0])
    assert expected is None or len(doc)==expected,(name,len(doc))
    assert not outside,(name,outside)
    assert not broken,(name,broken)
    if expected:
        tag='M1' if name.startswith('M1') else 'Visual'
        for n,page in enumerate(doc,1):assert tag+' / '+str(n) in page.get_text(),(name,n)
    report['pdfs'][name]={'pages':len(doc),'outside_words':len(outside),'broken_internal_links':len(broken),'links':sum(len(p.get_links()) for p in doc)}
notes=(HERE/'04_SPEAKER_NOTES_EN.md').read_text()
times=re.findall(r'^\| \d+\. .*?\| (\d+):(\d+) \|',notes,re.M)
report['timing_seconds']=sum(int(m)*60+int(s) for m,s in times)
assert len(times)==20 and report['timing_seconds']==600
p=json.loads((HERE/'visual_assets/pixel_evidence.json').read_text())
assert p['pixels'][0]['rgb']==[255,218,59] and p['pixels'][0]['hsv']==[34,196,255]
assert p['pixels'][0]['bins_zero_based']==[2,6,7]
assert all(sum(h)==16384 for h in p['hist_counts'])
assert all(abs(sum(h)-1)<1e-10 for h in p['histograms'])
report['pixel_A_verified']=True
report['svg_xml_valid']=0
for path in list((HERE/'visual_assets').glob('*.svg'))+list((HERE/'story_assets').glob('*.svg')):
    ET.parse(path);assert path.with_suffix('.png').exists();report['svg_xml_valid']+=1
cnn=json.loads((HERE/'visual_assets/cnn_activation_evidence.json').read_text())
assert cnn['layers']['features.0']['shape']==[1,16,112,112]
assert cnn['layers']['features.12']['shape']==[1,576,7,7]
expected={'model_baseline.joblib':'9967ae658571f878dda2159bbe957e2481c3a74ca049b34cfc49c701d75f93ff','model_improved.pt':'6f01c744e96cafeb0cc3ad33eeb814b4d871883256626a628521f02ce0f61686'}
report['supplied_model_sha256']={}
for name,digest in expected.items():
    actual=hashlib.sha256((ROOT/'models'/name).read_bytes()).hexdigest();assert actual==digest
    report['supplied_model_sha256'][name]=actual
browser=Path('/private/tmp/aider-explorer-verified.html').read_text()
report['browser']={}
for key in ['self-test','browser-checks']:
    match=re.search('data-'+key+'="([^"]*)"',browser);assert match,key
    report['browser'][key]=json.loads(html.unescape(match[1]))
assert report['browser']['browser-checks']['allPassed']
assert all(report['browser']['self-test'][k] for k in ['countsOK','scoresOK'])
# Ensure the tested embedded dataset is the dataset in the delivered HTML.
pattern=r'<script id="data" type="application/json">(.*?)</script>'
assert re.search(pattern,browser,re.S)[1]==re.search(pattern,(HERE/'PIXEL_TO_PREDICTION_EXPLORER.html').read_text(),re.S)[1]
report['browser']['tested_delivered_data']=True
report['all_passed']=True
(HERE/'build/visual_verification_en.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
