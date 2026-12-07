#!/bin/bash
# v3 premium : télécharge les rushes Mixkit (licence gratuite Mixkit, sans attribution) dans $DL
# et en extrait 2,5 s (75 images 1080x1920) dans clip3/<id>/. Recadrage 9:16 centré sur X (0..1) pour les plans horizontaux.
# Ligne : id résolution départ(0..1 de la durée) X  [ralenti]
cd "$(dirname "$0")"
DL=${DL:-/tmp/mixkit}; mkdir -p "$DL"
while read -r id q at x slow; do
  [ -z "$id" ] && continue
  f=$DL/$id-$q.mp4
  [ -s "$f" ] || curl -s -f --max-time 600 -o "$f" https://assets.mixkit.co/videos/$id/$id-$q.mp4 </dev/null || { echo "ÉCHEC $id"; continue; }
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  slow=${slow:-1}; span=$(python3 -c "print(2.6/$slow)")
  ss=$(python3 -c "print(max(0, min($d-$span-.1, $d*$at)))")
  mkdir -p clip3/$id
  ffmpeg -nostdin -v error -y -ss $ss -t $span -i "$f" -an -vf \
    "setpts=$slow*PTS,fps=30,scale=-2:1920:flags=lanczos,crop=1080:1920:'max(0,min(iw-1080,iw*$x-540))':0,unsharp=5:5:0.4" \
    -frames:v 75 -q:v 2 clip3/$id/%04d.jpg
  echo "$id $(ls clip3/$id | wc -l)"
done <<'LIST'
22739 1080 .35 .5
42230 1080 .4 .5
50433 1080 .3 .5
50435 1080 .4 .5
50438 1080 .4 .5
49875 1080 .3 .5
49876 1080 .4 .5
49878 1080 .4 .5
51571 1080 .3 .5
52415 1080 .4 .5
302 2160 .4 .35
350 2160 .4 .45
341 2160 .4 .5
337 2160 .4 .35
836 2160 .4 .4
42418 2160 .3 .5
42421 2160 .3 .55
46887 2160 .4 .5
46896 2160 .4 .42
46897 2160 .4 .62
51539 2160 .4 .32
51540 2160 .4 .55
51550 2160 .4 .4
43964 2160 .4 .55
49079 2160 .4 .5
41154 2160 .4 .35
42292 2160 .4 .45
42299 2160 .4 .5
4416 1080 .4 .4
4172 1080 .4 .35
51549 1080 .4 .7
51562 1080 .4 .55
4188 1080 .4 .5
48508 720 .4 .5
48510 720 .4 .62
22850 720 .3 .55
LIST
