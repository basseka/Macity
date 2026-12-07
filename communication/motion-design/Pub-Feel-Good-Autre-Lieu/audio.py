"""Bande son sans musique : voix d'Henri (voix/v1..v7.wav) + bruitages discrets.
Tic-tac qui s'emballe sur l'accroche, souffle sur « ralentir », clic feutré sur chaque coupe, basses sur BOUM et la révélation,
scintillement sur MaCity. Coupes lues dans plan.json, instants de voix dans feelgood.html (bloc CUES).
Sorties : audio_voix_seule.wav et audio_voix_bruitages.wav."""
import numpy as np, wave, re, json
SR = 44100
V = {k: float(v) for k, v in re.findall(r'(\w+): ([\d.]+)', re.search(r'/\*CUES\*/(.*?)/\*END\*/', open('feelgood.html').read(), re.S).group(1))}
P = json.load(open('plan.json'))
DUR = V['DUR']; N = int(SR * DUR)
rng = np.random.default_rng(7)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
lp = lambda x, k: np.convolve(x, np.ones(k) / k, 'same')
voice = np.zeros(N)
for k in ('v1', 'v2', 'v3', 'v4', 'v5', 'v6', 'v7'): add(voice, rd(f'voix/{k}.wav'), V[k])
fx = np.zeros(N)
def click(tt, a=.12):
    n = int(.06 * SR); x = np.arange(n) / SR
    add(fx, a * (lp(rng.standard_normal(n), 4) * .6 + np.sin(2 * np.pi * 1800 * x) * .4) * np.exp(-x / .012), tt)
def tick(tt, f=2600, a=.22):
    n = int(.05 * SR); x = np.arange(n) / SR
    add(fx, a * (np.sin(2 * np.pi * f * x) + .5 * np.sin(2 * np.pi * f * 1.5 * x)) * np.exp(-x / .006), tt)
def swish(tt, d=.45, a=.22):
    n = int(d * SR); p = np.arange(n) / n
    add(fx, a * (lp(rng.standard_normal(n), 10) - lp(rng.standard_normal(n), 120)) * np.sin(np.pi * p) ** 2, tt - d * .75)
def boom(tt, a=.55, f0=40):
    n = int(2.5 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * np.cumsum(f0 + 50 * np.exp(-x * 6)) / SR) * np.minimum(1, x / .01) * np.exp(-x / .7), tt)
def breath(tt, d=2.4, a=.16):   # souffle long, filtré, qui monte puis retombe
    n = int(d * SR); p = np.arange(n) / n
    add(fx, a * lp(lp(rng.standard_normal(n), 30), 30) * 6 * np.sin(np.pi * p) ** 1.5, tt)
def shimmer(tt, a=.07):
    for j, f in enumerate((1568, 2093, 2637, 3136)):
        n = int(2 * SR); x = np.arange(n) / SR
        add(fx, a * np.sin(2 * np.pi * f * x) * np.exp(-x / .6) * np.minimum(1, x / .01), tt + j * .05)
# accroche : tic-tac de plus en plus serré, puis silence net à 3 s
x, step = 0.0, .375
while x < 2.95: tick(x, 2600 if int(x / step) % 2 == 0 else 2100); x += step; step = max(.12, step * .86)
for c in P['cuts']:
    if c['seq'] in 'CDE': click(c['t0'], .10 if c['seq'] != 'D' else .14)
breath(3.0, 2.6)
for s in (5.6, 10.6, 14.6, 20.0): swish(s)
boom(0, .35); boom(10.6, .3); boom(11.9, .6, 34); boom(17.0, .5); swish(17.0, .6, .3)
shimmer(23.65)
def out(name, x):
    fade = np.clip((DUR - np.arange(N) / SR) / .6, 0, 1)
    x = x * fade; x = x / max(1e-9, np.max(np.abs(x))) * .89
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
out('audio_voix_seule.wav', voice)
out('audio_voix_bruitages.wav', voice * 1.5 + fx * .45)
print('ok', DUR)
