"""Calage voix off (Denise +12 %) : place chaque phrase, écrit voix/cues.json et l'injecte dans cesoir.html."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [('v1', .35), ('v2', -.25), ('v3', -.05), ('v4', .1), ('v5', .55), ('v6', .25), ('v7', .45)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.6, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('cesoir.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('cesoir.html', 'w').write(h)
print(json.dumps(cue))
