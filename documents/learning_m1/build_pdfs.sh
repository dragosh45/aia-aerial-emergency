#!/bin/sh
# Rebuild English learning artifacts only. No dataset download or model execution.
set -eu
cd "$(dirname "$0")"
python3 build_materials.py
python3 build_flows.py
# These read prepared numerical evidence; neither executes a model.
python3 build_pixel_explorer.py
python3 build_visual_decks.py
python3 - <<'PY'
from pathlib import Path
import re
main=Path('02_UNDERSTAND_THE_PROJECT_EN.md').read_text()
gloss=Path('07_GLOSSARY_EN.md').read_text()
story=Path('09_PRESENTATION_STORY_EN.md').read_text()
combined=main+'\n\n'+story+'\n\n'+gloss
for name in ['02_UNDERSTAND_THE_PROJECT_EN.md','07_GLOSSARY_EN.md']:
 combined=combined.replace('('+name+'#','(#')
Path('build/combined_guide.md').write_text(combined)
# Standalone glossary retains useful routes back to the complete PDF.
standalone=gloss.replace('02_UNDERSTAND_THE_PROJECT_EN.md#','AIDER_LEARNING_GUIDE_EN.pdf#')
Path('build/glossary_standalone.md').write_text(standalone)
PY
pandoc build/combined_guide.md --standalone --to typst --metadata-file pdf_meta.yaml --toc --toc-depth 1 --include-in-header guide_style.typ --output build/guide_en.typ
python3 - <<'PY'
from pathlib import Path
p=Path('build/guide_en.typ');s=p.read_text()
for folder in ['assets','visual_assets','run_assets','story_assets']:
 s=s.replace('image("'+folder+'/', 'image("../'+folder+'/')
p.write_text(s)
PY
typst compile --root . build/guide_en.typ AIDER_LEARNING_GUIDE_EN.pdf
pandoc 01_FILE_MAP_EN.md --metadata lang=en --standalone --to typst --metadata-file pdf_meta.yaml --include-in-header guide_style.typ --output build/file_map_en.typ
typst compile --root . build/file_map_en.typ FILE_MAP_EN.pdf
pandoc 04_SPEAKER_NOTES_EN.md --standalone --to typst --metadata-file pdf_meta.yaml --include-in-header guide_style.typ --include-in-header speaker_style.typ --output build/notes_en.typ
typst compile --root . build/notes_en.typ M1_SPEAKER_NOTES_EN.pdf
pandoc 11_PRESENTATION_REVIEW_EN.md --standalone --to typst --metadata-file pdf_meta.yaml --include-in-header guide_style.typ --include-in-header speaker_style.typ --output build/review_en.typ
typst compile --root . build/review_en.typ M1_PRESENTATION_REVIEW_EN.pdf
pandoc 03_RUN_AND_OBSERVE_EN.md --standalone --to typst --metadata-file pdf_meta.yaml --include-in-header guide_style.typ --output build/run_en.typ
typst compile --root . build/run_en.typ RUN_AND_OBSERVE_EN.pdf
pandoc build/glossary_standalone.md --metadata lang=en --standalone --to typst --metadata-file pdf_meta.yaml --include-in-header guide_style.typ --output build/glossary_en.typ
typst compile --root . build/glossary_en.typ GLOSSARY_EN.pdf
pandoc 10_EXECUTION_STATUS_EN.md --standalone --to typst --metadata-file pdf_meta.yaml --include-in-header guide_style.typ --output build/execution_en.typ
python3 - <<'PY'
from pathlib import Path
p=Path('build/execution_en.typ');p.write_text(p.read_text().replace('image("story_assets/','image("../story_assets/'))
PY
typst compile --root . build/execution_en.typ EXECUTION_STATUS_EN.pdf
python3 - <<'PY'
from pathlib import Path
atlas=['#set page(paper:"a4", margin:16mm, numbering:"1")','#set text(font:"Arial",size:10pt)','#set par(leading:0.4em)']
figures=sorted(Path('assets').glob('*.svg'))+sorted(Path('visual_assets').glob('*.svg'))+[Path('visual_assets/cnn_feature_responses.png')]+sorted(Path('story_assets').glob('*.svg'))
for i,p in enumerate(figures):
 if p.suffix=='.svg':
  p.with_suffix('.typ').write_text(f'#set page(width:1200pt,height:auto,margin:0pt)\n#image("{p.name}",width:1200pt)\n')
 if i:atlas.append('#pagebreak()')
 atlas.append(f'#image("../{p.as_posix()}",width:100%,height:240mm,fit:"contain")')
 atlas.append('#v(8pt)\nFull explanations and clickable terms are in AIDER_LEARNING_GUIDE_EN.pdf.')
Path('build/atlas_en.typ').write_text('\n'.join(atlas))
PY
typst compile --root . build/atlas_en.typ DIAGRAM_ATLAS_EN.pdf
for figure in assets/*.typ visual_assets/*.typ story_assets/*.typ; do
 typst compile --format png --ppi 100 "$figure" "${figure%.typ}.png"
done

# Optional completed local-run companion; this only reads its existing evidence.
if [ -f 08_LOCAL_RUN_WALKTHROUGH_EN.md ]; then
 python3 build_run_pdf.py
fi
