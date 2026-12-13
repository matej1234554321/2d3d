# 2d3d: animated history Shorts from verified sources

A Claude skill that turns a true history or science story into a finished animated video. Flat 2D "bean-head" cartoon
characters act inside a painted 3D world (three.js rendered with Remotion).

- **Two formats:** a YouTube Short (30-45 s, vertical 9:16, 4K) or a long video (~5 min, 16:9, 1080p, several character voices).
- **Zero cost per video:** runs on a CPU with no GPU. The narration uses the free, open-source [Chatterbox](https://github.com/resemble-ai/chatterbox)
  model, which acts emotions per line (with [Kokoro](https://github.com/thewh1teagle/kokoro-onnx) as a light fallback), and all sound effects and music are generated in code.
- **Sourced:** every video keeps a sources file, quotes are used only when they appear word for word in a source,
  and a script must pass a story-structure check before any voice is made.
- **Word-timed captions:** local forced alignment (PocketSphinx) of the voice.
- **Checked output:** preview stills before the render, then an automatic check of every frame (black, frozen, blank),
  loudness normalised to -14 LUFS.

## Use it
1. Download `dist/2d3d.skill` and add it to Claude as a skill (or copy `skill/2d3d/` into your skills folder).
2. In a chat, type `/2d3d` and choose a Short or a long video.

The skill sets up the engine itself (`skill/2d3d/assets/setup.sh`): Remotion project, tools, Chatterbox (needs ~8 GB disk) and Kokoro.

## Layout
```
skill/2d3d/SKILL.md          the instructions Claude follows
skill/2d3d/assets/           engine (Remotion + three.js project, tools), setup script, Kokoro voice script
skill/2d3d/references/       style targets, story structure, topics already made
dist/2d3d.skill              the same skill packaged for upload
```

## License
MIT, see LICENSE. Voice models, downloaded at setup time and not included here: Chatterbox (MIT, Resemble AI; its audio carries an inaudible PerTh watermark) and Kokoro (Apache-2.0). `ref_narrator.wav` is a Kokoro-generated clip.
