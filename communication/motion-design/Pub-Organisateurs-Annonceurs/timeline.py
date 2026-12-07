"""Calage voix off (Denise +5 %, accroche + énigme) : place chaque phrase, écrit voix/cues.json,
injecte les temps (CUES) et les débuts de segments parlés (MOTS, voir voix/trim.py) dans pub.html."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
mots = json.load(open('voix/mots.json'))
plan = [("a1", .1), ("c1", .3), ("d1", .35), ("e1", .3), ("f1", .3), ("b1", .55), ("g1", .35), ("g2", .45), ("h1", .4)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.1, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('pub.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
h = re.sub(r'/\*MOTS\*/.*?/\*ENDM\*/', '/*MOTS*/' + json.dumps(mots) + '/*ENDM*/', h, flags=re.S)
open('pub.html', 'w').write(h)
print(json.dumps(cue))
