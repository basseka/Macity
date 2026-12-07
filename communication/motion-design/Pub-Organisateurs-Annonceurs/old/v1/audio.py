"""Bande son « MaCity organisateurs et annonceurs » : house synthétisée 122 BPM, libre de droits.
Accroche : impact à 0 s, groove plein. Salle vide (« Et ton événement ? ») : la musique se coupe, tic-tac + battement.
Retour du groove sur « Tu organises ». Énigme : suspension (tic-tac + montée) jusqu'au logo MaCity, impact + accord.
Voix off calée par timeline.py. Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
a, c, d, e, f, b, g1, g2, h = (V[k] for k in ('a1', 'c1', 'd1', 'e1', 'f1', 'b1', 'g1', 'g2', 'h1'))
SC = [c - .15, d - .15, e - .15, f - .15, b - .15, g1 - .15, h - .2]
EMPTY = a + 3.05                       # salle vide : coupure
BACK = d - .15                         # retour du groove
Q0, Q1 = g1 + 4.0, g2 + .7             # énigme suspendue jusqu'au logo
STOP = DUR - 1.8
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
rng = np.random.default_rng(11); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def lp(s, k):
    return np.convolve(s, np.ones(k)/k, 'same') if k > 1 else s
def saw(m, dur, g=1., det=(-.006, 0, .006), cut=6, a=.005, r=.25):
    n = int(dur*SR); x = np.arange(n)/SR
    s = sum(2*((hz(m)*(1+dd)*x) % 1) - 1 for dd in det)/len(det)
    env = np.minimum(1, x/a)*np.exp(-x/r)*np.minimum(1, (dur - x)/.02)
    return g*lp(s, cut)*env
def sine(m, dur, g=1., a=.005, r=.3):
    n = int(dur*SR); x = np.arange(n)/SR
    return g*np.sin(2*np.pi*hz(m)*x)*np.minimum(1, x/a)*np.exp(-x/r)*np.minimum(1, (dur - x)/.02)
def kick(g=1.):
    n = int(.3*SR); x = np.arange(n)/SR
    return g*np.sin(2*np.pi*np.cumsum(45 + 150*np.exp(-x*32))/SR)*np.exp(-x/.14)
def noise(dur):
    return rng.standard_normal(int(dur*SR))
def hat(g=1., dur=.06):
    n = int(dur*SR); x = np.arange(n)/SR; s = np.diff(np.concatenate([[0], noise(dur)]))
    return g*s*np.exp(-x/(dur/3))
def clap(g=1.):
    n = int(.2*SR); x = np.arange(n)/SR; s = lp(noise(.2), 2)*np.exp(-x/.05)
    for dl in (.01, .02): s[int(dl*SR):] += .6*s[:-int(dl*SR)]
    return g*s*.35
def cymbal(g=1., dur=2.):
    n = int(dur*SR); x = np.arange(n)/SR; s = np.diff(np.concatenate([[0], noise(dur)]))
    return g*s*np.exp(-x/.7)
def boom(g=1.):
    n = int(1.4*SR); x = np.arange(n)/SR
    return g*(np.sin(2*np.pi*np.cumsum(32 + 90*np.exp(-x*9))/SR)*np.exp(-x/.5) + .3*lp(noise(1.4), 30)*np.exp(-x/.2))
def whoosh(g=1., dur=.45):
    n = int(dur*SR); x = np.arange(n)/SR; s = noise(dur)
    sw = np.sin(np.pi*x/dur)**2
    return g*(s - lp(s, 8))*sw*.5
def popb(g=1.):
    n = int(.08*SR); x = np.arange(n)/SR
    return g*.35*np.sin(2*np.pi*np.cumsum(600 + 1100*np.exp(-x*60))/SR)*np.exp(-x/.02)
BPM = 122; beat = 60/BPM; bar = 4*beat
CH = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]    # Am F C G
ROOT = [33, 29, 36, 31]
def groove_on(tt):
    return tt < EMPTY or (BACK <= tt < Q0) or (Q1 <= tt < STOP)
def full(tt):                           # pendant S1 et la fin d'énigme : seulement si groove_on
    return groove_on(tt)
bi = 0
while bi*beat < STOP:
    tt = bi*beat; ci = (bi // 4) % 4; ch = CH[ci]
    if groove_on(tt):
        add(mus, kick(.9), tt)
        if bi % 2 == 1: add(mus, clap(.8), tt)
        add(mus, hat(.25, .12), tt + beat/2)                         # charleston ouvert sur le contretemps
        for q in (0, .25, .75): add(mus, hat(.08), tt + q*beat)
        # basse pompée sur le contretemps
        add(mus, saw(ROOT[ci] + 12, beat*.45, .32, det=(0,), cut=10, r=.12), tt + beat/2)
        add(mus, sine(ROOT[ci], beat*.45, .35, r=.15), tt + beat/2)
        # accords pluck
        for q in (.5, 1.5) if bi % 2 == 0 else (.25,):
            for m in ch: add(mus, saw(m + 12, .3, .06, cut=4, r=.1), tt + q*beat/2)
    bi += 1
# mélodie lead (deux mesures) sur les passages pleins
MEL = [(0, 76), (1, 79), (1.5, 81), (2.5, 79), (3, 76), (4, 74), (5, 76), (5.5, 72), (6.5, 74), (7, 71)]
r = 0; L = 2*bar
while r*L < STOP:
    for off, m in MEL:
        tt = r*L + off*beat
        if groove_on(tt) and not (a + .5 < tt < EMPTY): add(mus, saw(m + 12, .35, .045, cut=3, r=.18), tt); add(mus, sine(m + 24, .3, .02, r=.15), tt)
    r += 1
# ACCROCHE : impact à 0 et sur le compteur 5 000
add(fx, boom(.7), 0); add(fx, cymbal(.15), 0)
add(fx, boom(.45), a + .7); add(fx, cymbal(.1), a + .7)
# SALLE VIDE : coupure nette (vinyle qui ralentit), tic-tac, battement de cœur
n = int(.5*SR); x = np.arange(n)/SR
add(fx, .4*np.sin(2*np.pi*np.cumsum(300*np.exp(-x*5))/SR)*np.exp(-x/.25), EMPTY - .05)
k = 0
while EMPTY + .2 + k*.5 < BACK - .1:
    tt = EMPTY + .2 + k*.5
    add(fx, sine(96 if k % 2 == 0 else 91, .06, .06, r=.02), tt); k += 1
for tt in np.arange(c - .1, BACK - .2, .8):
    add(fx, kick(.35), tt); add(fx, kick(.22), tt + .2)
add(fx, boom(.5), a + 4.1)                                          # « 0 vue »
# montée vers le retour du groove
rl = BACK - c; n = int(rl*SR); x = np.arange(n)/SR
add(fx, (np.sin(2*np.pi*np.cumsum(200 + 800*(x/rl)**2)/SR)*.05 + (noise(rl) - lp(noise(rl), 6))*.1)*(x/rl)**3, c)
add(fx, boom(.6), BACK); add(fx, cymbal(.18), BACK)
# transitions : souffle sur chaque volet
for s in SC: add(fx, whoosh(.5), s - .3)
# pops sur les apparitions
for tt in [d + .05, d + 1.25, d + 2.1, d + 2.85, e + .05, e + .65, e + 1.25, f - .05, f + .87, f + 1.6, f + 4.1, f + 4.6, f + 4.75, b + 1.05, b + 2.3, b + 3.05, g1 + .55, g1 + 2.05]:
    add(fx, popb(), tt)
# publié : petit carillon + impact « gratuit »
for j, m in enumerate((84, 88, 91, 96)): add(fx, sine(m, .5, .07, r=.2), d + 4.4 + j*.05)
add(fx, boom(.35), d + 4.4)
# résultat : impact
add(fx, boom(.5), e + 3.25); add(fx, cymbal(.15), e + 3.25)
add(fx, boom(.4), g1 + .05)
# ÉNIGME : tic-tac + montée, puis révélation
k = 0
while Q0 + k*beat/2 < Q1 - .1:
    add(fx, sine(96 if k % 2 == 0 else 91, .08, .08, r=.03), Q0 + k*beat/2); k += 1
rl = Q1 - Q0; n = int(rl*SR); x = np.arange(n)/SR
add(fx, (np.sin(2*np.pi*np.cumsum(300 + 1100*(x/rl)**2)/SR)*.06 + (noise(rl) - lp(noise(rl), 4))*.1)*(x/rl)**3, Q0)
add(fx, boom(.9), Q1); add(fx, cymbal(.3, 2.5), Q1)
for j, m in enumerate((57, 64, 69, 72, 76, 81)): add(fx, saw(m, 1.6, .05, cut=3, r=.8), Q1 + j*.02)
for j, m in enumerate((81, 84, 88, 93)): add(fx, sine(m, .8, .06, r=.3), Q1 + .1 + j*.07)
# fin : accord tenu
for m in (57, 60, 64, 69, 72): add(mus, saw(m, 1.8, .04, cut=3, a=.05, r=1.2), STOP)
t = np.arange(N)/SR
voice = np.zeros(N)
for kk in [kk for kk in V if not kk.endswith('_end') and kk != 'DUR']:
    w = rd(f'voix/{kk}.wav'); i = int(V[kk]*SR); voice[i:i+len(w)] += w[:N-i]
fade = np.minimum(1, (DUR - t)/.6)*np.minimum(1, t/.004)
ve = np.convolve(np.abs(voice), np.ones(2205)/2205, 'same')
duck = 1 - .55*np.clip(ve/.05, 0, 1)
def rev(x):
    y = x.copy()
    for dl, g in ((.031, .2), (.053, .15), (.089, .1), (.137, .07)): y[int(dl*SR):] += g*x[:-int(dl*SR)]
    return y
def out(name, sig):
    sig = sig/np.max(np.abs(sig))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
m = rev(mus + fx)
out('music.wav', m*fade)
out('audio_voix.wav', (.36*m/np.max(np.abs(m))*duck + voice)*fade)
out('audio_voix_seule.wav', voice*fade)
print('ok', DUR)
