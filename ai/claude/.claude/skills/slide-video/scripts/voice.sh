#!/usr/bin/env bash
# Narrate the project in the current folder: local TTS, word timings, captions.
# Usage: voice.sh <text or .txt file> [voice] [speed]
#   voice: pm_alex (default, male pt-BR) or pf_dora (female pt-BR); any Kokoro voice works.
# To use your own recording instead, put it at assets/voice.wav and pass --recorded.
set -euo pipefail

input="${1:?usage: voice.sh <text|file.txt|--recorded> [voice] [speed]}"
voice="${2:-pm_alex}"
speed="${3:-1.0}"
[[ -f index.html ]] || { echo "run inside a slide-video project" >&2; exit 1; }

# Kokoro runs in its own venv, made once.
venv="$HOME/.local/share/slide-video/venv"
if [[ ! -x "$venv/bin/python" ]]; then
    uv venv -q "$venv"
    uv pip install -q --python "$venv/bin/python" kokoro-onnx soundfile
fi
export HYPERFRAMES_PYTHON="$venv/bin/python"

if [[ "$input" != --recorded ]]; then
    npx hyperframes tts "$input" --voice "$voice" --speed "$speed" --output assets/voice.wav
fi
[[ -f assets/voice.wav ]] || { echo "assets/voice.wav is missing" >&2; exit 1; }

# Word timestamps; whisper small is multilingual, pt is the narration language.
npx hyperframes transcribe assets/voice.wav --language pt --model small

dur="$(ffprobe -v error -show_entries format=duration -of csv=p=0 assets/voice.wav)"
python3 -I - "$dur" <<'PY'
import json, re, sys
dur = float(sys.argv[1])
html = open("index.html", encoding="utf-8").read()
words = json.load(open("assets/transcript.json", encoding="utf-8"))
# Replace the transcript block and the voice placeholder (or an earlier voice tag).
html = re.sub(r'(<script id="transcript" type="application/json">).*?(</script>)',
              lambda m: m.group(1) + json.dumps(words, ensure_ascii=False) + m.group(2), html, flags=re.S)
tag = (f'<audio id="voice" class="clip" src="assets/voice.wav" data-start="0" '
       f'data-duration="{dur:.2f}" data-track-index="1"></audio>')
html = re.sub(r'<!-- voice:.*?-->|<audio id="voice"[^>]*></audio>', tag, html, count=1)
open("index.html", "w", encoding="utf-8").write(html)
total = float(re.search(r'id="root"[^>]*data-duration="([\d.]+)"', html).group(1))
print(f"voice: {dur:.1f}s, {len(words)} words; composition: {total:.0f}s")
if dur > total:
    print("warning: the voice is longer than the composition; raise data-duration", file=sys.stderr)
PY
echo "Check the caption words against the script: whisper can mishear names and numbers."
