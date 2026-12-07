#!/bin/bash
# Génère chaque phrase (Denise), coupe les silences de début et de fin, écrit durs.tsv
ET=/tmp/claude-1353404749/-home-carlos-basseka-celadodc-rswl-com-Bureau-cba-appli-pulz-app/c296b004-4718-4bbc-91b3-8dfea0d1f6b6/scratchpad/venv/bin/edge-tts
cd "$(dirname "$0")"; : > durs.tsv
while IFS=$'\t' read -r k txt; do
  for i in 1 2 3 4 5; do
    $ET --voice fr-FR-DeniseNeural --rate=+12% --pitch=+4Hz --text "$txt" --write-media $k.mp3 2>/dev/null && ffmpeg -nostdin -v error -i $k.mp3 -af "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse" -ar 44100 -ac 1 -y $k.wav && break
    sleep 2
  done
  echo -e "$k\t$(ffprobe -v error -show_entries format=duration -of csv=p=0 $k.wav)" >> durs.tsv
done < lignes.tsv
cat durs.tsv
