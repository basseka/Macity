# Pub « Ce soir » (9:16, 23,3 s)

Vidéos : `MACITY_Pub_Ce_Soir_voix.mp4` (voix off) et `MACITY_Pub_Ce_Soir_musique_seule.mp4`.
Voix : edge-tts Denise +12 %. Musique house festive (126 BPM, majeur) et bruitages synthétisés (`audio.py`), libres de droits.
Tout le texte est à l'écran : la pub se comprend sans le son.

| Temps | Voix | À l'écran |
|---|---|---|
| 0 - 2,6 s | Tu cherches quoi faire ce soir ? | Rue de Toulouse la nuit, 🌙, « TU CHERCHES QUOI FAIRE CE SOIR ? » |
| 2,6 - 6,8 s | Une soirée, un événement, un concert, un endroit où sortir… | 4 coupes avec flash et impact sur chaque mot (bar, foule, concert, club) |
| 6,8 - 10,4 s | Tout ce qui se passe dans ta ville, au même endroit. | Mosaïque de 6 vidéos aspirée vers le centre |
| 10,4 - 12,5 s | Ouvre Ma City. | Téléphone, tap sur l'icône MaCity, l'accueil s'ouvre |
| 12,5 - 15,2 s | Appuie sur « Ce soir ». | Zoom sur le bouton « Ce soir », tap, la page Ce soir glisse |
| 15,2 - 17,5 s | Et trouve ton prochain plan. | La fiche d'un concert monte, sticker « 🌙 Ton plan de ce soir » |
| 17,5 - 23,3 s | Ma City. Ta ville bouge. | Logo, « TA VILLE BOUGE. », bouton Télécharge MaCity, badges App Store et Google Play |

## Modifier
- Voix : régénérer `voix/v*.wav`, mettre à jour `voix/durs.tsv`, puis `python3 timeline.py` (recale tout).
- Visuel : `cesoir.html`. Son : `python3 audio.py`.
- Rendu : `PW=<playwright-core> node render_node.js cesoir.html frames 30`, puis
  `ffmpeg -framerate 30 -i frames/f%04d.jpg -i audio_voix.wav -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest -movflags +faststart MACITY_Pub_Ce_Soir_voix.mp4`
