"""Calage du dialogue Henri/Denise : place chaque réplique, écrit voix/cues.json et l'injecte dans pub.html."""
import json, re
d = {k: float(v) for k, v, *_ in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [('h1', .2), ('h2', .3), ('h3', .25), ('m1', .5), ('o1', .55), ('s1', .55), ('n1', .55), ('p1', .55), ('f1', .6), ('f2', .35)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.2, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('pub.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('pub.html', 'w').write(h)
print(json.dumps(cue))
