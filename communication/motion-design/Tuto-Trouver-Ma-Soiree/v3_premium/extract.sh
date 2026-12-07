#!/bin/bash
# v3 premium : télécharge les rushes Mixkit (licence gratuite Mixkit, sans attribution) dans $DL
# et en extrait 1,5 s (45 images 1080x1920) dans clip/<id>/ + une vignette dans clip/<id>.jpg.
# Ligne : id résolution départ(0..1 de la durée) X(0..1, centre du recadrage 9:16)
cd "$(dirname "$0")"
DL=${DL:-/tmp/mixkit}; mkdir -p "$DL" clip
while read -r id q at x; do
  [ -z "$id" ] && continue
  f=$DL/$id-$q.mp4
  [ -s "$f" ] || curl -s -f --max-time 900 -o "$f" https://assets.mixkit.co/videos/$id/$id-$q.mp4 </dev/null || { echo "ÉCHEC $id"; continue; }
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  ss=$(python3 -c "print(max(0, min($d-1.7, $d*$at)))")
  mkdir -p clip/$id
  ffmpeg -nostdin -v error -y -ss $ss -t 1.6 -i "$f" -an -vf \
    "fps=30,scale=-2:1920:flags=lanczos,crop=1080:1920:'max(0,min(iw-1080,iw*$x-540))':0,unsharp=5:5:0.35" \
    -frames:v 45 -q:v 2 clip/$id/%04d.jpg
  cp clip/$id/0020.jpg clip/$id.jpg
  echo "$id $(ls clip/$id | wc -l)"
done <<'LIST'
4490 2160 .5 .5
42038 2160 .4 .5
41161 2160 .4 .5
42342 2160 .4 .5
303 2160 .4 .4
344 2160 .4 .45
348 2160 .4 .5
332 2160 .4 .45
830 2160 .4 .5
46893 2160 .4 .5
40479 2160 .4 .5
342 2160 .3 .5
43962 2160 .4 .5
40477 2160 .4 .5
4061 1080 .5 .5
40654 1080 .4 .5
4344 1080 .4 .5
4026 1080 .4 .5
4043 1080 .4 .5
4293 1080 .4 .5
5132 1080 .4 .5
5133 1080 .4 .5
4269 1080 .4 .5
22738 1080 .4 .5
LIST
