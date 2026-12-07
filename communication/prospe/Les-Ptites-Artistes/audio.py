"""Musique « Les P'tites Artistes » : pop acoustique joyeuse synthétisée, libre de droits (112 BPM, majeur) + voix off calée par timeline.py.
Ukulélé en Karplus-Strong, glockenspiel, kick doux, claps, whoosh aux transitions, pops aux apparitions. Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
SC = [0] + [V[k] - .2 for k in ('a2', 'c1', 'd1', 'e1', 'f1', 'g1', 'h1')]
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
rng = np.random.default_rng(5); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def pluck(f, dur=.9, bright=.5):
    L = max(2, int(SR/f)); n = int(dur*SR); y = np.zeros(n + L + 1)
    y[:L] = rng.uniform(-1, 1, L); y[:L] = np.convolve(y[:L], [bright, 1-bright], 'same')
    for s in range(L, n, L):
        e = min(s+L, n); seg = y[s-L:e-L]; nxt = y[s-L+1:e-L+1]
        y[s:e] = .996*.5*(seg + nxt)
    return y[:n]*np.exp(-np.arange(n)/SR/.6)
BPM = 112; beat = 60/BPM; bar = 4*beat
CH = [(60, 64, 67, 72), (53, 60, 65, 69), (55, 62, 67, 71), (57, 64, 69, 72)]   # C F G Am
STOP = DUR - 1.6
# strum : D . D U . U D U
PAT = [(0, 1, 1.0), (1, 1, .8), (1.5, -1, .5), (2.5, -1, .5), (3, 1, .7), (3.5, -1, .5)]
b = 0
while b*bar < STOP:
    ch = CH[b % 4]
    for off, dirn, g in PAT:
        tt = b*bar + off*beat
        if tt >= STOP: break
        notes = ch if dirn > 0 else ch[::-1]
        for j, m in enumerate(notes):
            add(mus, .16*g*pluck(hz(m), .8), tt + j*.012)
    # basse
    for off in (0, 2):
        n = int(beat*1.6*SR); x = np.arange(n)/SR
        add(mus, .22*np.sin(2*np.pi*hz(ch[0]-24)*x)*np.exp(-x/.35)*np.minimum(1, x/.005), b*bar + off*beat)
    b += 1
# batterie légère (à partir de la scène 2)
k = 0
while SC[1] + k*beat < STOP:
    tb = SC[1] + k*beat
    if k % 2 == 0:
        n = int(.25*SR); x = np.arange(n)/SR
        add(mus, .5*np.sin(2*np.pi*np.cumsum(55 + 90*np.exp(-x*35))/SR)*np.exp(-x/.12), tb)
    else:
        for d in (0, .012, .024):
            n = int(.12*SR); x = np.arange(n)/SR
            add(mus, .14*np.convolve(rng.standard_normal(n), [1, -1], 'same')*np.exp(-x/.04), tb + d)
    n = int(.04*SR); add(mus, .04*np.diff(rng.standard_normal(n+1))*np.exp(-np.arange(n)/SR/.01), tb + beat/2)
    k += 1
# glockenspiel : petite mélodie qui revient
MEL = [(0, 79), (1, 76), (1.5, 77), (2, 79), (3, 84), (4, 81), (5, 79), (5.5, 77), (6, 76), (7, 74)]
for rep in range(int(STOP/(2*bar)) + 1):
    if rep == 0: continue
    for off, m in MEL:
        tt = rep*2*bar + off*beat
        if tt >= STOP: continue
        n = int(1.0*SR); x = np.arange(n)/SR
        add(mus, .07*(np.sin(2*np.pi*hz(m)*x) + .4*np.sin(2*np.pi*hz(m)*2.76*x)*np.exp(-x/.08))*np.exp(-x/.4), tt)
# whoosh + petit "plop" de peinture aux transitions
for s in SC[1:]:
    n = int(.6*SR); x = np.arange(n)/SR; no = np.convolve(rng.standard_normal(n), np.ones(10)/10, 'same')
    add(fx, .35*no*np.sin(np.pi*x/.6)**2, s - .3)
    n = int(.15*SR); x = np.arange(n)/SR
    add(fx, .35*np.sin(2*np.pi*np.cumsum(300 + 500*x/.15)/SR)*np.exp(-x/.04), s)
# pops : polaroïds, cartes, stickers
pops = [V['e1'] + x for x in (.15, .85, 1.5, 2.45, 3.4, 3.95)] + [V['f1'] + x for x in (.15, 1.3, 3.95, 5.8)] + [SC[6] + .6 + i*.35 for i in range(4)]
for tt in pops:
    n = int(.12*SR); x = np.arange(n)/SR
    add(fx, .3*np.sin(2*np.pi*np.cumsum(900 - 500*x/.12)/SR)*np.exp(-x/.03), tt + .05)
# accord final
n = int(2.5*SR); x = np.arange(n)/SR
for j, m in enumerate((48, 60, 64, 67, 72, 76)):
    add(mus, .14*pluck(hz(m), 2.4), STOP + j*.02)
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
print('ok')
