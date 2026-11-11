// Shared presentation typography. Figures use the same Arial family and roles.
#set document(title: "AIDER — Visual algorithm companion", author: "Răzvan Goga, Dragoș Preda", keywords: ("AIDER", "M1", "baseline", "local baseline results"))
#let navy = rgb("102c46")
#let blue = rgb("1576b8")
#let teal = rgb("008779")
#let orange = rgb("d57a18")
#let muted = rgb("53677a")
#let title-size = 30pt
#let section-size = 20pt
#let body-size = 18pt
#let caption-size = 16pt
#let figure-size = 28pt
#set page(width: 960pt, height: 540pt, margin: (top: 30pt, bottom: 34pt, x: 42pt), fill: white)
#set text(font: "Arial", size: body-size, fill: navy, lang: "en", hyphenate: false)
#set par(leading: 0.5em, spacing: 0.4em)
#set list(indent: 16pt, body-indent: 8pt, spacing: 12pt)
#show raw: set text(font: "Arial", size: body-size)
#let card(title, body, color: blue) = block(width: 100%, fill: color.lighten(94%), stroke: 0.7pt + color.lighten(55%), radius: 10pt, inset: 14pt)[
  #text(fill: color, weight: "bold", size: section-size)[#title]
  #v(8pt)
  #text(size: body-size, body)
]
#let bodycopy(body) = block(text(size: body-size, fill: navy, body))
#let caption(body) = block(text(size: caption-size, fill: navy, body))
#let small(body) = caption(body)
#let slide(n, title, source, body) = {
 set page(footer: context grid(columns: (1fr, auto), column-gutter: 16pt,
  text(size: 9pt, fill: muted)[#source], text(size: 9pt, fill: muted)[Visual / #n]))
 text(size: 11pt, weight: "bold", fill: teal, tracking: 1.2pt)[ARTIFICIAL INTELLIGENCE APPLICATIONS]
 v(12pt)
 text(size: title-size, weight: "bold")[#title]
 v(16pt)
 body
}
#slide(1, [How to use this visual companion], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #text(size:23pt)[Follow one real validation image: pixel → colour bin → image descriptor → fitted classifier → screen.]
 #v(20pt)
 #grid(columns:(1fr,1fr),gutter:22pt,
 card([Timed presentation], [The main deck has 20 slides with a 10-minute speaking budget. It now includes the histogram, fitted-SVM route and CNN feature maps. These extra pages are for further study and questions.]),
 card([Interactive version], [Open PIXEL_TO_PREDICTION_EXPLORER.html locally. Select five validation examples and inspect any pixel.],color:teal))
 #v(22pt)
 #text(size:17pt)[The explorer uses cached predictions from the saved local baseline. Pixel selection explains measurements; it does not rerun or train the model. No new test or CNN result is claimed.]
 
])

#pagebreak()
#slide(2, [HSV: separate colour family, intensity and brightness], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #image("visual_assets/hsv_meaning.svg",width:100%,height:290pt,fit:"contain")
 #small[Each row varies one component while holding the others fixed. V is HSV value, not HSL lightness. Hue is unstable or uninformative near grey.]
 
])

#pagebreak()
#slide(3, [A real pixel becomes three bin contributions], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #grid(columns:(0.75fr,1.6fr),gutter:18pt,
 [#image("visual_assets/fire_pixel_locations.png",width:100%,height:300pt,fit:"contain")],
 [#image("visual_assets/pixels_to_bins.svg",width:100%,height:290pt,fit:"contain")])
 #small[Coordinates and bytes are measured after the baseline's bilinear resize to 128 × 128. Each pixel adds one count to each of three separate histograms.]
 
])

#pagebreak()
#slide(4, [Counting pixels produces 32 colour features], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #image("visual_assets/hsv_histograms.svg",width:100%,height:290pt,fit:"contain")
 #small[Histogram height is a proportion of all 16,384 pixels. Each channel histogram sums to 1; concatenating three histograms gives 32 entries with total sum 3. Spatial position is lost.]
 
])

#pagebreak()
#slide(5, [HOG: from brightness changes to local edge patterns], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #grid(columns:(1fr,1fr,1fr),gutter:20pt,
 [#image("visual_assets/fire_128.png",width:100%,height:235pt,fit:"contain")
 #small[Resized RGB input.]],
 [#image("visual_assets/hog_cell_block.png",width:100%,height:235pt,fit:"contain")
 #small[Grayscale plus cell grid and one highlighted block.]],
 [#image("visual_assets/fire_hog.png",width:100%,height:235pt,fit:"contain")
 #small[Actual HOG drawing. The model receives numerical descriptors, not this drawing.]])
 #v(15pt)
 #text(size:18pt)[Gradient = local brightness change. Strong changes vote for a direction bin. Normalising each block reduces sensitivity to contrast; overlap retains neighbouring context.]
 
])

#pagebreak()
#slide(6, [Why exactly 1764 HOG numbers?], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #image("visual_assets/hog_process.svg",width:100%,height:290pt,fit:"contain")
 #small[Unsigned edge orientations: opposite directions describe the same edge orientation. L2-Hys normalisation is applied per block.]
 
])

#pagebreak()
#slide(7, [The fitted SVM classifies the whole image], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #image("visual_assets/classification_story.svg",width:100%,height:290pt,fit:"contain")
 #small[The classifier is a scikit-learn SVC subclass. Its RBF kernel enables nonlinear boundaries. The 1796 features are measurements, not 1796 class votes.]
 
])

#pagebreak()
#slide(8, [How Gradio connects the classifier to the browser], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #image("visual_assets/gradio_route.svg",width:100%,height:290pt,fit:"contain")
 #small[Architecture illustration, not a captured live screen. The original app loads models/; this separately reproduced baseline is in models_m1/. No model switch or live-drone integration was added.]
 
])

#pagebreak()
#slide(9, [PEAS in ordinary language], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #grid(columns:(1fr,1fr),gutter:18pt,
 card([Performance: how do we judge success?], [Macro-F1 gives all five classes equal importance. Recall asks how many real cases we find.]),
 card([Environment: what does it encounter?], [Aerial scenes with different heights, lighting, weather and class appearances.],color:orange),
 card([Actuator: what action can it take?], [Show a scene prediction, scores and any warning on the browser interface.],color:teal),
 card([Sensor: what information enters?], [An uploaded RGB image. A camera may have taken it, but this prototype receives an image file.]))
 #v(18pt)
 #text(size:18pt)[This software assists a person. Displaying a result does not command a drone or transmit an emergency alert.]
 
])

#pagebreak()
#slide(10, [Macro-F1: each class gets an equal vote], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #grid(columns:(1fr,1fr),gutter:22pt,
 card([One class at a time], [Recall: of the real fires, how many did we find? Precision: of the predicted fires, how many were really fire? F1 balances both.]),
 card([Then average five F1 scores], [Collapsed, fire, flood, normal and traffic each get one equal vote, even though normal has many more images.],color:teal))
 #v(18pt)
 #text(size:19pt)[Local validation fire: 37 correct out of 78 real fires → recall *47.4%*. There were 64 fire predictions → precision *57.8%*. Fire F1 is *52.1%*.]
 #v(14pt)
 #small[Fire is one class, not the macro average. The selected model's five-class macro-F1 is 0.6175. Always-normal accuracy is 68.29%, but macro-F1 only 0.1623.]
 
])

#pagebreak()
#slide(11, [CNN: a different way to produce useful features], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #grid(columns:(1fr,1fr),gutter:22pt,
 card([Baseline: fixed measurements], [RGB → HSV + HOG → stored scaler → SVM. Colour and edge calculations stay fixed; the classifier learns from labelled AIDER features.]),
 card([CNN: learned visual features], [RGB → convolutional feature maps → pooling → five-class output. Pretrained weights start from ImageNet; all layers are fine-tuned here.],color:teal))
 #v(20pt)
 #text(size:18pt)[A convolution applies learned small filters across the image. Feature maps record their responses. Later layers combine responses into more useful representations. The classifier converts the final representation into five scores.]
 #v(14pt)
 #small[The HOG pictures earlier in this companion are not MobileNet feature maps. The next page shows actual CNN responses from one inference with the supplied checkpoint. Real AIDER CNN training has not been reproduced.]
 
])

#pagebreak()
#slide(12, [Inside the supplied CNN: actual feature maps], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #image("visual_assets/cnn_feature_responses.png",width:100%,height:290pt,fit:"contain")
 #small[One saved-model inference on the validation fire. Early output: 16 channels at 112 × 112; late output: 576 channels at 7 × 7. Four channels shown per stage. Pooling and the head turn the late representation into five class scores.]
 
])

#pagebreak()
#slide(13, [Explore further and check the exact implementation], [Optional learning and backup material · Actual local validation evidence · English · 8 November 2026], [
 #text(size:19pt)[Original local visualisations: measured validation pixels, fixed descriptors, saved baseline scores and explanatory diagrams. No external teaching code was copied.]
 #v(16pt)
 #text(size:18pt)[#link("https://poloclub.github.io/cnn-explainer/")[CNN Explainer] illustrates convolution and feature maps with its own TinyVGG model. Use the interaction idea, then return to this project's different MobileNetV3 architecture.]
 #v(12pt)
 #text(size:18pt)[#link("https://playground.tensorflow.org/")[TensorFlow Playground] shows neural-network decision boundaries on toy two-dimensional data. It is not this project's SVM or AIDER model.]
 #v(12pt)
 #text(size:16pt)[Technical references: #link("https://pillow.readthedocs.io/en/stable/handbook/concepts.html#modes")[Pillow HSV modes] · #link("https://scikit-image.org/docs/stable/auto_examples/features_detection/plot_hog.html")[scikit-image HOG] · #link("https://scikit-learn.org/stable/modules/generated/sklearn.svm.SVC.html")[scikit-learn SVC]. Images: AIDER, Kyrkou, #link("https://zenodo.org/records/3888300")[Zenodo].]
 #v(14pt)
 #small[Code and evidence: functions/features.py, baseline.py, predict.py, app/app.py; results_m1/worked_validation_example.json and visual_assets/pixel_evidence.json. See AIDER_LEARNING_GUIDE_EN.pdf for the linked glossary and full code flow.]
 
])
