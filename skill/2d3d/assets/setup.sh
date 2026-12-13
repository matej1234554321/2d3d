#!/bin/bash
# Unpacks the cartoon engine into /home/claude and installs what it needs. Safe to re-run.
set -e
SK="$(cd "$(dirname "$0")" && pwd)"
mkdir -p /home/claude /home/claude/remotion-tmp
if [ ! -d /home/claude/cartoon-project/src/videos/harrison ]; then tar -xzf "$SK/engine.tar.gz" -C /home/claude; fi
cd /home/claude/cartoon-project
[ -d node_modules/remotion ] || npm install --no-audit --no-fund
pip install --break-system-packages -q pocketsphinx scipy numpy pillow 2>/dev/null || pip install -q pocketsphinx scipy numpy pillow
command -v ffmpeg >/dev/null || { apt-get update -qq && apt-get install -y -qq ffmpeg; }
if [ ! -x /usr/bin/google-chrome ]; then
  C=$(ls -d /opt/pw-browsers/chromium*/chrome-linux/chrome /opt/pw-browsers/chromium 2>/dev/null | head -1)
  if [ -n "$C" ]; then printf '#!/bin/sh\n[ "$(id -u)" -ne 0 ] || set -- --no-sandbox "$@"\nexec %s "$@"\n' "$C" > /usr/bin/google-chrome; chmod +x /usr/bin/google-chrome
  else npx remotion browser ensure; B=$(find ~/.cache /home/claude/cartoon-project/node_modules -name 'chrome-headless-shell' -type f 2>/dev/null | head -1); printf '#!/bin/sh\nexec %s --no-sandbox "$@"\n' "$B" > /usr/bin/google-chrome; chmod +x /usr/bin/google-chrome; fi
fi
# free English voice: Kokoro (replaces ElevenLabs). Model files ~350 MB into /home/claude/kokoro/model.
pip install --break-system-packages -q kokoro-onnx soundfile 2>/dev/null || pip install -q kokoro-onnx soundfile
K=/home/claude/kokoro; mkdir -p $K/model $K/scripts
[ -s $K/model/kokoro.onnx ] || curl -sL -o $K/model/kokoro.onnx https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
[ -s $K/model/voices.bin ] || curl -sL -o $K/model/voices.bin https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin
cp "$SK/kokoro_voice.py" $K/scripts/kokoro_voice.py
[ -s $K/model/kokoro.onnx ] && [ -s $K/model/voices.bin ] && echo "KOKORO READY" || echo "KOKORO MISSING (GitHub download failed)"
# emotional voice: Chatterbox (Resemble AI, MIT), the default narrator. Needs ~7 GB free disk
# (PyTorch ~3.5 GB from PyPI, model ~3 GB from Hugging Face). Kokoro above stays as the fallback.
CB=/home/claude/cbx; mkdir -p /home/claude/cbx_scripts
cp "$SK/chatterbox_voice.py" "$SK/ref_narrator.wav" /home/claude/cbx_scripts/
FREE_GB=$(df -BG --output=avail /home/claude | tail -1 | tr -dc 0-9)
if [ "$FREE_GB" -ge 8 ] || [ -x $CB/bin/python ]; then
  [ -x $CB/bin/python ] || python3 -m venv $CB
  $CB/bin/python -c "import torch" 2>/dev/null || $CB/bin/pip install --no-cache-dir -q torch==2.6.0 torchaudio==2.6.0 || $CB/bin/pip install --no-cache-dir -q torch torchaudio
  $CB/bin/python -c "import chatterbox" 2>/dev/null || { $CB/bin/pip install --no-cache-dir -q chatterbox-tts==0.1.7 --no-deps
    $CB/bin/pip install --no-cache-dir -q "numpy>=2" librosa==0.11.0 s3tokenizer transformers==5.2.0 diffusers==0.29.0 resemble-perth conformer==0.3.2 safetensors==0.5.3 pyloudnorm omegaconf huggingface_hub soundfile "setuptools<81"; }
  TQDM_DISABLE=1 $CB/bin/python -W ignore -c "from chatterbox.tts import ChatterboxTTS; ChatterboxTTS.from_pretrained(device='cpu')" >/dev/null 2>&1 && echo "CHATTERBOX READY" || echo "CHATTERBOX MISSING (use Kokoro)"
else
  echo "CHATTERBOX SKIPPED: only ${FREE_GB} GB free, needs 8 GB (use Kokoro)"
fi
npx tsc --noEmit -p . 2>&1 | grep -v primitive | head -5
echo "ENGINE READY"
