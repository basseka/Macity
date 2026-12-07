"""Fond vertical coupé sur les temps de « idek » (80 BPM, 1er temps à 0,295 s). Écrit bg_cmd.sh et bg_plan.json."""
import json, shlex
BEAT0, BEAT, FPS = 0.295, 0.75, 30
T2 = 'rushes/TEASER-PAYSAGE-PAGE-D_ACCUEIL-2_1.mp4'; T1 = 'rushes/TEASER-PAYSAGE-PAGE-D_ACCUEIL-1-2-1.mp4'
FP = 'rushes/ETOILEFPVHORIZONTAL_4.webm'; ST = 'rushes/story_2911.mp4'
# (source, début dans la source, nb de temps, recadrage horizontal 0..1)
SH = [(FP, .2, 2, .5), (FP, 3.0, 2, .45),                        # 0-4 intro
      ('clip:4066', 0, 2, .5), (T2, .3, 2, .62),                   # 4-8
      (ST, .3, 6, .5),                                             # 8-14 story 1
      (T2, 9.0, 8, .42),                                           # 14-22 rafale photos (couvert)
      (T2, 7.1, 1, .55), ('clip:50998', 0, 1, .5), (T2, 14.0, 1, .5),
      (T1, 19.2, 1, .95), (T2, 12.0, 1, .62), (T1, 29.4, 1, .5),   # 22-28 montage
      (ST, 6.6, 4, .5),                                            # 28-32 story 2
      (T1, 27.2, 8, .5),                                           # 32-40 mur de photos (couvert)
      (T2, 16.0, 4, .5),                                           # 40-44 affiche
      ('clip:4353', 0, 6, .5)]                                     # 44-50 fin
bounds = [0]; b = 0
for s in SH: b += s[2]; bounds.append(round((BEAT0 + b * BEAT) * FPS))
bounds[-1] += 9
ins, fl, story = [], [], []
for i, (src, ss, nb, x) in enumerate(SH):
    nf = bounds[i + 1] - bounds[i]
    if src.startswith('clip:'):
        ins += ['-framerate', '15', '-stream_loop', '-1', '-i', f'clip/{src[5:]}/%04d.jpg']
        v = f'[{i}:v]fps=30,scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920'
    elif src == ST:
        ins += ['-ss', str(ss), '-i', src]
        v = f'[{i}:v]fps=30,scale=1080:1920:flags=lanczos,unsharp=5:5:0.5'
        story.append({'t0': bounds[i] / FPS, 't1': bounds[i + 1] / FPS, 'ss': ss})
    else:
        ins += ['-ss', str(ss), '-i', src]
        v = f'[{i}:v]fps=30,scale=-2:1920:flags=lanczos,crop=1080:1920:(iw-1080)*{x}:0'
        if src in (T1, FP): v += ',unsharp=5:5:0.6'
    fl.append(f'{v},trim=end_frame={nf},setpts=PTS-STARTPTS,eq=contrast=1.06:saturation=1.12,format=yuvj420p,setsar=1[v{i}]')
fl.append(''.join(f'[v{i}]' for i in range(len(SH))) + f'concat=n={len(SH)}:v=1:a=0[out]')
open('bg_cmd.sh', 'w').write('ffmpeg -nostdin -v error -y ' + ' '.join(shlex.quote(a) for a in ins) + ' -filter_complex ' + shlex.quote(';'.join(fl)) + ' -map "[out]" -q:v 2 bgframes/f%04d.jpg\n')
json.dump({'bounds': bounds, 'story': story}, open('bg_plan.json', 'w'))
print('temps', b, 'images', bounds[-1], story)
