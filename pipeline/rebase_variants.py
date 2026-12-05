"""Normalize variants: composite each variant's mask-interior over the current
project source, so the strict invariant (== source outside mask) holds exactly.
Inside-mask pixels are untouched. Backups: variants/<name>.png.bak-<date>-raw"""
import shutil, sys
import numpy as np
from PIL import Image
from pathlib import Path

proj = Path(sys.argv[1])
src = Image.open(proj / 'source.png').convert('RGBA')
for vpath in sorted((proj / 'variants').glob('*.png')):
    if '.bak-' in vpath.name:
        continue
    name = vpath.stem
    mpath = proj / 'variant-requests' / name / 'mask.png'
    if not mpath.exists():
        print(f'{name}: no mask, skipped')
        continue
    bak = vpath.with_suffix('.png.bak-20261124-raw')
    if not bak.exists():
        shutil.copy(vpath, bak)
    var = Image.open(vpath).convert('RGBA')
    mask = Image.open(mpath).convert('RGBA')
    inside = Image.fromarray((np.asarray(mask)[:, :, 3] == 0).astype(np.uint8) * 255, 'L')
    out = Image.composite(var, src, inside)
    out.save(vpath)
    print(f'{name}: rebased onto current source')
