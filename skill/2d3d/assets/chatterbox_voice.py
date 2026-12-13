"""English narration with emotions, free, on CPU: Chatterbox (Resemble AI, MIT).
usage: python chatterbox_voice.py <script.txt> <out_raw48.wav> [ref_voice.wav|-] [base_exaggeration]
script.txt: one line per beat, optionally starting with ONE emotion tag, e.g. [dramatically].
The tag sets how strongly that line is acted (Chatterbox "exaggeration") and the pause after it.
ref_voice.wav: 5-15 s of clean speech to clone as the narrator; "-" uses Chatterbox's built-in voice.
Writes 48 kHz mono 16-bit WAV for trim_voice.py. Every file carries Resemble's inaudible PerTh watermark."""
import os, re, sys, time, warnings
os.environ.setdefault("TQDM_DISABLE", "1"); warnings.filterwarnings("ignore")
import numpy as np, soundfile as sf, torch
from chatterbox.tts import ChatterboxTTS

src, out = sys.argv[1:3]
ref = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] != "-" else None
base = float(sys.argv[4]) if len(sys.argv) > 4 else 0.5
torch.set_num_threads(max(1, torch.get_num_threads()))
# tag -> (exaggeration offset, cfg_weight, pause after in s). Higher exaggeration = more acted (and faster);
# a lower cfg_weight keeps the pace calm when the line is very emotional.
TAGS = {"dramatically": (+0.35, 0.35, 0.45), "excited": (+0.4, 0.3, 0.25), "surprised": (+0.3, 0.4, 0.35),
        "mischievously": (+0.2, 0.45, 0.35), "sarcastic": (+0.15, 0.5, 0.3), "curious": (+0.05, 0.5, 0.3),
        "serious": (-0.1, 0.55, 0.3), "warmly": (0.0, 0.5, 0.3), "sad": (-0.15, 0.45, 0.4), "whispers": (-0.2, 0.5, 0.35)}
t0 = time.time()
model = ChatterboxTTS.from_pretrained(device="cpu")
if ref:
    model.prepare_conditionals(ref, exaggeration=base)
parts = []
for line in open(src, encoding="utf-8").read().splitlines():
    line = line.strip()
    if not line:
        continue
    m = re.match(r"^\[([a-z ]+)\]\s*", line)
    dx, cfg, pause = TAGS.get(m.group(1), (0.0, 0.5, 0.3)) if m else (0.0, 0.5, 0.3)
    text = re.sub(r"\[[^\]]*\]\s*", "", line)
    wav = model.generate(text, exaggeration=float(np.clip(base + dx, 0.25, 1.2)), cfg_weight=cfg)
    a = wav.squeeze(0).cpu().numpy().astype(np.float32)
    parts += [a, np.zeros(int(pause * model.sr), np.float32)]
    print(f"  {len(a) / model.sr:5.1f} s  [{m.group(1) if m else '-'}] {text[:60]}", flush=True)
audio = np.concatenate(parts)
audio = audio / max(1e-6, np.abs(audio).max()) * 0.89
n48 = int(len(audio) * 48000 / model.sr)
audio48 = np.interp(np.linspace(0, len(audio) - 1, n48), np.arange(len(audio)), audio).astype(np.float32)
sf.write(out, audio48, 48000, subtype="PCM_16")
print(f"{out}: {n48 / 48000:.1f} s audio, {time.time() - t0:.0f} s compute")
