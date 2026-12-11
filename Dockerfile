FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    bash \
    ca-certificates \
    findutils \
    procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY music/ /app/music/
COPY background.mp4 /app/background.mp4
COPY start.sh /app/start.sh
COPY healthcheck.sh /app/healthcheck.sh

RUN chmod +x /app/start.sh /app/healthcheck.sh

# Container-level health check: verifies the FFmpeg process is alive.
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
  CMD ["/app/healthcheck.sh"]

CMD ["/app/start.sh"]
