#!/bin/bash
set -uo pipefail

if [[ -z "${YOUTUBE_STREAM_KEY:-}" ]]; then
  echo "ERROR: YOUTUBE_STREAM_KEY is missing. Add it as a Koyeb Secret."
  exit 1
fi

STREAM_URL="${YOUTUBE_INGEST_URL:-rtmps://a.rtmps.youtube.com:443/live2}"

if [[ ! -s /app/background.mp4 ]]; then
  echo "ERROR: /app/background.mp4 is missing or empty."
  exit 1
fi

mkdir -p /tmp/radio
: > /tmp/radio/playlist.txt

# Keep music filenames simple; avoid apostrophes for FFmpeg concat compatibility.
mapfile -d '' tracks < <(
  find /app/music -maxdepth 1 -type f \
    \( -iname '*.mp3' -o -iname '*.m4a' \) -print0 | sort -z
)

if (( ${#tracks[@]} == 0 )); then
  echo "ERROR: No MP3/M4A tracks found in /app/music."
  exit 1
fi

for file in "${tracks[@]}"; do
  printf "file '%s'\n" "$file" >> /tmp/radio/playlist.txt
done

echo "Found ${#tracks[@]} audio tracks."
echo "Starting YouTube music radio stream..."

while true; do
  ffmpeg -hide_banner -loglevel info \
    -re -stream_loop -1 -f concat -safe 0 -i /tmp/radio/playlist.txt \
    -stream_loop -1 -i /app/background.mp4 \
    -map 1:v:0 -map 0:a:0 \
    -vf "scale=426:240:force_original_aspect_ratio=decrease,pad=426:240:(ow-iw)/2:(oh-ih)/2,setsar=1" \
    -c:v libx264 -preset ultrafast -tune stillimage \
    -pix_fmt yuv420p -r 10 -g 20 \
    -b:v 64k -maxrate 64k -bufsize 128k \
    -c:a aac -b:a 96k -ar 44100 -ac 2 \
    -f flv "${STREAM_URL}/${YOUTUBE_STREAM_KEY}"

  status=$?
  echo "FFmpeg exited with status ${status}. Retrying in 10 seconds..."
  sleep 10
done
