#!/bin/bash
# Docker/Koyeb container health check.
# This checks the local FFmpeg process; it does not prove YouTube is receiving data.
set -eu

if pgrep -x ffmpeg >/dev/null 2>&1; then
  exit 0
fi

echo "Unhealthy: FFmpeg process is not running."
exit 1
