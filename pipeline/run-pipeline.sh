#!/usr/bin/env bash
# Peg Talk parts pipeline — trial runner v0.1 (2026-11-24)
# Runs stages 1-6 of PIPELINE.md and STOPS at the deploy gate.
# Usage: run-pipeline.sh [project-dir]
set -u
STUDIO="$HOME/workspace/mesh-avatar-test/mesh-avatar-studio"
PIPE="$HOME/workspace/peg-speaking-avatar/pipeline"
PROJ="${1:-$STUDIO/projects/peg-talk}"
TS="$(date +%Y%m%d-%H%M%S)"
RUN="$PIPE/runs/$TS"
mkdir -p "$RUN"
LOG="$RUN/run.log"
REPORT="$RUN/report.md"
exec > >(tee -a "$LOG") 2>&1

echo "# Pipeline trial run $TS"
echo "project: $PROJ"
FAIL=0
note() { echo "$1" | tee -a "$REPORT"; }

note "## Stage 1: rebase variants onto current source, then verify"
python3 "$PIPE/rebase_variants.py" "$PROJ"
if python3 "$PIPE/check_transplants.py" "$PROJ"; then
  note "STAGE1 PASS"
else
  note "STAGE1 FAIL — stopping before build"
  echo "PIPELINE RESULT: FAIL (stage 1)"
  exit 1
fi

export PATH="$HOME/.local/bin:$PATH"
cd "$STUDIO" || exit 1

note "## Stage 2: build layers + sprites"
uv run --with numpy --with pillow --with opencv-python-headless tools/build-layers.py projects/peg-talk --rig rig.draft.json 2>&1 | tail -1
uv run tools/build-sprites.py projects/peg-talk 2>&1 | tail -1
python3 - <<'PYEOF'
import json, sys
s = json.load(open('projects/peg-talk/built/sprites/sprites.json'))
want = {'eyes_closed_0','eyes_closed_1','eyes_half_0','eyes_half_1','eyes_smile_0','eyes_smile_1',
        'mouth_a','mouth_a_half','mouth_angry','mouth_i','mouth_o','mouth_sad'}
have = set(s['layers'].keys())
print('sprites:', len(have), 'missing:', sorted(want - have))
sys.exit(0 if want <= have else 1)
PYEOF
if [ $? -eq 0 ]; then note "STAGE2 PASS"; else note "STAGE2 FAIL"; FAIL=1; fi

note "## Stage 3: pack + validate"
npm run pack-avatar -- projects/peg-talk 2>&1 | tail -1
mv "$STUDIO/projects/peg-talk.mavatar" "$RUN/peg-talk.mavatar"
if npm run validate-avatar -- "$RUN/peg-talk.mavatar" 2>&1 | grep -q "Valid avatar archive"; then
  note "STAGE3 PASS ($(stat -c%s "$RUN/peg-talk.mavatar") bytes, md5 $(md5sum "$RUN/peg-talk.mavatar" | cut -d' ' -f1))"
else
  note "STAGE3 FAIL"; FAIL=1
fi

note "## Stage 4: render QC (pose subset)"
python3 "$PIPE/make_render_script.py" "$STUDIO"
rm -rf "$PROJ/review-pipeline"
if node --experimental-strip-types tools/render-pipeline-poses.mjs projects/peg-talk 2>&1 | tail -1; then
  note "STAGE4 RENDERED (visual QC by Peg follows)"
else
  note "STAGE4 FAIL"; FAIL=1
fi
rm -f "$STUDIO/tools/render-pipeline-poses.mjs"

note "## Stage 5: pre-deploy check (no deploy in trial)"
HDR="$(curl -sI https://eclipso.mixh.jp/peg-talk/ | grep -i 'x-robots-tag' || echo 'x-robots-tag: MISSING')"
note "live header: $HDR"
curl -s https://eclipso.mixh.jp/peg-talk/avatar/peg-talk.mavatar -o "$RUN/served.mavatar"
python3 - "$RUN/peg-talk.mavatar" "$RUN/served.mavatar" <<'PYEOF'
import sys, zipfile
def listing(p):
    try:
        with zipfile.ZipFile(p) as z:
            return sorted((i.filename, i.CRC) for i in z.infolist())
    except Exception as e:
        return f'ERR {e}'
a, b = listing(sys.argv[1]), listing(sys.argv[2])
print('built entries:', len(a) if isinstance(a, list) else a)
print('served entries:', len(b) if isinstance(b, list) else b)
print('CONTENT MATCH' if a == b else 'CONTENT DIFFERS (expected if inputs changed since last deploy)')
PYEOF

note "## Stage 6: GATE"
note "Trial stops here. Nothing was deployed."
if [ $FAIL -eq 0 ]; then
  echo "PIPELINE RESULT: PASS (through stage 5, stopped at gate)"
else
  echo "PIPELINE RESULT: FAIL"
fi
echo "report: $REPORT"
