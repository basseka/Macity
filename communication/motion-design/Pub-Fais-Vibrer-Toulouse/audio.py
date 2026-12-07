"""Bande son premium « Fais vibrer Toulouse » : deep house chaude 118 BPM, synthétisée, libre de droits.
Piano électrique (accords de 9e), basse ronde, kick feutré, shaker, nappe aérienne, vraie réverbération (convolution).
Accroche : nappe + impact grave dès 0 s. Salle vide : la musique s'étouffe (filtre), battement lointain.
Retour plein sur « Tu organises ». Énigme : tout se retire, tic discret + souffle montant, puis logo : impact grave,
accord lumineux et scintillement. Sorties : audio_voix.wav, music.wav, audio_voix_seule.wav"""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); MO = json.load(open('voix/mots.json')); DUR = V['DUR']; N = int(SR*DUR)
a, c, d, e, f, b, g1, g2, h = (V[k] for k in ('a1', 'c1', 'd1', 'e1', 'f1', 'b1', 'g1', 'g2', 'h1'))
SC = [c - .25, d - .3, e - .3, f - .3, b - .3, g1 - .3, g2 - .2, h - .3]
EMPTY = a + MO['a1'][3] - .12
BACK = c - .25
Q0 = g1 + MO['g1'][1] - .3; Q1 = g2 - .05
STOP = DUR - 2.0
rng = np.random.default_rng(3)
hz = lambda m: 440*2**((m-69)/12)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
def lp1(x, fc):                       # passe-bas 1 pôle
    al = 1 - np.exp(-2*np.pi*fc/SR); y = np.zeros_like(x); s = 0.
    for i in range(len(x)): s += al*(x[i] - s); y[i] = s
    return y
def lpf(x, fc):                       # passe-bas rapide par FFT (doux)
    X = np.fft.rfft(x); fq = np.fft.rfftfreq(len(x), 1/SR)
    return np.fft.irfft(X/np.sqrt(1 + (fq/fc)**4), len(x))
def env(n, at, rel, dur):
    x = np.arange(n)/SR; return np.minimum(1, x/at)*np.exp(-x/rel)*np.minimum(1, np.maximum(0, dur - x)/.03), x
def epiano(m, dur, g=1.):             # piano électrique type Rhodes
    n = int(dur*SR); en, x = env(n, .004, .9, dur); fq = hz(m)
    trem = 1 + .12*np.sin(2*np.pi*4.5*x)
    s = np.sin(2*np.pi*fq*x + .8*np.exp(-x*6)*np.sin(2*np.pi*fq*x)) + .25*np.sin(4*np.pi*fq*x)*np.exp(-x*3) + .08*np.sin(2*np.pi*fq*7*x)*np.exp(-x*25)
    return g*s*en*trem
def sub(m, dur, g=1.):
    n = int(dur*SR); en, x = env(n, .01, .5, dur); fq = hz(m)
    return g*(np.sin(2*np.pi*fq*x) + .2*np.sin(4*np.pi*fq*x))*en
def kick(g=1.):
    n = int(.4*SR); x = np.arange(n)/SR
    return g*np.sin(2*np.pi*np.cumsum(42 + 90*np.exp(-x*28))/SR)*np.exp(-x/.16)
def shaker(g=1.):
    n = int(.09*SR); x = np.arange(n)/SR; s = rng.standard_normal(n); s = s - np.convolve(s, np.ones(5)/5, 'same')
    return g*s*np.sin(np.pi*x/.09)**3
def rim(g=1.):
    n = int(.05*SR); x = np.arange(n)/SR
    return g*(np.sin(2*np.pi*1700*x) + .5*rng.standard_normal(n))*np.exp(-x/.008)
def pad(ms, dur, g=1.):
    n = int(dur*SR); x = np.arange(n)/SR
    s = sum(np.sin(2*np.pi*hz(m)*(1 + dd)*x + dd*900) for m in ms for dd in (-.003, 0, .003))
    return g*s/len(ms)/3*np.minimum(1, x/1.2)*np.minimum(1, np.maximum(0, dur - x)/1.2)
def swell(dur, g=1.):                 # souffle inversé qui monte
    n = int(dur*SR); x = np.arange(n)/SR; s = rng.standard_normal(n)
    return g*lpf(s, 6000)*(x/dur)**3
def boom(g=1.):
    n = int(2.5*SR); x = np.arange(n)/SR
    return g*np.sin(2*np.pi*np.cumsum(30 + 60*np.exp(-x*6))/SR)*np.exp(-x/.8)
def chime(m, g=1.):
    n = int(2.5*SR); x = np.arange(n)/SR; fq = hz(m)
    return g*(np.sin(2*np.pi*fq*x) + .3*np.sin(2*np.pi*fq*2.01*x)*np.exp(-x*2))*np.exp(-x/.9)*np.minimum(1, x/.002)
BPM = 127; beat = 60/BPM; bar = 4*beat
# Am9 · Fmaj9 · Cmaj9 · Em7 (voicings ouverts)
CH = [(57, 64, 67, 71, 72), (53, 60, 64, 67, 69), (48, 55, 59, 62, 64), (52, 59, 62, 67, 71)]
ROOT = [33, 29, 36, 28]
drums = np.zeros(N); keys = np.zeros(N); bass = np.zeros(N); air = np.zeros(N); fx = np.zeros(N)
def groove(tt): return tt < EMPTY or (BACK <= tt < Q0) or (Q1 + bar <= tt < STOP)
bi = 0
while bi*beat < STOP + bar:
    tt = bi*beat; ci = (bi // 4) % 4; ch = CH[ci]
    full = groove(tt) and tt > .05
    if full and tt < STOP:
        add(drums, kick(.85), tt)
        for q in (.5,): add(drums, shaker(.22), tt + q*beat)
        for q in (.25, .75): add(drums, shaker(.09), tt + q*beat)
        if bi % 4 == 3: add(drums, rim(.18), tt + .75*beat)
        add(bass, sub(ROOT[ci] + 12, beat*.8, .5), tt + .5*beat)
    if bi % 4 == 0 and tt < STOP + .1:
        # accords : sur la mesure, avec une syncope ; présents aussi hors groove (plus doux)
        gk = .09 if full else .05
        for j, m in enumerate(ch): add(keys, epiano(m, bar*.95, gk), tt + j*.012)
        if full:
            for j, m in enumerate(ch[1:]): add(keys, epiano(m, beat*1.4, .05), tt + 2.5*beat + j*.01)
    bi += 1
# nappe aérienne continue
for k in range(int(STOP/bar) + 1):
    ci = (k*4 // 4) % 4
    add(air, pad([m + 12 for m in CH[ci][1:4]], bar + 1.2, .05), k*bar - .3)
# motif mélodique discret (aigu, épars) sur les passages pleins
MEL = [(0, 76), (1.5, 79), (3, 74), (6, 72), (7.5, 76), (10, 71), (12, 74), (13.5, 72)]
r = 0
while r*4*bar < STOP:
    for off, m in MEL:
        tt = r*4*bar + off*beat
        if groove(tt) and tt < STOP: add(keys, epiano(m + 12, 1.2, .035), tt)
    r += 1
# ACCROCHE : impact grave + chime dès 0
add(fx, boom(.8), 0); add(fx, chime(81, .06), 0); add(fx, chime(88, .04), .05)
# chiffres : léger « tick » lumineux sur le compteur
for j in range(10): add(fx, chime(96 + (j % 3)*2, .012), .1 + j*.11)
# SALLE VIDE : battement lointain
for tt in np.arange(EMPTY + .2, BACK - .3, .6): add(fx, kick(.35), tt); add(fx, kick(.2), tt + .22)
# transitions : souffle montant avant chaque scène
for s in SC: add(fx, swell(.7, .07), s - .7)
add(fx, swell(1.6, .12), BACK - 1.6); add(fx, boom(.55), BACK)
# publié / résultat / logo : chimes
P = e + .75
for j, m in enumerate((84, 88, 91)): add(fx, chime(m, .05), P + .2 + j*.09)
add(fx, boom(.3), f + .1)
for j in range(3): add(fx, chime(91 + j*2, .04), b + .6 + j*.45)
add(fx, boom(.35), b + MO['b1'][1] - .15)
# rafale de pops (stories qui apparaissent sur la carte)
for j in range(6): add(fx, chime(93 + (j % 3)*3, .02), f + MO['f1'][1] - .2 + j*.1)
# ÉNIGME : tic discret + souffle montant, puis révélation
k = 0
while Q0 + .3 + k*beat < Q1 - .2:
    add(fx, chime(100, .02), Q0 + .3 + k*beat); k += 1
add(fx, swell(Q1 - Q0, .2), Q0)
add(fx, boom(1.), Q1)
for j, m in enumerate((45, 57, 64, 67, 71, 76)): add(fx, epiano(m, 3, .07), Q1 + j*.03)
for j, m in enumerate((88, 91, 95, 100, 103)): add(fx, chime(m, .045), Q1 + .15 + j*.12)
# fin : accord tenu
for j, m in enumerate((45, 57, 64, 67, 71, 76)): add(fx, epiano(m, 2.4, .06), STOP + j*.02)
# filtre d'étouffement : salle vide + énigme
t = np.arange(N)/SR
music = drums*.9 + keys + bass + air
muff = np.where((t >= EMPTY) & (t < BACK), 1., 0.) + np.where((t >= Q0) & (t < Q1), 1., 0.)
muff = np.convolve(muff, np.ones(int(.25*SR))/int(.25*SR), 'same')
music = music*(1 - muff) + lpf(music, 380)*muff*.75
# réverbération par convolution (réponse impulsionnelle synthétique 2,6 s)
def reverb(x, wet=.22, dur=2.6):
    n = int(dur*SR); xi = np.arange(n)/SR
    ir = rng.standard_normal(n)*np.exp(-xi/(dur/6.9)); ir = lpf(ir, 7000); ir[:int(.012*SR)] = 0; ir /= np.sqrt(np.sum(ir**2))
    L = len(x) + n; F = 1 << int(np.ceil(np.log2(L)))
    y = np.fft.irfft(np.fft.rfft(x, F)*np.fft.rfft(ir, F), F)[:len(x)]
    return x + wet*y
mix = reverb(music, .25) + reverb(fx, .4)
voice = np.zeros(N)
for kk in [kk for kk in V if not kk.endswith('_end') and kk != 'DUR']:
    w = rd(f'voix/{kk}.wav'); i = int(V[kk]*SR); voice[i:i+len(w)] += w[:N-i]
voice = voice + .06*reverb(voice, 1., 1.2) - .06*voice      # légère ambiance sur la voix
fade = np.minimum(1, (DUR - t)/1.2)*np.minimum(1, t/.003)
ve = np.convolve(np.abs(voice), np.ones(4410)/4410, 'same')
duck = 1 - .5*np.clip(ve/.045, 0, 1)
def out(name, sig):
    sig = np.tanh(sig/np.max(np.abs(sig))*1.15)/np.tanh(1.15)*.93
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((sig*32767).astype(np.int16).tobytes()); w.close()
out('music.wav', mix*fade)
out('audio_voix.wav', (.33*mix/np.max(np.abs(mix))*duck + voice)*fade)
out('audio_voix_seule.wav', voice*fade)
print('ok', DUR)
