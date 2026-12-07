"""Bande son version premium, sans musique : voix d'Henri traitée façon radio (pas de voix sur l'accroche) + bruitages secs et discrets
(clic feutré sur chaque coupe pour porter le rythme, souffle sur les changements de séquence, grave + scintillement sur la signature).
Les instants de coupe sont lus dans premium.html (rendu de window.CUTS recalculé ici à l'identique).
Sorties : audio_premium_voix_seule.wav et audio_premium_voix_bruitages.wav."""
import numpy as np, wave, re
SR = 44100
h = open('premium.html').read()
C = eval(re.search(r'/\*CUES\*/(.*?)/\*END\*/', h, re.S).group(1))
DUR = C['DUR']; N = int(SR * DUR)
SEGS = [(0, 3.2, .55), (5.6, 9.6, .5), (9.6, 12.0, .6), (12.0, 14.4, .6)]   # mêmes valeurs que premium.html
PHONE = (3.2, 5.6); END = 14.4
cuts = []
for a, b, d in SEGS:
    x = a
    while x < b - .01: cuts.append(x); x += d
x = PHONE[0]
while x < PHONE[1] - .01: cuts.append(x); x += .4
rng = np.random.default_rng(5)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
lp = lambda x, k: np.convolve(x, np.ones(k) / k, 'same')
voice = np.zeros(N)
# pas de voix sur « Toute ta ville dans ta poche » : elle arrive sur « Ma City »
for k in ('ma', 'imite', 'egale', 'dl'):
    add(voice, rd(f'voix_premium2/{k}.wav'), C[k])
fx = np.zeros(N)
def click(tt, a=.12):   # clic feutré (obturateur)
    n = int(.06 * SR); x = np.arange(n) / SR
    s = (lp(rng.standard_normal(n), 4) * .6 + np.sin(2 * np.pi * 1800 * x) * .4) * np.exp(-x / .012)
    add(fx, a * s, tt)
def swish(tt, d=.45, a=.22):
    n = int(d * SR); p = np.arange(n) / n
    add(fx, a * (lp(rng.standard_normal(n), 10) - lp(rng.standard_normal(n), 120)) * np.sin(np.pi * p) ** 2, tt - d * .75)
def boom(tt, a=.55):
    n = int(2.5 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * np.cumsum(40 + 50 * np.exp(-x * 6)) / SR) * np.minimum(1, x / .01) * np.exp(-x / .7), tt)
def shimmer(tt, a=.07):
    for j, f in enumerate((1568, 2093, 2637, 3136)):
        n = int(2 * SR); x = np.arange(n) / SR
        add(fx, a * np.sin(2 * np.pi * f * x) * np.exp(-x / .6) * np.minimum(1, x / .01), tt + j * .05)
for c in cuts: click(c)
for s in (PHONE[0], SEGS[1][0], SEGS[2][0], SEGS[3][0], END): swish(s); boom(s, .3)
boom(0, .4)
boom(C['ma'] - .1, .45)
shimmer(END + .3)
def out(name, x):
    x = x / max(1e-9, np.max(np.abs(x))) * .89
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
out('audio_premium_voix_seule.wav', voice)
out('audio_premium_voix_bruitages.wav', voice * 1.5 + fx * .45)
print('ok', DUR, len(cuts), 'coupes')
