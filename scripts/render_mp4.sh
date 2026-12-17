#!/usr/bin/env bash
set -euo pipefail
FRAMES_DIR="${1:-renders/preview/frames}"
OUTPUT="${2:-renders/preview/preview.mp4}"
FPS="${3:-24}"
mkdir -p "$(dirname "$OUTPUT")"
command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg is required but was not found." >&2; exit 2; }
test -f "$FRAMES_DIR/frame_0001.png" || { echo "No rendered frames found at $FRAMES_DIR/frame_0001.png" >&2; exit 3; }
ffmpeg -y -framerate "$FPS" -i "$FRAMES_DIR/frame_%04d.png" -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p -movflags +faststart "$OUTPUT"
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate,codec_name -of default=noprint_wrappers=1 "$OUTPUT"
echo "Created $OUTPUT"
