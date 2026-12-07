"""Fond vertical 1080x1920 de la pub Feel Good : une liste de plans (rush, début, durée, recadrage, vitesse).
Écrit bg_cmd.sh (ffmpeg -> bgframes/f%04d.jpg) et plan.json (coupes + étiquettes, lus par feelgood.html et audio.py)."""
import json, shlex
FPS = 30
# (rush, début dans le rush, durée en s, recadrage horizontal 0..1, ralenti, étiquette, séquence)
SH = [
    # A · accroche 0 - 3 s : décembre, la pression (coupes 0,375 s)
    ('39825', 2.0, .375, .68, 1, '', 'A'), ('4401', 3.0, .375, .5, 1, '', 'A'),
    ('5601', 2.0, .375, .43, 1, '', 'A'), ('39825', 6.4, .375, .68, 1, '', 'A'),
    ('46530', 8.0, .375, .35, 1, '', 'A'), ('25592', 3.0, .375, .35, 1, '', 'A'),
    ('4401', 12.0, .375, .3, 1, '', 'A'), ('39825', 9.6, .375, .68, 1, '', 'A'),
    # B · ralentir 3 - 5,6 s
    ('48919', 4.0, 1.2, .87, 1.6, '', 'B'), ('42904', 8.0, 1.4, .88, 1.5, '', 'B'),
    # C · les cours 5,6 - 10,6 s
    ('43736', 2.0, .5, .65, 1, 'Yoga', 'C'), ('48561', 3.0, .5, .43, 1, 'Pilates', 'C'),
    ('49576', 8.0, .5, .5, 1, 'Qi Gong', 'C'), ('16117', 6.0, .5, .5, 1, 'Zumba', 'C'),
    ('43462', 8.0, .5, .16, 1, 'Barre Sculpt', 'C'), ('52104', 5.0, .5, .43, 1, 'Postural Ball', 'C'),
    ('36541', 4.0, .5, .57, 1, "Let's Dance", 'C'), ('43721', 3.0, .5, .85, 1, 'Yoga Flow', 'C'),
    ('45765', 1.5, .5, .45, 1, 'Pilates Active', 'C'), ('33058', 4.0, .5, .43, 1, 'Yin Nidra', 'C'),
    # D · Zumba BOUM fluo 10,6 - 14,6 s (coupes 0,4 s)
    ('50433', 1.0, .4, .5, 1, '', 'D'), ('49983', 2.0, .4, .35, 1, '', 'D'),
    ('33904', 5.0, .4, .43, 1, '', 'D'), ('867', 6.1, .4, .65, 1, '', 'D'),
    ('50435', 4.0, .4, .5, 1, '', 'D'), ('49983', 6.0, .4, .4, 1, '', 'D'),
    ('867', 18.3, .4, .43, 1, '', 'D'), ('50433', 4.5, .4, .5, 1, '', 'D'),
    ('50438', 4.0, .4, .5, 1, '', 'D'), ('50435', 9.0, .4, .5, 1, '', 'D'),
    # E · soins 14,6 - 17 s
    ('52147', 2.0, .5, .43, 1, '', 'E'), ('14781', 8.0, .5, .5, 1, '', 'E'),
    ('36550', 3.0, .5, .38, 1, '', 'E'), ('14781', 15.0, .45, .3, 1, '', 'E'),
    ('9267', 5.0, .45, .5, 1, '', 'E'),
    # F · révélation 17 - 20 s
    ('4840', 5.0, 1.5, .5, 1.3, '', 'F'), ('46692', 6.0, 1.5, .5, 1.3, '', 'F'),
    # G · infos + fin 20 - 26 s (fond flouté par le HTML)
    ('43733', 2.0, 6.0, .45, 1.4, '', 'G'),
]
VERT = {'50433', '50435', '50438', '42230', '32631', '32635'}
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
