"""Mesure EBU R128 d'une capture WAV NeoST couvrant le démarrage et le retour au logo."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys
from flight_music import SCENES


def analyse(fichier, filtre, options=()):
    return subprocess.run(['ffmpeg', '-nostats', *options, '-i', fichier, '-af', filtre,
                           '-f', 'null', '-'], check=True, stderr=subprocess.PIPE,
                          text=True).stderr


def bornes(fichier):
    # Le silence du démarrage et celui qui précède la boucle durent plus de
    # 350 ms. Les coupures rythmiques d'une croche sont plus courtes.
    trace = analyse(fichier, 'silencedetect=n=-48dB:d=0.35')
    debut, retour = map(float, re.findall(r'silence_end: ([0-9.]+)', trace)[:2])
    if not 618 < retour - debut < 621:
        raise ValueError('Expected one full PAL show and a return to the title')
    return debut, (retour - debut) / 323


def mesure(fichier, debut, duree):
    trace = analyse(fichier, 'ebur128=peak=true:framelog=verbose',
                    ['-ss', str(debut), '-t', str(duree)])
    return tuple(float(re.search(r'\b' + cle + r':\s+([-0-9.]+)', trace).group(1))
                 for cle in ('I', 'LRA', 'Peak'))


if __name__ == '__main__':
    fichier = Path(sys.argv[1])
    debut, unite = bornes(fichier)
    segments = [(0, 323, 'total')]
    for (a, _, style, _), b in zip(SCENES, [s[0] for s in SCENES[1:]] + [323]):
        segments.append((a, b, style))

    def ligne(segment):
        a, b, nom = segment
        i, lra, pic = mesure(fichier, debut+a*unite, (b-a)*unite)
        return f'{a:3} {b:3} {nom:8} {i:5.1f} {lra:4.1f} {pic:5.1f}'

    print('Bar End Style     LUFS  LRA  dBTP')
    with ThreadPoolExecutor(3) as pool:
        for resultat in pool.map(ligne, segments):
            print(resultat)
