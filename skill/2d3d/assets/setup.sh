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
npx tsc --noEmit -p . 2>&1 | grep -v primitive | head -5
echo "ENGINE READY"
