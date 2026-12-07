#!/bin/bash
# Version luxe : plans longs (150 images = 5 s) au ralenti fluide.
# Rushes à 50/60 i/s : ralenti natif. Rushes à 25/30 i/s : images intermédiaires calculées (minterpolate).
cd "$(dirname "$0")"
ext() { # id fichier ralenti début(s)
  local id=$1 f=$2 slow=$3 ss=$4 fps
  fps=$(echo "$f" | sed -E 's/.*_([0-9]+)fps.*/\1/')
  local span=$(python3 -c "print(5.2/$slow)")
  local interp=""
  [ "$fps" -lt 50 ] && interp="minterpolate=fps=$(python3 -c "print(int(30*$slow))"):mi_mode=mci:mc_mode=aobmc:vsbmc=1,"
  mkdir -p clip_luxe/$id
  ffmpeg -v error -y -ss $ss -t $span -i "$f" -an -vf \
    "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,${interp}setpts=$slow*PTS*$fps/$fps,fps=30" \
    -frames:v 150 -q:v 2 clip_luxe/$id/%04d.jpg
  echo "$id $(ls clip_luxe/$id | wc -l)"
}
ext 11 14973729_1080_1920_60fps.mp4 2 2 &
ext 15 16398025_2160_3840_60fps.mp4 2 2 &
ext 20 19106944-hd_1080_1920_30fps.mp4 1.6 5 &
ext 23 8039797-uhd_2160_4096_25fps.mp4 1.5 6 &
ext 10 14966287_1080_1920_30fps.mp4 1.5 6 &
ext 13 15021280_2160_3840_30fps.mp4 1.5 1 &
wait
