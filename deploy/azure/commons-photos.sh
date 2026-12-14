#!/usr/bin/env bash
# Fetches the demo's two Wikimedia Commons items (docs/PHOTO-CREDITS.md):
# a folding umbrella, 4 photos by Kritzolina, and a scientific calculator,
# 3 photos by Multicherry, all CC BY-SA 4.0. Each file is checked against
# the sha1 Commons gives for it; a mismatch stops the run. The folder is
# gitignored: the photos are never committed. demo-photos.sh reads them.
#
#   deploy/azure/commons-photos.sh [<out dir>]
set -euo pipefail

out=${1:-"$(cd "$(dirname "$0")" && pwd)/commons-photos.local"}
base=https://upload.wikimedia.org/wikipedia/commons

# name | path under $base | sha1 from the Commons API (14 Dec 2026)
files=(
  "umbrella-1.jpg|2/22/Folding_umbrella_01.jpg|8534b1482d8352763e210d34fb91a282142a07c3"
  "umbrella-2.jpg|3/39/Folding_umbrella_02.jpg|ead493cddbadbf78edd9d9fe5d7626f420b93d96"
  "umbrella-3.jpg|2/29/Folding_umbrella_03.jpg|49ec7a81119b8be87543dcfc53e6ddb42a555878"
  "umbrella-4.jpg|b/b7/Folding_umbrella_04.jpg|ab99603e6695585bcada5dc591b59b1cf4a95c09"
  "calculator-1.jpg|1/1f/Poundland_%C2%A31_scientific_calculator_%28front%29.jpg|f8c7522a910dbb80ccff3386c9a60b61febedd60"
  "calculator-2.jpg|c/c1/Poundland_%C2%A31_scientific_calculator_%28rear%29.jpg|cf746d353491635f5f71d0552445644411136858"
  "calculator-3.jpg|e/ec/Poundland_%C2%A31_scientific_calculator_%28cover_in_place%29.jpg|dad72ad9f8641dce2c9e550e6f2b6fb0ae631ca6"
)

mkdir -p "$out"
for line in "${files[@]}"; do
  IFS='|' read -r name path sha1 <<<"$line"
  target="$out/$name"
  if [[ -f $target ]] && [[ $(shasum -a 1 "$target" | cut -d' ' -f1) == "$sha1" ]]; then
    echo "$name: already here"
    continue
  fi
  curl -sSfL -A "findmystuff-demo-photos/1.0 (class project)" \
    -o "$target.part" "$base/$path"
  got=$(shasum -a 1 "$target.part" | cut -d' ' -f1)
  if [[ $got != "$sha1" ]]; then
    rm -f "$target.part"
    echo "$name: sha1 $got, expected $sha1; stopped" >&2
    exit 1
  fi
  mv "$target.part" "$target"
  echo "$name: $(wc -c <"$target" | tr -d ' ') bytes, sha1 checked"
done
echo "Photos in $out (CC BY-SA 4.0; credits in docs/PHOTO-CREDITS.md)."
