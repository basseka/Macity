"""Bande son pub « Toute ta ville dans ta poche » : musique hypnotique synthétisée, libre de droits (120 BPM, la mineur,
arpège en doubles croches, basse en contretemps), impacts sur chaque changement de scène, montées avant « Ma City » et « égalé »,
passage étouffé sur « toujours imité » (la copie) puis drop plein sur « jamais égalé » (l'original).
Sorties : audio_voix.wav (voix + musique), music.wav (musique seule),
audio_voix_seule.wav (voix sans rien) et audio_voix_bruitages.wav (voix + bruitages, sans musique)."""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR * DUR)
t = np.arange(N) / SR
rng = np.random.default_rng(7)
BEAT = .5; BAR = 4 * BEAT
hz = lambda m: 440 * 2 ** ((m - 69) / 12)

def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float) / 32768
def env(n, a=.005, d=.2):
    x = np.arange(n) / SR; return np.minimum(1, x / a) * np.exp(-x / d)
def add(buf, sig, start):
    i = int(round(start * SR)); n = min(len(sig), N - i)
    if n > 0 and i >= 0: buf[i:i + n] += sig[:n]
def lp(x, k):  # passe-bas simple (moyenne glissante)
    return np.convolve(x, np.ones(k) / k, 'same')

# ── Voix ───────────────────────────────────────────────────────────────────
voice = np.zeros(N)
for k in ('v1', 'v2', 'v3', 'v4', 'v5'):
    add(voice, rd(f'voix/{k}.wav') * 1.1, V[k])

# ── Sections ───────────────────────────────────────────────────────────────
IMITE = (12.0, V['v5'] - .05)     # passage « copie » : étouffé, sans grosse caisse
END = 20.0                        # fin du groove, puis queue de réverbe
CH = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]   # Am F C G
ROOT = [33, 29, 36, 31]
chord = lambda tt: int(tt // BAR) % 4

drums, bass, arp, pads, fx = (np.zeros(N) for _ in range(5))
k = 0
while k * BEAT < END:
    tb = k * BEAT; ci = chord(tb + .01)
    copy = IMITE[0] <= tb < IMITE[1]
    if not copy:
        kn = int(.32 * SR); xk = np.arange(kn) / SR
        add(drums, .9 * np.sin(2 * np.pi * np.cumsum(48 + 140 * np.exp(-xk * 38)) / SR) * env(kn, .001, .15), tb)
        if k % 2 == 1:   # clap sur 2 et 4
            for d in (0, .012, .024):
                cn = int(.16 * SR); add(drums, .2 * np.convolve(rng.standard_normal(cn), [1, -1], 'same') * env(cn, .001, .05), tb + d)
    # charleston ouvert sur le contretemps, shaker en doubles croches
    hn = int(.1 * SR); add(drums, (.05 if copy else .14) * np.diff(rng.standard_normal(hn + 1)) * env(hn, .001, .04), tb + BEAT / 2)
    for q in (1, 3):
        sn = int(.035 * SR); add(drums, .05 * np.diff(rng.standard_normal(sn + 1)) * env(sn, .001, .01), tb + q * BEAT / 4)
    # basse en contretemps (dents de scie filtrée)
    bn = int(.22 * SR); xb = np.arange(bn) / SR; f = hz(ROOT[ci] + 12)
    saw = 2 * ((xb * f) % 1) - 1
    add(bass, (.12 if copy else .3) * lp(saw, 14) * env(bn, .004, .09), tb + BEAT / 2)
    k += 1

# arpège hypnotique en doubles croches + écho
j = 0
while j * BEAT / 4 < END:
    tt = j * BEAT / 4; ch = CH[chord(tt + .01)]
    notes = list(ch) + [x + 12 for x in ch]
    m = notes[[0, 2, 4, 1, 3, 5, 4, 2][j % 8]] + 12
    copy = IMITE[0] <= tt < IMITE[1]
    n = int(.28 * SR); x = np.arange(n) / SR
    det = 1 + (.012 * np.sin(2 * np.pi * 5 * x) if copy else 0)   # la copie chevrote
    s = (np.sin(2 * np.pi * hz(m) * det * x) + .35 * np.sin(2 * np.pi * 2 * hz(m) * x) + .15 * np.sin(2 * np.pi * 3 * hz(m) * x)) * np.exp(-x / .1)
    if copy: s = np.round(s * 6) / 6      # grain lo-fi
    a = .085 if tt > 1.75 else .05
    add(arp, a * s, tt); add(arp, a * .35 * s, tt + .375); add(arp, a * .15 * s, tt + .75)
    j += 1

# nappe (accords tenus, douce)
for b in range(int(END / BAR) + 1):
    t0 = b * BAR; ch = CH[b % 4]; n = int(BAR * SR); x = np.arange(n) / SR
    s = sum(np.sin(2 * np.pi * hz(m) * x) + .5 * np.sin(2 * np.pi * hz(m) * 1.003 * x) for m in ch)
    add(pads, .025 * s * np.minimum(1, x / .3) * np.minimum(1, (BAR - x) / .3), t0)

# ── Effets ─────────────────────────────────────────────────────────────────
def boom(tt, a=1.0):
    n = int(1.4 * SR); x = np.arange(n) / SR
    add(fx, a * .8 * np.sin(2 * np.pi * np.cumsum(32 + 90 * np.exp(-x * 9)) / SR) * env(n, .001, .5), tt)
    nz = lp(rng.standard_normal(n), 3) * env(n, .001, .12); add(fx, a * .25 * nz, tt)
def riser(t0, t1, a=.4):
    n = int((t1 - t0) * SR); x = np.arange(n) / SR; p = x / (t1 - t0)
    nz = rng.standard_normal(n) - lp(rng.standard_normal(n), 30)
    tone = np.sin(2 * np.pi * np.cumsum(200 + 1400 * p ** 2) / SR)
    add(fx, a * (nz * .6 + tone * .3) * p ** 2.5, t0)
def whoosh(tt, d=.35, a=.25):
    n = int(d * SR); x = np.arange(n) / SR; p = x / d
    add(fx, a * lp(rng.standard_normal(n), 8) * np.sin(np.pi * p) ** 2, tt - d * .8)
def tick(tt, a=.12):
    n = int(.05 * SR); x = np.arange(n) / SR
    add(fx, a * np.sin(2 * np.pi * 2400 * x) * np.exp(-x / .01), tt)

boom(0, 1.0)
for i in range(1, 7): tick(i * .25)
riser(.9, 1.75, .3); boom(1.75, .7)
for tt in (4, 6, 8): whoosh(tt); boom(tt, .55)
riser(8.4, 10, .55); boom(10, 1.1)
whoosh(12); boom(12, .6)
riser(13.2, V['v5'] - .05, .4); boom(V['v5'] - .05, 1.2); boom(V['v5'] + .42, .6)
riser(15.2, 16, .3); boom(16, .9)
boom(END, .8)

# ── Mixage ─────────────────────────────────────────────────────────────────
music = drums + bass + arp + pads
# passage « copie » étouffé
cmask = ((t >= IMITE[0]) & (t < IMITE[1])).astype(float)
cmask = lp(cmask, int(.03 * SR))
music = music * (1 - cmask) + lp(music, 18) * cmask * 1.2
# fondu final
music *= np.clip((DUR - t) / (DUR - END), 0, 1) ** .7 * (t > END) + (t <= END)
music += fx
# atténuation sous la voix
vm = lp((np.abs(voice) > .01).astype(float), int(.12 * SR))
duck = 1 - .45 * np.clip(vm * 3, 0, 1)

def out(name, x):
    x = x / max(1e-9, np.max(np.abs(x))) * .89
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
out('music.wav', music)
out('audio_voix.wav', music * duck + voice * 1.6)
# versions sans musique : voix seule, et voix + bruitages (impacts, montées, whooshes)
out('audio_voix_seule.wav', voice)
out('audio_voix_bruitages.wav', fx * .3 + voice * 1.6)
print('ok', DUR)
