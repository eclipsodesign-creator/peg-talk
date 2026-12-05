"""Stage 1: verify every variant equals the project source outside its mask.
Also audits the source's semi-transparent fringe (defringe state)."""
import sys
import numpy as np
from PIL import Image
from pathlib import Path

proj = Path(sys.argv[1])
src = np.asarray(Image.open(proj / 'source.png').convert('RGBA')).astype(int)
ok = True
for vpath in sorted((proj / 'variants').glob('*.png')):
    if '.bak-' in vpath.name:
        continue
    name = vpath.stem
    mpath = proj / 'variant-requests' / name / 'mask.png'
    if not mpath.exists():
        print(f'{name}: no mask, skipped')
        continue
    var = np.asarray(Image.open(vpath).convert('RGBA')).astype(int)
    mask = np.asarray(Image.open(mpath).convert('RGBA'))
    outside = mask[:, :, 3] == 255
    diff = np.abs(var[:, :, :3] - src[:, :, :3]).max(axis=2)
    d_out = int(diff[outside].max()) if outside.any() else 0
    d_in = int((diff[~outside] > 30).sum())
    status = 'PASS' if d_out == 0 else 'FAIL'
    if d_out != 0:
        ok = False
    print(f'{name}: outside-mask max diff {d_out} [{status}], drawing px inside {d_in}')
a = src[:, :, 3]
fringe = int(((a > 0) & (a < 210)).sum())
print(f'source fringe px (0<alpha<210): {fringe}')
print('STAGE1', 'PASS' if ok else 'FAIL')
sys.exit(0 if ok else 1)
