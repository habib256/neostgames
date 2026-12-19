"""Génération originale des décors et trajectoires en coordonnées écran."""
from math import sin, cos, tau, pi
from pathlib import Path
from random import Random
from struct import pack

out = Path("out")
out.mkdir(exist_ok=True)
rng = Random(31)
# Glyphes en colonnes, bit faible en haut.
alphabet = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-!"
letters = """
0000000000 7e0909097e 7f49494936 3e41414122 7f4141221c 7f49494941
7f09090901 3e41495172 7f0808087f 41417f4141 204040403f 7f08142241
7f40404040 7f020c027f 7f0408107f 3e4141413e 7f09090906 3e4151215e
7f09192946 2649494932 01017f0101 3f4040403f 1f2040201f 7f2018207f
6314081463 0304780403 6151494543 3e5149453e 00427f4000 6251494946
2241494936 1814127f10 2745454539 3e49494932 0171090503 3649494936
264949493e 0060600000 0808080808 00005f0000
""".split()
font = dict(zip(alphabet, map(bytes.fromhex, letters)))
# Les deux plans hauts restent fixes. Crêtes éclairées et perspective sur le lac.
screen = [[0]*320 for _ in range(200)]
for _ in range(320):
    x,y=rng.randrange(320),rng.randrange(140)
    screen[y][x]=rng.choice((4,4,8,12))
for x in range(320):
    for y in range(73,147):
        if (x-160)**2+(y-134)**2<59**2 and (y<113 or y%7>1):
            screen[y][x]=4 if y>97 else 8
    for layer in range(2):
        def ridge(u):
            return int(142+layer*11-abs(u-160)*.28+9*sin(u*.072+layer*12)+5*sin(u*.21)+2*sin(u*.48))
        h=ridge(x)+rng.randrange(3)
        for y in range(h,160):
            screen[y][x]=[4,0][layer]
            if y<h+2+(ridge(x-3)-h)*.6 and (x+y)%3: screen[y][x]=[8,4][layer]
# Logotype incliné et biseauté, construit par bandes.
for i,ch in enumerate("VIBE"):
    for u,b in enumerate(font[ch]):
        for v in range(7):
            if b>>v&1:
                for j in range(4):
                    y=4+4*v+j
                    x=65+48*i+8*u+(32-y)//3
                    for k in range(8):
                        screen[y+2][x+k-2]=4
                        screen[y][x+k]=[12,12,8,8,4,12,8][v] | (2 if j==0 else 0)
for x in range(320):
    d=min(x,319-x)
    if 8<d<52:
        for i in range(3):
            if d>8+i*8: screen[13+5*i][x]=[4,8,12][i]
with (out/'sky.bin').open('wb') as f:
    for row in screen:
        for x in range(0,320,16):
            for plane in range(4):
                f.write(pack('>H',sum(((row[x+k]>>plane)&1)<<(15-k) for k in range(16))))

def project(x,y,z,a):
    x,z=x*cos(a)-z*sin(a),x*sin(a)+z*cos(a)
    y,z=y*cos(a*.5)-z*sin(a*.5),y*sin(a*.5)+z*cos(a*.5)
    scale=37/(1+z*.13)
    return 160+x*scale*.94,93+y*scale*.86

def mix(p,q,t):
    return tuple(a+(b-a)*t for a,b in zip(p,q))

def vertex(n):
    return tuple(1 if n>>k&1 else -1 for k in range(3))

edges=[(vertex(i),vertex(i^(1<<k))) for k in range(3) for i in range(8) if not i>>k&1]
# Quatre temps de 96 images. La dernière pose rejoint exactement la première.
def scene(n,i,t):
    u=tau*i/320
    a=tau*t/192
    if n==0:
        p,q=edges[i%12]
        return project(*mix(p,q,(i//12)/26),a)
    if n==1:
        r=9+(i*47%79)
        b=u*19+a*2+r*.019
        return 160+1.54*r*cos(b),93+.62*r*sin(b)
    if n==2:
        r=2+cos(3*u+a)
        return 160+34*r*cos(2*u),93+18*r*sin(2*u)
    r=sin(5*u+a)*cos(u*3)*.65+1
    return 160+68*r*cos(u),93+33*r*sin(u)
with (out/'points.bin').open('wb') as f,(out/'lines.bin').open('wb') as g:
    for t in range(384):
        n=t//96
        k=max(0,(t%96-55)/41)
        k=k*k*(3-2*k)
        for i in range(320):
            x,y=map(round,mix(scene(n,i,t),scene((n+1)%4,i,t),k))
            assert 0<=x<320 and 34<=y<152,(x,y,t)
            f.write(pack('>H',320*y+x))
        # Un motif orbital par face visible. Même projection que les particules.
        lines=[]
        if t<=55:
            a=tau*t/192
            for p,q in edges:
                lines.append((project(*p,a),project(*q,a)))
            for side in range(6):
                axis=side//2
                sign=1 if side%2 else -1
                def face(u,v):
                    p=[u,v]
                    p.insert(axis,sign)
                    return project(*p,a)
                o=face(0,0)
                b,c=face(1,0),face(0,1)
                if ((b[0]-o[0])*(c[1]-o[1])-(c[0]-o[0])*(b[1]-o[1]))*sign*(-1)**axis>=0:continue
                ring=[]
                for j in range(12):
                    u=j*tau/12+a
                    r=.52+.19*cos((side+1)*u+t*.16)
                    ring.append(face(r*cos(u),r*sin(u)))
                lines.extend(zip(ring,ring[1:]+ring[:1]))
        if t>55:continue
        assert len(lines)<=48
        g.write(pack('>H',len(lines)))
        for p,q in lines:g.write(pack('>4h',*map(round,(*p,*q))))
        g.write(bytes(8*(48-len(lines))))
