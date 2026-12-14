# Mockups

The design canvas: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft

Since plan Task 23 every picture of cloth on the canvas is output from `LoomKit`, rendered with `loom-preview`. Nothing woven is drawn by hand any more. This file records how each picture was made so it can be rendered again, and which parts of each board are still drawn by hand.

## Boards

| Board (file under `project/`) | Size | What it shows |
|---|---|---|
| Story session, by firelight (`Main.dc.html`) | 390 x 844 | Cloth full screen, firelight palette |
| Story session, by daylight (`Daylight.dc.html`) | 390 x 844 | The same moment, daylight palette |
| Story session, after a tap (`Controls.dc.html`) | 390 x 844 | `ControlsOverlay` over the dimmed daylight cloth |
| Home (`Home.dc.html`) | 390 x 1004 | `HomeView`, scrolled out to its full length |
| Gallery (`Gallery.dc.html`) | 390 x 912 | `GalleryView` with four finished cloths, full length |
| Story session as a frieze (`Frieze.dc.html`) | 844 x 390 | Landscape session |
| Visual spec (`Spec.dc.html`) | 1440 x 3700 | Palette, type, touch, register anatomy, seeds, cast, growing edge, frieze |

Home and Gallery are taller than a phone on purpose: both screens scroll, and the boards show the whole scroll rather than clip it. A phone shows the first 844 pt.

## Rendering the pictures

All commands are run from the repo root. Seed 1 is the default.

```sh
export PATH=/opt/swift/usr/bin:$PATH
P="swift run --package-path LoomKit loom-preview"
mkdir -p ppm assets

# Theseus hanging: daylight, firelight, and two other seeds
$P story theseus hanging ppm/theseus-h-s1.ppm      --scale 2
$P story theseus hanging ppm/theseus-h-s1-fire.ppm --scale 2 --firelight
$P story theseus hanging ppm/theseus-h-s7.ppm      --scale 2 --seed 7
$P story theseus hanging ppm/theseus-h-s23.ppm     --scale 2 --seed 23
# Theseus as a frieze
$P story theseus frieze  ppm/theseus-f-s1.ppm      --scale 2
# The other two myths, for the Gallery
$P story persephone hanging ppm/persephone-h-s1.ppm --scale 2
$P story persephone hanging ppm/persephone-h-s4.ppm --scale 2 --seed 4
$P story arachne    hanging ppm/arachne-h-s1.ppm    --scale 2
$P story arachne    hanging ppm/arachne-h-s9.ppm    --scale 2 --seed 9
# Home thumbnails: the app's preview seed, HomeModel.previewSeed = 0x7ED = 2029
$P story theseus    hanging ppm/theseus-h-s2029.ppm    --scale 1 --seed 2029
$P story persephone hanging ppm/persephone-h-s2029.ppm --scale 1 --seed 2029
$P story arachne    hanging ppm/arachne-h-s2029.ppm    --scale 1 --seed 2029
# The spec board's cast sheet
$P cast ppm/cast.ppm --scale 2
# The endless loom's thumbnail: loom-preview cannot weave without a story, so a
# twenty-line helper does what HomeModel.entries does (seed 0x7ED, 456 ticks)
swift run --package-path docs/superpowers/mockups/tools/loomthumb loomthumb ppm/loom-s2029.ppm

# Crop and convert to indexed PNG (needs Python with Pillow and numpy)
python3 docs/superpowers/mockups/tools/make_assets.py
```

`tools/make_assets.py` holds the crops. In threads and picks (multiply by the render scale for pixels):

| Picture | Source | Crop |
|---|---|---|
| `session-day.png`, `session-fire.png` | `theseus-h-s1`, `theseus-h-s1-fire` | picks 559 to 1025 whole (467 picks: what a 390 x 844 screen shows above an edge at nine-tenths), plus pick 1026 for its first 148 threads, the rest transparent: the shuttle's pass |
| `session-frieze.png` | `theseus-f-s1` | picks 753 to 1099 whole (347 picks), plus pick 1100 for its first 110 threads |
| `home-theseus.png`, `home-persephone.png`, `home-arachne.png` | `*-h-s2029` | first three registers: picks 0 to 455 |
| `home-loom.png` | `loom-s2029` | whole (456 picks) |
| `gallery-theseus-s1.png`, `gallery-arachne-s9.png`, `gallery-persephone-s4.png`, `gallery-theseus-s7.png` | the named story and seed | the whole cloth, halved to one pixel a thread |
| `spec-register.png` | `theseus-h-s1` | register 9: picks 1216 to 1367 |
| `spec-register-s1.png`, `-s7.png`, `-s23.png`, `-fire.png` | `theseus-h-s1`, `-s7`, `-s23`, `-s1-fire` | the same register, one pixel a thread |
| `spec-threads.png` | `theseus-h-s1` | threads 77 to 132, picks 1309 to 1364 (56 square, around the kept mistake at thread 111, pick 1353), 6 px a thread |
| `spec-cast.png` | `cast` | whole, one pixel a thread |

`make_assets.py` also writes `gallery-persephone-s1.png` and `gallery-theseus-s23.png`, which were uploaded but are not on a board at present.

The pictures are uploaded to the canvas as assets, and the boards refer to them by the address each upload returned. `tools/build_boards.py` writes the board files and `canvas.json`; the table of addresses at its top must be replaced after a fresh upload, and its `OLD` and `ROOT` paths point at a scratch folder and need changing. It builds the spec board by keeping the head of the previous `Spec.dc.html` (palette, type, touch, made by hand) and rewriting everything from the anatomy down, so it needs a copy of the current board to start from.

`build.py` and `motifs.py` in this folder made the first, hand-drawn boards. They are kept for the record and no longer describe the canvas.

## What is engine output and what is drawn by hand

Engine output, pixel for pixel (flat thread colours, as `loom-preview` writes them):

- The cloth on the three session boards and the frieze board, including the part-woven pick at the growing edge.
- The four Home thumbnails.
- The four Gallery cloths.
- On the spec board: the annotated register, the thread-by-thread enlargement, the three seeds and the firelight version, the cast sheet, the foot of cloth in "The growing edge", and the frieze.

Redrawn from the app's own code, so the construction is the app's but the picture is not a capture of it:

- The shuttle, the bare warp and the loom weights (`Spindle/Frieze/ClothView.swift`: same formulas, opacities and colours).
- The icons (`Spindle/Theme/Icons.swift`: the same curves).
- The brushed button outlines, pause disc, progress thread and thumbnail outlines (`Spindle/Theme/RoughShape.swift`: the same construction, different random numbers, so each wobble differs from the app's).
- Layout of Home, Gallery and the controls (`Spindle/Screens/`: the same paddings, spacings and sizes, with a 59 pt safe area above and 34 pt below assumed).

Drawn by hand:

- All lettering: IM Fell DW Pica loaded from Google Fonts and set by the browser, not by iOS. Line breaks and metrics may differ slightly from a device.
- The grain of the Home and Gallery backgrounds: an SVG noise filter standing in for `ClayGrain`.
- The dimming behind the controls: a flat 65 percent black, as in `ControlsOverlay`.
- On the spec board: swatches, labels, brackets, numbered markers and all the prose.

Not shown at all, because only a device can show them: the uneven weave the app adds when it draws the session's tiles (`TileCache`: a darker layer true to the grid, then each thread a hair off its place), the ripple under a finger (`Weave.metal`), motion, haptics and sound. The boards show the threads the engine chose, not how a phone renders them.
