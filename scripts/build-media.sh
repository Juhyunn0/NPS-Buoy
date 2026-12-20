#!/usr/bin/env bash
# Builds every video and image the page uses (static/videos, static/images) from the originals in fig/.
# Run from the project folder:   bash scripts/build-media.sh
# Needs: brew install ffmpeg webp imagemagick
set -euo pipefail
cd "$(dirname "$0")/.."

V=static/videos
I=static/images
P=$I/people
mkdir -p "$V" "$I" "$P"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Same color settings as the Swim-out-of-Sim page: Safari then shows the same colors as Chrome, and the
# posters match the clips, so nothing jumps when a clip starts.
SET="setparams=color_primaries=bt709:color_trc=iec61966-2-1:colorspace=bt709:range=tv"
X="colorprim=bt709:transfer=iec61966-2-1:colormatrix=bt709"
M="in_color_matrix=bt709:in_range=tv:out_range=pc"

# encode SRC OUT FILTERS CRF  -> silent, 30 fps H.264 that starts playing before it has fully downloaded
encode() {
  ffmpeg -v error -y -i "$1" -an -vf "$3,fps=30,$SET" -c:v libx264 -preset slow -crf "$4" -profile:v high \
    -pix_fmt yuv420p -x264-params "$X" -movflags +faststart "$2"
}

# poster SRC OUT FILTERS  -> the clip's first frame as WebP
poster() {
  ffmpeg -v error -y -i "$1" -frames:v 1 -vf "$3:flags=lanczos:$M,format=rgb24" "$TMP/poster.png"
  cwebp -quiet -q 80 -m 6 -sharp_yuv "$TMP/poster.png" -o "$2"
}

# ---------- Cover video ----------
# fig/buoy teaser.mov (2704 x 1450) has "NPS Buoy Project" written into its left third (up to x = 940).
# Both crops start at x = 980, right of the lettering, so it never shows behind the page's own title.
#   tablets and desktops: 1724 x 970 from (980, 87), scaled to 1920 x 1080
#   phones:               816 x 1450 from (980, 0), scaled to 608 x 1080 (the buoy sits near the middle)
COVER="fig/buoy teaser.mov"
DESK="crop=1724:970:980:87,scale=1920:1080:flags=lanczos"
MOB="crop=816:1450:980:0,scale=608:1080:flags=lanczos"
encode "$COVER" $V/teaser.mp4 "$DESK" 24
encode "$COVER" $V/teaser-mobile.mp4 "$MOB" 25
poster "$COVER" $I/cover-poster.webp "crop=1724:970:980:87,scale=1920:1080"
poster "$COVER" $I/cover-poster-mobile.webp "crop=816:1450:980:0,scale=608:1080"

# ---------- Section videos ----------
encode "fig/inspiration.mov" $V/mooring-hook.mp4 "scale=720:-2:flags=lanczos" 26
poster "fig/inspiration.mov" $I/mooring-hook-poster.webp "scale=720:-2"
encode "fig/testtank view.mp4" $V/tank-test.mp4 "scale=720:-2:flags=lanczos" 28   # rippling water: big at 26
poster "fig/testtank view.mp4" $I/tank-test-poster.webp "scale=720:-2"
encode "fig/retrieval tool inspiration.mov" $V/pruner.mp4 "scale=1280:-2:flags=lanczos" 26
poster "fig/retrieval tool inspiration.mov" $I/pruner-poster.webp "scale=1280:-2"

# ---------- Figures ----------
# The PNGs have transparent backgrounds; they are put on white, the page's background.
# Buoy overview: full container width, so four sizes (as Fig. 1 on Swim-out-of-Sim).
magick "fig/buoy overview.png" -background white -flatten -fuzz 1% -trim +repage "$TMP/overview.png"
for w in 960 1344 2016 2688; do
  magick "$TMP/overview.png" -filter Lanczos -resize ${w}x -strip "$TMP/overview-$w.png"
  cwebp -quiet -q 85 -m 6 -sharp_yuv "$TMP/overview-$w.png" -o $I/fig-overview-$w.webp
done
magick "$TMP/overview-1344.png" -strip -quality 84 -interlace JPEG $I/fig-overview-1344.jpg

# Three views of the PowerBuoy: the original is only 1022 px wide, so it is used at that size and at 960.
magick "fig/buoy overview2.png" -background white -flatten +repage "$TMP/views.png"
cwebp -quiet -q 88 -m 6 -sharp_yuv "$TMP/views.png" -o $I/fig-views-1022.webp
magick "$TMP/views.png" -filter Lanczos -resize 960x -strip "$TMP/views-960.png"
cwebp -quiet -q 88 -m 6 -sharp_yuv "$TMP/views-960.png" -o $I/fig-views-960.webp
magick "$TMP/views-960.png" -strip -quality 86 -interlace JPEG $I/fig-views-960.jpg

# ---------- People ----------
# Faces are cut from fig/collab ppl.png: a square just inside each round photo (center x, center y, side).
# They show at 128 px, so 256 px keeps them sharp on 2x screens.
magick "fig/collab ppl.png" -background white -flatten "$TMP/collab.png"
for spec in barbara-block:165:890:218 hae-young-noh:474:673:220 kristen-davis:777:679:252 \
            barbara-simpson:1120:661:236 halleh-balch:492:1169:218 manu-prakash:818:1185:218 \
            stephen-monismith:1129:1193:242; do
  IFS=: read -r name cx cy side <<< "$spec"
  magick "$TMP/collab.png" -crop ${side}x${side}+$((cx - side / 2))+$((cy - side / 2)) +repage \
    -filter Lanczos -resize 256x256 -strip -quality 85 -interlace JPEG $P/$name.jpg
done

# Single portraits in fig/: converted to sRGB (they may carry a display profile) and cut square around the face.
magick "fig/olivia velten-lomelin.png" -profile "/System/Library/ColorSync/Profiles/sRGB Profile.icc" \
  -background white -flatten -crop 390x390+45+0 +repage -filter Lanczos -resize 256x256 -strip \
  -quality 85 -interlace JPEG $P/olivia-velten-lomelin.jpg 2>/dev/null

# Naval Postgraduate School crest (the shield at the top left of fig/collab ppl.png).
magick "$TMP/collab.png" -crop 620x425+0+0 +repage -fuzz 4% -trim +repage -filter Lanczos -resize x256 \
  -strip "$TMP/nps.png"
cwebp -quiet -q 88 -m 6 -sharp_yuv "$TMP/nps.png" -o $I/nps-crest.webp

echo "Done."
ls -la $V $I $P
