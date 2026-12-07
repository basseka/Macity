"""Calage voix off (Denise +14 %) : place chaque phrase, écrit voix/cues.json et l'injecte dans tuto.html."""
import json, re
d = {k: float(v) for k, v, *_ in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [('a1', .15), ('a2', .3), ('b1', .55), ('c1', .7), ('c2', .3), ('d1', .7), ('d2', .45), ('d3', .45), ('e1', .7), ('e2', .45)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.0, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('tuto.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('tuto.html', 'w').write(h)
print(json.dumps(cue))
