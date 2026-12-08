#!/usr/bin/env bash
# Regenerate the sample PDFs, the README preview, and the template thumbnail.
# Typst Universe requires the thumbnail to show a page of the template as initialized, so it is the first page of main.typ.
# Requires typst and ImageMagick (magick).
set -euo pipefail

cd "$(dirname "$0")/.."

# Physical pages of showcase.pdf shown in assets/preview.webp (section slides count as pages).
PREVIEW_PAGES=(1 3 7 19)

version=$(sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Make the template's @preview import resolve to this repository, not the published package.
mkdir -p "$work/packages/preview/touying-sakusaku"
ln -s "$PWD" "$work/packages/preview/touying-sakusaku/$version"
compile() { typst compile --package-path "$work/packages" "$@"; }

compile template/main.typ assets/main.pdf
compile template/showcase.typ assets/showcase.pdf

compile template/main.typ "$work/thumb.png" --pages 1 --ppi 250
magick "$work/thumb.png" -define webp:lossless=true thumbnail.webp

compile template/showcase.typ "$work/s{p}.png" --ppi 87
framed=()
for p in "${PREVIEW_PAGES[@]}"; do
  magick "$work/s$p.png" -bordercolor '#d9d9e0' -border 1 "$work/b$p.png"
  framed+=("$work/b$p.png")
done
magick montage "${framed[@]}" -tile 2x -geometry +12+12 -background white "$work/preview.png"
magick "$work/preview.png" -quality 90 -define webp:method=6 assets/preview.webp
