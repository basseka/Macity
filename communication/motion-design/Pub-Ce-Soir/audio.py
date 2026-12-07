"""Bande son pub « Ce soir » : voix off (edge-tts Denise +12 %, calée par timeline.py), musique house festive synthétisée libre de droits (126 BPM, majeur),
impacts sur chaque mot, clics des taps, atténuation sous la voix. Sorties : audio_voix.wav et music.wav (sans voix)."""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
t = np.arange(N)/SR
rng = np.random.default_rng(11); mus = np.zeros(N); fx = np.zeros(N)
hz = lambda m: 440*2**((m-69)/12)
def env(n, a=.005, d=.2):
    x = np.arange(n)/SR; return np.minimum(1, x/a)*np.exp(-x/d)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
# mêmes instants que cesoir.html
V2W = [V['v2'] + x for x in (.19, .95, 1.80, 2.66)]
T_SAME = V['v3'] + 1.72; T_ICON = V['v4'] + .75; T_TAP = V['v5'] + 1.06; T_PUSH = T_TAP + .55
T_EVENT = V['v6'] + .85; T_END = V['v7'] - .15; T_TAG = V['v7'] + 1.62
DROP = V2W[0]; STOP = T_TAG + 2.2
BPM = 126; beat = 60/BPM; bar = 4*beat
# accords pop majeurs, festifs : C G Am F
CH = [(60, 64, 67), (55, 59, 62), (57, 60, 64), (53, 57, 60)]
ROOT = [36, 43, 45, 41]
def chord_at(tt): return int(max(0, tt - DROP)//bar) % 4
# accroche : marimba joyeux + riser vers le drop
for j in range(int(DROP/(beat/2))):
    tt = j*beat/2; ch = CH[0] if tt < DROP/2 else CH[1]; m = (ch + tuple(x+12 for x in ch))[[0, 2, 4, 1, 3, 5, 4, 2][j % 8]] + 12
    n = int(.3*SR); x = np.arange(n)/SR
    add(mus, .16*(np.sin(2*np.pi*hz(m)*x) + .3*np.sin(2*np.pi*hz(m)*4*x))*np.exp(-x/.12), tt)
n = int(DROP*SR); x = np.arange(n)/SR
nz = np.convolve(rng.standard_normal(n), np.ones(20)/20, 'same')
add(fx, .35*nz*(x/DROP)**3, 0)
# groove house à partir du drop
k = 0
while DROP + k*beat < STOP:
    tb = DROP + k*beat; ci = chord_at(tb + .01); ch = CH[ci]
    kn = int(.3*SR); xk = np.arange(kn)/SR
    add(mus, .85*np.sin(2*np.pi*np.cumsum(50 + 120*np.exp(-xk*40))/SR)*env(kn, .001, .14), tb)
    # charleston ouvert sur le contretemps + shaker en doubles croches
    hn = int(.12*SR); add(mus, .16*np.diff(rng.standard_normal(hn+1))*env(hn, .001, .05), tb + beat/2)
    for q in (1, 3):
        sn = int(.04*SR); add(mus, .06*np.diff(rng.standard_normal(sn+1))*env(sn, .001, .012), tb + q*beat/4)
    # clap sur 2 et 4 (3 bouffées)
    if k % 2 == 1:
        for d in (0, .011, .022):
            cn = int(.15*SR); add(mus, .22*np.convolve(rng.standard_normal(cn), [1, -1], 'same')*env(cn, .001, .05), tb + d)
    # stabs d'accord sur le contretemps (piano house)
    sn = int(.18*SR); xs = np.arange(sn)/SR
    stab = sum(np.sin(2*np.pi*hz(m+12)*xs) + .5*np.sin(2*np.pi*hz(m+12)*2*xs) + .25*np.sin(2*np.pi*hz(m+12)*3*xs) for m in ch)/6
    add(mus, .22*stab*env(sn, .002, .07), tb + beat/2)
    # basse rebondissante en octaves
    for q, o in ((0, 0), (.5, 12), (.75, 0)):
        bn = int(beat/4*SR*1.6); xb = np.arange(bn)/SR
        add(mus, .28*np.tanh(2.5*np.sin(2*np.pi*hz(ROOT[ci]+o)*xb))*env(bn, .003, .07), tb + q*beat)
    k += 1
# mélodie accrocheuse (pluck) pendant la partie app et la fin
MEL = [0, 2, 4, 2, 7, 4, 2, 0,  4, 4, 7, 9, 7, 4, 2, 4]
for j in range(int((STOP - V['v3'])/(beat/2))):
    tt = V['v3'] + j*beat/2; ch = CH[chord_at(tt)]
    if j % 16 in (5, 13): continue
    m = 72 + MEL[j % 16]; n = int(.28*SR); x = np.arange(n)/SR
    sq = np.sign(np.sin(2*np.pi*hz(m)*x))*.5 + np.sin(2*np.pi*hz(m)*x)
    add(mus, .07*np.convolve(sq, np.ones(4)/4, 'same')*np.exp(-x/.09), tt)
# break pendant la mosaïque : petit roulement de toms avant « au même endroit »
for j in range(8):
    n = int(.15*SR); x = np.arange(n)/SR
    add(fx, .3*np.sin(2*np.pi*np.cumsum(140 + 60*j/8 + 80*np.exp(-x*30))/SR)*np.exp(-x/.08), T_SAME - .5 + j*.0625)
# impacts
def impact(tt, g=1.):
    n = int(1.2*SR); x = np.arange(n)/SR
    boom = np.sin(2*np.pi*np.cumsum(40 + 90*np.exp(-x*20))/SR)*np.exp(-x/.35)
    crash = np.convolve(rng.standard_normal(n), np.ones(3)/3, 'same')*np.exp(-x/.25)
    add(fx, g*(.8*boom + .25*crash), tt)
for tt in V2W: impact(tt, .8)
impact(T_SAME, .6); impact(T_TAG, 1.)
# whoosh
for tw in (V['v3'], T_SAME + .55, T_PUSH, T_END):
    n = int(.6*SR); x = np.arange(n)/SR; no = np.convolve(rng.standard_normal(n), np.ones(8)/8, 'same')
    add(fx, .4*no*np.sin(np.pi*x/.6)**2, tw - .35)
# clics des taps
for tt in (T_ICON, T_TAP):
    n = int(.04*SR); x = np.arange(n)/SR
    add(fx, .6*np.sin(2*np.pi*1800*x)*np.exp(-x/.008) + .2*rng.standard_normal(n)*np.exp(-x/.004), tt)
# carillon à l'arrivée du plan + logo
for t0 in (T_EVENT, V['v7']):
    for j, m in enumerate((72, 76, 79, 84)):
        n = int(1.2*SR); x = np.arange(n)/SR
        add(fx, .2*np.sin(2*np.pi*hz(m)*x)*np.exp(-x/.35), t0 + j*.08)
# accord final
n = int(3*SR); x = np.arange(n)/SR
add(mus, .4*sum(np.sin(2*np.pi*hz(m)*x) for m in (48, 60, 64, 67, 72))/4*np.exp(-x/1.4), STOP)
ve = np.convolve(np.abs(voice), np.ones(2205)/2205, 'same')
duck = 1 - .55*np.clip(ve/.05, 0, 1)
fade = np.minimum(1, (DUR - t)/.8)
def out(name, sig):
    sig = sig/np.max(np.abs(sig))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
out('audio_voix.wav', (.5*mus*duck + .8*fx*duck + voice)*fade)
out('music.wav', (.6*mus + .8*fx)*fade)
print('ok', DUR)
# version voix seule (sans musique ni bruitages)
out('audio_voix_seule.wav', voice*fade)
