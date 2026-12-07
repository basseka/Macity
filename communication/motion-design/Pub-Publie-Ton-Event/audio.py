"""Bande son sans musique : voix d'Henri (voix/v1..v9.wav, calage voix/cues.json) + bruitages discrets.
Clics sur les coupes de l'accroche, papier arraché, compte à rebours, frappe au clavier, tap + validation,
chute du pin, notification, basses sur les catégories et sur GRATUIT, scintillement sur MaCity.
Sorties stéréo 48 kHz : audio_voix_seule.wav et audio_voix_bruitages.wav."""
import numpy as np, wave, json
SR = 48000
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR * DUR)
P = json.load(open('plan.json'))
rng = np.random.default_rng(5)
def rd(p):
    w = wave.open(p); sr = w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    return np.interp(np.arange(0, len(x), sr / SR), np.arange(len(x)), x)
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
lp = lambda x, k: np.convolve(x, np.ones(k) / k, 'same')
voice = np.zeros(N)
for k in [k for k in V if k != 'DUR']: add(voice, rd(f'voix/{k}.wav'), V[k])
fx = np.zeros(N)
def env(n, tau): x = np.arange(n) / SR; return x, np.exp(-x / tau)
def click(tt, a=.12, f=1800):
    x, e = env(int(.06 * SR), .012); add(fx, a * (lp(rng.standard_normal(len(x)), 4) * .6 + np.sin(2 * np.pi * f * x) * .4) * e, tt)
def key(tt, a=.07):
    x, e = env(int(.03 * SR), .004); add(fx, a * lp(rng.standard_normal(len(x)), 2) * e, tt)
def tick(tt, f=2600, a=.15):
    x, e = env(int(.05 * SR), .006); add(fx, a * (np.sin(2 * np.pi * f * x) + .5 * np.sin(3 * np.pi * f * x)) * e, tt)
def tap(tt, a=.18):
    x, e = env(int(.08 * SR), .018); add(fx, a * np.sin(2 * np.pi * (900 + 600 * np.exp(-x * 60)) * x) * e, tt)
def swish(tt, d=.45, a=.22):
    n = int(d * SR); p = np.arange(n) / n
    add(fx, a * (lp(rng.standard_normal(n), 10) - lp(rng.standard_normal(n), 120)) * np.sin(np.pi * p) ** 2, tt - d * .75)
def boom(tt, a=.45, f0=40):
    x, e = env(int(2.2 * SR), .6); add(fx, a * np.sin(2 * np.pi * np.cumsum(f0 + 50 * np.exp(-x * 6)) / SR) * np.minimum(1, x / .01) * e, tt)
def rip(tt, d=.55, a=.3):     # papier arraché : bruit granuleux qui craque
    n = int(d * SR); p = np.arange(n) / n
    g = (rng.random(n) < .02 + .08 * np.sin(np.pi * p)).astype(float) * rng.standard_normal(n)
    add(fx, a * (lp(g, 3) * 3 + lp(rng.standard_normal(n), 6) * .5) * np.sin(np.pi * p) ** .5, tt)
def chime(tt, fs=(1318.5, 1975.5), a=.09):
    for j, f in enumerate(fs):
        x, e = env(int(1.2 * SR), .35); add(fx, a * np.sin(2 * np.pi * f * x) * e * np.minimum(1, x / .005), tt + j * .09)
def shimmer(tt, a=.06):
    for j, f in enumerate((1568, 2093, 2637, 3136)):
        x, e = env(int(2 * SR), .6); add(fx, a * np.sin(2 * np.pi * f * x) * e * np.minimum(1, x / .01), tt + j * .05)
def thud(tt, a=.35):
    x, e = env(int(.4 * SR), .08); add(fx, a * np.sin(2 * np.pi * (70 + 80 * np.exp(-x * 30)) * x) * e, tt)
for c in P['cuts']:
    if c['seq'] in 'ADF' and c['t0'] > 0: click(c['t0'], .1 if c['seq'] == 'A' else .13)
boom(0, .3); boom(3.0, .3); swish(3.0)
rip(3.62); rip(3.78, .45, .22)
for k in range(10): tick(5.1 + k * .13, 2600 if k % 2 else 2100, .1)
swish(5.6, .9, .18); swish(7.0)
for k in range(19): key(7.5 + k / 16)
for k in range(9): tap(8.0 + k * .2, .07)
boom(10.3, .45); swish(10.3)
swish(13.65, .5, .25)
for a, s in ((13.95, 15), (14.25, 18), (14.5, 16)):
    for k in range(s): key(a + k / 70, .05)
tap(14.75, .25); chime(14.85, (1046.5, 1568, 2093), .08)
thud(16.1); chime(18.35)
swish(19.5); boom(19.5, .3)
boom(23.34, .6, 34); swish(23.34, .6, .28)
swish(24.4); swish(26.05, .6, .25); boom(26.1, .4); shimmer(26.45)
tap(27.15, .2)
def out(name, x):
    fade = np.clip((DUR - np.arange(N) / SR) / .8, 0, 1)
    x = x * fade; x = x / max(1e-9, np.max(np.abs(x))) * .89
    s = (np.repeat(x[:, None], 2, 1) * 32767).astype(np.int16)
    w = wave.open(name, 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(s.tobytes()); w.close()
out('audio_voix_seule.wav', voice)
out('audio_voix_bruitages.wav', voice * 1.5 + fx * .45)
print('ok', DUR)
