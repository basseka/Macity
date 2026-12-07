"""Bande son v2 : house synthétisée libre de droits (128 BPM, la mineur : Am F C G), stéréo.
Accroche en son « club d'à côté » (filtré), roulement + montée, coupure, DROP à 3,75 s ; cassure à 14,53 s et 2e DROP sur « Ma City » (15 s).
Grosse caisse en 4/4, clap sur 2 et 4, charley ouvert en contretemps, basse roulante et accords « stab » avec effet de pompe (sidechain).
Sorties : audio_v2_musique.wav (voix + musique + bruitages), music_v2.wav (musique seule),
audio_v2_voix_bruitages.wav (sans musique) et audio_v2_voix_seule.wav.
Lancer avec le python du venv qui a numpy + scipy."""
import numpy as np, wave, re
from scipy.signal import butter, sosfilt
SR = 44100
h = open('pub_v2.html').read()
C = eval(re.search(r'/\*CUES\*/(.*?)/\*END\*/', h, re.S).group(1))
DUR = C['DUR']; N = int(SR * DUR); t = np.arange(N) / SR
B = 60 / 128; BAR = 4 * B
T_DROP, T_PHONE, T_QUIZ, T_END = 2 * BAR, 4 * BAR, 4 * BAR + 9 * B, 8 * BAR
BREAK = (T_END - B, T_END)          # dernier temps avant le 2e drop : vide
GAP = (T_DROP - .23, T_DROP)        # coupure avant le 1er drop
STOP = 11 * BAR                     # fin du groove (20,63 s)
rng = np.random.default_rng(11)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
CH = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]   # Am F C G
ROOT = [45, 41, 36, 43]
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
def saw(f, n, ph=0):
    x = np.arange(n) / SR; return 2 * ((x * f + ph) % 1) - 1
def silent(x):   # instants où la musique se tait
    return GAP[0] <= x < GAP[1] or BREAK[0] <= x < BREAK[1] or x >= STOP

kick, clap, hats, bass, stab, fx = (np.zeros((2, N)) for _ in range(6))
mono = lambda s: np.vstack([s, s])
pan = lambda s, p: np.vstack([s * np.sqrt((1 - p) / 2), s * np.sqrt((1 + p) / 2)])

# ── Batterie ───────────────────────────────────────────────────────────────
nb = int(STOP / B) + 1
for k in range(nb):
    tb = k * B
    if silent(tb): continue
    hook = tb < T_DROP
    n = int(.4 * SR); x = np.arange(n) / SR
    body = np.sin(2 * np.pi * np.cumsum(50 + 160 * np.exp(-x * 42)) / SR) * env(n, .001, .2)
    click = hpf(rng.standard_normal(n), 3000) * env(n, .0005, .004)
    add(kick, mono(body + .3 * click), tb, .62 if hook else 1.0)
    if k % 2 == 1 and not (hook and tb < BAR):
        for d in (0, .011, .023):
            cn = int(.2 * SR); add(clap, pan(bpf(rng.standard_normal(cn), 900, 6000) * env(cn, .001, .06), .0), tb + d, .28)
    if not hook or tb >= BAR:
        hn = int(.14 * SR); add(hats, pan(hpf(rng.standard_normal(hn), 7000) * env(hn, .001, .05), .25), tb + B / 2, .22)
    for q in (1, 3):
        sn = int(.04 * SR)
        add(hats, pan(hpf(rng.standard_normal(sn), 9000) * env(sn, .001, .012), -.4 if q == 1 else .4), tb + q * B / 4, .12)
# roulement de caisse claire avant le drop (croches puis doubles croches) et avant le 2e drop
for a, b in ((BAR, GAP[0]), (T_END - 2 * BAR + 2 * B, BREAK[0])):
    x0 = a; k = 0
    while x0 < b - .01:
        step = B / 2 if x0 < (a + b) / 2 else B / 4
        g = .08 + .25 * (x0 - a) / (b - a)
        sn = int(.12 * SR); add(clap, mono(bpf(rng.standard_normal(sn), 700, 5000) * env(sn, .001, .04)), x0, g)
        x0 += step

# ── Basse roulante (doubles croches, sauf sur la grosse caisse) ────────────
for j in range(int(STOP / (B / 4)) + 1):
    tt = j * B / 4
    if silent(tt) or tt < BAR or j % 4 == 0: continue
    m = ROOT[chord(tt + 1e-3)] - 12 + (12 if j % 4 == 2 else 0)
    n = int(.11 * SR); s = lpf(saw(hz(m), n) + .5 * saw(hz(m) * 1.005, n), 900 if tt >= T_DROP else 400)
    add(bass, mono(s * env(n, .003, .07)), tt, .34)

# ── Accords « stab » syncopés + écho ───────────────────────────────────────
PAT = [0, 3, 6, 10, 12, 14]   # positions en doubles croches dans la mesure
for bar in range(int(STOP / BAR) + 1):
    for p in PAT:
        tt = bar * BAR + p * B / 4
        if silent(tt) or tt >= STOP: continue
        hook = tt < T_DROP
        n = int(.24 * SR); s = np.zeros(n)
        for m in CH[chord(tt + 1e-3)]:
            for d in (-.008, 0, .008): s += saw(hz(m + 12) * (1 + d), n, rng.random())
        s = lpf(s, 1100 if hook else 3800) * env(n, .002, .09) / 6
        st = np.vstack([s, np.concatenate([np.zeros(int(.012 * SR)), s])[:n]])   # largeur stéréo
        add(stab, st, tt, .55 if hook else .75)
        add(stab, st[::-1], tt + .75 * B, .22)                                   # écho ping-pong

# ── Bruitages ──────────────────────────────────────────────────────────────
def boom(tt, a=1.0):
    n = int(1.8 * SR); x = np.arange(n) / SR
    s = np.sin(2 * np.pi * np.cumsum(34 + 110 * np.exp(-x * 9)) / SR) * env(n, .001, .6)
    s += .3 * lpf(rng.standard_normal(n), 2500) * env(n, .001, .15)
    add(fx, mono(s), tt, a)
def riser(t0, t1, a=.4):
    n = int((t1 - t0) * SR); p = np.arange(n) / n
    nz = hpf(rng.standard_normal(n), 400)
    tone = np.sin(2 * np.pi * np.cumsum(220 + 1800 * p ** 2) / SR)
    s = (nz * .5 + tone * .3) * p ** 2.4
    add(fx, np.vstack([s, np.roll(s, 300)]), t0, a)
def whoosh(tt, d=.4, a=.35):
    n = int(d * SR); p = np.arange(n) / n
    s = bpf(rng.standard_normal(n), 300, 4000) * np.sin(np.pi * p) ** 2
    add(fx, np.vstack([s * (1 - p), s * p]) * 1.4, tt - d * .8, a)
def pop(tt, a=.3, f=880):
    for j, ff in enumerate((f, f * 1.5)):
        n = int(.18 * SR); x = np.arange(n) / SR
        add(fx, mono(np.sin(2 * np.pi * ff * x) * env(n, .003, .05)), tt + j * .07, a)
def tap(tt, a=.3):
    n = int(.08 * SR); x = np.arange(n) / SR
    add(fx, mono((np.sin(2 * np.pi * 620 * x) + .4 * rng.standard_normal(n)) * np.exp(-x / .016)), tt, a)
def shimmer(tt, a=.08):
    for j, f in enumerate((1568, 2093, 2637, 3136)):
        n = int(2 * SR); x = np.arange(n) / SR
        add(fx, pan(np.sin(2 * np.pi * f * x) * np.exp(-x / .6) * np.minimum(1, x / .01), (-1) ** j * .5), tt + j * .05, a)

for k in range(4): pop(k * B, .32)
riser(BAR, T_DROP - .23, .5)
boom(T_DROP, 1.1); whoosh(T_DROP)
for k in range(1, 8): boom(T_DROP + k * B, .18)
whoosh(T_PHONE, .35, .45); boom(T_PHONE, .7)
for x in (C['v3'] - .03, C['v3'] + .43, C['v3'] + 1.06, C['v3'] + 1.92): pop(x, .18, 1320)
whoosh(T_QUIZ, .3, .35); boom(T_QUIZ, .5)
for k in range(5): tap(T_QUIZ + (k + 1) * B)
shimmer(T_QUIZ + 5 * B + .22, .05)
riser(T_END - 2 * BAR + 2 * B, T_END, .55)
boom(T_END, 1.2); whoosh(T_END, .5, .45); shimmer(T_END + .1)
pop(C['v7'] + 1.08, .28); pop(C['v7'] + 2.06, .28, 990)
boom(STOP, .9); shimmer(STOP, .06)

# ── Voix ───────────────────────────────────────────────────────────────────
voice = np.zeros((2, N))
for k in ('v1', 'v2', 'v3', 'v4', 'v5', 'v6', 'v7'):
    add(voice, mono(rd(f'voix_v2/{k}.wav')), C[k])

# ── Mixage ─────────────────────────────────────────────────────────────────
sb = (t % B) / B
pump = 1 - .7 * np.clip(1 - sb / .45, 0, 1) ** 2                     # pompe sur chaque temps
pump = np.where(t < BAR, 1, pump)
music = kick + clap + hats + (bass + stab) * pump
# accroche : son « derrière la porte du club » qui s'ouvre sur la montée
hook_lp = np.vstack([lpf(music[c], 600, 4) for c in range(2)])
op = np.clip((t - BAR) / (T_DROP - BAR), 0, 1) ** 2
wet = np.where(t < T_DROP, 1 - op, 0)
music = music * (1 - wet) + hook_lp * wet * 1.6
# queue : réverbe pauvre (échos filtrés) après l'arrêt
tail = np.zeros_like(music)
for d, g in ((.11, .5), (.23, .35), (.37, .22), (.52, .14)):
    s = int(d * SR); tail[:, s:] += g * lpf(music[:, :-s].copy(), 3000)
music = music + tail * (t >= STOP - .05)
vm = np.convolve((np.abs(voice[0]) > .015).astype(float), np.ones(int(.1 * SR)) / int(.1 * SR), 'same')
duck = 1 - .62 * np.clip(vm * 3, 0, 1)
def out(name, x):
    x = np.tanh(x / max(1e-9, np.max(np.abs(x))) * 1.25) / np.tanh(1.25) * .9    # léger écrêtage doux = plus de punch
    w = wave.open(name, 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x.T * 32767).astype(np.int16).tobytes()); w.close()
out('music_v2.wav', music + fx * .6)
out('audio_v2_musique.wav', (music * .8) * duck + fx * .45 + voice * 1.9)
out('audio_v2_voix_bruitages.wav', voice * 1.6 + fx * .5)
out('audio_v2_voix_seule.wav', voice)
print('ok', DUR)
