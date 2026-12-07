"""Génère les phrases de voix off avec edge-tts, les nettoie (silences) et les traite.
Usage : python3 gen_voix.py <dossier> <voix> <débit> <hauteur> <traitement> clé=texte [clé=texte ...]
  traitement : "radio" (voix d'annonceur : proche, chaude, compressée), "doux", "luxe", "sport" ou "brut".
Écrit <dossier>/<clé>.wav et <dossier>/durs.tsv.
Remplace les boucles shell `while read` : ffmpeg y lisait l'entrée standard et mangeait la
première lettre des lignes suivantes (« ans ta poche » au lieu de « Dans ta poche »)."""
import subprocess, sys, os
EDGE = os.environ.get('EDGE_TTS', 'edge-tts')
d, voice, rate, pitch, mode, *items = sys.argv[1:]
os.makedirs(d, exist_ok=True)
TRIM = 'silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse'
FX = {
    'radio': ('highpass=f=75,equalizer=f=160:t=q:w=1:g=4,equalizer=f=450:t=q:w=1.2:g=-2,'
              'equalizer=f=3200:t=q:w=1:g=4,equalizer=f=9000:t=q:w=1:g=2,'
              'acompressor=threshold=-26dB:ratio=6:attack=3:release=90:makeup=5,'
              'asoftclip=type=tanh,alimiter=limit=0.9'),
    'doux': 'bass=g=3:f=120,acompressor=threshold=-20dB:ratio=3:attack=8:release=120',
    'brut': 'anull',
    'sport': 'volume=1.15,acompressor=threshold=-18dB:ratio=4:attack=5:release=80,volume=2dB',
    'luxe': 'bass=g=3:f=120,acompressor=threshold=-20dB:ratio=3:attack=10:release=150',
}[mode]
rows = []
for it in items:
    k, txt = it.split('=', 1)
    mp3, wav = f'{d}/{k}.mp3', f'{d}/{k}.wav'
    subprocess.run([EDGE, '--voice', voice, f'--rate={rate}', f'--pitch={pitch}', '--text', txt, '--write-media', mp3],
                   check=True, stdin=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y', '-i', mp3, '-af', f'{TRIM},{FX}', '-ar', '44100', '-ac', '1', wav],
                   check=True, stdin=subprocess.DEVNULL)
    dur = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', wav],
                         capture_output=True, text=True).stdout.strip()
    rows.append(f'{k}\t{dur}\t{txt}')
open(f'{d}/durs.tsv', 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
