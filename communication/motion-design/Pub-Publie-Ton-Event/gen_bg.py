"""Fond vertical 1080x1920 de la pub « Publie ton event » : liste de plans (rush, début, durée, recadrage, ralenti, étiquette, séquence).
Écrit bg_cmd.sh (ffmpeg -> bgframes/f%04d.jpg), plan.json et plan.js (coupes + étiquettes, lus par pub.html et audio.py).
Les coupes de D et F tombent sur les mots de la voix (voix/cues.json + transcription faster-whisper)."""
import json, shlex
FPS = 30
SH = [
    # A · accroche 0 - 3 s : la soirée est prête (matos, lumières), puis la salle vide
    ('42421', 2.0, .375, .5, 1, '', 'A'), ('23208', 3.0, .375, .5, 1, '', 'A'),
    ('42418', 1.5, .375, .7, 1, '', 'A'), ('1357', 3.0, .375, .62, 1, '', 'A'),
    ('44049', 4.0, .375, .5, 1, '', 'A'), ('25242', 5.0, .375, .42, 1, '', 'A'),
    ('4632', 3.0, .75, .53, 1.3, '', 'A'),
    # B · affiches arrachées sous la pluie, story qui disparaît 3 - 7 s
    ('4332', 2.0, 1.85, .45, 1.2, '', 'B'), ('4911', 1.0, 2.15, .63, 1.1, '', 'B'),
    # C · des milliers de gens cherchent 7 - 10,3 s
    ('49878', 3.0, 1.0, .5, 1, '', 'C'), ('3428', 4.0, .8, .5, 1, '', 'C'),
    ('14669', 2.0, .7, .62, 1, '', 'C'), ('40654', 4.0, .8, .5, 1, '', 'C'),
    # D · catégories sur les mots, puis le formulaire 10,3 - 15,3 s
    ('474', 3.0, .66, .42, 1, 'Concert', 'D'), ('4640', 6.0, .74, .45, 1, 'Soirée', 'D'),
    ('46425', 11.0, .64, .08, 1, 'Expo', 'D'), ('40014', 1.5, .66, .4, 1, 'Atelier', 'D'),
    ('43499', 2.0, .65, .4, 1, 'Match', 'D'), ('4915', 3.0, 1.65, .5, 1.3, '', 'P'),
    # E · carte, Ce soir, rappel 15,3 - 19,5 s (fond derrière le téléphone)
    ('40746', 2.0, 1.4, .5, 1.1, '', 'E'), ('8900', 2.0, 1.3, .5, 1, '', 'E'), ('42299', 3.0, 1.5, .45, 1.1, '', 'E'),
    # F · organisateurs, assos, établissements, gratuit et illimité 19,5 - 24,4 s
    ('832', 2.8, 1.15, .5, 1, 'Organisateurs', 'F'), ('4588', 3.0, .6, .5, 1, 'Assos', 'F'),
    ('4295', 6.0, .45, .45, 1, 'Établissements', 'F'), ('4043', 4.0, .4, .4, 1, 'Établissements', 'F'),
    ('834', .3, 2.3, .4, 1.2, '', 'H'),
    # G · le public est là, puis MaCity 24,4 - 30 s
    ('48509', 3.0, .9, .5, 1, '', 'G'), ('14088', 4.0, .85, .5, 1, '', 'G'), ('4064', 2.0, 3.85, .5, 1, '', 'Z'),
]
VERT = {'49878', '40654', '40746'}
ins, fl, cuts, t, f0 = [], [], [], 0.0, 0
for i, (src, ss, d, x, slow, lab, seq) in enumerate(SH):
    t += d; f1 = round(t * FPS); nf = f1 - f0
    ins += ['-ss', str(ss), '-i', f'rushes/{src}.mp4']
    v = f'[{i}:v]setpts={slow}*PTS,fps={FPS},'
    if src in VERT: v += 'scale=1080:1920:flags=lanczos'
    else: v += f'scale=-2:1920:flags=lanczos,crop=1080:1920:(iw-1080)*{x}:0'
    fl.append(f'{v},trim=end_frame={nf},setpts=PTS-STARTPTS,format=yuvj420p,setsar=1[v{i}]')
    cuts.append({'t0': f0 / FPS, 't1': f1 / FPS, 'src': src, 'lab': lab, 'seq': seq})
    f0 = f1
fl.append(''.join(f'[v{i}]' for i in range(len(SH))) + f'concat=n={len(SH)}:v=1:a=0[out]')
open('bg_cmd.sh', 'w').write('mkdir -p bgframes\nffmpeg -nostdin -v error -y ' + ' '.join(shlex.quote(a) for a in ins)
                             + ' -filter_complex ' + shlex.quote(';'.join(fl)) + ' -map "[out]" -q:v 2 bgframes/f%04d.jpg\n')
P = {'dur': f0 / FPS, 'cuts': cuts}
json.dump(P, open('plan.json', 'w'), indent=0)
open('plan.js', 'w').write('window.PLAN = ' + json.dumps(P) + ';\n')
print('durée', f0 / FPS, 'plans', len(SH))
