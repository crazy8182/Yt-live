# YouTube Music Radio — Koyeb Worker

A small FFmpeg streaming worker for a continuous YouTube Live music stream.

## Included
- `background.mp4`: a 60-second silent sample video. Replace it with your own silent MP4.
- `music/`: add your licensed MP3/M4A tracks here.
- `start.sh`: loops the playlist and the silent video, then sends video + music to YouTube over RTMPS.
- `healthcheck.sh`: checks whether FFmpeg is running.
- `Dockerfile`: builds the FFmpeg container and includes a Docker HEALTHCHECK instruction.

## Before deploying
1. Replace `background.mp4` with your own silent video, keeping the exact filename.
2. Put your MP3/M4A tracks in `music/`.
3. Keep filenames simple; avoid apostrophes.
4. Use only music/video you own or are licensed to broadcast publicly.
5. Never put your YouTube stream key in GitHub.

## Koyeb deployment
- Deploy this GitHub repository using the Dockerfile builder.
- Choose service type **Worker**, not Web Service.
- Set one instance and do not scale to zero.
- Add environment variables:
  - `YOUTUBE_STREAM_KEY` = your YouTube stream key (prefer a Koyeb Secret)
  - `YOUTUBE_INGEST_URL` = `rtmps://a.rtmps.youtube.com:443/live2`
- Start with the smallest paid instance only for a test. If FFmpeg is unstable or memory/CPU is insufficient, choose a larger instance.

## Health-check note for Koyeb
Koyeb's own configurable TCP/HTTP service health checks are for exposed ports on Web Services; Worker services are not exposed and do not have those port-based health checks. This repo therefore includes:
- a Docker `HEALTHCHECK` that checks whether the FFmpeg process exists (container-level; platform handling can vary), and
- a restart loop in `start.sh` that retries FFmpeg after an encoder/connection exit.

The process check does not prove YouTube is receiving a valid stream. Confirm the incoming stream in YouTube Studio and monitor Koyeb logs.

## Media updates
After changing media in GitHub, push the changes and redeploy/rebuild the Koyeb service so the new files are copied into the image.
