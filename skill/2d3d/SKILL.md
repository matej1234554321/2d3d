---
name: "2d3d"
description: "Make our cartoon history/science video (bean-head 2D characters in a painted 3D world). First asks: YouTube Short (30-45 s, vertical) or a normal long YouTube video (~5 min, 16:9), then runs the whole pipeline."
---

# /2d3d: our cartoon video, short or long

The user writes in Slovak; answer in Slovak. The videos are in English.

## Step 0: ask first
Use AskUserQuestion before anything else:
- "Aké video chceš?" options: **YouTube Short (30–45 s, na výšku 9:16, 4K)** / **Dlhé YouTube video (~5 min, na šírku 16:9, 1080p)**.
- Short = for YouTube Shorts only. Long = a normal (long-form) YouTube video, never posted as a Short.
- If the user brought a topic or a template (predloha), use it; otherwise offer 2-3 new topics (step 2).

## Step 1: set up the engine (each new chat starts empty)
`bash <this skill>/assets/setup.sh` unpacks the engine into /home/claude and installs it (2-3 min, prints ENGINE READY):
- /home/claude/cartoon-project: Remotion 4 + three.js engine. Template project src/videos/harrison (story.ts shots/cameras/DOF,
  world.ts sets: hall, farm/yard, town street, ward, ship at sea with rocks; cast.ts staging; toon.ts characters with hats
  hair/wig/crown/tricorn/cap/tophat/longhair, props in hands: watch, telescope, ["axe",k], syringe, papers, scalpel;
  bfx.ts cards; Harrison.tsx captions/hook card/proof tags/end card). scripts/stills.mjs renders check stills.
- /home/claude/youtube-video-maker/tools: trim_voice.py, fast_beats.py + gen_beats.py (pocketsphinx aligner in
  /home/claude/tacoma-short/tools/align.py), story_loop.py, render4k_v6.sh, blank_check.py, patch_frames.py, finish.sh, poll.sh, thumb.py.
  AUTOMATION.md and STORY_LOOP.md hold every rule learned so far: read both.
- /home/claude/templates/harrison-short (narration, beats, mix.py sound template) and templates/wegener-short (a ready,
  checked script about Alfred Wegener, not yet voiced: a good first topic).
New project: copy src/videos/harrison to src/videos/<name>, rename component/frames constant, register it in src/Root.tsx.
Never delete an existing project folder.

## Step 2: topic (both modes)
- Read references/topics_done.md and, with the Windsor YouTube connector, the channel's current titles. Never repeat a topic.
- Real, surprising, visual story; facts from real sources (Wikipedia, Britannica, museums, journals) written into SCRIPT.md
  with links. No invented quotes, no claims the sources don't support (soften wording when unsure).
- Never name or copy the reference channels studied for style (numbers and patterns only).

## Step 3: voice (Chatterbox with emotions, free; Kokoro fallback; NOT ElevenLabs)
The voice is made with Chatterbox (Resemble AI, open source, MIT): free, runs on the CPU, and ACTS the emotions.
Do NOT use ElevenLabs unless the user explicitly asks for it in this chat (the ElevenLabs rules in AUTOMATION.md are
replaced by this step). setup.sh installs it into /home/claude/cbx and prints CHATTERBOX READY (it needs ~8 GB free
disk; if it prints SKIPPED or MISSING, use Kokoro below and tell the user why in one line).
- Write <project>/build/tts.txt: one line per beat, each line may start with ONE emotion tag: [dramatically],
  [excited], [surprised], [mischievously], [sarcastic], [curious], [serious], [warmly], [sad], [whispers]. The tag sets
  how strongly Chatterbox acts that line ("exaggeration", 0.25-1.2) and the pause after it. Strong emotion speeds speech
  up, so the script lowers cfg_weight on those lines to keep the pace. Write numbers as words.
- Generate (≈70 s of compute per 15 s of speech on 2 CPU cores, ≈4 min for a Short; free, so a retake is fine):
  `/home/claude/cbx/bin/python /home/claude/cbx_scripts/chatterbox_voice.py <project>/build/tts.txt <project>/voice/raw48.wav /home/claude/cbx_scripts/ref_narrator.wav 0.5`
  The last number is the base emotion level (0.5 normal, 0.7 livelier). Output: 48 kHz mono WAV.
- Narrator: the reference clip ref_narrator.wav (a firm male voice, ~118 Hz). Use "-" instead of the clip for
  Chatterbox's own built-in voice (lighter, ~142 Hz). Keep the voice the user picked in this chat. Never clone a real
  person's voice or a commercial voice (no ElevenLabs output, no celebrities) as a reference.
- Long videos: MORE voices are allowed. Every recurring character gets its own fixed reference clip for the whole
  video (make one with Kokoro: 10 s of af_heart, af_bella, bf_emma, bm_george, am_puck ...), cloned by Chatterbox so
  the characters act too. One tts file per speaker; cut and place the lines in script order; captions show who speaks.
- Fallback, Kokoro (no emotions, ~45 s compute per Short): `python -I /home/claude/kokoro/scripts/kokoro_voice.py
  /home/claude/kokoro/model <project>/build/tts.txt <project>/voice/raw48.wav am_michael 1.0` (tags only change speed).
- Chatterbox and Kokoro are English only here and Kokoro cannot clone: for Slovak or another language, ask whether
  to use ElevenLabs (credits).
- Every Chatterbox file carries Resemble AI's inaudible PerTh watermark (marks it as AI speech; fine for YouTube).
- Pace: `cd <project> && GAP=0.12 python3 /home/claude/youtube-video-maker/tools/trim_voice.py voice 1.0`, then
  `cp voice/trimmed.wav voice/trimmed_1x.wav` (fast_beats.py needs it). tempo = max(1, trimmed seconds / 42.5) for a
  Short (≈x1.2-1.3, ~3.6-3.9 words/s); `ffmpeg -i voice/trimmed.wav -af atempo=<tempo> voice/voice_fast.wav` and
  `ffmpeg -i voice/voice_fast.wav -ar 16000 voice/vf16k.wav`. The user found 5 words/s too fast and x1.65 too fast.
  A short script (<120 words) can stay at x1.0.
- Alignment: fast_beats.py <build> <voice> <PFX> <tempo> '{subs}' '[[index,count,"DISPLAY"],...]' (merges for numbers
  and hyphenated names, e.g. [[26,2,"Courtenay-Latimer"]]); words missing from the cmudict must be swapped in subs
  (e.g. {"coachmen":"coachman"}). Checked: the Kokoro voice aligned 154/154 words (2026-12-12); Chatterbox installed and tested 2026-12-13.

## SHORT mode = YouTube Shorts (30-45 s, 1080x1920 vertical, final 4K)
Script rules (story_loop.py must print no FIX):
- Pattern of the reference Shorts channel (references/shorts_reference_*): underdog doubted by experts, three escalating
  snubs, the mechanism explained LAST, last line echoes the first, title "The <thing> That ..." with a number.
- 8 blocks: hook (≤8 words, one fact hidden, stakes) → lead past 10 s → body → open loop ("Here's the twist") → body →
  open loop ("And it got worse") → body/payoff → comment question CTA. Re-hook every ≤10 s, ≥3 spoken numbers.
- ~150-165 words; total ≤45 s incl. 2 s like/subscribe card (beats.ts: `(W.end + 2.0)`).
Picture rules:
- REAL look (plain Lambert, side sun, vignette); mustard knitted scarf on the hero (bends in the wind along its whole length).
- Hook text card on frame 1 (2-4 words, adds to the line), phrase captions 2-3 words with the spoken word in a yellow box,
  source tags while a fact is said, a peak (cut/kick/flash/SFX) every 4-5 s, cuts every ~1.5 s in the first seconds.
- Props are always HELD (toon.ts hand props) or INSIDE what they act on; never a loose card floating next to someone.
- Check stills at 0.5 for every shot (framing, who is in frame, cropped banners) before rendering.
Sound: templates/harrison-short/mix.py pattern (ambience per set, SFX on every action, music peak -16 dB, ducked 70 %),
loudnorm -14 LUFS.
Render: render4k_v6.sh in two lanes (≈3 h for 45 s in this 2-core cloud), keep the turn alive with sleep-polls,
finish.sh, then remux without -shortest so no frames are lost; QA: 0 black/frozen/blank.
Deliver with SendUserFile: video_1080p.mp4, video.mp4 (4K), thumbnail.jpg (caption-free frame + 2-3 words that don't
repeat the title). Then title, description and tags in copy blocks. The user uploads himself.

## LONG mode = normal long-form YouTube video (~5 min, 1920x1080 16:9, 1080p)
Read references/longform_reference.md first. Format: "What If You ..." second-person story anchored in real history/science.
Script (~700-780 words, ~150 wpm):
1. 0-10 s cold open: the rule shown by a shock event, no intro. 2. Name the rule + one big number.
3. ~30 s promise for the whole video ("by the end of this video, X will look very different").
4. A ladder with an on-screen counter tag (YEAR 1 → 10 → 40 → ... / AGE 7 → 10 → ...), a new rung every 20-40 s, escalating.
5. A buddy character and a running bet/object that pays off as a callback at the end; short dialogue lines (2nd voice possible).
6. One real, sourced fact per rung. 7. Comment prompts at ~50 % and ~80 % plus the end.
8. Last third: the emotional cost, then a twist ending that loops to the opening.
Picture: same characters and REAL look, composition registered at width 1920 height 1080 (cameras use vertical fov, so
re-frame wider); captions bottom-centre one line; counter/label tags top-left.
Render budget (this cloud has 2 cores, no GPU):
- Mark each shot hold or animated. Hold shots: render one frame and turn it into a clip with ffmpeg (slow zoompan push).
  Animated shots: render at 15 fps and double frames to 30 (their hits have ~50 % identical consecutive frames).
- Render 1080p (--scale=1 on the 1920x1080 comp), lighter post if needed. Measure the speed on the first 10 s and tell the
  user the estimate before the full render; expected order 1.5-3 h for 5 min.
- Assemble with ffmpeg concat (same codec settings), add the mix, QA as in short mode, deliver 1080p + thumbnail (16:9,
  big face + 2-3 words) + title/description/tags + chapters.

## Honesty
Never promise views. Virality claims only from real data (Windsor channel stats); say what cannot be predicted.
Scores from hookscore.py are a keyword heuristic: report them, do not oversell them.
