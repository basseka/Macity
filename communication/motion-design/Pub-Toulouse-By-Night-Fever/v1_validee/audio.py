"""Bande son sans musique : voix d'Henri (radio) + bruitages (notifications de message, clics sur les coupes,
souffles et graves aux changements de scène, tapotements du questionnaire, scintillement sur la signature).
Les instants sont lus dans pub.html (CUES) et recopiés ici depuis les scènes : à garder alignés.
Sorties : audio_voix_seule.wav et audio_voix_bruitages.wav."""
import numpy as np, wave, re
SR = 44100
h = open('pub.html').read()
C = eval(re.search(r'/\*CUES\*/(.*?)/\*END\*/', h, re.S).group(1))
DUR = C['DUR']; N = int(SR * DUR)
T_CUTS, T_PHONE, T_QUIZ, T_END = 2.4, 6.4, 11.6, 15.6
rng = np.random.default_rng(7)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
lp = lambda x, k: np.convolve(x, np.ones(k) / k, 'same')
voice = np.zeros(N)
for k in ('v1', 'v2', 'v3', 'v4', 'v5', 'v6'):
    add(voice, rd(f'voix/{k}.wav'), C[k])
fx = np.zeros(N)
def env(n, att, dec): x = np.arange(n) / SR; return np.minimum(1, x / att) * np.exp(-x / dec)
def pop(tt, a=.3, f=880):   # notification de message (deux notes)
    for j, ff in enumerate((f, f * 1.5)):
        n = int(.18 * SR); x = np.arange(n) / SR
        add(fx, a * np.sin(2 * np.pi * ff * x) * env(n, .003, .05), tt + j * .07)
def click(tt, a=.13):
    n = int(.06 * SR); x = np.arange(n) / SR
    add(fx, a * (lp(rng.standard_normal(n), 4) * .6 + np.sin(2 * np.pi * 1800 * x) * .4) * np.exp(-x / .012), tt)
def tap(tt, a=.25):
    n = int(.08 * SR); x = np.arange(n) / SR
    add(fx, a * (np.sin(2 * np.pi * 520 * x) + .4 * lp(rng.standard_normal(n), 3)) * np.exp(-x / .018), tt)
def swish(tt, d=.45, a=.25):
    n = int(d * SR); p = np.arange(n) / n
    add(fx, a * (lp(rng.standard_normal(n), 10) - lp(rng.standard_normal(n), 120)) * np.sin(np.pi * p) ** 2, tt - d * .75)
def boom(tt, a=.5):
    n = int(2.2 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * np.cumsum(42 + 55 * np.exp(-x * 6)) / SR) * np.minimum(1, x / .01) * np.exp(-x / .6), tt)
def shimmer(tt, a=.07):
    for j, f in enumerate((1568, 2093, 2637, 3136)):
        n = int(2 * SR); x = np.arange(n) / SR
        add(fx, a * np.sin(2 * np.pi * f * x) * np.exp(-x / .6) * np.minimum(1, x / .01), tt + j * .05)
# accroche : messages qui tombent
for t0 in (.15, .7, 1.2, 1.65): pop(t0)
# coupes rapides et fonds montés
for a, b, d in ((T_CUTS, T_PHONE, .3), (T_PHONE, T_QUIZ, .5), (T_QUIZ, T_END, .4)):
    x = a
    while x < b - .01: click(x, .13 if d == .3 else .07); x += d
for s in (T_CUTS, T_PHONE, T_QUIZ, T_END): swish(s); boom(s, .35)
boom(C['v2'] + 1.6, .45)   # « TOULOUSE »
# chips et questionnaire
for t0 in (C['v3'] - .05, C['v3'] + .7, C['v3'] + 1.5): pop(t0, .16, 1320)
for t0 in (12.55, 13.32, 13.8, 14.18, 14.52): tap(t0)
shimmer(14.72, .05)
# signature
shimmer(T_END + .3)
pop(C['v6'] + 1.25, .25); pop(C['v6'] + 2.15, .25, 990)
def out(name, x):
    x = x / max(1e-9, np.max(np.abs(x))) * .89
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
out('audio_voix_seule.wav', voice)
out('audio_voix_bruitages.wav', voice * 1.5 + fx * .45)
print('ok', DUR)
