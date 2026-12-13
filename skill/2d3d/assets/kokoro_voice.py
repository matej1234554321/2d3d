"""Free English narration with Kokoro (replaces ElevenLabs).
usage: python -I kokoro_voice.py <model_dir> <script.txt> <out_raw48.wav> [voice] [speed]
script.txt: one line per beat; an optional leading emotion tag like [dramatically] is removed and
only changes that line's speed and the pause after it (Kokoro cannot act out tags).
Writes 48 kHz mono 16-bit WAV, ready for trim_voice.py."""
import re, sys
import numpy as np, soundfile as sf
from kokoro_onnx import Kokoro

model_dir, src, out = sys.argv[1:4]
voice = sys.argv[4] if len(sys.argv) > 4 else "am_michael"
base = float(sys.argv[5]) if len(sys.argv) > 5 else 1.0
# tag -> (speed factor, pause after in s)
TAGS = {"dramatically": (0.92, 0.45), "serious": (0.97, 0.3), "sad": (0.9, 0.4), "whispers": (0.9, 0.35),
        "curious": (1.0, 0.3), "warmly": (0.97, 0.3), "mischievously": (1.02, 0.35), "sarcastic": (1.0, 0.3),
        "surprised": (1.05, 0.35), "excited": (1.08, 0.25)}
k = Kokoro(model_dir + "/kokoro.onnx", model_dir + "/voices.bin")
lang = "en-gb" if voice.startswith(("bf_", "bm_")) else "en-us"
parts, sr = [], 24000
for line in open(src, encoding="utf-8").read().splitlines():
    line = line.strip()
    if not line:
        continue
    m = re.match(r"^\[([a-z ]+)\]\s*", line)
    sp, pause = TAGS.get(m.group(1), (1.0, 0.3)) if m else (1.0, 0.3)
    text = re.sub(r"\[[^\]]*\]\s*", "", line)
    a, sr = k.create(text, voice=voice, speed=base * sp, lang=lang)
    parts += [a.astype(np.float32), np.zeros(int(pause * sr), np.float32)]
audio = np.concatenate(parts)
audio = audio / max(1e-6, np.abs(audio).max()) * 0.89
# 24 kHz -> 48 kHz (linear is fine for speech; ffmpeg handles the rest of the chain)
x = np.arange(len(audio) * 2) / 2.0
audio48 = np.interp(x, np.arange(len(audio)), audio).astype(np.float32)
sf.write(out, audio48, 48000, subtype="PCM_16")
print(f"{out}: {len(audio48) / 48000:.1f} s, voice {voice}")
