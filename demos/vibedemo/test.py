"""Relecture PAL 1 Mo, avec volumes temporaires et contrôle vidéo et audio."""
from pathlib import Path
from tempfile import TemporaryDirectory
from shutil import copyfile
from subprocess import run
from array import array
import os
import wave

neo = Path(os.environ["NEOST_ROOT"]).resolve()
out = Path(__file__).resolve().parent / "out"

def screen(file):
    header = b"P6\n416 285\n255\n"
    buf = file.read_bytes()
    assert buf.startswith(header)
    buf = buf[len(header):]
    return [buf[(416*y+48)*3:(416*y+368)*3] for y in range(38,238)]

def cadence(machine,rom,w,hdd,blank,start):
    # Une capture par VBL. Vérifier le trajet horizontal et la vague.
    run([neo/'build/neost-headless', neo/f'roms/tos{rom}uk.img',
         '--machine',machine,'--mem','1m','--disk',blank,'--disk-ro',
         '--gemdos',hdd,'--gemdos-ro','--auto','VIBE.PRG',
         '--frames',str(start+119),'--shot-from',str(start),'--shot-every','1',w/'r'],check=True)
    # Suivre les colonnes d'encre dans le repère du texte. Leur dessin
    # reste identique après translation verticale, leur hauteur doit varier.
    previous=None
    tracks={}
    for i in range(start,start+120):
        frame=screen(w/f'r{i:05}.ppm')[152:]
        bg=frame[-1][:3]
        current=[]
        for x in range(320):
            column=[row[x*3:x*3+3] for row in frame]
            ink=[j for j,color in enumerate(column) if color!=bg]
            if ink:
                tracks.setdefault(x+2*(i-start),[]).append(ink[0])
                current.append(column[ink[0]:ink[-1]+1])
            else:
                current.append([])
        if previous is not None:
            assert previous[2:]==current[:-2] and previous!=current,i
        previous=current
    # Un aller-retour en 64 VBL, y compris au raccord du texte.
    long=[ys for ys in tracks.values() if len(ys)>=65]
    assert len(long)>40
    for ys in long:
        assert max(ys)-min(ys)==20 and ys[:-64]==ys[64:]
        assert max(abs(a-b) for a,b in zip(ys,ys[1:]))<=1
    print(machine,'120 frames, 2 px/VBL, 20 px vertical travel, 64 VBL period OK')

def check(machine,rom,first,end):
    with TemporaryDirectory() as work:
        w = Path(work)
        hdd = w/'c'
        hdd.mkdir()
        copyfile(out/'VIBE.PRG', hdd/'VIBE.PRG')
        blank = w/'empty.st'
        blank.write_bytes(bytes(720*1024))
        run(['mformat','-i',blank,'-a','-t','80','-h','2','-s','9','::'],check=True)
        run([neo/'build/neost-headless', neo/f'roms/tos{rom}uk.img',
             '--machine',machine,'--mem','1m','--disk',blank,'--disk-ro',
             '--gemdos',hdd,'--gemdos-ro','--auto','VIBE.PRG',
             '--frames',str(end+110),'--shot-from',str(first),'--shot-every','50',w/'v',
             '--sound-dump',w/'music.wav','--scancode-at',str(end+10),'39'],check=True)
        shots=[screen(w/f'v{i:05}.ppm') for i in range(first,end+1,50)]
        title=shots[0][:34]
        assert len(set(b''.join(title)))>4
        assert all(frame[:34]==title for frame in shots)
        for start,stop in [(34,152),(152,200)]:
            assert len({b''.join(frame[start:stop]) for frame in shots})>=15
        desktop=screen(w/f'v{end+100:05}.ppm')
        # Le bureau GEM est vert sous la fenêtre, avec 3 bits sur ST et 4 sur STE.
        green=bytes((0,238 if machine=='st' else 255,0))
        assert desktop[:34]!=title and desktop[191].count(green)>200
        with wave.open(str(w/'music.wav')) as audio:
            assert audio.getsampwidth()==2
            levels=[]
            for frame in range(first,end+101,50):
                audio.setpos((frame-25)*audio.getframerate()//50)
                levels.append(max(array('h',audio.readframes(audio.getframerate()//4))))
            assert min(levels[:-2])>500 and levels[-1]<100
        cadence(machine,rom,w,hdd,blank,1160 if machine=='st' else 820)
        print(machine,'Vibe motion, scroll, music and desktop OK')

check('st','104',300,1050)
check('ste','162',800,1600)
