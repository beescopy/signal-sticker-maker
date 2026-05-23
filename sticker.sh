#!/usr/bin/env bash
set -e

if [[ $# -lt 1 ]]; then
  echo "Usage:"
  echo "  $0 input_image [\"TEXT\"] [options]"
  exit 1
fi

INPUT="$1"
TEXT=""
TEXT_MODE="plain"
IMAGE_MODE="crop"
FONT_SIZE=48
TEXT_COLOR="white"
OFFSET_X=0
OFFSET_Y=0

# ---------- parse args ----------
shift
while [[ $# -gt 0 ]]; do
  case "$1" in
    --textbg)
      TEXT_MODE="textbg"
      TEXT_COLOR="black"
      ;;
    --fit)
      IMAGE_MODE="fit"
      ;;
    --fontsize)
      FONT_SIZE="$2"
      shift
      ;;
    --color)
      TEXT_COLOR="$2"
      shift
      ;;
    --offset)
      OFFSET_X="${2%,*}"
      OFFSET_Y="${2#*,}"
      shift
      ;;
    *)
      TEXT="$1"
      ;;
  esac
  shift
done

FONT="./impact.ttf"
OUT="${INPUT%.*}.png"

FINAL=512
MARGIN=16
INNER=$((FINAL - 2*MARGIN))
STRIP_HEIGHT=64

# ---------- IMAGE PROCESSING ----------
if [[ "$IMAGE_MODE" == "crop" ]]; then
  magick "$INPUT" \
    -auto-orient \
    -gravity center \
    -crop 1:1 \
    -resize "${INNER}x${INNER}" \
    -background none \
    -extent "${INNER}x${INNER}" \
    "$OUT.base.png"
else
  magick "$INPUT" \
    -auto-orient \
    -resize "${INNER}x${INNER}" \
    -background none \
    -gravity center \
    -extent "${INNER}x${INNER}" \
    "$OUT.base.png"
fi

magick "$OUT.base.png" \
  -background none \
  -gravity center \
  -extent "${FINAL}x${FINAL}" \
  "$OUT.tmp.png"

rm -f "$OUT.base.png"

# ---------- TEXT ----------
if [[ -n "$TEXT" ]]; then
  if [[ "$TEXT_MODE" == "textbg" ]]; then
    magick "$OUT.tmp.png" \
      -background white \
      -gravity south \
      -splice 0x${STRIP_HEIGHT} \
      -extent "${FINAL}x${FINAL}" \
      -font "$FONT" \
      -gravity south \
      -pointsize "$FONT_SIZE" \
      -fill "$TEXT_COLOR" \
      -stroke none \
      -annotate +${OFFSET_X}+$((${OFFSET_Y}+16)) "$TEXT" \
      "$OUT"
  else
    magick "$OUT.tmp.png" \
      -font "$FONT" \
      -gravity south \
      -pointsize "$FONT_SIZE" \
      -fill "$TEXT_COLOR" \
      -stroke none \
      -annotate +${OFFSET_X}+$((${OFFSET_Y}+24)) "$TEXT" \
      "$OUT"
  fi
else
  mv "$OUT.tmp.png" "$OUT"
fi

rm -f "$OUT.tmp.png"

echo "Created: $OUT"

