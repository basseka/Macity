"""Calage voix off (Henri +6 %, -4 Hz, doux) : écrit voix/cues.json puis l'injecte dans bateaux.html."""
import json, re
d = {k: float(v) for k, v, *_ in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [('a1', .35), ('a2', .3), ('a3', .35), ('b1', .75), ('b2', .35), ('b3', .35),
        ('c0', .8), ('c1', .3), ('c2', .3), ('c3', .3), ('d1', .75), ('e1', .75)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 3.0, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('bateaux.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('bateaux.html', 'w').write(h)
print(json.dumps(cue))
