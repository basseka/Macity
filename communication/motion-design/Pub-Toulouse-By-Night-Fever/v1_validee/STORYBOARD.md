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
