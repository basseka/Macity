# Story « Ton week-end à Toulouse » (28 et 29 novembre)

Format 1080 x 1920, 30 i/s, 41 s, musique synthétisée libre de droits (audio.py, 120 BPM, calée sur les changements de plan).

| Temps | Plan |
|---|---|
| 0 à 4 s | Intro sur photo TGS floutée : « Ton week-end à Toulouse », 4 gros events + 5 idées |
| 4 à 20 s | 4 gros events plein écran (4 s chacun) : Toulouse Game Show, Expo Layup, TFC vs Rennes (logos), Soirée Fluo Wanted Jack |
| 20 à 22 s | Transition « Les autres idées » |
| 22 à 37 s | 5 cartes (3 s chacune) : Marché de Noël, Allées enchantées, Balkanica, Girls Don't Cry, Ciné-concert Hitchcock |
| 37 à 41 s | Fin : logo, « Ton week-end est plié », bouton « Télécharge MaCity » |

Photos : scraped_events (assets/photos). Pas de visuel en base pour les Allées enchantées et le ciné-concert Hitchcock : tuiles emoji.
Rendu : `PW=<playwright> node render_node.js weekend.html <dossier> 30`, puis ffmpeg avec music.wav.
