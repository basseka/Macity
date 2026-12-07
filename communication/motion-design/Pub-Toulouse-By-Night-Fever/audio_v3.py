"""Bande son v3 premium : deep house synthétisée libre de droits (124 BPM, ré mineur : Dm7 Bbmaj7 Gm7 A7sus), stéréo.
Accroche étouffée (club derrière la porte), une notification par temps, coupure puis DROP à 3,87 s ; cassure à 16,94 s, 2e DROP sur « Ma City » (17,42 s).
Grosse caisse ronde, claquements de doigts sur 2 et 4, shaker, basse sub en contretemps, accords piano électrique (trémolo) avec pompe.
Sorties : audio_v3_musique.wav (voix + musique + bruitages), music_v3.wav, audio_v3_voix_bruitages.wav, audio_v3_voix_seule.wav.
Lancer avec le python du venv qui a numpy + scipy."""
import numpy as np, wave, re
from scipy.signal import butter, sosfilt
SR = 44100
h = open('pub_v3.html').read()
C = eval(re.search(r'/\*CUES\*/(.*?)/\*END\*/', h, re.S).group(1))
DUR = C['DUR']; N = int(SR * DUR); t = np.arange(N) / SR
B = 60 / 124; BAR = 4 * B
T_DROP, T_CAT = 2 * BAR, 4 * BAR
T_PHONE, T_QUIZ, T_END = T_CAT + 8 * B, T_CAT + 13 * B, 9 * BAR
GAP = (T_DROP - .1, T_DROP); BREAK = (T_END - B, T_END); STOP = 12 * BAR
rng = np.random.default_rng(23)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
CH = [(62, 65, 69, 72), (58, 62, 65, 69), (55, 58, 62, 65), (57, 62, 64, 67)]   # Dm7 Bbmaj7 Gm7 A7sus4
ROOT = [38, 34, 31, 33]
chord = lambda x: int(x // BAR) % 4

def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def add(buf, sig, start, g=1.0):
    i = int(round(start * SR)); n = min(sig.shape[-1], buf.shape[-1] - i)
    if n > 0 and i >= 0: buf[..., i:i + n] += g * sig[..., :n]
def env(n, a=.002, d=.2):
    x = np.arange(n) / SR; return np.minimum(1, x / a) * np.exp(-x / d)
def lpf(x, f, o=2): return sosfilt(butter(o, f, 'low', fs=SR, output='sos'), x)
def hpf(x, f, o=2): return sosfilt(butter(o, f, 'high', fs=SR, output='sos'), x)
def bpf(x, a, b): return sosfilt(butter(2, [a, b], 'band', fs=SR, output='sos'), x)
silent = lambda x: GAP[0] <= x < GAP[1] or BREAK[0] <= x < BREAK[1] or x >= STOP
mono = lambda s: np.vstack([s, s])
pan = lambda s, p: np.vstack([s * np.sqrt((1 - p) / 2), s * np.sqrt((1 + p) / 2)])

drums, bass, keys, fx = (np.zeros((2, N)) for _ in range(4))
for k in range(int(STOP / B) + 1):
    tb = k * B
    if silent(tb): continue
    n = int(.45 * SR); x = np.arange(n) / SR
    body = np.sin(2 * np.pi * np.cumsum(46 + 120 * np.exp(-x * 30)) / SR) * env(n, .002, .22)
    add(drums, mono(body), tb, .9 if tb >= T_DROP else .55)
    if k % 2 == 1 and tb >= BAR:   # claquement de doigts
        sn = int(.12 * SR); s = bpf(rng.standard_normal(sn), 1500, 5000) * env(sn, .0008, .03)
        add(drums, pan(s, .1), tb, .5)
    sh = int(.07 * SR)
    for q in range(4):
        g = (.07, .04, .1, .04)[q] * (1 if tb >= T_DROP else .6)
        add(drums, pan(hpf(rng.standard_normal(sh), 6000) * env(sh, .004, .025), .35 if q % 2 else -.35), tb + q * B / 4, g)
    if tb >= T_DROP:   # charley ouvert doux en contretemps
        hn = int(.18 * SR); add(drums, pan(hpf(rng.standard_normal(hn), 8000) * env(hn, .002, .07), .2), tb + B / 2, .12)
    # basse sub en contretemps + petite note de passage
    if tb >= BAR:
        ci = chord(tb + 1e-3); bn = int(.3 * SR); xb = np.arange(bn) / SR
        f = hz(ROOT[ci])
        s = np.sin(2 * np.pi * f * xb) + .25 * np.sin(2 * np.pi * 2 * f * xb) + .1 * np.tanh(3 * np.sin(2 * np.pi * f * xb))
        add(bass, mono(s * env(bn, .006, .16)), tb + B / 2, .5)
        if k % 4 == 3: add(bass, mono(np.sin(2 * np.pi * hz(ROOT[ci] + 7) * xb) * env(bn, .006, .08)), tb + .75 * B, .3)

# piano électrique : accords syncopés, trémolo, écho
PAT = [(0, .5), (3, .25), (6, .4), (10, .5), (14, .25)]
for bar in range(int(STOP / BAR) + 1):
    for p, ln in PAT:
        tt = bar * BAR + p * B / 4
        if silent(tt) or tt >= STOP: continue
        n = int((ln * B + .5) * SR); x = np.arange(n) / SR; s = np.zeros(n)
        for m in CH[chord(tt + 1e-3)]:
            f = hz(m)
            s += (np.sin(2 * np.pi * f * x + .8 * np.sin(2 * np.pi * f * 2 * x) * np.exp(-x / .15))) * np.exp(-x / .45)
        s *= (1 + .25 * np.sin(2 * np.pi * 5.2 * x)) * np.minimum(1, x / .004) / 4
        s = lpf(s, 2600 if tt >= T_DROP else 900)
        st = np.vstack([s, np.concatenate([np.zeros(int(.015 * SR)), s])[:n]])
        add(keys, st, tt, .5)
        add(keys, st[::-1], tt + .75 * B, .16)

def boom(tt, a=1.0):
    n = int(2.0 * SR); x = np.arange(n) / SR
    s = np.sin(2 * np.pi * np.cumsum(32 + 90 * np.exp(-x * 7)) / SR) * env(n, .002, .8)
    s += .2 * lpf(rng.standard_normal(n), 1800) * env(n, .001, .2)
    add(fx, mono(s), tt, a)
def riser(t0, t1, a=.35):
    n = int((t1 - t0) * SR); p = np.arange(n) / n
    s = bpf(rng.standard_normal(n), 300, 7000) * p ** 2.6
    add(fx, np.vstack([s, np.roll(s, 400)]), t0, a)
def swoosh(tt, d=.5, a=.3):
    n = int(d * SR); p = np.arange(n) / n
    s = bpf(rng.standard_normal(n), 400, 5000) * np.sin(np.pi * p) ** 2
    add(fx, np.vstack([s * (1 - p), s * p]) * 1.3, tt - d * .8, a)
def ding(tt, a=.25, f=1046):   # notification douce (deux notes cristallines)
    for j, ff in enumerate((f, f * 1.335)):
        n = int(.5 * SR); x = np.arange(n) / SR
        add(fx, pan((np.sin(2 * np.pi * ff * x) + .3 * np.sin(2 * np.pi * 2 * ff * x)) * env(n, .002, .14), .2 - .4 * j), tt + j * .08, a)
def tap(tt, a=.22):
    n = int(.06 * SR); x = np.arange(n) / SR
    add(fx, mono(np.sin(2 * np.pi * 900 * x) * np.exp(-x / .01)), tt, a)
def shimmer(tt, a=.07):
    for j, f in enumerate((1175, 1397, 1760, 2349)):
        n = int(2.4 * SR); x = np.arange(n) / SR
        add(fx, pan(np.sin(2 * np.pi * f * x) * np.exp(-x / .8) * np.minimum(1, x / .01), (-1) ** j * .5), tt + j * .06, a)

for k in range(4): ding(k * B)
riser(BAR, GAP[0], .45); boom(T_DROP, 1.0); swoosh(T_DROP); shimmer(T_DROP + .05, .05)
for x in (T_CAT, T_CAT + 3 * B, T_CAT + 5.5 * B): swoosh(x, .4, .25)
swoosh(T_PHONE, .5, .3); boom(T_PHONE, .35)
swoosh(T_QUIZ, .4, .25)
for k in range(5): tap(T_QUIZ + (k + 1) * B)
shimmer(T_QUIZ + 5 * B + .2, .05)
riser(T_END - 2 * BAR + 2 * B, BREAK[0] + B * .9, .45)
boom(T_END, 1.1); swoosh(T_END, .6, .35); shimmer(T_END + .1)
ding(C['v6'] + 1.1, .25)
boom(STOP, .7); shimmer(STOP, .05)

voice = np.zeros((2, N))
for k in ('v1', 'v2', 'v3', 'v4', 'v5', 'v6', 'v7'):
    add(voice, mono(rd(f'voix_v3/{k}.wav')), C[k])

sb = (t % B) / B
pump = np.where(t < T_DROP, 1, 1 - .55 * np.clip(1 - sb / .5, 0, 1) ** 2)
music = drums + (bass + keys) * pump
hook_lp = np.vstack([lpf(music[c], 500, 4) for c in range(2)])
op = np.clip((t - BAR) / (T_DROP - BAR), 0, 1) ** 2
wet = np.where(t < T_DROP, 1 - .7 * op, 0)
music = music * (1 - wet) + hook_lp * wet * 1.7
tail = np.zeros_like(music)
for d, g in ((.12, .5), (.25, .35), (.4, .22), (.58, .14), (.8, .08)):
    s = int(d * SR); tail[:, s:] += g * lpf(music[:, :-s].copy(), 2500)
music = music + tail * (t >= STOP - .05)
vm = np.convolve((np.abs(voice[0]) > .015).astype(float), np.ones(int(.1 * SR)) / int(.1 * SR), 'same')
duck = 1 - .6 * np.clip(vm * 3, 0, 1)
def out(name, x):
    x = np.tanh(x / max(1e-9, np.max(np.abs(x))) * 1.2) / np.tanh(1.2) * .9
    w = wave.open(name, 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x.T * 32767).astype(np.int16).tobytes()); w.close()
out('music_v3.wav', music + fx * .6)
out('audio_v3_musique.wav', music * .8 * duck + fx * .45 + voice * 1.9)
out('audio_v3_voix_bruitages.wav', voice * 1.6 + fx * .5)
out('audio_v3_voix_seule.wav', voice)
m = vm > .5
print('ok', DUR, 'voix/musique dB', round(20 * np.log10(np.sqrt(np.mean((voice[0][m] * 1.9) ** 2)) / np.sqrt(np.mean((music[0] * .8 * duck)[m] ** 2))), 1))
