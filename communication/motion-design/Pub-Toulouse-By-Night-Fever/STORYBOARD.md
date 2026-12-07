# Pub MaCity pour @toulousebynightfever (Reel 9:16, 23,5 s, sans musique)

Vidéos : `MACITY_Pub_TBNF_voix_bruitages.mp4` (recommandée) et `MACITY_Pub_TBNF_voix_seule.mp4`.
Voix : edge-tts Henri (+6 %, -4 Hz, traitement radio), silences raccourcis à 0,3 s. Originaux dans `voix/orig/`.
Images : rushes « nuit » de `../pub-new-style` (3 passages par rush, `./extract.sh`) + vraies captures de l'appli (écran Nuit, Map Live).
Textes tenus entre y 250 et y 1500 (zone non recouverte par l'interface Reels).

Énigme : la conversation de groupe « on sort où ce soir ?? » reste sans réponse jusqu'à la fin, où « Toi » répond « j'ai trouvé. on y va ».

| Temps | Voix | À l'écran |
|---|---|---|
| 0 - 2,4 s | On sort où, ce soir ? | SAMEDI 23:47, conversation « Les potes » : 4 messages qui tombent, « … » en train d'écrire, zoom d'aspiration |
| 2,4 - 6,4 s | Pendant que tu cherches… Toulouse, elle, a déjà commencé. | 14 coupes à 0,3 s (foule, DJ, club, concerts, festival), mots géants : TOULOUSE et COMMENCÉ en rose |
| 6,4 - 11,6 s | Les clubs, les soirées, les concerts. Tout ce qui se passe ce soir, autour de toi. | Téléphone : écran Nuit qui défile puis Map Live avec pastilles live ; pastilles CLUBS / SOIRÉES / CONCERTS ; TOUT CE SOIR. AUTOUR DE TOI. |
| 11,6 - 15,6 s | Tu sais pas quoi choisir ? Cinq questions, et on te trouve ta soirée. | Carte « Trouver ma soirée » : 5 questions tapées à toute vitesse, puis « 3 soirées pour toi » |
| 15,6 - 23,5 s | Ma City. L'appli gratuite pour sortir à Toulouse. Télécharge-la. Ce soir, c'est toi qui proposes. | Icône, logo, accroche, réponse dans la conversation, bouton « Télécharge MaCity », badges stores |

## Modifier
- Voix : `EDGE_TTS=<venv>/bin/edge-tts python3 gen_voix.py voix fr-FR-HenriNeural +6% -4Hz radio v1=... v2=...`, puis recaler `C` dans `pub.html`.
- Visuel : `pub.html`. Son : `python3 audio.py` (instants recopiés depuis `pub.html`).
- Rendu : `PW=<playwright-core> node render_node.js pub.html frames 30`, puis
  `ffmpeg -framerate 30 -i frames/f%04d.jpg -i audio_voix_bruitages.wav -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest -movflags +faststart MACITY_Pub_TBNF_voix_bruitages.mp4`

# v2 « plus de peps » (Reel 9:16, 21,8 s, house 128 BPM)

Vidéos : `MACITY_Pub_TBNF_v2_musique.mp4` (recommandée), `..._v2_voix_bruitages.mp4` (sans musique), `..._v2_voix_seule.mp4`.
La v1 validée reste intacte dans `v1_validee/`.
Musique synthétisée libre de droits (`audio_v2.py`, venv avec numpy + scipy) : la mineur, grosse caisse 4/4, basse roulante, accords « stab » avec pompe.
Voix : Henri +14 %, -2 Hz, radio, pauses ramenées à 0,2 s (`voix_v2/`, originaux `*.orig.wav`).
Tout est calé sur la grille : 1 temps = 0,46875 s. Zoom « punch » sur chaque temps, secousse + aberration chromatique + flash sur les impacts.

| Temps | Son | À l'écran |
|---|---|---|
| 0 - 3,75 s | groove étouffé (club derrière la porte), une notif par temps, roulement + montée, coupure | Conversation sur un vrai plan de club ; aspiration dans la bulle « … » |
| 3,75 s DROP | « Toulouse, elle, a déjà commencé ! » | TOULOUSE géant rempli de vidéo, A DÉJÀ, COMMENCÉ ! sur bandeau rose ; plans au temps puis à la croche ; CLUBS / LIVE / AFTERS / CE SOIR. |
| 7,5 - 11,7 s | « Clubs, soirées, concerts. Tout ce qui se passe ce soir, autour de toi. » | Téléphone qui s'écrase à l'écran (traînée), écran Nuit puis Map Live, pastilles sur les mots |
| 11,7 - 15 s | « Pas d'idée ? Cinq questions, et ta soirée est trouvée. » | Questionnaire : un appui par temps, résultat « 3 soirées pour toi » ; l'image se vide sur le dernier temps |
| 15 s DROP | « Ma City. L'appli gratuite pour sortir à Toulouse. Télécharge-la. Ce soir, c'est toi qui proposes. » | Rayons roses, icône, logo qui s'écrase, réponse dans la conversation, bouton avec reflet, badges |

Rendu : `PW=<playwright-core> node render_node.js pub_v2.html frames_v2 30`, son : `<venv>/bin/python audio_v2.py`, puis ffmpeg avec `audio_v2_<version>.wav`.

# v3 premium (Reel 9:16, 24 s, deep house 124 BPM)

Vidéos : `MACITY_Pub_TBNF_v3_musique.mp4` (recommandée), `..._v3_voix_bruitages.mp4` (sans musique), `..._v3_voix_seule.mp4`.
Rushes entièrement nouveaux : 36 plans Mixkit en 4K / 1080 vertical (`./extract_v3.sh` → `clip3/`, liste et licence dans `SOURCES_v3.txt`).
Image : étalonnage ciné, halo sur les lumières, grain, brûlures de pellicule roses aux transitions. Texte : Playfair italique + capitales fines Inter, accents roses.
Voix : Henri +8 %, -6 Hz, radio (`voix_v3/`). Son : `audio_v3.py` (venv numpy + scipy).

| Temps | Voix | À l'écran |
|---|---|---|
| 0 - 3,87 s | On sort où, ce soir ? | Écran verrouillé « samedi 5 décembre · 23:47 » sur danseurs aux lasers ; 4 notifications en verre dépoli, une par temps ; elles s'envolent |
| 3,87 s DROP | Toulouse ne dort pas. | Bouchon de champagne qui saute, club, DJ, flûte, lasers… « Toulouse » en italique ; 2e mesure à la croche |
| 7,74 - 11,6 s | Les meilleurs clubs. Les soirées privées. Les concerts. | 3 chapitres plein cadre : 01 Les clubs, 02 Les soirées privées (champagne, cierges magiques), 03 Les concerts |
| 11,6 - 14 s | Tout ce qui se passe ce soir, autour de toi. | Téléphone : écran Nuit puis Map Live |
| 14 - 17,4 s | Cinq questions... et ta soirée est trouvée. | Carte en verre fumé sur cocktails fumants ; 5 appuis sur les temps ; « Ta soirée est prête. » |
| 17,42 s DROP | Ma City. Ce soir, c'est toi qui proposes. Télécharge l'appli. C'est gratuit. | Vue aérienne de ville la nuit, logo, notification « Toi : j'ai trouvé. on y va », bouton, badges |
