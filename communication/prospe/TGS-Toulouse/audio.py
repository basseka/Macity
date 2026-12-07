"""Bande son « TGS Toulouse » : musique chiptune / jeu vidéo synthétisée, libre de droits (140 BPM),
arpèges en signal carré, basse triangle, batterie 8 bits, impacts sur les apparitions, voix off calée par timeline.py.
Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
SC = [V['c1'] - .12, V['d1'] - .15, V['e1'] - .15, V['g1'] - .15, V['b1'] - .15, V['f1'] - .15, V['h1'] - .18]
SUSP0, SUSP1 = V['g1'] - .15, V['g2'] + .6     # énigme : musique suspendue jusqu'au logo
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
rng = np.random.default_rng(7); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def sq(m, dur, g=1., duty=.5, dec=None):
    n = int(dur*SR); x = np.arange(n)/SR; ph = (hz(m)*x) % 1
    s = np.where(ph < duty, 1., -1.) - (2*duty - 1)
    env = np.minimum(1, x/.003)*np.minimum(1, (dur - x)/.01)
    if dec: env *= np.exp(-x/dec)
    return g*s*env
def tri(m, dur, g=1.):
    n = int(dur*SR); x = np.arange(n)/SR; ph = (hz(m)*x) % 1
    return g*(4*np.abs(ph - .5) - 1)*np.minimum(1, x/.003)*np.minimum(1, (dur - x)/.01)
def kick(g=1.):
    n = int(.22*SR); x = np.arange(n)/SR
    return g*np.sin(2*np.pi*np.cumsum(50 + 160*np.exp(-x*35))/SR)*np.exp(-x/.12)
def noise(dur, g, dec, hp=True):
    n = int(dur*SR); x = np.arange(n)/SR; z = rng.standard_normal(n)
    if hp: z = np.diff(np.concatenate([[0], z]))
    return g*z*np.exp(-x/dec)
BPM = 140; beat = 60/BPM; bar = 4*beat
# grille épique : Am F C G (2 dernières mesures de chaque scène qui montent)
CH = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]
ROOT = [45, 41, 36, 43]
STOP = DUR - 1.9
INTRO = V['a1'] + 3.6           # « à Toulouse » lance la batterie complète
b = 0
while b*bar < STOP:
    ci = b % 4; ch = CH[ci]; tb = b*bar
    full = tb >= INTRO - bar
    # arpège 16es en carré (duty 25 %)
    for q in range(16):
        tt = tb + q*beat/4
        if tt >= STOP: break
        m = ch[q % 3] + 12*(q//3 % 2)
        if not (SUSP0 <= tt < SUSP1): add(mus, sq(m + 12, beat/4*.9, .05, .25, .08), tt)
    # basse triangle en croches
    for q in range(8):
        tt = tb + q*beat/2
        if tt >= STOP: break
        if not (SUSP0 <= tt < SUSP1): add(mus, tri(ROOT[ci] + (12 if q % 2 else 0), beat/2*.85, .3), tt)
    if full:
        for q in range(4):
            tt = tb + q*beat
            if tt < STOP and not (SUSP0 <= tt < SUSP1): add(mus, kick(.55), tt)
        for q in (1, 3):
            tt = tb + q*beat
            if tt < STOP and not (SUSP0 <= tt < SUSP1): add(mus, noise(.18, .16, .05), tt)
        for q in range(8):
            tt = tb + q*beat/2 + beat/4
            if tt < STOP and not (SUSP0 <= tt < SUSP1): add(mus, noise(.04, .05, .01), tt)
    else:
        add(mus, kick(.35), tb); add(mus, kick(.3), tb + 2*beat)
    b += 1
# mélodie lead (carré 50 %) après l'accroche : phrase de 4 mesures
MEL = [(0, 76, 1), (1, 76, .5), (1.5, 74, .5), (2, 72, 1), (3, 74, 1),
       (4, 72, 1), (5, 69, .5), (5.5, 72, .5), (6, 76, 1.5), (7.5, 77, .5),
       (8, 79, 1), (9, 77, .5), (9.5, 76, .5), (10, 72, 1), (11, 76, 1),
       (12, 74, 1), (13, 71, .5), (13.5, 74, .5), (14, 79, 2)]
r = 0
t0 = V['a1'] + 3.6
while t0 + r*4*bar < STOP:
    for off, m, d in MEL:
        tt = t0 + r*4*bar + off*beat
        if tt < STOP - .3 and not (SUSP0 <= tt < SUSP1): add(mus, sq(m, d*beat*.92, .06, .5) + sq(m + .1, d*beat*.92, .03, .5), tt)
    r += 1
# accord final + « level up »
for j, m in enumerate((57, 64, 69, 72, 76)): add(mus, sq(m, 1.8, .05, .5, .7), STOP + j*.02)
for j, m in enumerate((72, 76, 79, 84, 88, 91, 96)): add(fx, sq(m, .09, .07, .5), V['h1'] + 2.0 + j*.05)
# montée (riser) + impact à chaque volet
for s in SC:
    n = int(.6*SR); x = np.arange(n)/SR
    add(fx, .18*noise(.6, 1, 10)*(x/.6)**2, s - .6)
    add(fx, .05*np.sign(np.sin(2*np.pi*np.cumsum(300 + 1500*(x/.6)**2)/SR)), s - .6)
    add(fx, kick(.7), s); add(fx, noise(.35, .18, .12, False), s)
# impacts sur les « slams »
hits = [0.0] + [V['a1'] + x for x in (.9, 1.95, 2.5, 3.6)] + [V['c1'] + u + .1 for u in (0, .66, 1.45, 2.07, 2.82)] + [V['g2'] + .6, V['b1'] + .45, V['f1'] + .15, V['h1'] + .15]
# énigme : tic-tac 8 bits + montée jusqu'au logo
k = 0
while SUSP0 + .1 + k*beat/2 < V['g2'] + .5:
    add(fx, sq(96 if k % 2 == 0 else 91, .03, .05, .5), SUSP0 + .1 + k*beat/2); k += 1
rl = V['g2'] + .6 - SUSP0; n = int(rl*SR); x = np.arange(n)/SR
add(fx, .06*np.sign(np.sin(2*np.pi*np.cumsum(200 + 1200*(x/rl)**2)/SR))*(x/rl)**2 + .15*noise(rl, 1, 10)*(x/rl)**3, SUSP0)
# révélation du logo : gros impact + « level up »
add(fx, kick(1.), V['g2'] + .6); add(fx, noise(.8, .3, .25, False), V['g2'] + .6)
for j, m in enumerate((72, 76, 79, 84, 88, 91)): add(fx, sq(m, .09, .07, .5), V['g2'] + .65 + j*.05)
for tt in hits: add(fx, kick(.6), tt); add(fx, noise(.25, .12, .07), tt)
# blips 8 bits sur les cartes, lignes du programme et chiffres
blips = [V['b1'] + x for x in (1.95, 3.25, 3.85)] + [V['d1'] + x for x in (0, 1.0, 3.6, 4.85, 6.05)] + \
        [V['e1'] + x for x in (.85, 1.85, 2.8, 4.25, 5.0)] + [V['f1'] + 1.2, V['h1'] + 1.05]
for tt in blips:
    add(fx, sq(84, .05, .07, .5) , tt); add(fx, sq(91, .07, .07, .5), tt + .05)
t = np.arange(N)/SR
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
fade = np.minimum(1, (DUR - t)/.6)*np.minimum(1, t/.05)
ve = np.convolve(np.abs(voice), np.ones(2205)/2205, 'same')
duck = 1 - .62*np.clip(ve/.05, 0, 1)
# léger filtre passe-bas pour adoucir les carrés
def lp(x, k=3): return np.convolve(x, np.ones(k)/k, 'same')
def out(name, sig):
    sig = sig/np.max(np.abs(sig))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
m = lp(mus) + fx
out('music.wav', m*fade)
out('audio_voix.wav', (.32*m/np.max(np.abs(m))*duck + voice)*fade)
out('audio_voix_seule.wav', voice*fade)
print('ok', DUR)
