"""Calage voix off (Denise +15 %, accroche + énigme) : place chaque phrase, écrit voix/cues.json et l'injecte dans gmplt.html."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [("a1", .15), ("c1", .55), ("d1", .3), ("e1", .3), ("g1", .45), ("g2", .5), ("b1", .45), ("f1", .3), ("h1", .35)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue["DUR"] = round(t + 2.3, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('gmplt.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('gmplt.html', 'w').write(h)
print(json.dumps(cue))
