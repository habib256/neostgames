# Banc du rendu en mer. Pack68 simule le 68000, en RAM sans interruptions.
require 'open3'
require 'tmpdir'
require_relative '../../sdk/tools/dense'
Dir.chdir(__dir__)
VASM=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
PROBE=File.join(ENV.fetch('PACK68_HOME',File.expand_path('~/.cache/pack68')),'probe')
FOND=[0xa53c,0xc369,0x7b14,0x2def].pack('n4')*4000
DESSIN=File.read('dessin.i')
SIGNAL=File.read('signal.i')
LARGE=NgDense.unpack(File.binread('out/large.bin'))
DEBUTS=File.read('out/large.i').scan(/^(\w+) equ (\d+)/).to_h.transform_values(&:to_i)

def mesure(dir,code,src,image)
  File.binwrite("#{dir}/in",src)
  File.binwrite("#{dir}/out",image)
  File.write("#{dir}/test.s","    org $10000\n"+code)
  system(VASM,'-quiet','-m68000','-Fbin','-no-opt','-o',"#{dir}/test.bin","#{dir}/test.s",exception:true)
  sortie,ok=Open3.capture2e(PROBE,"#{dir}/test.bin","#{dir}/in","#{dir}/out")
  raise "Display mismatch: #{sortie}" unless ok.success?
  sortie.split.first.to_i
end

# Reconstituer les quatre plans, même pour les pixels à cheval sur deux
# groupes du ST. Vérifier tout l'écran pour déceler aussi les bavures.
def navire(src,adresse,x,h)
  mot=-> { n=src.unpack1('s>',offset:adresse); adresse+=2; n }
  ecran=FOND.dup
  sommet=(src.unpack1('s>',offset:adresse)+80).div(160)
  base=160*[16-sommet,[h,162].min].max
  while (y=mot.call)!=-1
    (mot.call+1).times do |n|
      masque=mot.call&65535
      next if masque==65535
      couleur=if masque==0x55a5
        masque=mot.call&65535
        [0]*4
      else
        Array.new(4){mot.call&65535}
      end
      16.times do |i|
        next if masque[15-i]==1
        g,b=(x+i).divmod(16)
        p=base+y+(n+g)*8
        4.times do |plan|
          o=p+plan*2+b/8
          bit=1<<(7-b%8)
          ancien=ecran.getbyte(o)
          ecran.setbyte(o,couleur[plan][15-i]==1 ? ancien|bit : ancien&~bit)
        end
      end
    end
  end
  ecran
end

# A6 pointe sur l'écran de travail. A1 avance jusqu'au suivant.
def initialise(i)
  <<~ASM
        move.l a1,a6
        move.l \#$a53cc369,d0
        move.l \#$7b142def,d1
        move.w #399,d7
    Ligne#{i}
        rept 10
        move.l d0,(a1)+
        move.l d1,(a1)+
        endr
        dbra d7,Ligne#{i}
  ASM
end

def coques(dir,nom,src,poses,dx,h=0)
  pivot=nom=='coast' ? 140 : 120
  code=<<~ASM
    Hauteur equ $ef8000
    DecalageNef equ $ef8002
        move.w ##{256*h},Hauteur
    #{poses.each_with_index.map{|p,i|<<~POSE
    #{initialise(i)}
        move.w ##{dx},DecalageNef
        move.l a1,-(sp)
        lea #{0x20000+p},a1
        move.w ##{pivot},d2
        bsr DessineNef
        move.l (sp)+,a1
    POSE
    }.join}
        rts
  ASM
  temoin=mesure(dir,code+"DessineNef\n    rts\n",src,FOND*poses.size)
  image=poses.map{|pos|navire(src,pos,144+dx,h+pivot)}.join
  nef=DESSIN[/^DessineNef\n.*?(?=^EauProche\n)/m]
  table=256.times.map{|x|x.chr*4}.join
  code << "DemiMasques equ #{0x20000+src.size}\n"
  (mesure(dir,code+nef,src+table,image)-temoin)/poses.size
end

def navires(dir)
  nef=File.binread('out/nef.bin')
  # Les pointeurs des quinze poses suivent les 225 angles.
  esquif=LARGE[DEBUTS.fetch('Esquif')+450..]
  [['coast',nef,nef.unpack('N17')],['ocean',esquif,esquif.unpack('n15')]].each do |nom,src,poses|
    (-32..32).step(8) do |dx|
      cycles=coques(dir,nom,src,poses,dx)
      puts "%s x %+3d: %5d cycles (%d poses)"%[nom,dx,cycles,poses.size] if [0,8].include?(dx)
      # Vérifier les deux limites du dessin, contre chacun des bandeaux.
      coques(dir,nom,src,poses,dx,-70) if dx==-24
      coques(dir,nom,src,poses,dx,30) if dx==32
    end
  end
end

# Couvrir les pixels du mât et du conseil sur un paysage non uniforme.
# Les colonnes de la pluie sont testées pendant la traversée.
def ciel(dir,y,dx,vide=false)
  fond=Random.new(268000).bytes(32000)
  ecran=fond.dup
  (20..26).each{|k|ecran[k*160+64,32]="\0"*32}
  (y..111).each{|k|ecran[k*160+32+dx,80]="\0"*80}
  ecran[160*112,44*160]="\0"*(44*160)
  code=<<~ASM
    CielBas equ 46
    Traces equ $ef8100
    VueMer equ $ef8104
    Bandeau equ $ef8108
    Distance equ $ef810c
    Foudre equ $20000
    Approche equ 42688
        move.l a1,a6
        move.l a0,Bandeau
        lea 34*160(a0),a2
        move.l a2,VueMer
        lea 32000(a0),a0
        move.w #7999,d7
    Remplit
        move.l (a0)+,(a1)+
        dbra d7,Remplit
        move.w ##{(y-16)*160+dx},$ef8110
        move.l \#$ef8112,Traces
        bsr RestaureCiel
        rts
  ASM
  code += vide ? "RestaureCiel\n    rts\n" : DESSIN[/^RestaureCiel\n.*?(?=^Cote\n)/m]
  mesure(dir,code,fond+ecran,vide ? ecran : fond)
end

# Calculer les groupes de deux octets des quatre plans dans l'ordre des
# pentes de la banque. Les pixels transparents laissent le fond intact.
def lame(src,points,phase,limite)
  image=FOND.dup
  points.each_cons(2).with_index do |(a,b),i|
    index=limite+b-a
    index+=17*((phase+2*i)%4) if limite==8
    pos=src.unpack1('n',offset:2*index)
    haut,bas=[a,b].minmax
    (haut...26).each do |y|
      ecran=(140+y)*160+i*8
      if y<bas
        masque,*teinte=src.unpack('n5',offset:pos)
        pos+=10
        plans=image.unpack('n4',offset:ecran)
        image[ecran,8]=plans.zip(teinte).map{|x,c|(x&masque)|c}.pack('n4')
      elsif y<bas+26
        image[ecran,8]=src[pos,8]
        pos+=8
      else
        image[ecran,8]=[0,0,0,65535].pack('n4')
      end
    end
  end
  image
end

def surface(dir,large)
  portee=large ? 16 : 8
  motifs=large ? LARGE[DEBUTS.fetch('EcumeLarge')...DEBUTS.fetch('Esquif')] : File.binread('out/vagues.bin')
  profils=(large ? [0] : [0,1,2,3]).product((0..portee).to_a).map do |k,p|
    [k,21.times.map{|x|[0,p,0,-p][x%4]-(large ? 20 : 0)}]
  end
  src=motifs.dup
  code=<<~ASM
    Vagues equ $20000
    Vallee equ Vagues
    EcumeLarge equ 0
    Courant equ $ef8100
    DecalageVue equ $ef8104
    PlanMer equ $ef8106
    Ampleur equ $ef8108
    Phase equ $ef810a
    Etat equ $ef810c
    Distance equ $ef8110
    Cretes equ $ef8120
    Onde equ $ef8180
    Temps equ $ef8182
    Caps equ $ef8190
    Approche equ 42688
        move.w ##{large ? 2 : 0},PlanMer
        move.w #256,Ampleur
        move.l \#$ef9000,Courant
  ASM
  images=profils.each_with_index.map do |(phase,points),i|
    code << <<~ASM
    #{initialise(i)}
        move.l a1,-(sp)
        lea Vagues+#{src.size},a2
        move.b ##{phase*8},Phase
        bsr Surface
        move.l (sp)+,a1
    ASM
    src<<points.map{|v|[(v+(large ? 20 : 0))*256].pack('n')+"\0"*30}.join
    lame(motifs,points,phase,portee)
  end
  code << "    rts\n"
  reference=mesure(dir,code+"Surface\n    rts\n",src,FOND*profils.size)
  dessin=DESSIN[/^Cote\n.*?(?=^QuartClapot macro)/m]
  cycles=(mesure(dir,code+dessin,src,images.join)-reference)/profils.size
  puts "#{profils.size} waterlines (+/-#{portee} px): #{cycles} cycles/frame"
end

# Rejouer les huit rotations des seize phases du clapot.
def eau(dir,n,vide)
  banque=File.binread('out/clapot.bin')
  code=<<~ASM
    Clapot equ $20000
    EcumeVue equ $ef8200
    DecalageNef equ $ef8202
    Etat equ $ef8204
    Compteur equ $ef8206
        move.w #1,Etat
        move.l a1,a6
        suba.l #166*160,a6
        move.w ##{n*20-1},d7
    .vide
        rept 40
        clr.l (a1)+
        endr
        dbra d7,.vide
    Boucle
        move.b Compteur+1,EcumeVue
        bsr PremierPlan
        lea 20*160(a6),a6
        addq.w #1,Compteur
        cmp.w ##{n},Compteur
        blo Boucle
        rts
  ASM
  code += vide ? "PremierPlan\n    rts\n" : DESSIN[/^QuartClapot macro.*?^PremierPlan\n.*?(?=^NouveauBord\n)/m]
  img=vide ? "\0".b*(n*3200) : n.times.map do |p|
    20.times.map do |y|
      m=banque.unpack("n8",offset:((p%16)*20+y)*22).rotate(p/16)
      (m+m+m[0,4]).map{|offset|banque[7040+offset,8]}.join
    end.join
  end.join
  mesure(dir,code,banque,img)
end

POLICE=File.binread('out/temps.bin')
# Produire les six paires de chiffres et la jauge sans cache.
def page(i)
  fond="\0".b*32000
  t=(i+1)*2/5
  or_total=(i+1)/13
  largeur=(i+1)*2048/43008
  {8=>or_total/100,16=>or_total%100,32=>11,112=>17,136=>t/100,144=>t%100}.each do |x,val|
    7.times do |y|
      v=POLICE.getbyte(val/10*7+y)*256+POLICE.getbyte((x==144 ? 70 : 0)+val%10*7+y)
      pos=160*(7+y)+x
      c=x==144 && y==6 ? 128 : 0
      fond[pos,8]=[~v|c,v|c,v|c,0].pack('n4')
    end
  end
  16.times do |n|
    bits=65535<<(16-(largeur-n*16).clamp(0,16))
    fond[187*160+16+n*8,8]=[bits,-1,bits,~bits].pack('n4')
  end
  3.times do |y|
    {56=>0x400,96=>0x20}.each do |x,b|
      pos=(186+y)*160+x
      u=fond[pos,8].unpack('n4')
      fond[pos,8]=[u[0]|b,u[1]|b,u[2]|b,u[3]&~b].pack('n4')
    end
  end
  # Le conseil et le début du saut se suivent sur des pages distinctes.
  phase=(i+1)%32
  if phase==31 || phase==0
    signal=phase==31 ? -1 : 0
    fond[197*160+40,32]=[signal,signal,-1,0].pack('n4')*4
    fond[197*160+88,24]=[0,0,-1,0].pack('n4')*3 if phase==0
  end
  fond
end

def bord(dir,n,vide)
  vars=%w[Etat Choix Chrono Pieces Chaine RecordSurf Assiette SousVoile Allure Appel SautLibre ChargeNef Plongee Voilure Vol Reste Compteur]
  code=<<~ASM
    #{vars.each_with_index.map{|v,k|"#{v} equ #{0xef8100+k*2}"}.join("\n")}
    Distance equ $ef8140
    Dos equ $ef8144
    PageBord equ $ef8148
    CacheBord equ $ef8150
    Menu equ $20000
    Chiffres equ $20000
    Etendue equ 43008
    ChargeMax equ 20
        move.l a1,a6
        move.w #15999,d7
    Efface
        clr.l (a1)+
        dbra d7,Efface
        move.w #1,Etat
        move.w #11,Chaine
        move.w #17,RecordSurf
        move.l a6,Dos
        bsr NouveauBord
    Boucle
        addq.w #1,Compteur
        addq.w #2,Chrono
        add.l #2048,Distance
        moveq #0,d0
        move.w Compteur,d0
        divu #13,d0
        move.w d0,Pieces
        move.w Compteur,d0
        and.w #31,d0
        seq Vol
        cmp.w #31,d0
        seq d0
        and.w #ChargeMax,d0
        move.w d0,ChargeNef
        bsr Route
        move.l a6,d0
        eor.l #32000,d0         ; deux pages contiguës du banc
        move.l d0,a6
        move.l d0,Dos
        cmp.w ##{n},Compteur
        blo Boucle
        rts
    Copie
    MenuSuite
        rts
  ASM
  code += DESSIN[/^NouveauBord\n.*?(?=^Route\n)/m]
  code += vide ? "Route\n    rts\n" : DESSIN[/^Route\n.*/m]+SIGNAL[/^Chronometre\n.*?(?=^Ponton\n)/m]
  mesure(dir,code,POLICE,vide ? "\0".b*64000 : page(n-2)+page(n-1))
end

Dir.mktmpdir('banc-mer') do |dir|
  navires(dir)
  [false,true].each{|large|surface(dir,large)}
  [16,46].each do |y|
    [-16,0,16].each do |dx|
      cycles=ciel(dir,y,dx)-ciel(dir,y,dx,true)
      puts "Sky from line #{y}: #{cycles} cycles" if dx==0
    end
  end
  puts "128 foregrounds: #{(eau(dir,128,false)-eau(dir,128,true))/128} cycles/frame"
  [2,1024].each do |n|
    puts "HUD over #{n} frames: #{(bord(dir,n,false)-bord(dir,n,true))/n} cycles/frame"
  end
end
