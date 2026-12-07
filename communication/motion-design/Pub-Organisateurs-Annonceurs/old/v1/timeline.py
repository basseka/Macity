"""Calage voix off (Denise +12 %, accroche + énigme) : place chaque phrase, écrit voix/cues.json et l'injecte dans pub.html."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [("a1", .1), ("c1", .35), ("d1", .4), ("e1", .3), ("f1", .3), ("b1", .75), ("g1", .35), ("g2", .55), ("h1", .5)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.3, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('pub.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('pub.html', 'w').write(h)
print(json.dumps(cue))
