"""Raccourcit automatiquement les pauses de plus de MAXP s (copie d'origine en *_raw.wav), réécrit durs.tsv et mots.json (début de chaque segment parlé)."""
import subprocess, os, re, json
MAXP = {'g1': .45}; DEF = .26
mots = {}; out = []
for l in open('lignes.tsv'):
    k = l.split('\t')[0]; raw = f'{k}_raw.wav'
    if not os.path.exists(raw): os.rename(f'{k}.wav', raw)
    log = subprocess.run(['ffmpeg', '-nostdin', '-i', raw, '-af', 'silencedetect=n=-38dB:d=0.12', '-f', 'null', '-'], capture_output=True, text=True).stderr
    st = [float(x) for x in re.findall(r'silence_start: ([\d.]+)', log)]; en = [float(x) for x in re.findall(r'silence_end: ([\d.]+)', log)]
    mp = MAXP.get(k, DEF); cuts = []
    for s, e in zip(st, en):
        if e - s > mp: m = (s + e)/2; cuts.append((m - (e - s - mp)/2, m + (e - s - mp)/2))
    if cuts:
        cond = '+'.join(f'between(t,{a:.3f},{b:.3f})' for a, b in cuts)
        subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-i', raw, '-af', f"aselect='not({cond})',asetpts=N/SR/TB", '-y', f'{k}.wav'], check=True)
    else: subprocess.run(['cp', raw, f'{k}.wav'])
    # débuts des segments parlés dans le fichier raccourci
    starts = [0.]
    for s, e in zip(st, en):
        sh = sum(b - a for a, b in cuts if b <= e + 1e-6)
        starts.append(round(e - sh, 3))
    mots[k] = starts
    d = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{k}.wav'], capture_output=True, text=True).stdout.strip()
    out.append(f'{k}\t{d}')
open('durs.tsv', 'w').write('\n'.join(out) + '\n'); json.dump(mots, open('mots.json', 'w'))
print('\n'.join(out)); print(json.dumps(mots))
