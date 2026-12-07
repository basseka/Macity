"""Découpe les captures de grille Instagram (grilles/etoileN.png) en cases (cases/gN_rR_cC.png)."""
import glob, os, subprocess, numpy as np
os.makedirs('cases', exist_ok=True)
def rd(p):
    w, h = map(int, subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'stream=width,height', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout.strip().split(','))
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(h, w, 3).astype(float)
def runs(mask, minlen):
    out, s = [], None
    for i, m in enumerate(list(mask) + [False]):
        if m and s is None: s = i
        if not m and s is not None:
            if i - s >= minlen: out.append((s, i))
            s = None
    return out
def separators(img, axis):
    # une ligne de séparation = quasi blanche (>225) sur presque toute sa longueur
    g = img.mean(2); white = (g > 225).mean(axis=axis)
    return white > .8
n = 0
for p in sorted(glob.glob('grilles/etoile*.png'), key=lambda s: int(s.split('etoile')[1][:-4])):
    gi = int(p.split('etoile')[1][:-4]); img = rd(p); H, W, _ = img.shape
    col = ~separators(img, 0); cols = runs(col, 120); rows = []
    for c, (x0, x1) in enumerate(cols):
        sub = img[:, x0:x1]; rr0 = runs(~((sub.mean(2) > 225).mean(1) > .8), 120); rr = []
        for a, b in rr0:                                   # rangées collées sans ligne blanche : pas de 258 px
            k = max(1, round((b - a) / 258))
            if k > 1 and abs((b - a) / k - 258) < 8: rr += [(a + round(i * (b - a) / k), a + round((i + 1) * (b - a) / k)) for i in range(k)]
            elif k > 1 and b - a > 300:                     # bloc + bout de case coupée : garder les cases entières depuis le haut ou le bas
                top = a if (b - a) % 258 < 30 or a > 5 else b - k * 258
                rr += [(a + i * 258, a + (i + 1) * 258) for i in range((b - a) // 258)] if a > 5 else [(b - (i + 1) * 258, b - i * 258) for i in range((b - a) // 258)]
            else: rr.append((a, b))
        rows.append(rr)
        for r, (y0, y1) in enumerate(rr):
            if y1 - y0 < 230 or y1 - y0 > 290: continue        # case coupée par le bord de la capture
            out = f'cases/g{gi:02d}_r{r}_c{c}.png'
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', p, '-vf', f'crop={x1-x0}:{y1-y0}:{x0}:{y0}', out]); n += 1
    print(p, 'colonnes', [b - a for a, b in cols], 'lignes', [[b - a for a, b in r] for r in rows][0])
print('cases', n)
