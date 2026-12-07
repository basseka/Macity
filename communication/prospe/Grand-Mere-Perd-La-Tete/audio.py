"""Bande son « Grand-mère perd la tête » version pétillante : pop sautillante 4/4 à 124 BPM,
glockenspiel, boîte à musique, basse pizz rebondie, claps et shaker, libre de droits.
Accroche : « boing » + coup d'orchestre à 0 s. Énigme : la musique se suspend sur « tu as deviné ? »
(tic-tac + montée), révélation : cymbale + accord + pop sur le titre. Voix off calée par timeline.py.
Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
SC = [V[k] - .3 for k in ('c1', 'd1', 'e1', 'b1', 'f1', 'h1')]
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
rng = np.random.default_rng(5); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def env(n, a, r):
    x = np.arange(n)/SR; return np.minimum(1, x/a)*np.exp(-x/r), x
def glock(m, dur=1.2, g=1.):     # glockenspiel : partiels inharmoniques brillants
    n = int(dur*SR); e, x = env(n, .001, .5); f = hz(m)
    return g*e*(np.sin(2*np.pi*f*x) + .5*np.sin(2*np.pi*f*2.76*x)*np.exp(-x/.12) + .25*np.sin(2*np.pi*f*5.4*x)*np.exp(-x/.04))
def mbox(m, dur=.5, g=1.):
    n = int(dur*SR); e, x = env(n, .002, .25); f = hz(m)
    return g*e*(np.sin(2*np.pi*f*x) + .3*np.sin(2*np.pi*f*3*x)*np.exp(-x/.05))
def pizz(m, dur=.35, g=1.):
    n = int(dur*SR); e, x = env(n, .003, .12); f = hz(m)
    return g*e*(np.sin(2*np.pi*f*x) + .45*np.sin(4*np.pi*f*x)*np.exp(-x/.04))
def uke(m, dur=.4, g=1.):        # pluck type ukulélé (Karplus-Strong simplifié)
    n = int(dur*SR); p = max(2, int(SR/hz(m))); buf = rng.uniform(-1, 1, p); out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]; buf[i % p] = .5*(buf[i % p] + buf[(i+1) % p])*.996
    return g*out
def noise(dur, lp=1):
    n = int(dur*SR); s = rng.standard_normal(n)
    return np.convolve(s, np.ones(lp)/lp, 'same') if lp > 1 else s
def clap(g=1.):
    n = int(.18*SR); x = np.arange(n)/SR; s = noise(.18)*np.exp(-x/.035)
    for dl in (.008, .016): s[int(dl*SR):] += .7*s[:-int(dl*SR)]*np.exp(-x[int(dl*SR):]/.03)
    return g*s*.4
def shaker(g=1.):
    n = int(.07*SR); x = np.arange(n)/SR; s = noise(.07)
    s = s - np.convolve(s, np.ones(6)/6, 'same')
    return g*s*np.sin(np.pi*x/.07)**2
def kick(g=1.):
    n = int(.25*SR); x = np.arange(n)/SR
    return g*np.sin(2*np.pi*np.cumsum(50 + 110*np.exp(-x*30))/SR)*np.exp(-x/.09)
def cymbal(g=1.):
    n = int(2.2*SR); x = np.arange(n)/SR; s = noise(2.2)
    s = s - np.convolve(s, np.ones(4)/4, 'same')
    return g*s*np.exp(-x/.6)*np.minimum(1, x/.003)
def pad(m, dur, g=1.):
    n = int(dur*SR); x = np.arange(n)/SR; f = hz(m)
    s = sum(np.sin(2*np.pi*f*(1 + d)*x) for d in (-.004, 0, .004))/3
    return g*s*np.minimum(1, x/.15)*np.minimum(1, np.maximum(0, dur - x)/.3)
BPM = 124; beat = 60/BPM; bar = 4*beat
CH = [(60, 64, 67), (55, 59, 62), (57, 60, 64), (53, 57, 60)]     # C G Am F
ROOT = [36, 43, 45, 41]
G1, G2, H = V['g1'], V['g2'], V['h1']
SUSP0, SUSP1 = G1 - .35, G2 - .05          # musique suspendue pendant l'énigme
STOP = DUR - 1.6
T0 = .0
b = 0
while T0 + b*bar < STOP:
    ci = b % 4; ch = CH[ci]; tb = T0 + b*bar
    for q in range(8):                     # croches
        tt = tb + q*beat/2
        if SUSP0 <= tt < SUSP1 or tt >= STOP: continue
        if q % 2 == 0: add(mus, pizz(ROOT[ci] + (12 if q in (2, 6) else 0), .3, .5), tt)
        if q in (0, 4): add(mus, kick(.55), tt)
        if q in (2, 6): add(mus, clap(.8), tt)
        add(mus, shaker(.12 if q % 2 else .07), tt)
        if q in (1, 3, 5, 7): add(mus, uke(ch[q % 3] + 12, .35, .09) + uke(ch[(q+1) % 3] + 12, .35, .07), tt)
    if not (SUSP0 <= tb < SUSP1): add(mus, pad(ch[0] + 12, bar, .02) + pad(ch[2] + 12, bar, .015), tb)
    b += 1
# mélodie glockenspiel (2 mesures, en boucle), sautillante
MEL = [(0, 79), (.5, 84), (1, 83), (1.5, 79), (2, 76), (3, 79), (3.5, 76), (4, 74), (4.5, 79), (5, 77), (6, 76), (6.5, 74), (7, 72)]
r = 0; L = 2*bar
while r*L < STOP:
    for off, m in MEL:
        tt = r*L + off*beat
        if .3 <= tt < STOP - .3 and not (SUSP0 <= tt < SUSP1): add(mus, glock(m, 1.0, .1), tt)
    r += 1
# ACCROCHE : « boing » + coup d'orchestre à 0 s
n = int(.6*SR); x = np.arange(n)/SR
boing = np.sin(2*np.pi*np.cumsum(220 + 140*np.sin(2*np.pi*9*x)*np.exp(-x*4) + 200*np.exp(-x*8))/SR)*np.exp(-x/.25)
add(fx, .35*boing, .02)
for m in (48, 60, 64, 67, 72): add(fx, pizz(m, .5, .25), .0)
add(fx, cymbal(.12), .0)
# petit « ?! » sur la secousse
for j, m in enumerate((84, 91)): add(fx, glock(m, .8, .12), V['a1'] + 1.3 + j*.08)
# ÉNIGME : tic-tac + montée vers la révélation
k = 0
while SUSP0 + k*beat/2 < SUSP1 - .1:
    add(fx, mbox(96 if k % 2 == 0 else 91, .1, .1), SUSP0 + k*beat/2); k += 1
rl = SUSP1 - SUSP0; n = int(rl*SR); x = np.arange(n)/SR
riser = np.sin(2*np.pi*np.cumsum(300 + 900*(x/rl)**2)/SR)*(x/rl)**2*.06 + noise(rl, 3)*(x/rl)**3*.08
add(fx, riser, SUSP0)
# RÉVÉLATION : cymbale + accord + pop + arpège
def popb():
    n = int(.08*SR); x = np.arange(n)/SR
    return .35*np.sin(2*np.pi*np.cumsum(700 + 900*np.exp(-x*60))/SR)*np.exp(-x/.02)
add(fx, popb(), SUSP1); add(fx, cymbal(.28), SUSP1); add(fx, kick(.8), SUSP1)
for m in (48, 60, 64, 67, 72, 76): add(fx, pizz(m, .6, .22), SUSP1)
for j, m in enumerate((72, 76, 79, 84, 88, 91)): add(fx, glock(m, 1.2, .09), SUSP1 + .05 + j*.06)
# transitions : glissando de glockenspiel
for s in SC:
    for j, m in enumerate((84, 88, 91, 96)): add(fx, glock(m, .6, .04), s - .2 + j*.045)
# pops sur les apparitions
for tt in [V['d1'] + x for x in (-.05, .7, 1.4)] + [V['e1'] + x for x in (1.65, 2.3, 3.0)] + [V['f1'] + x for x in (1.25, 1.9, 3.15)] + [V['b1'] - .05, V['b1'] + 2.9, V['c1'] + 1.75]:
    add(fx, popb(), tt)
# CTA : confettis
add(fx, popb(), H + 1.4); add(fx, cymbal(.15), H + 1.4)
for j, m in enumerate((79, 84, 88)): add(fx, glock(m, 1., .08), H + 1.45 + j*.07)
# fin : accord tenu
for j, m in enumerate((72, 76, 79, 84, 88)): add(mus, glock(m, 2, .09), STOP + j*.08)
add(mus, pad(60, 1.6, .05) + pad(64, 1.6, .04), STOP)
t = np.arange(N)/SR
voice = np.zeros(N)
for kk in [kk for kk in V if not kk.endswith('_end') and kk != 'DUR']:
    a = rd(f'voix/{kk}.wav'); i = int(V[kk]*SR); voice[i:i+len(a)] += a[:N-i]
fade = np.minimum(1, (DUR - t)/.6)*np.minimum(1, t/.005)
ve = np.convolve(np.abs(voice), np.ones(2205)/2205, 'same')
duck = 1 - .5*np.clip(ve/.05, 0, 1)
def rev(x):
    y = x.copy()
    for dl, g in ((.029, .22), (.047, .18), (.083, .12), (.131, .08)): y[int(dl*SR):] += g*x[:-int(dl*SR)]
    return y
def out(name, sig):
    sig = sig/np.max(np.abs(sig))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
m = rev(mus + fx)
out('music.wav', m*fade)
out('audio_voix.wav', (.34*m/np.max(np.abs(m))*duck + voice)*fade)
out('audio_voix_seule.wav', voice*fade)
print('ok', DUR)
