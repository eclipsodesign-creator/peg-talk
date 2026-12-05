"""Generate a trimmed render script (QC pose subset) from the studio's
render-form-poses.mjs, writing into review-pipeline/."""
import sys
studio = sys.argv[1]
src = open(f'{studio}/tools/render-form-poses.mjs').read()
start = src.index('const poses = [')
end = src.index('];', start) + 2
new_poses = """const poses = [
  ['rest', {}], ['form-a', { mouthOpen: 1, mouthForm: 0 }], ['form-o', { mouthOpen: 0.3, mouthForm: 1 }],
  ['form-u', { mouthOpen: 0.12, mouthForm: 1 }], ['form-e', { mouthOpen: 0.3, mouthForm: -0.3 }],
  ['form-i', { mouthOpen: 0.25, mouthForm: -1 }], ['eyes-closed', { eyeLOpen: 0, eyeROpen: 0 }],
  ['angry', {}, 'angry'], ['sad', {}, 'sad'],
];"""
src = src[:start] + new_poses + src[end:]
src = src.replace("...(rig.legs ? [", "...(false ? [")
src = src.replace("...(rig.arms ? [", "...(false ? [")
src = src.replace("'review-form'", "'review-pipeline'")
open(f'{studio}/tools/render-pipeline-poses.mjs', 'w').write(src)
print('render script generated')
