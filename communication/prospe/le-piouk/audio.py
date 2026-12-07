"""Bande son « Le Piouk » : musique créole façon biguine synthétisée, libre de droits (118 BPM),
clarinette, guitare, basse, ti-bwa, tanbou ka et chacha, voix off calée par timeline.py.
Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
SC = [0] + [V[k] - .2 for k in ('a2', 'c1', 'd1', 'e1', 'f1', 'h1')]
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
rng = np.random.default_rng(3); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def pan(m, dur=.6, g=1.):   # steel drum : partiels légèrement inharmoniques
    n = int(dur*SR); x = np.arange(n)/SR; f = hz(m)
    s = np.sin(2*np.pi*f*x) + .5*np.sin(2*np.pi*f*2.01*x)*np.exp(-x/.15) + .3*np.sin(2*np.pi*f*3.03*x)*np.exp(-x/.07)
    return g*s*np.minimum(1, x/.004)*np.exp(-x/.28)
BPM = 118; beat = 60/BPM; bar = 4*beat
def pluck(f, dur=.7, g=1.):   # guitare / banjo (Karplus-Strong)
    L = max(2, int(SR/f)); n = int(dur*SR); y = np.zeros(n + L + 1)
    y[:L] = rng.uniform(-1, 1, L)
    for s in range(L, n, L):
        e = min(s+L, n); y[s:e] = .995*.5*(y[s-L:e-L] + y[s-L+1:e-L+1])
    return g*y[:n]*np.exp(-np.arange(n)/SR/.5)
def clar(m, dur, g=1.):       # clarinette : harmoniques impaires + vibrato
    n = int(dur*SR); x = np.arange(n)/SR
    f = hz(m)*(1 + .006*np.sin(2*np.pi*5.5*x)*np.minimum(1, x/.25)); ph = 2*np.pi*np.cumsum(f)/SR
    s = np.sin(ph) + .45*np.sin(3*ph) + .2*np.sin(5*ph) + .08*np.sin(7*ph)
    return g*s*np.minimum(1, x/.03)*np.minimum(1, (dur - x)/.06)
# grille biguine : C A7 Dm G7
CH = [(60, 64, 67), (61, 64, 67, 69), (62, 65, 69), (59, 62, 65, 67)]
ROOT = [36, 33, 38, 31]
STOP = DUR - 1.8
TIBWA = [1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 1, 0]   # ti-bwa en doubles croches
b = 0
while b*bar < STOP:
    ci = b % 4; ch = CH[ci]; tb = b*bar
    # guitare : accords en contretemps, façon biguine
    for off, g in ((.5, .9), (1.5, .7), (2, .5), (2.5, .9), (3.5, .7)):
        for j, m in enumerate(ch): add(mus, pluck(hz(m+12), .45, .07*g), tb + off*beat + j*.008)
    # basse : fondamentale et quinte
    for off, iv in ((0, 0), (1.5, 7), (2, 7), (3, 0)):
        n = int(beat*.9*SR); x = np.arange(n)/SR
        add(mus, .26*np.sin(2*np.pi*hz(ROOT[ci]+iv)*x)*np.exp(-x/.3)*np.minimum(1, x/.006), tb + off*beat)
    if tb >= SC[1] - bar:
        for q, on in enumerate(TIBWA):      # ti-bwa (bois)
            if not on: continue
            n = int(.03*SR); x = np.arange(n)/SR
            add(mus, (.16 if q % 4 == 0 else .09)*np.sin(2*np.pi*1750*x)*np.exp(-x/.008), tb + q*beat/4)
        for off, g in ((0, 1), (.75, .6), (1.5, .8), (2, 1), (2.75, .6), (3.5, .8)):   # tanbou ka
            n = int(.3*SR); x = np.arange(n)/SR
            add(mus, .42*g*np.sin(2*np.pi*np.cumsum(95 + 60*np.exp(-x*30))/SR)*np.exp(-x/.14), tb + off*beat)
        for q in range(8):                  # chacha
            n = int(.06*SR); x = np.arange(n)/SR
            add(mus, .04*np.diff(rng.standard_normal(n+1))*np.exp(-x/.02), tb + q*beat/2 + .01)
    b += 1
# mélodie de clarinette (phrase de 4 mesures, à partir de la scène salé)
MEL = [(0, 72, .5), (.5, 76, .5), (1, 79, 1), (2, 81, .5), (2.5, 79, .5), (3, 76, 1),
       (4, 73, .5), (4.5, 76, .5), (5, 79, .75), (5.75, 81, .25), (6, 82, 1), (7, 81, 1),
       (8, 77, .5), (8.5, 81, .5), (9, 77, .5), (9.5, 74, .5), (10, 77, 1.5), (11.5, 76, .5),
       (12, 74, .5), (12.5, 77, .5), (13, 79, .5), (13.5, 77, .5), (14, 74, 1), (15, 71, 1)]
r = 0
while r*4*bar < STOP:
    for off, m, d in MEL:
        tt = r*4*bar + off*beat
        if SC[2] - .1 <= tt < STOP - .3: add(mus, clar(m, d*beat*.95, .09), tt)
    r += 1
# accord final
for j, m in enumerate((48, 60, 64, 67, 72)): add(mus, pluck(hz(m), 2.5, .18), STOP + j*.03)
add(mus, clar(84, 1.6, .08), STOP)
# transitions : glissando doré + pops aux apparitions des photos
for s in SC[1:]:
    n = int(.5*SR); x = np.arange(n)/SR; no = np.convolve(rng.standard_normal(n), np.ones(10)/10, 'same')
    add(fx, .3*no*np.sin(np.pi*x/.5)**2, s - .25)
    for j, m in enumerate((84, 88, 91, 96)): add(fx, pan(m, .5, .06), s - .2 + j*.04)
pops = [V['c1'] + x for x in (1.0, 1.6, 2.45, 3.4)] + [V['d1'] + x for x in (1.0, 2.1, 2.95, 5.15, 5.9, 6.5)] + \
       [V['e1'] + x for x in (.1, 1.1, 1.75)] + [V['f1'] + x for x in (1.05, 1.95, 2.55)]
for tt in pops:
    n = int(.12*SR); x = np.arange(n)/SR
    add(fx, .25*np.sin(2*np.pi*np.cumsum(900 - 500*x/.12)/SR)*np.exp(-x/.03), tt + .05)
t = np.arange(N)/SR
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
fade = np.minimum(1, (DUR - t)/.6)*np.minimum(1, t/.05)
ve = np.convolve(np.abs(voice), np.ones(2205)/2205, 'same')
duck = 1 - .6*np.clip(ve/.05, 0, 1)
def out(name, sig):
    sig = sig/np.max(np.abs(sig))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
m = mus + fx
out('music.wav', m*fade)
out('audio_voix.wav', (.32*m/np.max(np.abs(m))*duck + voice)*fade)
out('audio_voix_seule.wav', voice*fade)
print('ok', DUR)
