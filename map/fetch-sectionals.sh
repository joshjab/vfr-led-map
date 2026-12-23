#!/usr/bin/env bash
# Download the FAA Memphis and Atlanta sectional charts (GeoTIFF) that the print is made from.
# Usage: map/fetch-sectionals.sh [MM-DD-YYYY]   (edition date; default: the current one on faa.gov)
# Files land in map/source/ (gitignored). Each zip holds "<Chart> SEC.tif" plus its .tfw world file.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p source
EDITION="${1:-}"
if [ -z "$EDITION" ]; then
  EDITION=$(curl -fsSL "https://www.faa.gov/air_traffic/flight_info/aeronav/digital_products/vfr/" \
    | grep -o 'aeronav.faa.gov/visual/[0-9-]*/sectional-files/Memphis.zip' | head -1 | cut -d/ -f3)
fi
[ -n "$EDITION" ] || { echo "could not find the current edition; pass one, e.g. 10-29-2026" >&2; exit 1; }
for chart in Memphis Atlanta; do
  echo "Fetching $chart ($EDITION)..."
  curl -fL --retry 3 -o "source/$chart.zip" "https://aeronav.faa.gov/visual/$EDITION/sectional-files/$chart.zip"
  unzip -o -q "source/$chart.zip" -d source
done
echo "Done: map/source/Memphis SEC.tif and map/source/Atlanta SEC.tif"
