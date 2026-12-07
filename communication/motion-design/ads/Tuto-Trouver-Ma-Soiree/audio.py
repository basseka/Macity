"""Bande son du tuto « 3 façons de trouver ta soirée », sans musique : voix d'Henri (calée par timeline.py)
+ bruitages discrets. Écrit audio_voix_seule.wav et audio_voix_bruitages.wav.
Les instants des taps sont lus dans voix/taps.json (exporté depuis tuto.html par render_node)."""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
TAPS = json.load(open('voix/taps.json'))
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
rng = np.random.default_rng(5); fx = np.zeros(N)
def add(sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: fx[i:i+n] += sig[:n]
def click(tt, a=.35):
    n = int(.04*SR); x = np.arange(n)/SR
    add(a*np.sin(2*np.pi*1800*x)*np.exp(-x/.008) + .12*rng.standard_normal(n)*np.exp(-x/.004), tt)
def whoosh(tt, a=.3, d=.5):
    n = int(d*SR); x = np.arange(n)/SR; no = np.convolve(rng.standard_normal(n), np.ones(10)/10, 'same')
    add(a*no*np.sin(np.pi*x/d)**2, tt - d/2)
def ding(tt, notes=(76, 83), a=.25):
    hz = lambda m: 440*2**((m-69)/12)
    for j, m in enumerate(notes):
        n = int(1.0*SR); x = np.arange(n)/SR; add(a*np.sin(2*np.pi*hz(m)*x)*np.exp(-x/.3), tt + j*.11)
def buzz(tt, d=.35, a=.12):  # grésillement de néon (horloge 20:00)
    n = int(d*SR); x = np.arange(n)/SR
    add(a*np.sign(np.sin(2*np.pi*100*x))*(rng.random(n) > .4)*np.exp(-x/.25), tt)
for tt in TAPS: click(tt)
buzz(.7); ding(.75, (72,), .18)
for i, tt in enumerate((V['a2'] + .5, V['a2'] + .85, V['a2'] + 1.2)): ding(tt, ((76,), (79,), (84,))[i], .14)
for tw in (V['a2_end'] + .4, V['c1'] - .5, V['d1'] - .45): whoosh(tw, .22)
ding(V['c5'] - .4, (79, 84), .18); ding(V['d4'] - .2, (79, 84), .18); ding(V['e1'] - .4, (72, 76, 79), .2)
t = np.arange(N)/SR; fade = np.minimum(1, (DUR - t)/.8)
for name, mix in (('audio_voix_seule.wav', voice), ('audio_voix_bruitages.wav', voice + .8*fx)):
    m = mix*fade; m = m/np.max(np.abs(m))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((m*32767).astype(np.int16).tobytes()); w.close()
print('ok', DUR, len(TAPS), 'taps')
