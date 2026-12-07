# Pub MaCity « organisateurs et annonceurs » (9:16, 43,7 s)

Cible : organisateurs d'événements, établissements (bars, restos, clubs), marques et annonceurs.
Structure : accroche 0-3 s, énigme « où sont les 5 000 Toulousains ? », MaCity révélé seulement à 35 s.
DA MaCity : nuit #1A0F2E / #0A0514, rose #FF1E8E, magenta #E91E63 (boutons), crème #FAFAF7, Inter Black + Poppins.
Voix off : Denise (edge-tts, +12 %). Musique : house 122 BPM synthétisée, libre de droits (audio.py).

| Temps | Scène |
|---|---|
| 0 - 3 s | Accroche : « Attends… », compteur 0 → 5 000 « Toulousains cherchent où sortir ce soir » sur une foule en club |
| 3 - 5 s | Coupure : salle vide en noir et blanc, « Et ton événement ? », « 0 vue 👀 », musique coupée |
| 5 - 7 s | Mystère : le public converge vers un téléphone flouté marqué « ? », « ils sont tous au même endroit » |
| 7 - 12,5 s | Publier : « une soirée / un concert / une expo », formulaire qui se remplit, « Publié ! », « C'est gratuit » |
| 12,5 - 17 s | Rappels : 3 notifications J-2, J-1, H-1, puis « plus de monde à l'entrée » |
| 17 - 23 s | Établissements : bar / resto / club, écran « À la une » encadré, carte avec pin « Ton établissement » |
| 23 - 28,5 s | Annonceurs : « Deviens annonceur », spot vidéo + bannière dans l'appli, « devant toute la ville » |
| 28,5 - 35 s | Preuve + énigme : 5 000 téléchargements à Toulouse, « Diffusé sur Toulouse FM », « Alors… tu as deviné où ils sont ? » |
| 35 - 36,5 s | Révélation : « Ils sont tous sur » + logo MaCity, confettis |
| 36,5 - 43,7 s | Fin : « Publie ton événement » / « Deviens partenaire », macity.app, badges stores |

## Modifier
- Texte voix : `voix/lignes.tsv`, puis `voix/gen.sh`, `python3 voix/trim.py` (dans voix/), `python3 timeline.py`.
- Animations : `pub.html`. Musique : `audio.py`.
- Rendu : `PW=<playwright> node render_node.js pub.html frames 30`, puis ffmpeg avec audio_voix.wav.
