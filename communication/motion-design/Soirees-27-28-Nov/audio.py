"""Musique « Soirées du week-end » : électro / EDM synthétisée, libre de droits, 140 BPM,
calée sur la séquence de soirees.html (intro en montée, drop sur chaque jour, impact à chaque carte).
Sortie : music.wav"""
import numpy as np, wave, json, sys
SR = 44100; BPM = 140; BEAT = 60/BPM; LEAD = .3
SEQ = json.load(open('data/seq.json')); DUR = SEQ['DUR']; N = int(SR*DUR)
rng = np.random.default_rng(11); mix = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(sig, t0, g=1.):
    i = int(t0*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: mix[i:i+n] += g*sig[:n]
def kick():
    n = int(.3*SR); x = np.arange(n)/SR
    return np.tanh(2.2*np.sin(2*np.pi*np.cumsum(45 + 200*np.exp(-x*38))/SR))*np.exp(-x/.16)
def hat(d=.05):
    n = int(d*SR); x = np.arange(n)/SR; z = np.diff(np.concatenate([[0], rng.standard_normal(n)]))
    return np.diff(np.concatenate([[0], z]))*np.exp(-x/(d/3))*.5
def clap():
    n = int(.22*SR); x = np.arange(n)/SR; z = rng.standard_normal(n); z = np.diff(np.concatenate([[0], z]))
    env = np.exp(-x/.07) + .6*np.exp(-np.maximum(0, x-.012)/.01)*(x > .012) + .5*np.exp(-np.maximum(0, x-.024)/.01)*(x > .024)
    return z*env*.6
def saw(f, n):
    ph = (f*np.arange(n)/SR) % 1; return 2*ph - 1
def supersaw(ms, dur, g=1., cut=.0):
    n = int(dur*SR); x = np.arange(n)/SR; s = np.zeros(n)
    for m in ms:
        for dt in (-.012, -.005, 0, .005, .012): s += saw(hz(m)*(1+dt), n)
    s /= len(ms)*5
    k = max(1, int(6 + 30*(1 - cut))); s = np.convolve(s, np.ones(k)/k, 'same')
    return g*s*np.minimum(1, x/.005)*np.exp(-x/(dur*.6))
def bass(m, dur):
    n = int(dur*SR); x = np.arange(n)/SR
    s = np.sign(np.sin(2*np.pi*hz(m)*x))*.5 + np.sin(2*np.pi*hz(m)*x)
    s = np.convolve(s, np.ones(18)/18, 'same')
    return s*np.minimum(1, x/.004)*np.minimum(1, (dur-x)/.01)*.5
def riser(dur):
    n = int(dur*SR); x = np.arange(n)/SR; k = x/dur
    no = rng.standard_normal(n); no = np.diff(np.concatenate([[0], no]))
    sw = saw(1, n)*0; f = 200 + 3000*k**2; sw = np.sin(2*np.pi*np.cumsum(f)/SR)
    return (no*.35 + sw*.25)*k**2
def impact():
    n = int(1.6*SR); x = np.arange(n)/SR
    boom = np.sin(2*np.pi*np.cumsum(30 + 90*np.exp(-x*8))/SR)*np.exp(-x/.5)
    no = rng.standard_normal(n); no = np.convolve(no, np.ones(6)/6, 'same')*np.exp(-x/.4)*.35
    return boom + no
CH = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]   # Am F C G
RT = [33, 29, 36, 31]
tb = lambda b: LEAD + b*BEAT
total_beats = int((DUR - LEAD)/BEAT)
intro_end = SEQ['events'][1]['b']    # début du jour 1 (drop)
outro_b = SEQ['events'][-1]['b']
day_bs = [e['b'] for e in SEQ['events'] if e['type'] == 'day']
for b in range(total_beats):
    t = tb(b); bar = b//4; ch = CH[bar % 4]; rt = RT[bar % 4]
    if b < intro_end:
        # intro : accords filtrés qui s'ouvrent + roulement de caisse claire qui accélère
        if b % 2 == 0: add(supersaw(ch, BEAT*2, .35, cut=b/intro_end), t)
        sub = 1 if b < 4 else 2 if b < 6 else 4
        for q in range(sub): add(clap(), t + q*BEAT/sub, .25 + .5*b/intro_end)
        continue
    if b >= outro_b + 8: break
    # avant chaque jour (sauf le premier) : 2 temps de coupure + riser
    if any(db - 2 <= b < db for db in day_bs[1:]): continue
    add(kick(), t, .9)
    add(hat(), t + BEAT/2, .5); add(hat(.03), t + BEAT/4, .2); add(hat(.03), t + 3*BEAT/4, .2)
    if b % 2 == 1: add(clap(), t, .6)
    add(bass(rt + (12 if b % 2 else 0), BEAT/2*.9), t + BEAT/2)
    # stabs de supersaw sur le motif 1 . . 1 . . 1 .
    for off in (0, .75, 1.5) if b % 2 == 0 else ():
        add(supersaw(ch, BEAT*.6, .32, cut=1), t + off*BEAT)
    # mélodie lead (arpège aigu) après le premier drop
    m = [ch[0]+24, ch[1]+24, ch[2]+24, ch[1]+24][b % 4]
    n = int(BEAT/2*SR); x = np.arange(n)/SR
    add(np.sign(np.sin(2*np.pi*hz(m)*x))*np.exp(-x/.12)*.07, t)
# montées et impacts
add(riser(intro_end*BEAT*.5), tb(intro_end) - intro_end*BEAT*.5, .5)
for db in day_bs: add(impact(), tb(db), .9)
for db in day_bs[1:]: add(riser(2*BEAT), tb(db) - 2*BEAT, .7)
add(impact(), tb(outro_b + 2), .7)
# whoosh à chaque carte
for t0 in SEQ['cards']:
    n = int(.25*SR); x = np.arange(n)/SR; no = np.diff(np.concatenate([[0], rng.standard_normal(n)]))
    add(no*np.sin(np.pi*x/.25)**2*.12, t0 - .12)
# accord final
add(supersaw((57, 64, 69, 72), 2.5, .45, cut=1), tb(outro_b + 8))
add(impact(), tb(outro_b + 8), .6)
t = np.arange(N)/SR
mix *= np.minimum(1, (DUR - t)/.5)
# compression douce
mix = np.tanh(mix/np.max(np.abs(mix))*2.2)
mix = mix/np.max(np.abs(mix))*.93
w = wave.open('music.wav', 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((mix*32767).astype(np.int16).tobytes()); w.close()
print('ok', DUR)
