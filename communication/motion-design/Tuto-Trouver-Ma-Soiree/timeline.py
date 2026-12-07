"""Calage voix off (Henri +8 %) : place chaque phrase, écrit voix/cues.json et l'injecte dans tuto.html."""
import json, re
d = {k: float(v) for k, v, *_ in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [  # (id, pause avant, en s) : pauses longues = temps des gestes à l'écran
 ('a1', .2), ('a2', .4),
 ('b1', .9), ('b2', 1.1), ('b3', .5),
 ('c1', 1.3), ('c2', 1.1), ('c3', .9), ('c4', 1.1), ('c5', 1.5),
 ('d1', 1.4), ('d2', .9), ('d3', 1.0), ('d4', 2.4),
 ('e1', 1.6),
]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.4, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('tuto.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('tuto.html', 'w').write(h)
print(json.dumps(cue))
