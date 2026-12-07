#!/bin/bash
# Extrait les plans Mixkit en suites d'images JPEG dans clip/<nom>/0001.jpg...
# Ligne : nom id debut(s) duree(s) cadrageX(0..1) largeur hauteur
DL=${DL:-/tmp/claude-1353404749/-home-carlos-basseka-celadodc-rswl-com-Bureau-cba-appli-pulz-app/861e56fc-1d65-44f7-866f-317aa3dd30ad/scratchpad/bt/dl}
while read -r n id ss du x w h; do
  [ -z "$n" ] && continue
  mkdir -p clip/$n; rm -f clip/$n/*.jpg
  ffmpeg -nostdin -v error -ss $ss -i $DL/$id.mp4 -t $du -r 30 \
    -vf "scale=w='if(gt(iw/ih,$w/$h),-2,$w)':h='if(gt(iw/ih,$w/$h),$h,-2)':flags=lanczos,crop=$w:$h:(iw-$w)*$x:(ih-$h)/2,unsharp=5:5:0.4" \
    -q:v 3 clip/$n/%04d.jpg
  echo "$n $(ls clip/$n | wc -l)"
done <<'L'
santa1 51337 0.8 2.2 0.5 1080 1920
tree 44579 4 1.3 0.5 1080 1920
drink 43255 2 1.1 0.32 1080 1920
santa2 51336 1 1.6 0.5 1080 1920
bokeh 12550 2 4.6 0.55 1080 1920
hero 51329 1 8 0.5 600 400
fire 2707 1 8 0.5 540 960
L
