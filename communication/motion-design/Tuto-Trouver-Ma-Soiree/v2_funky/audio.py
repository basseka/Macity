"""Bande son v2 funky (voix de Denise) : voix seule, voix + bruitages, voix + bruitages + beat funky (option).
Écrit audio_voix_seule.wav, audio_voix_bruitages.wav, audio_voix_beat.wav (stéréo 48 kHz)."""
import numpy as np, wave, json
SR = 48000
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
TH = json.load(open('voix/taps.json')); TAPS, HITS = TH['taps'], TH['hits']
def rd(p):
    w = wave.open(p); sr = w.getframerate(); a = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
    return np.interp(np.arange(0, len(a), sr/SR), np.arange(len(a)), a)
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
rng = np.random.default_rng(7)
def mk(): return np.zeros(N)
def add(buf, sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: buf[i:i+n] += sig[:n]
x_ = lambda d: np.arange(int(d*SR))/SR
fx = mk()
def click(tt): x = x_(.04); add(fx, .35*np.sin(2*np.pi*1800*x)*np.exp(-x/.008) + .12*rng.standard_normal(len(x))*np.exp(-x/.004), tt)
def hit(tt, a=.55):  # coup de basse + claquement
    x = x_(.45); f = 110*np.exp(-x*9) + 45
    add(fx, a*np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-x/.16), tt); add(fx, .25*rng.standard_normal(len(x))*np.exp(-x/.02), tt)
def whoosh(tt, a=.3, d=.4):
    x = x_(d); no = np.convolve(rng.standard_normal(len(x)), np.ones(8)/8, 'same'); add(fx, a*no*np.sin(np.pi*x/d)**2, tt - d/2)
def scratch(tt):  # « scratch » de vinyle pour le STOP
    x = x_(.32); f = 300 + 900*np.abs(np.sin(2*np.pi*6*x))
    add(fx, .35*np.sin(2*np.pi*np.cumsum(f)/SR)*(.5 + .5*rng.standard_normal(len(x))*.3)*np.exp(-x/.2), tt)
def ding(tt, notes=(76, 83), a=.22):
    for j, m in enumerate(notes):
        x = x_(.8); add(fx, a*np.sin(2*np.pi*440*2**((m-69)/12)*x)*np.exp(-x/.25), tt + j*.08)
for tt in TAPS: click(tt); ding(tt + .05, (79, 86), .16)
for tt in HITS: hit(tt); whoosh(tt - .05, .2)
scratch(V['a2'] - .05)
ding(V['d2'] - .1, (72, 79, 84), .2)
# beat funky 116 bpm : kick sur 1 et 3 (+ syncope), caisse claire 2 et 4, charleston en doubles croches
beat = mk(); bpm = 116; q = 60/bpm
x = x_(.3); kick = np.sin(2*np.pi*np.cumsum(120*np.exp(-x*30) + 48)/SR)*np.exp(-x/.12)
x = x_(.2); snare = (.6*rng.standard_normal(len(x)) + .5*np.sin(2*np.pi*190*x))*np.exp(-x/.06)
x = x_(.05); hat = rng.standard_normal(len(x))*np.exp(-x/.01); hat = np.diff(hat, prepend=0)
x = x_(.22)
t0 = V['a2']  # le beat démarre au STOP
k = 0
while t0 + k*q/4 < DUR - 1.2:
    tt = t0 + k*q/4; s = k % 16
    if s in (0, 6, 8, 11): add(beat, .55*kick, tt)
    if s in (4, 12): add(beat, .35*snare, tt)
    add(beat, (.10 if s % 2 else .06)*hat, tt)
    if s in (0, 3, 8, 10, 14):  # basse funky
        note = [41, 41, 44, 46, 39][[0, 3, 8, 10, 14].index(s)]
        add(beat, .22*np.sign(np.sin(2*np.pi*440*2**((note-69)/12)*x))*np.exp(-x/.09), tt)
    k += 1
beat = np.convolve(beat, np.ones(4)/4, 'same')
t = np.arange(N)/SR; fade = np.minimum(1, (DUR - t)/.7)
# la voix passe devant : le beat baisse quand elle parle
env = np.convolve((np.abs(voice) > .02).astype(float), np.ones(int(.15*SR))/int(.15*SR), 'same')
duck = 1 - .45*np.clip(env*3, 0, 1)
for name, mix in (('audio_voix_seule.wav', voice), ('audio_voix_bruitages.wav', voice + .7*fx),
                  ('audio_voix_beat.wav', voice + .6*fx + .55*beat*duck)):
    m = mix*fade; m = m/np.max(np.abs(m))*.92; st = np.repeat(m[:, None], 2, axis=1)
    w = wave.open(name, 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((st*32767).astype(np.int16).tobytes()); w.close()
print('ok', DUR, len(TAPS), len(HITS))
