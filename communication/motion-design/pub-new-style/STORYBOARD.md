# Pub « Toute ta ville dans ta poche » (9:16, 21 s, 120 BPM)

Vidéos : `MACITY_Pub_New_Style_voix_homme_henri.mp4`, `..._voix_homme_remy.mp4`, `..._voix_femme_denise.mp4` et `..._musique_seule.mp4`.
Voix homme sportif : edge-tts Henri (+8 %, -2 Hz) ou Rémy (+10 %), compressées pour plus de punch, dans `voix_henri/` et `voix_remy/`. Voix d'origine : Denise (-12 %, -6 Hz), dans `voix_denise/`.
Pour changer de voix : copier `voix_<nom>/*` dans `voix/`, puis `python3 timeline.py && python3 audio.py`. Musique hypnotique synthétisée (`audio.py`), libre de droits.
Images : les 25 rushes du dossier (le n° 12, la statue, n'est pas utilisé). Tout le texte est à l'écran.

| Temps | Voix | À l'écran |
|---|---|---|
| 0 - 1,75 s | Toute ta ville... | Coupes toutes les 0,25 s, « TOUTE / TA / VILLE » en lettres géantes remplies de vidéo |
| 1,75 - 4 s | dans ta poche. | Téléphones en abyme : zoom infini d'un écran dans l'autre, en spirale. « DANS TA POCHE » |
| 4 - 6 s | | Kaléidoscope à 10 branches qui tourne, une vidéo par temps |
| 6 - 8 s | | Mosaïque inclinée : les vignettes se retournent au hasard, à la croche ou à la noire |
| 8 - 10 s | | Tunnel en spirale de cadres vidéo qui accélère, montée, flash |
| 10 - 12 s | Ma City. | Logo, rayons qui tournent, deux anneaux de vidéos en orbite inverse |
| 12 - 14 s | Toujours imité... | Image délavée et dédoublée, « TOUJOURS IMITÉ » entouré de copies qui tremblent. Son étouffé |
| 14 - 16 s | mais jamais égalé. | Les copies rentrent dans l'original, couleurs franches, « ÉGALÉ » rose avec reflet. Drop |
| 16 - 21 s | | Icône, logo, « Toute ta ville dans ta poche. », bouton, badges stores |

## Modifier
- Voix : toujours passer par `gen_voix.py` (une boucle shell `while read` + ffmpeg mange la 1re lettre des lignes).
- Clips : `./extract.sh` (2,5 s par rush, ralenti pour les rushes à 50/60/100 i/s).
- Voix : régénérer `voix/v*.wav`, mettre à jour `voix/durs.tsv`, puis `python3 timeline.py`.
- Visuel : `pub.html`. Son : `python3 audio.py`.
- Rendu : `PW=<playwright-core> node render_node.js pub.html frames 30`, puis
  `ffmpeg -framerate 30 -i frames/f%04d.jpg -i audio_voix.wav -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest -movflags +faststart MACITY_Pub_New_Style_voix.mp4`

# Version luxe « parfum » (9:16, 24 s, sans musique)

Vidéos : `MACITY_Pub_Luxe_voix_seule.mp4` et `MACITY_Pub_Luxe_voix_bruitages.mp4`.
Voix : Henri (-18 %, -10 Hz, graves renforcés), dans `voix_luxe/`. Bruitages feutrés : souffles sur les fondus, grave doux et scintillement sur la signature.
Plans longs ralentis (`./extract_luxe.sh`, images intermédiaires calculées), fondus enchaînés, étalonnage chaud, grain, poussière d'or, Playfair italique.

| Temps | Voix | À l'écran |
|---|---|---|
| 0 - 3,8 s | Toute ta ville. | La ville la nuit vue d'en haut, faisceaux de lumière |
| 3,2 - 7,6 s | Dans ta poche. | Le téléphone comme un flacon : noir laqué, liseré doré, reflet au sol, l'écran montre une mer de lumières |
| 7 - 10,2 s | | Sauce qui coule sur un burger, au ralenti |
| 9,6 - 13,4 s | Toujours imité, | Chanteuse sur scène, néons |
| 12,8 - 16,8 s | mais jamais égalé. | Grand hall de musée |
| 16,2 - 24 s | Ma City. | Le flacon, l'icône s'allume, logo, « TOUTE TA VILLE DANS TA POCHE », badges discrets |

Visuel : `luxe.html`. Son : `python3 audio_luxe.py`. Rendu : `node render_node.js luxe.html frames_luxe 30` puis ffmpeg comme ci-dessus.

# Version premium dynamique (9:16, 18,5 s, sans musique, pas de voix sur l'accroche)

Vidéos : `MACITY_Pub_Premium_voix_seule.mp4` et `MACITY_Pub_Premium_voix_bruitages.mp4` (clic feutré sur chaque coupe).
Noir / blanc / argent, pas de doré. 28 coupes (~0,5 s), poussée sur chaque plan, flash bref à chaque séquence.
Voix : Henri (-4 %, -8 Hz) traitée façon voix radio, dans `voix_premium2/` (`python3 gen_voix.py voix_premium2 fr-FR-HenriNeural -4% -8Hz radio ma=... imite=... egale=... dl=...`).

| Temps | Voix | À l'écran |
|---|---|---|
| 0 - 3,2 s | (texte seul) Toute ta ville | 6 plans de nuit : faisceaux sur la ville, foule aux téléphones, club, concert |
| 3,2 - 5,6 s | (texte seul) dans ta poche. | Téléphone noir laqué, liseré argent, l'écran change toutes les 0,4 s |
| 5,6 - 9,6 s | | 8 plans : raclette, flammes, sauce, chanteuse, musicien, musée, grande roue, manège |
| 9,6 - 12 s | Ma City. Toujours imité, | Logo MaCity au-dessus du texte. Cinéma, musée de l'aviation, DJ, grand hall |
| 12 - 14,4 s | mais jamais égalé. | Foule, live, festival, ville la nuit |
| 14,4 - 18,5 s | Télécharge Ma City. | Téléphone, l'icône s'allume, logo, bouton « Télécharge MaCity », badges |

Visuel : `premium.html`. Son : `python3 audio_premium.py` (les coupes y sont recopiées, à garder alignées avec `SEGS`).
