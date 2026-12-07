"""Calage voix off (Denise +12 %, accroche + énigme) : place chaque phrase, écrit voix/cues.json et l'injecte dans tgs.html."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
plan = [("a1", .1), ("c1", .35), ("d1", .3), ("e1", .3), ("g1", .4), ("g2", .45), ("b1", .35), ("f1", .3), ("h1", .35)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.4, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('tgs.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('tgs.html', 'w').write(h)
print(json.dumps(cue))
