#!/usr/bin/env bash
# Usage: remove_music.sh input.mp4 [output.mp4]
# Removes background music, keeps the human voice. Local, no uploads.
# Works on Linux/macOS/Git-Bash. Installs the Python bits into a private venv.
set -euo pipefail
in="${1:?usage: remove_music.sh input.mp4 [output.mp4]}"
out="${2:-${in%.*}_voice_only.mp4}"
base="${NOMUSIC_HOME:-$HOME/.cache/nomusic}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

command -v ffmpeg >/dev/null || { cat >&2 <<'M'
ffmpeg is required but not found. Install it, then re-run:
  Windows: winget install Gyan.FFmpeg      macOS: brew install ffmpeg
  Ubuntu/Debian: sudo apt install ffmpeg   Fedora: sudo dnf install ffmpeg
M
exit 1; }
py="$(command -v python3 || command -v python || true)"
[ -n "$py" ] || { echo "Python 3 is required (https://www.python.org/downloads/)" >&2; exit 1; }

if [ ! -d "$base/venv" ]; then
  "$py" -m venv "$base/venv"
fi
bin="$base/venv/bin"; [ -d "$bin" ] || bin="$base/venv/Scripts"
if [ ! -x "$bin/audio-separator" ] && [ ! -x "$bin/audio-separator.exe" ]; then
  "$bin/python" -m pip install -q "audio-separator[cpu]" audioread
fi

ffmpeg -y -v error -i "$in" -vn -c:a libmp3lame -q:a 2 "$work/audio.mp3"
"$bin/audio-separator" "$work/audio.mp3" \
  --model_filename UVR-MDX-NET-Voc_FT.onnx \
  --output_dir "$work/sep" --model_file_dir "$base/models" >/dev/null 2>&1
voc="$(ls "$work"/sep/*Vocals*.flac | head -n1)"
ffmpeg -y -v error -i "$in" -i "$voc" -map 0:v -map 1:a \
  -c:v copy -c:a aac -b:a 192k -shortest "$out"
echo "Done: $out"
