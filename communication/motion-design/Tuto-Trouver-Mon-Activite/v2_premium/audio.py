"""Bande son du tuto premium, sans musique : voix de Denise (voix/, calage voix/cues.json) + bruitages discrets.
Clic sur chaque coupe de l'accroche, tap feutré sur chaque geste dans l'appli (mêmes instants que tuto.html),
souffle aux changements de scène, déclencheur photo sur les polaroïds, scintillement sur le logo.
Sorties stéréo 48 kHz : audio_voix_seule.wav et audio_voix_bruitages.wav."""
import numpy as np, wave, json
SR = 48000
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR * DUR)
rng = np.random.default_rng(3)
def rd(p):
    w = wave.open(p); sr = w.getframerate(); ch = w.getnchannels()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if ch == 2: x = x[::2]
    return np.interp(np.arange(0, len(x), sr / SR), np.arange(len(x)), x)
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
lp = lambda x, k: np.convolve(x, np.ones(k) / k, 'same')
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']: add(voice, rd(f'voix/{k}.wav'), V[k])
fx = np.zeros(N)
def click(tt, a=.12, f=1800):
    n = int(.06 * SR); x = np.arange(n) / SR
    add(fx, a * (lp(rng.standard_normal(n), 4) * .6 + np.sin(2 * np.pi * f * x) * .4) * np.exp(-x / .012), tt)
def tap(tt, a=.18):
    n = int(.08 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * (900 + 600 * np.exp(-x * 60)) * x) * np.exp(-x / .018), tt)
def swish(tt, d=.45, a=.22):
    n = int(d * SR); p = np.arange(n) / n
    add(fx, a * (lp(rng.standard_normal(n), 10) - lp(rng.standard_normal(n), 120)) * np.sin(np.pi * p) ** 2, tt - d * .75)
def boom(tt, a=.4):
    n = int(2 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * np.cumsum(40 + 50 * np.exp(-x * 6)) / SR) * np.minimum(1, x / .01) * np.exp(-x / .6), tt)
def shutter(tt, a=.2):
    for d in (0, .07): click(tt + d, a, 2600)
def shimmer(tt, a=.06):
    for j, f in enumerate((1568, 2093, 2637, 3136)):
        n = int(2 * SR); x = np.arange(n) / SR
        add(fx, a * np.sin(2 * np.pi * f * x) * np.exp(-x / .6) * np.minimum(1, x / .01), tt + j * .05)
for c in (0, .4, .8, 1.2, 1.38, 1.78, 2.18, 2.7): click(c)
boom(0, .3); boom(3.2, .35); swish(3.2)
# gestes (mêmes formules que tuto.html)
TB = V['b1_end'] + .4; TA = V['c2'] + .55; TN1 = V['c2_end'] + .75; TW1 = V['c3'] + 1.0; TW2 = V['c3'] + 1.85
TN2 = V['c3_end'] + .45; TWh = V['c4'] + 1.15; TN3 = V['c4_end'] + .45; TWe = V['c5'] + 1.55; TN4 = V['c5_end'] + .45; TS = V['d3'] + 1.7
for tt in (TB, TA, TN1, TW1, TW2, TN2, TWh, TN3, TWe, TN4, TS): tap(tt)
s2, s3 = V['a1_end'] + .45, V['d3_end'] + 1.0
swish(s2); swish(s3, .6, .25); boom(s3, .3)
for tt in (30.5, 31.0, 31.5, 32.0): shutter(tt)
shimmer(4.55); shimmer(V['g1'])
def out(name, x):
    fade = np.clip((DUR - np.arange(N) / SR) / .8, 0, 1)
    x = x * fade; x = x / max(1e-9, np.max(np.abs(x))) * .89
    s = (np.repeat(x[:, None], 2, 1) * 32767).astype(np.int16)
    w = wave.open(name, 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(s.tobytes()); w.close()
out('audio_voix_seule.wav', voice)
out('audio_voix_bruitages.wav', voice * 1.5 + fx * .45)
print('ok', DUR)
