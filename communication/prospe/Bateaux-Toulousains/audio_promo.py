"""Bande son de la promo grand public (promo.html) : voix Henri + bruitages, et en option une musique de Noël douce synthétisée (libre de droits).
Sorties : audio_voix_bruitages.wav (recommandé, sans musique), audio_musique.wav (voix + musique + bruitages), audio_voix_seule.wav.
Lancer avec le python du venv qui a numpy + scipy (calé sur voix/cues.json)."""
import numpy as np, wave, json
from scipy.signal import butter, sosfilt
SR = 44100
V = json.load(open('voix_promo/cues.json')); DUR = V['DUR']; N = int(SR * DUR); t = np.arange(N) / SR
W = {'bateau': V['a1'] + 1.3, 'macity': V['a2'] + .74, 'port': V['a3'] + 1.88, 'chants': V['a4'] + 1.18, 'vin': V['a4'] + 2.26,
     'dix': V['a5'] + 1.32, 'bebe': V['a5'] + 2.69, 'sam': V['a6'] + .91, 'dim': V['a6'] + 1.45, 'jusqu': V['a6'] + 2.13, 'places': V['a6'] + 3.64,
     'appli': V['a7'] + 1.73, 'vite': V['a7'] + 3.93}
rng = np.random.default_rng(7)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def add(buf, sig, start, g=1.0):
    i = int(round(start * SR)); n = min(sig.shape[-1], buf.shape[-1] - i)
    if n > 0 and i >= 0: buf[..., i:i + n] += g * sig[..., :n]
def env(n, a=.002, d=.2):
    x = np.arange(n) / SR; return np.minimum(1, x / a) * np.exp(-x / d)
def bpf(x, a, b): return sosfilt(butter(2, [a, b], 'band', fs=SR, output='sos'), x)
def lpf(x, f): return sosfilt(butter(2, f, 'low', fs=SR, output='sos'), x)
pan = lambda s, p: np.vstack([s * np.sqrt((1 - p) / 2), s * np.sqrt((1 + p) / 2)])
mono = lambda s: np.vstack([s, s])

# ── Musique : 96 BPM, ré majeur (D Bm G A), cloches, grelots, nappe, basse douce
B = 60 / 96; BAR = 4 * B
CH = [(62, 66, 69), (59, 62, 66), (55, 59, 62), (57, 61, 64)]; ROOT = [50, 47, 43, 45]
mus = np.zeros((2, N)); END = V['a7_end'] + .5
def bell(f, n):
    x = np.arange(n) / SR
    return (np.sin(2 * np.pi * f * x) + .45 * np.sin(2 * np.pi * f * 2.76 * x) * np.exp(-x / .25) + .25 * np.sin(2 * np.pi * f * 5.4 * x) * np.exp(-x / .08)) * env(n, .001, .7)
MEL = [9, 7, 5, 7, 9, 12, 9, 7]   # degrés (demi-tons au-dessus de ré 74)
for bar in range(int(END / BAR) + 1):
    tb = bar * BAR; c = bar % 4; n = int(BAR * SR) + SR; x = np.arange(n) / SR
    pad = sum(np.sin(2 * np.pi * hz(m) * x) + .3 * np.sin(2 * np.pi * hz(m) * 1.003 * x) for m in CH[c]) / 6
    add(mus, pan(lpf(pad, 1800) * np.minimum(1, x / .5) * np.exp(-np.maximum(0, x - BAR) / .3), .0), tb, .32)
    if tb > V['a2'] - .2:
        bn = int(.9 * SR); xb = np.arange(bn) / SR
        for q in (0, 2.5):
            add(mus, mono(np.sin(2 * np.pi * hz(ROOT[c]) * xb) * env(bn, .01, .35)), tb + q * B, .45)
    for q in range(8):   # cloches en croches arpégées
        m = CH[c][q % 3] + 12 + (12 if q in (3, 6) else 0)
        add(mus, pan(bell(hz(m), int(1.2 * SR)), .3 if q % 2 else -.3), tb + q * B / 2, .09)
    if bar % 2 == 1 and tb > V['a3']:
        for j, d in enumerate(MEL[:4]):
            add(mus, pan(bell(hz(74 + d), int(1.5 * SR)), .1), tb + j * B, .13)
    for q in range(16):   # grelots
        sn = int(.09 * SR); s = bpf(rng.standard_normal(sn), 5000, 11000) * env(sn, .002, .03)
        add(mus, pan(s, .4 if q % 2 else -.4), tb + q * B / 4, .1 if q % 4 == 2 else .045)
fade = np.clip((END + 2.5 - t) / 2.5, 0, 1); mus *= fade

# ── Bruitages
fx = np.zeros((2, N))
def whoosh(tt, d=.5, a=.3):
    n = int(d * SR); p = np.arange(n) / n
    s = bpf(rng.standard_normal(n), 400, 5000) * np.sin(np.pi * p) ** 2
    add(fx, np.vstack([s * (1 - p), s * p]) * 1.3, tt - d * .8, a)
def sparkle(tt, a=.08):
    for j, f in enumerate((1568, 2093, 2637, 3136, 3951)):
        add(fx, pan(bell(f, int(1.6 * SR)), (-1) ** j * .5), tt + j * .05, a)
def ding(tt, a=.2, f=1318):
    for j, ff in enumerate((f, f * 1.5)):
        add(fx, mono(bell(ff, int(.8 * SR))), tt + j * .09, a)
def tap(tt, a=.2):
    n = int(.06 * SR); x = np.arange(n) / SR; add(fx, mono(np.sin(2 * np.pi * 900 * x) * np.exp(-x / .01)), tt, a)
def boom(tt, a=.5):
    n = int(1.6 * SR); x = np.arange(n) / SR
    add(fx, mono(np.sin(2 * np.pi * np.cumsum(40 + 80 * np.exp(-x * 8)) / SR) * env(n, .002, .5)), tt, a)
def water(t0, d, a=.12):
    n = int(d * SR); s = lpf(rng.standard_normal(n), 900) * (1 + .6 * np.sin(2 * np.pi * 1.3 * np.arange(n) / SR)); p = np.arange(n) / n
    add(fx, pan(s * np.sin(np.pi * p) ** .5, .2), t0, a)
sparkle(.05, .07)
whoosh(W['bateau'] - .05, .45, .3); boom(W['bateau'] - .05, .4); water(W['bateau'] - .1, 1.6, .1)
whoosh(V['a2'] - .1, .5, .25); sparkle(W['macity'] + .4, .08)
whoosh(V['a3'] - .1, .4, .2); water(V['a3'] - .1, 3.4, .08); whoosh(W['port'] - .05, .35, .18)
for k in ('a4',): whoosh(V[k] - .1, .35, .2)
for k in ('chants', 'vin'): whoosh(W[k] - .05, .35, .18)
sparkle(W['chants'], .05)
whoosh(V['a5'] - .3, .5, .25)
for x in (V['a5'] - .05, W['dix'] - .1, W['bebe'] - .1): tap(x, .2)
ding(W['bebe'], .12, 1568)
whoosh(V['a6'] - .3, .5, .25)
for x in (V['a6'] - .05, W['sam'] - .1, W['dim'] - .1): tap(x, .2)
boom(W['places'] - .1, .3); ding(W['places'], .15)
whoosh(V['a7'] - .3, .6, .3); tap(W['appli'] + .9, .25)
whoosh(W['vite'] - .4, .6, .3); boom(W['vite'] - .4, .45); sparkle(W['vite'] - .3, .09)

voice = np.zeros((2, N))
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    add(voice, mono(rd(f'voix_promo/{k}.wav')), V[k])
vm = np.convolve((np.abs(voice[0]) > .015).astype(float), np.ones(int(.12 * SR)) / int(.12 * SR), 'same')
duck = 1 - .55 * np.clip(vm * 3, 0, 1)
def out(name, x):
    x = np.tanh(x / max(1e-9, np.max(np.abs(x))) * 1.1) / np.tanh(1.1) * .9
    w = wave.open(name, 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x.T * 32767).astype(np.int16).tobytes()); w.close()
out('audio_promo_voix_bruitages.wav', voice * 1.5 + fx * .55)
out('audio_promo_musique.wav', mus * .55 * duck + fx * .45 + voice * 1.6)
out('audio_promo_voix_seule.wav', voice)
m = vm > .5
print('ok', DUR, 'voix/musique dB', round(20 * np.log10(np.sqrt(np.mean((voice[0][m] * 1.6) ** 2)) / np.sqrt(np.mean((mus[0] * .55 * duck)[m] ** 2))), 1))
