# Story « 18 soirées ce week-end à Toulouse » (4, 5 et 6 décembre)

Format 1080 x 1920, 30 i/s, 52,3 s. Musique : « idek » (yvngLing), fichier fourni par l'utilisateur, joué à partir de 3 s. 80 BPM, 1er temps à 0,295 s.
Données : Supabase `scraped_events` (rubrique night + concerts et clubs du soir de la rubrique day) et `user_events`, ville Toulouse, du 4 au 6 décembre 2026 (data/).
DA : Montserrat, fonds flous tirés de l'affiche, rushes Mixkit de nuit pour les titres de jours, rose seulement sur le logo.

| Temps (temps musicaux) | Plan |
|---|---|
| 0 à 4 | Intro : affiches qui défilent sur les croches, compteur 18, « soirées à ne pas rater » |
| 1 temps | Titre du jour (Vendredi, Samedi, Dimanche) sur un rush de ville |
| 3 temps par soirée (2,25 s) | Affiche cadrée, jour et heure, nom, lieu, genre, compteur et barre de progression |
| 8 temps | Fin : « Toutes ces soirées sont sur MaCity », bouton, badges |

Rendu : `PW=<playwright> node render_node.js soirees.html frames 30`, puis ffmpeg avec audio_idek.wav.
Retirées : Laurent Voulzy (Agen), Love and Chill (rendez-vous à la gare), Sarāb et Martin Dupont (pour tenir la durée), les dates du Rex sans affiche.
