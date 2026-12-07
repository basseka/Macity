#!/bin/bash
# Extrait 2,5 s de chaque rush en images 1080x1920 (clip/NN) et 360x640 (clip_s/NN).
# Les rushes à 50/60/100 i/s passent au ralenti (rendu hypnotique).
cd "$(dirname "$0")"
i=0
for f in *.mp4; do
  i=$((i+1)); n=$(printf %02d $i)
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  fps=$(echo "$f" | sed -E 's/.*_([0-9]+)fps.*/\1/')
  slow=$(python3 -c "print(max(1, $fps/30))")
  span=$(python3 -c "print(2.5/$slow)")
  ss=$(python3 -c "print(max(0, $d/2 - $span/2))")
  mkdir -p clip/$n clip_s/$n
  ffmpeg -v error -y -ss $ss -t $span -i "$f" -an -filter_complex \
    "setpts=$slow*PTS,fps=30,scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,split[a][b];[b]scale=360:640[s]" \
    -map "[a]" -frames:v 75 -q:v 3 clip/$n/%04d.jpg -map "[s]" -frames:v 75 -q:v 4 clip_s/$n/%04d.jpg &
  (( i % 6 == 0 )) && wait
done
wait
for d in clip/*; do printf "%s:%s " $(basename $d) $(ls $d | wc -l); done; echo
