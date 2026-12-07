"""idek (à partir de 3 s) + son d'origine des passages story ; la musique s'efface sous les stories."""
import json, subprocess, sys, wave, numpy as np
SR = 48000; TMP = sys.argv[1]
P = json.load(open('bg_plan.json')); DUR = P['bounds'][-1] / 30; N = int(SR * DUR)
def load(args, out):
    subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y', *args, '-ar', str(SR), '-ac', '2', out], check=True)
    w = wave.open(out); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).reshape(-1, 2).T / 32768; return x
mus = load(['-ss', '3', '-t', str(DUR + .5), '-i', 'musique_idek.mp3'], f'{TMP}/m.wav')[:, :N]
mus = np.pad(mus, ((0, 0), (0, N - mus.shape[1])))
t = np.arange(N) / SR
g = np.ones(N); st = np.zeros((2, N))
for p in P['story']:
    d = p['t1'] - p['t0']
    x = load(['-ss', str(p['ss']), '-t', str(d), '-i', 'rushes/story_2911.mp4', '-vn'], f'{TMP}/s.wav')
    a = int(p['t0'] * SR); n = min(x.shape[1], N - a)
    env = np.minimum(1, np.arange(n) / (.06 * SR)) * np.minimum(1, (n - np.arange(n)) / (.12 * SR))
    st[:, a:a + n] += x[:, :n] * env
    k = np.clip(np.minimum((t - p['t0'] + .08) / .12, (p['t1'] + .1 - t) / .2), 0, 1)
    g *= 1 - (1 - 10 ** (-20 / 20)) * k          # musique à -20 dB sous la story
rms = lambda v: np.sqrt(np.mean(v ** 2) + 1e-12)
st *= rms(mus) / max(1e-9, rms(st[st != 0])) * 1.05
fade = np.minimum(1, t / .08) * np.clip((DUR - t) / 1.8, 0, 1)
mix = (mus * g + st) * fade
mix = np.tanh(mix * 1.1) / np.tanh(1.1); mix /= max(1, np.abs(mix).max() / .95)
w = wave.open('audio_mix_brut.wav', 'w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((mix.T * 32767).astype(np.int16).tobytes()); w.close(); print('ok', round(DUR, 2))
