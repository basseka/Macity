"""Mix voix + « idek » (fichier fourni par l'utilisateur), joué à partir de 3 s, ducking sous la voix, clics photo, fondu final."""
import json, subprocess, wave, numpy as np
from scipy.signal import butter, sosfilt
SR = 48000
DUR = 27.887; N = int(SR * DUR)
TH = {}
def rd(p):
    w = wave.open(p); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).reshape(-1, w.getnchannels()).T / 32768
    return x if w.getframerate() == SR else None
subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y', '-ss', '3', '-t', str(DUR + .5), '-i', 'musique_idek.mp3', '-ar', str(SR), '-ac', '2', '/tmp/claude-1353404749/-home-carlos-basseka-celadodc-rswl-com-Bureau-cba-appli-pulz-app/309f7df3-45c2-4ecf-adf2-0c923145b0b4/scratchpad/lv/_idek.wav'], check=True)
mus = rd('/tmp/claude-1353404749/-home-carlos-basseka-celadodc-rswl-com-Bureau-cba-appli-pulz-app/309f7df3-45c2-4ecf-adf2-0c923145b0b4/scratchpad/lv/_idek.wav')[:, :N]; mus = np.pad(mus, ((0, 0), (0, N - mus.shape[1])))
subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y', '-i', 'audio_voix_seule.wav', '-ar', str(SR), '-ac', '2', '/tmp/claude-1353404749/-home-carlos-basseka-celadodc-rswl-com-Bureau-cba-appli-pulz-app/309f7df3-45c2-4ecf-adf2-0c923145b0b4/scratchpad/lv/_voix.wav'], check=True)
voice = rd('/tmp/claude-1353404749/-home-carlos-basseka-celadodc-rswl-com-Bureau-cba-appli-pulz-app/309f7df3-45c2-4ecf-adf2-0c923145b0b4/scratchpad/lv/_voix.wav')[:, :N]; voice = np.pad(voice, ((0, 0), (0, N - voice.shape[1])))
# présence de la voix (enveloppe lissée) -> ducking de la musique
v = np.abs(voice).mean(0); hop = 480
e = np.array([v[i:i + hop].max() for i in range(0, N, hop)]); e = (e > .02).astype(float)
sm = np.zeros_like(e); a = 0
for i, x in enumerate(e): a = a + (x - a) * (.5 if x > a else .06); sm[i] = a
duck = np.repeat(sm, hop)[:N]
rms = lambda x: np.sqrt(np.mean(x ** 2) + 1e-12)
vr = rms(voice[0][np.abs(voice[0]) > .01]); mr = rms(mus[0])
m_lvl = vr / mr * 10 ** (-9 / 20)                       # musique à -9 dB sous la voix quand elle parle
g = m_lvl * (1 + (10 ** (5 / 20) - 1) * (1 - duck))     # remonte de 5 dB dans les silences
t = np.arange(N) / SR
# 16-22 s : focus voix, musique baissée de 8 dB de plus (rampes de 0,4 s)
cut = np.clip(np.minimum((t - 15.8) / .4, (22.2 - t) / .4), 0, 1)
g *= 1 - (1 - 10 ** (-8 / 20)) * cut
g *= np.minimum(1, t / .15) * np.clip((DUR - t) / 1.4, 0, 1)
# voix : petit coup de présence (passe-haut 90 Hz)
voice = sosfilt(butter(2, 90, 'high', fs=SR, output='sos'), voice)
fx = np.zeros((2, N)); rng = np.random.default_rng(3)
for tt in TH.get('shut', []):
    for j, dt in enumerate((0, .045)):
        n = int(.035 * SR); x = np.arange(n) / SR; s = int((tt + dt) * SR)
        if s + n < N: fx[:, s:s + n] += sosfilt(butter(2, 2500, 'high', fs=SR, output='sos'), rng.standard_normal(n)) * np.exp(-x / .006) * .12 * (1 - .3 * j)
mix = voice * 1.1 + mus * g + fx
mix = np.tanh(mix * 1.15) / np.tanh(1.15)   # limiteur doux pour garder du volume
mix /= max(1, np.abs(mix).max() / .97)
w = wave.open('audio_voix_idek.wav', 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((mix.T * 32767).astype(np.int16).tobytes()); w.close()
w = wave.open('audio_idek_seule.wav', 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes(((mus * np.minimum(1, t / .15) * np.clip((DUR - t) / 1.4, 0, 1) * .9 / max(1e-9, np.abs(mus).max())).T * 32767).astype(np.int16).tobytes()); w.close()
print('ok', round(DUR, 2), 'pic', round(float(np.abs(mix).max()), 2))
