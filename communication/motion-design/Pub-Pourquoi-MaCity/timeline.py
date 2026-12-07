"""Assemble pub.html (pub_src.html + CSS/symboles/fonctions communs repris de la pub organisateurs),
place chaque phrase de la voix off (Denise +15 %), écrit voix/cues.json et injecte CUES et MOTS."""
import json, re
d = {k: float(v) for k, v in (l.split('\t') for l in open('voix/durs.tsv').read().split('\n') if l)}
mots = json.load(open('voix/mots.json'))
plan = [("a1", .08), ("c1", .25), ("d1", .3), ("e1", .35), ("f1", .35), ("b1", .35), ("g1", .35), ("g2", .35), ("h1", .35)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 2.0, 2)
json.dump(cue, open('voix/cues.json', 'w'), indent=1)
h = open('pub_src.html').read()
for k in ('CSS', 'DEFS', 'HELPERS'): h = h.replace('{{' + k + '}}', open(f'_{k.lower()}.txt').read())
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
h = re.sub(r'/\*MOTS\*/.*?/\*ENDM\*/', '/*MOTS*/' + json.dumps(mots) + '/*ENDM*/', h, flags=re.S)
open('pub.html', 'w').write(h)
print(json.dumps(cue))
