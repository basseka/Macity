"""Calage voix off (Henri +8 %) : place chaque phrase, écrit voix/cues.json et l'injecte dans tuto.html."""
import json, re
d = {k: float(v) for k, v, *_ in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [  # (id, pause avant, en s) : pauses longues = temps des gestes à l'écran
 ('a1', .25), ('a2', .45), ('b1', .9), ('b2', 1.0), ('c1', 1.3), ('c2', .3), ('d1', 1.5), ('d2', .7),
 ('e1', 1.2), ('e2', 1.2), ('f1', 1.0), ('f2', .3), ('f3', 1.0), ('g1', 1.0), ('g2', 1.2),
 ('h1', 1.5), ('h2', 1.4), ('h3', .6), ('i1', 1.5), ('i2', .6), ('i3', .9), ('j1', 1.3),
]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.6, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('tuto.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('tuto.html', 'w').write(h)
print(json.dumps(cue))
