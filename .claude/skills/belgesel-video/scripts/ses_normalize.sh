#!/usr/bin/env bash
# Final sesi -14 LUFS'e getirir (YouTube). Kullanım: ses_normalize.sh girdi.mp4 cikti.mp4
set -euo pipefail
ffmpeg -y -i "$1" -c:v copy -af "loudnorm=I=-14:TP=-1.5:LRA=11" -c:a aac -b:a 320k "$2"
