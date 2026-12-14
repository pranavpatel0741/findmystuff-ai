#!/usr/bin/env bash
# Builds the demo items' photos from the phone photos in <dir> (HEIC or
# JPEG): one folder of JPEGs per item, at most 1600 px on a side, with all
# metadata (GPS, camera, time) stripped. The output folder is gitignored:
# these photos are never committed. findmystuff_agents/bin/seed_demo.dart
# and bin/e2e.dart read them.
#
#   deploy/azure/demo-photos.sh <phone photos dir> [<out dir>]
#
# Intake needs 3 photos of an item. Where the phone took fewer, a close-up
# of one of them is added: "IMG_6381@55" is the middle 55% of IMG_6381,
# as a desk would take a closer shot. Never list a photo that shows cards,
# an ID or a face (IMG_6391, the open wallet, is left out on purpose).
set -euo pipefail

src=${1:?"usage: demo-photos.sh <phone photos dir> [<out dir>]"}
out=${2:-"$(cd "$(dirname "$0")" && pwd)/demo-photos.local"}
command -v magick >/dev/null || {
  echo "Needs ImageMagick: brew install imagemagick" >&2
  exit 1
}

items=(
  "power-bank: IMG_6381 IMG_6382 IMG_6381@55"
  "bottle: IMG_6378 IMG_6379 IMG_6380"
  "smartwatch: IMG_6385 IMG_6386 IMG_6385@55"
  "steel-watch: IMG_6387 IMG_6388 IMG_6387@45"
  "laptop-sleeve: IMG_6383 IMG_6384 IMG_6383@60"
  "wallet: IMG_6390 IMG_6392 IMG_6390@60"
  "airpods: IMG_6389 IMG_6389@60 IMG_6389@40"
)

for line in "${items[@]}"; do
  name=${line%%:*}
  mkdir -p "$out/$name"
  rm -f "$out/$name"/*.jpg
  n=0
  for photo in ${line#*:}; do
    n=$((n + 1))
    base=${photo%@*}
    file=$(find "$src" -maxdepth 1 -iname "$base.heic" -o -maxdepth 1 \
      -iname "$base.jpg" | head -1)
    [[ -n $file ]] || {
      echo "Not found in $src: $base" >&2
      exit 1
    }
    crop=()
    if [[ $photo == *@* ]]; then
      pct=${photo#*@}
      crop=(-gravity center -crop "${pct}%x${pct}%+0+0" +repage)
    fi
    magick "$file" -auto-orient ${crop[@]+"${crop[@]}"} -resize '1600x1600>' -strip \
      -quality 85 "$out/$name/$n.jpg"
  done
  echo "$name: $n photos"
done
echo "Photos in $out (metadata stripped; not committed)."
