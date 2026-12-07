#!/bin/bash
# Extrait 3 passages de 2,5 s (à 25 %, 50 %, 75 %) de chaque rush « nuit » de ../pub-new-style
# en images 1080x1920 : clip/<n°><a|b|c>/NNNN.jpg. Rushes à 50/60 i/s ralentis.
cd "$(dirname "$0")"
SRC=../pub-new-style
files=($(cd $SRC && ls [0-9]*.mp4))
k=0
for n in 03 04 07 09 10 11 17 19 20 21 23 24 25; do
  f=$SRC/${files[$((10#$n-1))]}
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  fps=$(echo "$f" | sed -E 's/.*_([0-9]+)fps.*/\1/')
  slow=$(python3 -c "print(max(1, $fps/30))"); span=$(python3 -c "print(2.5/$slow)")
  for p in a:.25 b:.5 c:.75; do
    id=$n${p%%:*}; r=${p##*:}
    ss=$(python3 -c "print(max(0, min($d-$span-.1, $d*$r - $span/2)))")
    mkdir -p clip/$id
    ffmpeg -nostdin -v error -y -ss $ss -t $span -i "$f" -an -vf \
      "setpts=$slow*PTS,fps=30,scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920" \
      -frames:v 75 -q:v 3 clip/$id/%04d.jpg &
    k=$((k+1)); (( k % 8 == 0 )) && wait
  done
done
wait
for d in clip/*; do printf "%s:%s " $(basename $d) $(ls $d | wc -l); done; echo
