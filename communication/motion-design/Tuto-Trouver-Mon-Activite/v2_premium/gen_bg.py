"""Fond vidéo 1080x1920 du tuto premium « Trouver mon activité » : plans calés sur la voix (voix/cues.json).
(début absolu en s, rush, début dans le rush, recadrage horizontal 0..1, ralenti). Écrit bg_cmd.sh et plan.js."""
import json, shlex
FPS = 30
SH = [
 # accroche : « Une sortie en famille » (joie), « sans chercher pendant des heures ? » (ennui)
 (0.00, '48276', 6.0, .45, 1), (0.40, '40343', 8.0, .5, 1), (0.80, '48264', 3.0, .5, 1), (1.20, '48279', 13.95, .35, 1),
 (1.38, '4762', 3.0, .5, 1), (1.78, '48064', 6.0, .4, 1), (2.18, '5927', 5.0, .35, 1), (2.70, '4762', 6.0, .3, 1),
 # « Voici Trouver mon activité, sur MaCity »
 (3.20, '48277', 4.0, .5, 1.3),
 # étape 1 : ouvre Famille
 (5.90, '40330', 3.0, .45, 1.2), (7.60, '48570', 4.0, .55, 1.2), (9.30, '33784', 3.0, .45, 1),
 # étape 2 : 4 questions
 (11.20, '40336', 3.0, .45, 1), (12.70, '42167', 9.0, .55, 1),
 (13.90, '21713', 6.0, .5, 1), (14.45, '43361', 2.0, .5, 1),            # âge : tout-petit puis 6-10 ans
 (16.10, '3469', 3.0, .5, 1.2), (17.10, '13723', 2.0, .5, 1),           # envies : se défouler
 (17.95, '14377', 4.0, .55, 1), (19.20, '11095', 4.0, .4, 1),           # animaux
 (20.80, '48147', 1.0, .5, 1), (21.94, '48169', 6.0, .5, 1),            # dedans / dehors
 (23.50, '48264', 1.0, .5, 1), (25.08, '48275', 8.0, .5, 1), (26.70, '40343', 14.0, .45, 1),   # pour quand
 # étape 3 : tes idées
 (28.20, '48278', 4.0, .5, 1), (29.90, '48279', 6.0, .5, 1), (31.60, '42167', 4.0, .5, 1), (33.20, '43352', 6.0, .5, 1),
 (34.70, '52237', 4.0, .5, 1), (36.60, '49967', 3.0, .7, 1),
 # fin
 (38.55, '6213', 6.0, .55, 1.2), (43.10, '6472', 6.0, .55, 1.2),
]
DUR = json.load(open('voix/cues.json'))['DUR']
VERT = {'42196', '42863', '43361'}
ins, fl, cuts = [], [], []
for i, (t0, src, ss, x, slow) in enumerate(SH):
    t1 = SH[i + 1][0] if i + 1 < len(SH) else DUR
    f0, f1 = round(t0 * FPS), round(t1 * FPS)
    ins += ['-ss', str(ss), '-i', f'rushes/{src}.mp4']
    v = f'[{i}:v]setpts={slow}*PTS,fps={FPS},'
    v += 'scale=1080:1920:flags=lanczos' if src in VERT else f'scale=-2:1920:flags=lanczos,crop=1080:1920:(iw-1080)*{x}:0'
    fl.append(f'{v},trim=end_frame={f1 - f0},setpts=PTS-STARTPTS,format=yuvj420p,setsar=1[v{i}]')
    cuts.append({'t0': f0 / FPS, 't1': f1 / FPS, 'src': src})
fl.append(''.join(f'[v{i}]' for i in range(len(SH))) + f'concat=n={len(SH)}:v=1:a=0[out]')
open('bg_cmd.sh', 'w').write('mkdir -p bgframes\nffmpeg -nostdin -v error -y ' + ' '.join(shlex.quote(a) for a in ins)
                             + ' -filter_complex ' + shlex.quote(';'.join(fl)) + ' -map "[out]" -q:v 2 bgframes/f%04d.jpg\n')
open('plan.js', 'w').write('window.PLAN = ' + json.dumps({'dur': DUR, 'cuts': cuts}) + ';\n')
print(len(SH), 'plans', DUR)
