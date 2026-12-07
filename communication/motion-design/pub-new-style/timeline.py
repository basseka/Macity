"""Calage voix off (Denise -12 %, -6 Hz) : place chaque phrase sur la grille 120 BPM, écrit voix/cues.json et l'injecte dans pub.html."""
import json, re
d = {l.split('\t')[0]: float(l.split('\t')[1]) for l in open('voix/durs.tsv').read().split('\n') if l}
plan = {'v1': .30, 'v2': 2.05, 'v3': 10.12, 'v4': 12.20, 'v5': 14.05}   # instants absolus (s)
cue = {}
for k, t in plan.items():
    cue[k] = t; cue[k + '_end'] = round(t + d[k], 3)
cue['DUR'] = 21.0
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('pub.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('pub.html', 'w').write(h)
print(json.dumps(cue))
