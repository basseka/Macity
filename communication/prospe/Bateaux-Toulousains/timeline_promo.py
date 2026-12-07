"""Calage voix off de la promo (Henri +8 %, -4 Hz, doux) : écrit voix_promo/cues.json puis l'injecte dans promo.html."""
import json, re
d = {k: float(v) for k, v, *_ in (l.split('\t') for l in open('voix_promo/durs.tsv').read().split('\n') if l)}
plan = [('a1', .3), ('a2', .45), ('a3', .35), ('a4', .35), ('a5', .45), ('a6', .4), ('a7', .45)]
t = 0; cue = {}
for k, gap in plan:
    t += gap; cue[k] = round(t, 3); cue[k + '_end'] = round(t + d[k], 3); t += d[k]
cue['DUR'] = round(t + 3.2, 2)
json.dump(cue, open('voix_promo/cues.json', 'w'), indent=1)
h = open('promo.html').read()
h = re.sub(r'/\*CUES\*/.*?/\*END\*/', '/*CUES*/' + json.dumps(cue) + '/*END*/', h, flags=re.S)
open('promo.html', 'w').write(h)
print(json.dumps(cue))
