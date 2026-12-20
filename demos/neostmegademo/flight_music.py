"""Courant ascendant — trois voix YM2149, six VBL par double croche à 125 BPM."""
from pathlib import Path
from struct import pack, unpack_from

# Ré mineur. Chiffres de ré4 à do5, lettres de ré5 à ré6, x/X pour les sensibles.
GAMME = dict(zip("1234567ABCDEFGHxX", (62,64,65,67,69,70,72,74,76,77,79,81,82,84,86,73,85)))
ACCORDS = {
    'd': (38, 3, 7, 10), 'b': (34, 4, 7, 11), 'f': (41, 4, 7, 9),
    'c': (36, 4, 7, 14), 'g': (31, 3, 7, 10), 'A': (33, 4, 7, 10),
    'a': (33, 3, 7, 10), 'e': (40, 3, 6, 10),
}

# Un espace par temps. Le point prolonge la note, le tiret coupe la voix.
# Le thème du vol garde son appel ré-fa-la et la remontée sur la dominante.
VOL = [
    'd A..C E.D. C..7 A.5.', 'b 6.A. C..E .DC. A...',
    'f 7..5 7.C. .E.G E.C.', 'c D... B.7. 4.7. BCD.',
    'd E..G H... E.C. A.7.', 'b 6..7 A.C. E..F E.C.',
    'g D..A 6..A C.D. F.H.', 'A x..5 2.x. 5.x. BDEX',
]
LAC = [
    'b 3... .... ..2. 1...', 'f 5... .... -..3 5.7.',
    'c B... ..D. B... 7...', 'd 5... .... .... -... ',
    'g 6... ..5. 4..6 A...', 'd 3... .... 1... 2.3.',
    'e 4... .6.. 7.6. 4...', 'A 2... .... x... -..5',
]
ROUTE = [
    'f 5.-7 .C.. -7.5 ..35', 'c 4..7 -..B .D.B 7.-.',
    'd A..5 -3.5 .A.. C.A.', 'b 6... -..A .C.A 6.4.',
    'f 5.-7 .C.. -E.G ..EC', 'a B..7 -..5 .7.B E.-.',
    'g D..F .D.A -6.A .D..', 'c B.-7 .4.. 7.B. D.-7',
]
FEU = [
    'd 1-15 .1-7 .1-5 3.21', 'd A-5A .C-A .E.. -DC.',
    'b 6-36 .A-6 .C-A 6.53', 'A 5..2 x..5 B.x. 5-2-',
    'g 4-4A .4-6 .4-A 6.54', 'b 6-A6 .C-A .F.. -EC.',
    'e B-4B .6-B .4-6 B.D.', 'A E..B x..5 2-5x BDEX',
]
AILES = [
    'g 4..6 A... .... ..D.', 'b C... .A.. 6... -...',
    'd 5..A E... .... .D.C', 'a B... 7... 5... -...',
    'b 6..A C..E F... ..E.', 'g D... .A.. 6..4 6...',
    'c 7..B D... G... ..D.', 'A E... .... x... 5..x',
]
SPIRALE = [
    'd 1..2 3..5 7..A 5.3.', 'f 3..5 7..C E..G C.7.',
    'g 4..5 6..A D..F D.A.', 'A 5..x B..E X... -EBx',
]
# Deux appels courts et une quinte tenue. La réponse reprend le même rythme
# sur le relatif majeur, puis la deuxième moitié monte jusqu'au ré aigu.
HYMNE = [
    'd A.A. E... ..DC A..5', 'b 6.6. C... .A.C D.C.',
    'f 7.7. E... ..GE C..7', 'c D... ..CB 7..4 5.7.',
    'd A.A. E... ..DE H..E', 'b F... E.C. A..C D.F.',
    'g D..A 6.A. D..C A.6.', 'A 5..5 x.B. E... -5xB',
]
# Sur la dernière reprise, la deuxième phrase s'élargit au lieu de retomber.
SOMMET = HYMNE[:4] + [
    'b F.F. H... ..GF E.C.', 'c D.D. G... ..ED B.D.',
    'd E..A E..G H... ..GE', 'A X... E.B. x.5. -5xB',
]
MARCHE = [
    'd 1.1- 5..1 3.5. 7.5.', 'b 6..3 1.3. 6... -356',
    'g 4.4- A..4 6.A. D.A.', 'A x... 5..2 5.x. B.x.',
    'd 1.1- 5..1 3.5. 7.A.', 'f C..7 5.7. C... -7AC',
    'b 6..A C..A F.E. C.A.', 'A x..5 2.5. x.B. E..x',
]
# Les quatre mesures de montée laissent le dernier demi-temps au départ suivant.
ELAN = [
    'b 6.6. A..6 C.C. A.6.', 'c 7.7. B..7 D.D. B.7.',
    'd A.A. C..A E.E. D.C.', 'A B.x. 5.x. B.DE -...',
]
PONT = [
    'b 6..A C... .A.C F.E.', 'c D..B 7... ..4. 5.7.',
    'd A..5 3.5. A..C E..C', 'd A... -5.7 A.C. E.G.',
    'b F..C A... .6.A C.D.', 'g D..A 6..4 6.A. D.F.',
    'e B..6 4..6 B..D F.D.', 'A E... ..Bx 5..x B.DE',
]
FIN = [
    'b F.F. H... F.E. C.A.', 'A E..B x..5 2.5x BDEX',
    'd H... .... .... ....',
]

# Chaque entrée commence sur un temps fort. Phrases entières de quatre ou huit
# mesures, même au passage des illustrations. La dernière modulation est réservée
# au générique. Les hauteurs se lisent relativement à la tonique du tableau.
SCENES = [
    # Logo, portrait et envol
    (0, HYMNE, 'hymne', 0), (8, MARCHE, 'marche', 0),
    (16, AILES, 'essor', 0), (24, ELAN, 'montee', 0),
    (28, VOL, 'vol', 0), (36, HYMNE, 'galop', 0),
    (44, SPIRALE, 'rebond', 0), (48, ELAN, 'montee', 0),
    # Lac, corniche et volcan
    (52, LAC, 'lac', 0), (60, PONT, 'essor', 0),
    (68, AILES, 'marche', 0), (76, MARCHE, 'galop', 0),
    (84, ROUTE, 'route', 0), (92, VOL, 'route', 0),
    (100, HYMNE, 'hymne', 0), (108, ROUTE, 'galop', 0),
    (116, SPIRALE, 'feu', 0), (120, ELAN, 'montee', 0),
    (124, FEU, 'feu', 0), (132, MARCHE, 'feu', 0),
    # Forteresse, métamorphoses et animaux
    (140, LAC, 'lac', -2), (148, PONT, 'marche', -2),
    (156, HYMNE, 'essor', -2), (164, MARCHE, 'galop', -2),
    (172, FEU, 'galop', -2), (180, VOL, 'rebond', -2),
    (188, SPIRALE, 'route', -2), (192, ELAN, 'montee', -2),
    # Solides, vortex et salutations
    (196, AILES, 'lac', 0), (204, PONT, 'essor', 0),
    (212, SPIRALE, 'feu', 0), (216, MARCHE, 'marche', 0),
    (224, ELAN, 'montee', 0), (228, HYMNE, 'hymne', 0),
    (236, ROUTE, 'vol', 0), (244, VOL, 'galop', 0),
    (252, FEU, 'route', 0), (260, PONT, 'vol', 0),
    (268, SOMMET, 'hymne', 0), (276, SPIRALE, 'rebond', 0),
    # Cube souvenir, rappel, modulation et cadence
    (280, LAC, 'marche', 0), (288, AILES, 'essor', 0),
    (296, MARCHE, 'galop', 0), (304, ELAN, 'montee', 0),
    (308, ELAN, 'montee', 2), (312, SOMMET, 'hymne', 2),
    (320, FIN, 'fin', 2),
]

# K lance la grosse caisse, o la fondamentale, + l'octave, q la quinte.
# Les contretemps répondent aux coups de caisse, y compris dans les respirations.
BASSES = {
    'hymne':  'K.+o K.q. K.+o K.q+',
    'marche': 'K..o q.+. K..o q.o+',
    'essor':  'K.oq ..+. K.oq .+q.',
    'montee': 'K.+. K.+. K.oo K.oo',
    'vol':    'K.+. Ko.q K.+. Kqo+',
    'lac':    'K... ..q. +..o ..q.',
    'rebond': 'K.-+ .q-+ K.-+ .q+t',
    'route':  'K.oo K.+q K.oo K.+o',
    'feu':    'Ko+o K.qK o.+o KKo+',
    'galop':  'K.oo q.oo K.oo +.qo',
    'fin':    'K... .... .... ....',
}
BASSES = {k: v.replace(' ', '') for k, v in BASSES.items()}


def periode(note):
    return round(125000 / (440 * 2 ** ((note - 69) / 12)))


def basse(style, pas, v, fondamentale, tierce):
    motif = BASSES[style]
    debut = pas
    while motif[debut] == '.':
        debut -= 1
    attaque = motif[debut]
    age = (pas - debut) * 6 + v
    if attaque == '-':
        return 1, 0
    if attaque == 'K' and age < 4:
        return periode((57, 43, 34, 29)[age]), (15, 15, 15, 14)[age]
    note = fondamentale + {'K': 0, 'o': 0, '+': 12, 'q': 7, 't': tierce}[attaque]
    niveau = (14, 14, 13, 12, 11, 9)[min(age, 5)]
    if pas > debut or attaque == 'K':
        niveau = max(0, 12 - age//5)
    return periode(note), niveau


def accompagnement(style, pas, v, accord, ligne, fin):
    # Le bruit du YM partage la voix B avec l'harmonie. Un coup de cymbale
    # ouvre les phrases, la caisse tombe sur deux et quatre, sauf au lac.
    calme = style in ('lac', 'fin')
    if ligne % 4 == 0 and pas == 0 and v < 5:
        return 1, 2, 0x2a, 14-v
    if style == 'fin' and ligne == 2:
        base, t, q, _ = accord
        return periode(base + 24 + (0, t, q, 12)[pas % 4]), 0, 0x38, 12 - pas//3
    # Réponse des toms à mi-phrase, roulement de caisse en fin de phrase.
    if fin and ligne % 8 == 3 and pas >= 13:
        return periode((53, 48, 41)[pas-13] - v), 0, 0x38, 14 - v
    roulement = fin and pas >= 13 and not calme
    if pas in ((8,) if calme else (4, 12)) or roulement:
        if v < 5:
            return periode(57 - v*4), 5 + 3*v, 0x28 if v < 2 else 0x2a, 15-v-int(roulement)
    if pas % 4 == 2 and v < (3 if style in ('route', 'feu', 'hymne') else 2):
        return 1, 1, 0x2a, 12 - 2*v
    base, t, q, s = accord
    if calme or style in ('rebond', 'marche'):
        i = pas if style == 'rebond' else pas//2
        arp = (0, q, 12, s, t, q, s, q)
        volume = (12, 12, 11, 10, 9, 8)[v]
    elif style in ('hymne', 'galop', 'montee'):
        # Accords en triolets à contretemps, avec renversement à la réponse.
        arp = (0, t, q, t, q, 12) if ligne % 2 == 0 else (12, q, t, q, t, 0)
        i = 3*pas + v//2
        volume = (11, 11, 10, 10, 9, 8)[v]
    else:
        arp = (0, t, q, s, 12, s, q, t)
        i = (6*pas + v)//2
        volume = (11, 11, 10, 10, 9, 8)[v]
    return periode(base + 24 + arp[i % len(arp)]), 0, 0x38, volume


def chant(note, age, style):
    if note is None:
        return 1, 0
    p = periode(note)
    if age == 0 and style in ('route', 'feu', 'galop'):
        p = periode(note - 1)
    if age >= 9:
        p += (0, 1, 2, 1, 0, -1, -2, -1)[age % 8] * max(1, p//240)
    # Le refrain tient sa note au-dessus des arpèges. Les réponses se détachent.
    if style in ('hymne', 'montee', 'fin'):
        volume = 14 if age < 3 else 13 - age//21
    elif style == 'rebond' or age >= 24:
        volume = (14 if age < 12 else 11) - (age % 12)//2 - age//12
    else:
        volume = (14, 14, 13, 13, 12, 12)[min(age, 5)] - age//9
    return p, max(0, volume)


def niveaux(style, ligne, va, vb, vc):
    # Les pas du YM sont logarithmiques. Garder la mélodie au premier plan
    # au lac et au début des crescendos, en reculant seulement la rythmique.
    if style == 'lac' or (style == 'essor' and ligne < 4) or (style == 'montee' and ligne < 2):
        va, vb = max(0, va-1), max(0, vb-1)
    # Atténuer le bruit lorsque la grosse caisse et la caisse claire ou la
    # cymbale attaquent ensemble. Préserver la tenue de la voix C.
    if va == 15 and vb >= 14:
        vb -= 1
    return va, vb, vc


def compose(scenes, duree):
    piste = bytearray()
    note, age = None, 0
    for n, (debut, theme, style, ton) in enumerate(scenes):
        stop = scenes[n+1][0] if n+1 < len(scenes) else duree
        assert stop - debut == len(theme)
        for ligne, mesure in enumerate(theme):
            fin = ligne % 4 == 3
            harmonie, *temps = mesure.split()
            assert len(temps) == 4 and all(len(t) == 4 for t in temps)
            base, t, q, s = ACCORDS[harmonie]
            accord = (base + ton, t, q, s)
            for pas, signe in enumerate(''.join(temps)):
                if signe != '.':
                    age = 0
                    note = None if signe == '-' else GAMME[signe] + ton
                for v in range(6):
                    a, va = basse(style, pas, v, accord[0], t)
                    b, bruit, mix, vb = accompagnement(style, pas, v, accord, ligne, fin)
                    c, vc = chant(note, age, style)
                    # Un silence de croche précède le retour de la batterie.
                    if style == 'montee' and fin and pas >= 14:
                        va = vb = 0
                    # Aux deux derniers refrains, une seconde voix répond en
                    # sixtes sous les notes tenues, entre les coups de caisse.
                    if theme is SOMMET and note and age >= 6 and mix == 0x38:
                        degre = (note - ton) % 12
                        majeure = degre in (0, 5, 10) or (harmonie == 'A' and degre == 9)
                        tierce = 4 if majeure else 3
                        b, vb = periode(note + tierce - 12), 11
                    if style == 'fin' and ligne == 2:
                        fade = max(0, pas*6 + v - 38) // 4
                        va, vb, vc = (max(0, x-fade) for x in (va, vb, vc))
                    va, vb, vc = niveaux(style, ligne, va, vb, vc)
                    piste.extend(pack('<HHHBBBBB', a, b, c, bruit, mix, va, vb, vc))
                    age += 1
    return piste


def encode(piste):
    # Chaque double croche référence quatre blocs de six VBL. Les combinaisons
    # récurrentes partagent aussi leurs deux adresses de basse et d’accompagnement dans DuoYM.
    notes, duo, partition = bytearray(), bytearray(), bytearray()
    index, combinaisons = {}, {}
    for i in range(0, len(piste), 66):
        offsets = []
        for l, r in ((0, 2), (2, 4), (4, 6), (6, 11)):
            bloc = b''.join(piste[k+l:k+r] + bytes((r-l) % 2) for k in range(i, i+66, 11))
            if bloc not in index:
                index[bloc] = len(notes)
                notes.extend(bloc)
            offsets.append(index[bloc])
        cle = pack('>2h', *offsets[:2])
        if cle not in combinaisons:
            combinaisons[cle] = len(duo)
            duo.extend(cle)
        partition.extend(pack('>3h', combinaisons[cle], *offsets[2:]))
    return notes, duo, partition


def verifie(piste, notes, duo, partition):
    # Rejouer les déplacements signés et les trois pas d'adressage de Replay.s.
    assert len(piste) == 31008 * 11 and len(partition) == 31008
    assert piste[-3:] == bytes(3)
    for i in range(0, len(partition), 6):
        paire, c, mix = unpack_from('>3h', partition, i)
        a, b = unpack_from('>2h', duo, paire)
        for v in range(6):
            debut = (i + v) * 11
            paquet = b''.join(notes[p+2*v:p+2*v+2] for p in (a, b, c))
            paquet += notes[mix+6*v:mix+6*v+5]
            assert paquet == piste[debut:debut+11], i+v
            assert all(0 < p <= 4095 for p in unpack_from('<3H', paquet))
            assert paquet[6] < 32 and paquet[7] < 64 and max(paquet[8:]) <= 15


if __name__ == '__main__':
    vol = compose([(0, HYMNE, 'hymne', 0), (8, ROUTE, 'route', 0),
                   (16, VOL, 'galop', 0), (24, SOMMET, 'hymne', 0)], 32)
    suite = compose(SCENES, 323)
    notes, duo, partition = encode(suite)
    verifie(suite, notes, duo, partition)
    print('YM bytes:', len(notes), len(duo), len(partition))
    for nom, donnees in [('vol.ymraw', vol), ('megademo.ymraw', suite),
                         ('notes.bin', notes), ('duo.bin', duo), ('partition.bin', partition)]:
        Path('export', nom).write_bytes(donnees)
