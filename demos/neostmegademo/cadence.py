"""Cadence réelle de chaque séquence sur un 1040 ST émulé : cadence.py [scènes...]
Compte les pages publiées dans la trace du 68000, pas les changements de palette.
Attend le headless de NeoST et tos104uk.img sous NEOST_ROOT."""
import subprocess,sys,collections,tempfile
from pathlib import Path
ici=Path(__file__).resolve().parent
dossier=tempfile.TemporaryDirectory();S=dossier.name+'/'
SC=[('titre',6),('pilote',24),('vol',64),('corail',88),('lac',126),('route',170),('route2',205),('caldera',244),('boss',257),('morph',286),('aigle',305),('cheval',326),('papillon',349),('solides',366),('vortex',405),('merci',480),('cube-lat',542),('cube-bas',548),('final',612)]
img=str(ici/'out/NeoST Megademo.st');want=sys.argv[1:];tag='demo'
H=['ruby',ici.parents[1]/'sdk/tools/headless.rb','st','disk',img]
prev=0;st=[];START=1370
for n,t in SC:
    if want and n not in want:continue
    a=START+t*50
    sf=S+'m-'+tag+'.state'
    subprocess.run(H+st+['--frames',str(a-prev),'--save-state',sf],stdout=subprocess.DEVNULL,check=True);prev=a;st=['--load-state',sf]
    N=150
    p=subprocess.Popen(H+st+['--frames',str(N),'--trace','-'],stdout=subprocess.PIPE,text=True,errors='replace')
    pub=collections.defaultdict(list);v=0;last='';idle=tot=0;lt=None
    for l in p.stdout:
        i=l.find(': ')
        if i!=8:continue
        b=l[10:].rstrip();tot+=1
        if b.startswith('clr.b   $fa1b.w') and 'D0-D7/A0-A6, -(A7)' in last:v+=1
        elif b.startswith('st '):pub[b].append(v)
        elif b.startswith('tst.b') and b==lt:idle+=1
        if b.startswith('tst.b'):lt=b
        last=b
    if p.wait():
        raise subprocess.CalledProcessError(p.returncode,p.args)
    x=max(pub.values(),key=len) if pub else []
    d=collections.Counter(q-r for r,q in zip(x,x[1:]))
    print(f"{n:9} {50*len(x)/N:5.1f} i/s  trames/image {dict(sorted(d.items()))}",flush=True)
