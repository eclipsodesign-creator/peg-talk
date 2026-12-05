# Peg Talk

A browser-based talking avatar chat: an original anime-style character ("Peg")
that holds a conversation, blinks, moves its mouth in sync with speech, and
changes expression — running entirely as a static web page.

**Live demo:** https://eclipso.mixh.jp/peg-talk/
(The demo asks for your own Gemini API key in its Settings panel. No key is
stored on the server or included in this repository.)

## What this is

Peg Talk is the public face of "Peg", an AI partner developed by
[eclipsodesign](https://eclipsodesign.jp) (Yuri Ishikawa, Hiratsuka, Japan)
together with several AI collaborators. The avatar artwork, expressions and
voice concept were designed for this project; the chat runs on Google's
Gemini API with speech synthesis.

This repository publishes the **application code and the sprite-assembly
pipeline** so other builders can see how the deployed page is put together.

## Contents

- `index.html`, `assets/` — the deployed web application (production build).
- `pipeline/` — the tooling used to assemble the avatar sprite set:
  - `run-pipeline.sh` — end-to-end sprite build / verification pipeline
  - `check_transplants.py` — checks that transplanted facial parts align
  - `make_render_script.py` — generates the render script for a build run
  - `rebase_variants.py` — rebases expression variants onto a new base face

## Not included

- **Avatar asset files** (`.mavatar` package, sprite images, room background).
  The character artwork is not distributed; the live demo above is the place
  to see Peg in motion.
- **API keys.** The Gemini API key is entered by each visitor in the page's
  Settings and kept in their own browser only.

## Built on

- [AITuber OnAir](https://github.com/shinshin86/aituber-onair) and
  Mesh Avatar Studio by [@shinshin86](https://github.com/shinshin86) —
  the open-source avatar chat framework and avatar format this page runs on.
- Google Gemini API for conversation.
- Web Speech API for voice output in the current public build.

## Notes

The avatar's standard sprite set (12 parts: base face, blink/half-closed/
smiling eyes, four mouth shapes, anger/sadness variants) was produced through
the pipeline in `pipeline/`, with per-part quality checks before deployment —
the build stops at a manual review gate before anything goes live.

---

Peg Talk は、ブラウザ上で会話するアバター「Peg」の公開デモです。
キャラクター素材（アバター本体・背景画）は含みません。動く姿は上記の
ライブデモでご覧ください。APIキーは各自のブラウザ内でのみ保持されます。

© 2026 eclipsodesign
