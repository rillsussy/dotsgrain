<p align="center">
  <img src="assets/icon/app_icon.png" width="96" height="96" alt="DotGrain Icon" />
</p>

<h1 align="center">DotsGrain</h1>

<p align="center">
  <b>A Flutter dot-matrix camera, film-grain photo editor, and artistic export studio.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=flat&logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.13%2B-0175C2?style=flat&logo=dart" alt="Dart" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-222222?style=flat" alt="Platform Android and iOS" />
  <img src="https://img.shields.io/badge/Tests-17%20passing-2EA44F?style=flat" alt="Tests passing" />
</p>

<p align="center">
  <a href="https://rookieenough.github.io/Orion-Data/app/?id=dotsgrain">
    <img src="https://raw.githubusercontent.com/RookieEnough/Orion-Store/main/assets/orion-badge.png" width="180" alt="Get it on Orion Store" />
  </a>
</p>

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-hero.png" width="240" alt="DotGrain Studio" /><br /><sub><b>DotGrain Studio</b></sub></td>
    <td align="center"><img src="docs/screenshots/02-frames.png" width="240" alt="14 Artistic Frames" /><br /><sub><b>14 Artistic Frames</b></sub></td>
    <td align="center"><img src="docs/screenshots/03-dot-styles.png" width="240" alt="Four Dot Styles" /><br /><sub><b>Four Dot Styles</b></sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/04-fine-tune.png" width="240" alt="Fine-Tune Grain, Scale & Tone" /><br /><sub><b>Fine-Tune Grain, Scale &amp; Tone</b></sub></td>
    <td align="center"><img src="docs/screenshots/05-export-ready.png" width="240" alt="Export Ready" /><br /><sub><b>Export Ready · PNG · JPG · TIFF</b></sub></td>
  </tr>
</table>

---

## Features

- **Live Studio Camera**
  - Lens presets (`0.5x / 16MM`, `1x / 35MM`, `2x / 50MM`, `3x / 85MM`) with tap-to-focus and rule-of-thirds grid.
  - 5 capture aspect ratios (`3:4`, `1:1`, `4:3`, `9:16`, `16:9`).
  - 4 flash modes (`Off`, `Auto`, `Flash`, `Torch`), live dot overlay toggle, pre-capture frame picker sheet, and gallery import.

- **14 Artistic Dot Frames (+ Clean)**
  - **8 ASCII dot-matrix bitmaps:** *Mountains, Wild Horse, Ocean Wave, Pine Forest, Crescent Moon, Soaring Bird, Bonsai Tree, Lighthouse*.
  - **6 organic dot compositions:** *Five Moons, Scattered, Dot Cluster, Moon & Orbit, Little Cluster, Dot Field*.

- **4 Dot Overlay Styles**
  - *White Dots*, *Dark Dots*, *Paper Mask*, and *Dark Mask* with cutout apertures and subtle inner rim depth.
  - Drag and pinch directly on the canvas to reposition or scale dots, plus `Pattern Size`, `Dot Size`, and `Opacity` tick-ruler sliders.

- **Film & Color Grading**
  - Live `Brightness`, `Contrast`, `Saturation`, `Warmth`, and procedural `ISO Film Grain` adjustments.
  - Interactive non-destructive **Crop** (Free, Original, 1:1, 4:5, 3:4, 4:3, 16:9) and **90° Rotation**.
  - Hold-to-compare **Original** view and a **30-step undo stack**.

- **WYSIWYG Offscreen Export & Share**
  - Exact parity between live canvas preview and offscreen renderer for **PNG**, **JPG**, and **TIFF**.
  - Scale presets (`1x Web`, `Original`, `2x Print`, capped at 4096 px max edge), quality slider, and optional EXIF recipe metadata.
  - Save directly to the `DotGrain` Photos album via `gal` or share through the native OS share sheet via `share_plus`.

---

## Architecture & Project Structure

```text
dotsgrain/
├── assets/icon/app_icon.png               # Studio app icon artwork
├── docs/screenshots/                      # App Store showcase screenshots
├── lib/
│   ├── main.dart                          # App entrypoint & dark chrome overlay
│   ├── data/services/
│   │   ├── camera_service.dart            # Device camera discovery wrapper
│   │   ├── image_processor.dart           # Offscreen renderer, encoder & sample generator
│   │   └── media_service.dart             # Gallery import, Photos saving & sharing
│   ├── domain/models/
│   │   ├── dot_frame.dart                 # Frame, style & adjustment enums
│   │   ├── dot_frame_catalog.dart         # 14 dot-matrix & organic frame definitions
│   │   ├── export_config.dart             # Format, scale & size estimation model
│   │   └── photo_edit_state.dart          # Immutable photo edit & crop snapshot
│   └── ui/
│       ├── core/theme/dotgrain_theme.dart # Dark studio palette & Doto typography
│       ├── core/widgets/                  # DotMatrixPainter, PhotoCanvasPreview, TickRulerSlider, FrameSelectorGrid
│       └── features/
│           ├── camera/                    # CameraViewModel & CameraCaptureScreen
│           ├── editor/                    # EditorViewModel & PhotoEditorScreen
│           └── export/                    # ExportViewModel & ExportShareScreen
└── test/widget_test.dart                  # Unit, parity & widget flow tests (17 tests)
```

---

## Getting Started

```bash
git clone https://github.com/rillsussy/dotsgrain.git
cd dotsgrain
flutter pub get
flutter analyze
flutter test
flutter run
```
