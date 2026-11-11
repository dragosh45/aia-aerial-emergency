"""Build the timed English deck and optional algorithm illustrations from saved evidence.
No model fitting, data acquisition, or test-set prediction happens here.
"""
from pathlib import Path
import re
import subprocess
import colorsys

HERE = Path(__file__).resolve().parent
header = (HERE / 'templates/slide_style.typ').read_text()
# A compact controlled-colour teaching figure sized for the timed slide.
swatches=['<svg xmlns="http://www.w3.org/2000/svg" width="640" height="145" viewBox="0 0 640 145"><rect width="640" height="145" fill="white"/>']
for row,label in enumerate(['H: colour family','S: grey to vivid','V: dark to bright']):
    y=5+row*48
    # Render these labels at the common 16 pt figure size in the slide's column.
    swatches.append('<text x="0" y="'+str(y+25)+'" font-family="Arial" font-size="19.086" fill="#102c46">'+label+'</text>')
    for k in range(12):
        hsv=[(k/12,.9,.9),(.075,k/11,.8),(.075,.9,k/11)][row]
        colour='#'+''.join(format(round(c*255),'02x') for c in colorsys.hsv_to_rgb(*hsv))
        swatches.append('<rect x="'+str(255+k*31)+'" y="'+str(y)+'" width="31" height="34" fill="'+colour+'"/>')
(HERE/'visual_assets/hsv_slide_swatches.svg').write_text('\n'.join(swatches+['</svg>']))

# The main deck now follows the problem -> approach -> data -> models narrative.
# Its figures read saved images and run evidence only.
subprocess.run(['python3', str(HERE/'build_story_assets.py')], cwd=HERE, check=True)
subprocess.run(['python3', str(HERE/'build_slide_assets.py')], cwd=HERE, check=True)
subprocess.run(['python3', str(HERE/'build_model_teaching_assets.py')], cwd=HERE, check=True)
main = header + (HERE/'templates/M1_story_pages.typ').read_text()
(HERE/'M1_PRESENTATION_EN.typ').write_text(main)

pages = [
 ('How to use this visual companion', r'''
 #text(size:23pt)[Follow one real validation image: pixel → colour bin → image descriptor → fitted classifier → screen.]
 #v(20pt)
 #grid(columns:(1fr,1fr),gutter:22pt,
 card([Timed presentation], [The main deck has 20 slides with a 10-minute speaking budget. It now includes the histogram, fitted-SVM route and CNN feature maps. These extra pages are for further study and questions.]),
 card([Interactive version], [Open PIXEL_TO_PREDICTION_EXPLORER.html locally. Select five validation examples and inspect any pixel.],color:teal))
 #v(22pt)
 #text(size:17pt)[The explorer uses cached predictions from the saved local baseline. Pixel selection explains measurements; it does not rerun or train the model. No new test or CNN result is claimed.]
 '''),
 ('HSV: separate colour family, intensity and brightness', r'''
 #image("visual_assets/hsv_meaning.svg",width:100%,height:340pt,fit:"contain")
 #small[Each row varies one component while holding the others fixed. V is HSV value, not HSL lightness. Hue is unstable or uninformative near grey.]
 '''),
 ('A real pixel becomes three bin contributions', r'''
 #grid(columns:(0.75fr,1.6fr),gutter:18pt,
 [#image("visual_assets/fire_pixel_locations.png",width:100%,height:300pt,fit:"contain")],
 [#image("visual_assets/pixels_to_bins.svg",width:100%,height:320pt,fit:"contain")])
 #small[Coordinates and bytes are measured after the baseline's bilinear resize to 128 × 128. Each pixel adds one count to each of three separate histograms.]
 '''),
 ('Counting pixels produces 32 colour features', r'''
 #image("visual_assets/hsv_histograms.svg",width:100%,height:325pt,fit:"contain")
 #small[Histogram height is a proportion of all 16,384 pixels. Each channel histogram sums to 1; concatenating three histograms gives 32 entries with total sum 3. Spatial position is lost.]
 '''),
 ('HOG: from brightness changes to local edge patterns', r'''
 #grid(columns:(1fr,1fr,1fr),gutter:20pt,
 [#image("visual_assets/fire_128.png",width:100%,height:235pt,fit:"contain")
 #small[Resized RGB input.]],
 [#image("visual_assets/hog_cell_block.png",width:100%,height:235pt,fit:"contain")
 #small[Grayscale plus cell grid and one highlighted block.]],
 [#image("visual_assets/fire_hog.png",width:100%,height:235pt,fit:"contain")
 #small[Actual HOG drawing. The model receives numerical descriptors, not this drawing.]])
 #v(15pt)
 #text(size:18pt)[Gradient = local brightness change. Strong changes vote for a direction bin. Normalising each block reduces sensitivity to contrast; overlap retains neighbouring context.]
 '''),
 ('Why exactly 1764 HOG numbers?', r'''
 #image("visual_assets/hog_process.svg",width:100%,height:340pt,fit:"contain")
 #small[Unsigned edge orientations: opposite directions describe the same edge orientation. L2-Hys normalisation is applied per block.]
 '''),
 ('The fitted SVM classifies the whole image', r'''
 #image("visual_assets/classification_story.svg",width:100%,height:340pt,fit:"contain")
 #small[The classifier is a scikit-learn SVC subclass. Its RBF kernel enables nonlinear boundaries. The 1796 features are measurements, not 1796 class votes.]
 '''),
 ('How Gradio connects the classifier to the browser', r'''
 #image("visual_assets/gradio_route.svg",width:100%,height:340pt,fit:"contain")
 #small[Architecture illustration, not a captured live screen. The original app loads models/; this separately reproduced baseline is in models_m1/. No model switch or live-drone integration was added.]
 '''),
 ('PEAS in ordinary language', r'''
 #grid(columns:(1fr,1fr),gutter:18pt,
 card([Performance: how do we judge success?], [Macro-F1 gives all five classes equal importance. Recall asks how many real cases we find.]),
 card([Environment: what does it encounter?], [Aerial scenes with different heights, lighting, weather and class appearances.],color:orange),
 card([Actuator: what action can it take?], [Show a scene prediction, scores and any warning on the browser interface.],color:teal),
 card([Sensor: what information enters?], [An uploaded RGB image. A camera may have taken it, but this prototype receives an image file.]))
 #v(18pt)
 #text(size:18pt)[This software assists a person. Displaying a result does not command a drone or transmit an emergency alert.]
 '''),
 ('Macro-F1: each class gets an equal vote', r'''
 #grid(columns:(1fr,1fr),gutter:22pt,
 card([One class at a time], [Recall: of the real fires, how many did we find? Precision: of the predicted fires, how many were really fire? F1 balances both.]),
 card([Then average five F1 scores], [Collapsed, fire, flood, normal and traffic each get one equal vote, even though normal has many more images.],color:teal))
 #v(18pt)
 #text(size:19pt)[Local validation fire: 37 correct out of 78 real fires → recall *47.4%*. There were 64 fire predictions → precision *57.8%*. Fire F1 is *52.1%*.]
 #v(14pt)
 #small[Fire is one class, not the macro average. The selected model's five-class macro-F1 is 0.6175. Always-normal accuracy is 68.29%, but macro-F1 only 0.1623.]
 '''),
 ('CNN: a different way to produce useful features', r'''
 #grid(columns:(1fr,1fr),gutter:22pt,
 card([Baseline: fixed measurements], [RGB → HSV + HOG → stored scaler → SVM. Colour and edge calculations stay fixed; the classifier learns from labelled AIDER features.]),
 card([CNN: learned visual features], [RGB → convolutional feature maps → pooling → five-class output. Pretrained weights start from ImageNet; all layers are fine-tuned here.],color:teal))
 #v(20pt)
 #text(size:18pt)[A convolution applies learned small filters across the image. Feature maps record their responses. Later layers combine responses into more useful representations. The classifier converts the final representation into five scores.]
 #v(14pt)
 #small[The HOG pictures earlier in this companion are not MobileNet feature maps. The next page shows actual CNN responses from one inference with the supplied checkpoint. Real AIDER CNN training has not been reproduced.]
 '''),
 ('Inside the supplied CNN: actual feature maps', r'''
 #image("visual_assets/cnn_feature_responses.png",width:100%,height:320pt,fit:"contain")
 #small[One saved-model inference on the validation fire. Early output: 16 channels at 112 × 112; late output: 576 channels at 7 × 7. Four channels shown per stage. Pooling and the head turn the late representation into five class scores.]
 '''),
 ('Explore further and check the exact implementation', r'''
 #text(size:19pt)[Original local visualisations: measured validation pixels, fixed descriptors, saved baseline scores and explanatory diagrams. No external teaching code was copied.]
 #v(16pt)
 #text(size:18pt)[#link("https://poloclub.github.io/cnn-explainer/")[CNN Explainer] illustrates convolution and feature maps with its own TinyVGG model. Use the interaction idea, then return to this project's different MobileNetV3 architecture.]
 #v(12pt)
 #text(size:18pt)[#link("https://playground.tensorflow.org/")[TensorFlow Playground] shows neural-network decision boundaries on toy two-dimensional data. It is not this project's SVM or AIDER model.]
 #v(12pt)
 #text(size:16pt)[Technical references: #link("https://pillow.readthedocs.io/en/stable/handbook/concepts.html#modes")[Pillow HSV modes] · #link("https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html")[scikit-image HOG] · #link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[scikit-learn SVC]. Images: AIDER, Kyrkou, #link("https://zenodo.org/records/3888300")[Zenodo].]
 #v(14pt)
 #small[Code and evidence: functions/features.py, baseline.py, predict.py, app/app.py; results_m1/worked_validation_example.json and visual_assets/pixel_evidence.json. See AIDER_LEARNING_GUIDE_EN.pdf for the linked glossary and full code flow.]
 '''),
]
visual = header.replace('Aerial Emergency Classification — Milestone 1', 'AIDER — Visual algorithm companion').replace('[M1 / #n]', '[Visual / #n]')
visual = visual.replace('size: 20pt', 'size: 18pt').replace('size: 21pt', 'size: 20pt').replace('inset: 18pt', 'inset: 12pt')
for n, (title, body) in enumerate(pages, 1):
    if n > 1:
        visual += '\n#pagebreak()\n'
    body = body.replace('height:340pt','height:290pt').replace('height:325pt','height:290pt').replace('height:320pt','height:290pt')
    visual += '#slide(' + str(n) + ', [' + title + '], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [' + body + '\n])\n'
(HERE / 'VISUAL_EXPLAINER_EN.typ').write_text(visual)
for name in ['M1_PRESENTATION_EN', 'VISUAL_EXPLAINER_EN']:
    subprocess.run(['typst', 'compile', name + '.typ', name + '.pdf'], cwd=HERE, check=True)
print('Built 20-slide timed M1 deck and 13-page optional visual companion.')
