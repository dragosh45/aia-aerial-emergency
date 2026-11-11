# W2 – How the problem is solved today (DRAFT)

> **Notă (RO) pentru echipă.** Livrabil W2 (p. 9): text de 1–2 pagini despre cum se rezolvă azi problema, ce date există și 3–5 surse citate.
> Textul de mai jos este o **schiță generată de un instrument AI**. Toate sursele sunt reale, dar **echipa trebuie să le citească și să rescrie textul în
> cuvinte proprii** înainte de predare (p. 14: nu se prezintă conținut AI ca propriu). Engleza este acceptabilă pentru acest livrabil; dacă predați în
> română, traduceți după rescriere. Păstrați în bibliografie doar sursele pe care le-ați citit efectiv.

**Project:** AI-based classification of emergency situations from aerial images · **Team:** Răzvan Goga, Dragoș Preda

## 1. The problem
After a disaster (fire, flood, earthquake, major road accident), emergency services need a fast overview of a large area. Unmanned aerial vehicles (UAVs) can collect many images quickly, but a human operator must still look at every frame to decide where help is needed. The task we address is narrow: given **one aerial image**, decide automatically whether it shows a *collapsed building*, *fire/smoke*, a *flooded area*, a *traffic incident* or a *normal* scene, so that an operator can prioritise which images to inspect first.

## 2. How it is done today
In practice, aerial monitoring is still largely **manual**: images or video streams from helicopters, UAVs or satellites are inspected by trained analysts. Large-scale damage assessment programmes typically rely on satellite imagery and expert annotation, which is slow and depends on revisit times and cloud cover [5]. Research has shown that convolutional neural networks (CNNs) can classify such images automatically. Kyrkou and Theocharides introduced the AIDER dataset and a lightweight CNN designed to run on the embedded computers that UAVs carry, accepting a small loss of accuracy in exchange for much higher speed [2]. Their follow-up, *EmergencyNet*, uses atrous (dilated) convolutions and feature fusion to keep the model small and fast while remaining accurate [3]. A general approach that is widely used in practice is **transfer learning**: a network pre-trained on the large ImageNet collection [6] is re-used and only adapted to the new classes. Mobile architectures such as **MobileNetV3** [4] were designed precisely for devices with limited computation, which makes them a natural candidate for on-board or edge processing. Before deep learning, classical pipelines combined hand-crafted descriptors (colour histograms, histograms of oriented gradients) with classifiers such as support vector machines; we use such a pipeline as our *baseline*.

## 3. What data exist
- **AIDER** (Aerial Image Dataset for Emergency Response) [1], [2]: about 6,400 RGB images in five classes (collapsed building, fire, flood, traffic incident, normal), deliberately **imbalanced** (≈500 images per emergency class and >4,000 normal images) to mimic real monitoring, where most frames show nothing special. Images were collected mainly from the internet (news sites, video platforms, image search engines) and partly with the authors' own UAV, then manually checked. Licence: CC BY 4.0 according to Zenodo (the author's GitHub repository indicates GPL-3.0 – to be cited accordingly). No event, flight or location metadata are provided.
- **FloodNet** [7]: high-resolution UAV images collected after Hurricane Harvey, with image-level and pixel-level annotations for flood scene understanding.
- **xBD** [5]: pre- and post-disaster *satellite* images with building polygons and damage levels across several disaster types.

AIDER is the only one of these that matches our exact task (single-image, five-class emergency classification from low-altitude aerial views) and is small enough to be used on a laptop CPU, so we select it.

## 4. What remains difficult
Emergency classes are rare compared with normal scenes, so accuracy alone is misleading; images taken from the web may come from the same event, so a random split can overestimate performance; and changes in altitude, blur, illumination or compression can degrade a model trained on clean images. Our project measures these aspects explicitly (macro-F1, duplicate-aware split, robustness tests).

## References (IEEE)
[1] C. Kyrkou, "AIDER: Aerial Image Dataset for Emergency Response Applications," Zenodo, 2020, doi: 10.5281/zenodo.3888300.
[2] C. Kyrkou and T. Theocharides, "Deep-learning-based aerial image classification for emergency response applications using unmanned aerial vehicles," in *Proc. IEEE/CVF Conf. Computer Vision and Pattern Recognition Workshops (CVPRW)*, 2019, pp. 517–525, doi: 10.1109/CVPRW.2019.00077.
[3] C. Kyrkou and T. Theocharides, "EmergencyNet: Efficient aerial image classification for drone-based emergency monitoring using atrous convolutional feature fusion," *IEEE J. Sel. Topics Appl. Earth Observ. Remote Sens.*, vol. 13, pp. 1687–1699, 2020, doi: 10.1109/JSTARS.2020.2969809.
[4] A. Howard *et al.*, "Searching for MobileNetV3," in *Proc. IEEE/CVF Int. Conf. Computer Vision (ICCV)*, 2019, pp. 1314–1324.
[5] R. Gupta *et al.*, "Creating xBD: A dataset for assessing building damage from satellite imagery," in *Proc. IEEE/CVF CVPR Workshops*, 2019.
[6] J. Deng, W. Dong, R. Socher, L.-J. Li, K. Li, and L. Fei-Fei, "ImageNet: A large-scale hierarchical image database," in *Proc. IEEE CVPR*, 2009, pp. 248–255.
[7] M. Rahnemoonfar *et al.*, "FloodNet: A high resolution aerial imagery dataset for post flood scene understanding," *IEEE Access*, vol. 9, pp. 89644–89654, 2021, doi: 10.1109/ACCESS.2021.3090981.

*(For the 1–2-page W2 submission, keep 3–5 of these, e.g. [1]–[4] + [6]; [5] and [7] are optional context.)*
