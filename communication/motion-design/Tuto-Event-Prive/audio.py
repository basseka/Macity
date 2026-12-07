"""Bande son du tuto event privé, sans musique : voix d'Henri (calée par timeline.py) + bruitages discrets.
Écrit audio_voix_seule.wav et audio_voix_bruitages.wav."""
import numpy as np, wave, json
SR = 44100
V = json.load(open('voix/cues.json')); DUR = V['DUR']; N = int(SR*DUR)
def rd(p):
    w = wave.open(p); return np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(float)/32768
voice = np.zeros(N)
for k in [k for k in V if not k.endswith('_end') and k != 'DUR']:
    a = rd(f'voix/{k}.wav'); i = int(V[k]*SR); voice[i:i+len(a)] += a[:N-i]
rng = np.random.default_rng(3); fx = np.zeros(N)
def add(sig, start):
    i = int(start*SR); n = min(len(sig), N-i)
    if n > 0 and i >= 0: fx[i:i+n] += sig[:n]
def click(tt, a=.35):
    n = int(.04*SR); x = np.arange(n)/SR
    add(a*np.sin(2*np.pi*1800*x)*np.exp(-x/.008) + .12*rng.standard_normal(n)*np.exp(-x/.004), tt)
def whoosh(tt, a=.3, d=.5):
    n = int(d*SR); x = np.arange(n)/SR; no = np.convolve(rng.standard_normal(n), np.ones(10)/10, 'same')
    add(a*no*np.sin(np.pi*x/d)**2, tt - d/2)
def tick(tt, a=.18):
    n = int(.025*SR); x = np.arange(n)/SR; add(a*np.sin(2*np.pi*3200*x)*np.exp(-x/.004), tt)
def ding(tt, notes=(76, 83), a=.25):
    hz = lambda m: 440*2**((m-69)/12)
    for j, m in enumerate(notes):
        n = int(1.0*SR); x = np.arange(n)/SR; add(a*np.sin(2*np.pi*hz(m)*x)*np.exp(-x/.3), tt + j*.11)
def unlock(tt):  # clac métallique du cadenas
    n = int(.12*SR); x = np.arange(n)/SR
    add(.45*(np.sin(2*np.pi*900*x) + .6*np.sin(2*np.pi*2300*x))*np.exp(-x/.02) + .2*rng.standard_normal(n)*np.exp(-x/.01), tt)
    add(.3*np.sin(2*np.pi*600*x)*np.exp(-x/.03), tt + .09)
# mêmes instants que tuto.html
T_PUB = V['b1_end']+.3; T_PRIV = V['b2']+.55; T_POST = V['c2']+.35; T_DATE = V['c2']+1.75
T_SEAT = V['f2']+.5; T_SW = V['f3']+.7; T_CREATE = V['g1']+.95; T_SHARE = V['g2']+.25; T_WA = T_SHARE+.45
T_LINK = V['h1']+.55; T_VAULT = T_LINK+.3; T_OPEN = V['h1_end']+.35; T_OPENED = T_OPEN+.85; T_GO = V['h3']+.55
T_HOST = V['i1']+.2; T_TAB1 = V['i2']+1.0; T_TAB2 = V['i2']+2.2; T_CHAT = V['i3']+.5; T_EDIT = V['i3']+2.1
for tt in (T_PUB, T_PRIV, T_POST, T_DATE, T_SEAT, T_SW, T_CREATE, T_SHARE, T_LINK, T_OPEN, T_GO, T_TAB1, T_TAB2, T_CHAT, T_EDIT): click(tt)
# frappe au clavier
for a, b, nch in [(V['c2']+.8, V['c2']+1.5, 9), (V['c2']+2.3, V['c2']+2.7, 4), (V['d1']+.2, V['d1']+2.9, 22),
                  (V['e1_end']+.05, V['e1_end']+.95, 4), (T_SEAT+.3, T_SEAT+.45, 2), (V['h1']+1.35, V['h1']+2.2, 4)]:
    for k in range(nch): tick(a + (b-a)*k/max(1, nch-1))
# code des 4 points de l'accroche + roue du coffre
for i in range(4): tick(.5 + i*.35, .3)
whoosh(2.6, .25, .8)
# verrouillage des champs, coffre créé, message envoyé, coffre ouvert, inscrit
for i in range(3): unlock(V['d2']+.35 + i*.15)
ding(T_CREATE+.4); whoosh(T_WA+.2); ding(T_WA+.5, (81,), .18); ding(V['g2_end']-.3, (79,), .15)
unlock(T_OPEN+.1); ding(T_OPEN+.35, (72, 76, 79), .22); ding(T_GO+.2, (79, 84), .2)
for tw in (V['a2_end']+.3, T_VAULT, T_OPENED, T_HOST, V['i3_end']+.9): whoosh(tw, .22)
t = np.arange(N)/SR; fade = np.minimum(1, (DUR - t)/.8)
for name, mix in (('audio_voix_seule.wav', voice), ('audio_voix_bruitages.wav', voice + .8*fx)):
    m = mix*fade; m = m/np.max(np.abs(m))*.92
    w = wave.open(name, 'w'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((m*32767).astype(np.int16).tobytes()); w.close()
print('ok', DUR)
