"""Bande son « Grand-mère perd la tête » : valse douce façon boîte à musique et piano jouet (3/4, 92 BPM),
pizzicati, célesta, petits « pop » de ballons, libre de droits. Voix off calée par timeline.py.
Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
SC = [V[k] - .3 for k in ('b1', 'c1', 'd1', 'e1', 'f1', 'h1')]
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
rng = np.random.default_rng(5); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def mbox(m, dur=1.6, g=1.):     # lame de boîte à musique : partiels inharmoniques, attaque nette
    n = int(dur*SR); x = np.arange(n)/SR; f = hz(m)
    s = np.sin(2*np.pi*f*x)*np.exp(-x/.9) + .35*np.sin(2*np.pi*f*2.76*x)*np.exp(-x/.18) + .15*np.sin(2*np.pi*f*5.4*x)*np.exp(-x/.06)
    return g*s*np.minimum(1, x/.002)
def pizz(m, dur=.5, g=1.):       # contrebasse / violoncelle pizzicato
    n = int(dur*SR); x = np.arange(n)/SR; f = hz(m)
    s = np.sin(2*np.pi*f*x) + .4*np.sin(4*np.pi*f*x)*np.exp(-x/.05)
    return g*s*np.minimum(1, x/.004)*np.exp(-x/.16)
def pad(m, dur, g=1.):           # nappe très douce
    n = int(dur*SR); x = np.arange(n)/SR; f = hz(m)
    s = sum(np.sin(2*np.pi*f*(1 + d)*x) for d in (-.003, 0, .003))/3
    return g*s*np.minimum(1, x/.6)*np.minimum(1, (dur - x)/.6)
BPM = 92; beat = 60/BPM; bar = 3*beat
CH = [(60, 64, 67), (57, 60, 64), (53, 57, 60), (55, 59, 62)]     # C Am F G
ROOT = [48, 45, 41, 43]
STOP = DUR - 2.2
b = 0
while b*bar < STOP:
    ci = b % 4; ch = CH[ci]; tb = b*bar
    add(mus, pizz(ROOT[ci], .6, .35), tb)                       # « oum »
    for q in (1, 2): add(mus, mbox(ch[q], .6, .07), tb + q*beat)    # « pa pa »
    add(mus, pad(ch[0] + 12, bar*1.05, .03) + pad(ch[2], bar*1.05, .025), tb)
    b += 1
# mélodie boîte à musique (8 mesures en 3/4)
MEL = [(0, 76, 1), (1, 79, 1), (2, 84, 1), (3, 81, 2), (5, 79, 1), (6, 77, 1), (7, 76, 1), (8, 74, 1),
       (9, 72, 1.5), (10.5, 74, .5), (11, 76, 1), (12, 79, 2), (14, 76, 1), (15, 74, 1), (16, 72, 1), (17, 74, 1),
       (18, 76, 1), (19, 77, 1), (20, 79, 1), (21, 81, 2), (23, 84, 1)]
r = 0; L = 24*beat
while r*L < STOP:
    for off, m, d in MEL:
        tt = r*L + off*beat
        if V['a1'] - .2 <= tt < STOP - .4: add(mus, mbox(m, 1.8, .11), tt)
    r += 1
# fin : arpège montant et accord tenu
for j, m in enumerate((72, 76, 79, 84, 88)): add(mus, mbox(m, 2.6, .1), STOP + j*.12)
add(mus, pad(60, 2.2, .05) + pad(64, 2.2, .04), STOP)
# transitions : petit « glissando » de célesta + souffle doux
for s in SC:
    for j, m in enumerate((84, 88, 91, 96)): add(fx, mbox(m, .8, .045), s - .25 + j*.06)
    n = int(.8*SR); x = np.arange(n)/SR; no = np.convolve(rng.standard_normal(n), np.ones(40)/40, 'same')
    add(fx, .25*no*np.sin(np.pi*x/.8)**2, s - .5)
# « pop » de ballon et cloches sur les apparitions
def pop():
    n = int(.08*SR); x = np.arange(n)/SR
    return .3*np.sin(2*np.pi*np.cumsum(700 + 900*np.exp(-x*60))/SR)*np.exp(-x/.02)
for tt in [V['d1'] + x for x in (-.05, .8, 1.55)] + [V['e1'] + x for x in (1.3, 2.5, 3.1)] + [V['f1'] + x for x in (-.05, 1.35, 3.45)] + [V['h1'] + 2.05]:
    add(fx, pop(), tt)
t = np.arange(N)/SR
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
fade = np.minimum(1, (DUR - t)/.8)*np.minimum(1, t/.05)
ve = np.convolve(np.abs(voice), np.ones(2205)/2205, 'same')
duck = 1 - .55*np.clip(ve/.05, 0, 1)
# petite réverbération (échos) pour l'ambiance de salle
def rev(x):
    y = x.copy()
    for dl, g in ((.031, .3), (.053, .25), (.089, .2), (.137, .14), (.21, .09)): y[int(dl*SR):] += g*x[:-int(dl*SR)]
    return y
def out(name, sig):
    sig = sig/np.max(np.abs(sig))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
m = rev(mus + fx)
out('music.wav', m*fade)
out('audio_voix.wav', (.3*m/np.max(np.abs(m))*duck + voice)*fade)
out('audio_voix_seule.wav', voice*fade)
print('ok', DUR)
