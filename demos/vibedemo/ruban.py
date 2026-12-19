"""Lettres biseautées du ruban. Un seul alignement conservé sur disquette."""
from math import sin, tau
from struct import pack
from pathlib import Path

# Dessin original sur sept colonnes. Une paire hexadécimale par rangée.
glyphs = {
    'A':'1c3663637f636363', 'B':'7e63637e6363637e',
    'C':'3f6060606060603f', 'D':'7c6663636363667c',
    'E':'7f60607e6060607f', 'F':'7f60607e60606060',
    'G':'3f6060676363633f', 'H':'6363637f63636363',
    'I':'7e1818181818187e', 'J':'0f0303030363633e',
    'K':'63666c78786c6663', 'L':'606060606060607f',
    'M':'63777f6b63636363', 'N':'6373737b6f676763',
    'O':'3e6363636363633e', 'P':'7e6363637e606060',
    'Q':'3e636363636b663d', 'R':'7e6363637e6c6663',
    'S':'3f60603e0303037e', 'T':'7f18181818181818',
    'U':'636363636363633e', 'V':'6363636336361c08',
    'W':'636363636b7f7763', 'X':'6363361c1c366363',
    'Y':'6363361c18181818', 'Z':'7f03060c1830607f',
    '0':'3e63636b6b63633e', '2':'3e6303060c18307f',
    '3':'7e03031e0303037e', '6':'3e60607e6363633e',
    '8':'3e63633e6363633e', '!':'1818181818001818',
    '-':'0000007e7e000000', ' ':'0000000000000000',
}
message = 'NEOSTGAMES  -  VIBE  -  320 LIGHTS  -  ONE 68000  -  NO BLITTER!  -  SPACE TO EXIT  -  '
# Les 1024 positions horizontales ne contiennent aucune hauteur.
width = 2048
height = 27
order = sorted(set(message)-{' '})
layout = []
x0 = 0
for ch in message:
    if ch != ' ':
        layout.append((x0, order.index(ch)))
    x0 += 14 if ch == ' ' else 28
assert x0<=width
width_atlas = len(order)*48
ink = set()
for i,ch in enumerate(order):
    x0 = i*48+2
    for row,bits in enumerate(bytes.fromhex(glyphs[ch])):
        for u in range(7):
            if bits & (64>>u):
                for v in range(row*3,row*3+3):
                    for x in range(3*u,3*u+3):
                        ink.add((x0+x+(23-v)//5,v))
# Couper les marches isolées et arrondir les raccords diagonaux.
shape = set(ink)
for y in range(24):
    for x in range(width_atlas):
        if (x,y) in ink:continue
        for dx in [-1,1]:
            for dy in [-1,1]:
                if all((x+i*dx,y) in ink and (x,y+i*dy) in ink for i in [1,2]):
                    shape.add((x,y))
rows = [bytearray(width_atlas) for _ in range(height)]
ramp = [3,1,1,7,7,6,6,2,2,6,7,1,3,13,12,11,8,8,11,11,12,12,13,3]
for dy,dx,c in [(3,-2,4),(2,-1,15),(1,0,8),(0,0,0)]:
    for x,y in shape:
        u=x+dx
        v=y+dy
        col=c or ramp[y]
        if not c:
            if (x,y-1) not in shape:col=3
            elif (x-1,y) not in shape:col=1 if y<13 else 13
            elif (x+1,y) not in shape:col=6 if y<13 else 8
        rows[v][u]=col

with Path('out/ruban.bin').open('wb') as f:
    for i in range(len(order)):
        for row in rows:
            data=bytes(14)+row[i*48:i*48+34]
            for x in range(0,48,16):
                for plane in range(4):
                    f.write(pack('>H',sum(((data[x+k]>>plane)&1)<<(15-k) for k in range(16))))
    f.write(bytes(8))  # Groupe de garde pour NgRibbonInit.
size=Path("out/ruban.bin").stat().st_size
assert size*8<131072

# Le pas de la sinusoïde est indépendant du défilement horizontal.
with Path('out/onde.bin').open('wb') as f:
    for x in range(0,256,2):
        f.write(pack('>H',160*round(10+10*sin(tau*(x+12)/256))))

with Path('out/trajet.bin').open('wb') as f:
    for scroll in range(0,width,2):
        count=0
        for pos,index in layout:
            x=(pos-scroll+28)%width-28
            if x>=320:continue
            phase=7-(x%16)//2
            offset=phase*size+index*48*height//2
            f.write(pack('>hH',x,offset//2))
            count+=1
        assert count<=13
        f.write(pack('>H',32767)+bytes(4*(13-count)))
Path("out/ruban.i").write_text(f"Taille equ {size}\nPasTexte equ 54\nFinTexte equ {width//2*54}\n")
