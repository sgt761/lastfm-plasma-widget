#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

ID=$(grep -oP '"Id"\s*:\s*"\K[^"]+' package/metadata.json)
VERSION=$(grep -oP '"Version"\s*:\s*"\K[^"]+' package/metadata.json)
OUT="$ID-$VERSION.plasmoid"

rm -f "$OUT"
(cd package && zip -q -r "../$OUT" . -x '*~' '*.swp' '.*')

echo "$OUT  ($(du -h "$OUT" | cut -f1))"
echo
echo "contents:"
unzip -l "$OUT" | tail -n +4 | head -n -2 | awk '{print "  " $4}'
