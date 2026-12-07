"""Raccourcit les longues pauses des phrases (copie d'origine gardée en *_raw.wav), puis réécrit durs.tsv."""
import subprocess, os
CUTS = {'a1': [(.5, 1.0), (3.5, 4.05)], 'd1': [(2.75, 3.3), (4.78, 5.3)], 'e1': [(2.13, 2.68)],
        'f1': [(2.3, 2.8)], 'g1': [(1.95, 2.4), (4.2, 4.5)], 'h1': [(2.23, 2.75)]}
for k, cuts in CUTS.items():
    raw = f'{k}_raw.wav'
    if not os.path.exists(raw): os.rename(f'{k}.wav', raw)
    cond = '+'.join(f'between(t,{a},{b})' for a, b in cuts)
    subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-i', raw, '-af', f"aselect='not({cond})',asetpts=N/SR/TB", '-y', f'{k}.wav'], check=True)
out = []
for l in open('lignes.tsv'):
    k = l.split('\t')[0]
    d = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{k}.wav'], capture_output=True, text=True).stdout.strip()
    out.append(f'{k}\t{d}')
open('durs.tsv', 'w').write('\n'.join(out) + '\n'); print('\n'.join(out))
