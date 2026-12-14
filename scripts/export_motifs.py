#!/usr/bin/env python3
"""Write the mockup motif drawings out as thread charts for LoomKit.

Each chart is a text file: one line per row, '#' for a set crossing and '.'
for an unset one. Run from the repository root:

    python3 scripts/export_motifs.py

Needs Pillow. The drawings live in docs/superpowers/mockups/motifs.py.
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "docs" / "superpowers" / "mockups"))
import motifs  # noqa: E402

OUT = ROOT / "LoomKit" / "Sources" / "LoomKit" / "Resources" / "Motifs"
OUT.mkdir(parents=True, exist_ok=True)

for name, image in sorted(motifs.MOTIFS.items()):
    width, height = image.size
    pixels = image.load()
    rows = ["".join("#" if pixels[x, y] > 127 else "." for x in range(width)) for y in range(height)]
    # Trim empty rows and columns so a motif's size is its drawn size.
    while rows and "#" not in rows[0]:
        rows.pop(0)
    while rows and "#" not in rows[-1]:
        rows.pop()
    left = min(r.index("#") for r in rows if "#" in r)
    right = max(r.rindex("#") for r in rows if "#" in r)
    rows = [r[left:right + 1] for r in rows]
    (OUT / f"{name}.motif").write_text("\n".join(rows) + "\n")
    print(f"{name}: {len(rows[0])} x {len(rows)}")
