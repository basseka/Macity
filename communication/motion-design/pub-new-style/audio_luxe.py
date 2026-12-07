"""Bande son version luxe, sans musique : voix d'Henri (lente, grave) + bruitages feutrés
(souffles d'air sur les fondus, grave doux et scintillement sur la signature).
Sorties : audio_luxe_voix_seule.wav et audio_luxe_voix_bruitages.wav."""
import numpy as np, wave, re
SR = 44100
h = open('luxe.html').read()
C = eval(re.search(r'/\*CUES\*/(.*?)/\*END\*/', h, re.S).group(1))
DUR = C['DUR']; N = int(SR * DUR)
rng = np.random.default_rng(3)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
lp = lambda x, k: np.convolve(x, np.ones(k) / k, 'same')
voice = np.zeros(N)
for k in ('v1', 'v2', 'v3', 'v4', 'v5'):
    add(voice, rd(f'voix_luxe/{k}.wav'), C[k])
fx = np.zeros(N)
def air(tt, d=1.6, a=.2):          # souffle d'air, culmine sur le fondu
    n = int(d * SR); p = np.arange(n) / n
    s = lp(rng.standard_normal(n), 25) - lp(rng.standard_normal(n), 200)
    add(fx, a * s * np.sin(np.pi * p) ** 2, tt - d / 2)
def soft_boom(tt, a=.5):          # grave doux, sans attaque sèche
    n = int(3 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * 45 * x) * np.minimum(1, x / .08) * np.exp(-x / .9), tt)
def shimmer(tt, a=.08):           # scintillement cristallin
    for j, f in enumerate((1568, 2093, 2637, 3136, 4186)):
        n = int(2.5 * SR); x = np.arange(n) / SR
        add(fx, a * np.sin(2 * np.pi * f * x) * np.exp(-x / .8) * np.minimum(1, x / .01), tt + j * .07)
for tt in (3.5, 7.3, 9.9, 13.1, 16.5): air(tt)
soft_boom(.1, .35)
soft_boom(C['v5'] - .3, .6); shimmer(C['v5'] - .25)
def out(name, x):
    x = x / max(1e-9, np.max(np.abs(x))) * .89
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
out('audio_luxe_voix_seule.wav', voice)
out('audio_luxe_voix_bruitages.wav', voice * 1.4 + fx * .5)
print('ok', DUR)
