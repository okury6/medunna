#!/usr/bin/env bash
# Parçaları sırayla birleştirir. Kullanım: birlestir.sh cikti.mp4 parca_01.mp4 parca_02.mp4 ...
set -euo pipefail
CIKTI="$1"; shift
LISTE=$(mktemp)
for p in "$@"; do echo "file '$(realpath "$p")'" >> "$LISTE"; done
ffmpeg -y -f concat -safe 0 -i "$LISTE" -c copy "$CIKTI"
rm -f "$LISTE"
