"""Calage voix off (Denise +10 %) : place chaque phrase, écrit voix/cues.json et l'injecte dans lpa.html."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [('a1', .3), ('a2', -.75), ('b1', -.6), ('c1', -.4), ('d1', -.5), ('e1', -.5), ('f1', -.6), ('g1', -.5), ('h1', -.4)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.4, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('lpa.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('lpa.html', 'w').write(h)
print(json.dumps(cue))
