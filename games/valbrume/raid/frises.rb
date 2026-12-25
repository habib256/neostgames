# Vérifier le dessin réel des frises sur un fond alterné, même pour les
# colonnes 13..15 qui reviennent deux fois au début de la même ligne.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

# Un pas de 19 parcourt les 256 positions en forçant les sauts de
# phase. Les quatre bandes utilisent leurs vrais raccords de seize pixels.
def attendu(data,x)
  [[0,6],[4284,8]].map do |offset,h|
    h.times.map do |y|
      ligne=data.byteslice(offset+y*170,170).unpack('n*').each_slice(5).to_a
      20.times.flat_map do |i|
        k=(x/16+i)%16
        bloc=ligne[k].zip(ligne[k+1]).map{|a,b|((a<<16|b)>>(16-x%16))&65535}
        masque=bloc.shift
        bloc.map{|mot|mot|(masque&0xa55a)}
      end.pack('n*')
    end.join
  end.join
end

# Même contrôle pour les plans opaques, avec ou sans groupe de raccord.
# Après le dernier groupe, le premier fournit les pixels manquants.
def decale(source,phase,plans=4)
  mots=source.unpack('n*')
  mots.zip(mots.rotate(plans)).map{|a,b|((a<<phase)|(b>>(16-phase)))&65535}.pack('n*')
end

# Même clé sur deux positions, raccords, retour en arrière et bascule
# de décor sans changement de caméra. Le cache reçoit une page neuve.
def compose(data,x,fond)
  image=fond.unpack('n*')+[0]*(39*80)
  [[0,6,0,4],[1020,24,6,4],[4284,8,22,2],[5644,15,30,2]].each do |offset,h,y,pas|
    n=[6,8].include?(h) ? 5 : 4
    a=x/pas
    h.times do |l|
      source=data.byteslice(offset+l*17*n*2,17*n*2).unpack('n*')
      20.times do |i|
        k=((a/16+i)%16)*n
        mots=n.times.map{|p|((source[k+p]<<16|source[k+p+n])>>(16-a%16))&65535}
        mask=n==5 ? mots.shift : 0
        pos=80*(y+l)+4*i
        4.times{|p|image[pos+p]=(image[pos+p]&mask)|mots[p]}
      end
    end
  end
  image.pack('n*')
end

Dir.mktmpdir do |w|
  asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
  disque="#{w}/empty.st"
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  SondeValbrume.amorce(w,disque,asm)
  Dir.mkdir("#{w}/c")
  File.write("#{w}/test.s",<<~'ASM')
        section text
        clr.w -(sp)
        pea ResultatFrises(pc)
        move.w #$3c,-(sp)
        trap #1
        addq.l #8,sp
        move.w d0,CanalFrises
        lea Paysages,a6
    DecorFrises
        clr.w TestX
    ImageFrises
        lea Ecran,a0
        move.w #14*160/4-1,d7
    RemplitFrises
        move.l #$a55aa55a,(a0)+
        dbra d7,RemplitFrises
        lea Ecran,a0
        move.l a6,a1
        lea PhaseMilieu,a4
        lea CacheFrises,a5
        move.w TestX,d0
        moveq #5,d7
        jsr MasqueLong
        lea 4284(a6),a1
        move.w TestX,d0
        moveq #7,d7
        jsr MasqueLong
        move.l #14*160,d0
        bsr EcritFrises
        add.b #19,TestX+1
        bne ImageFrises
        lea 8000(a6),a6
        cmpa.l #Paysages+4*8000,a6
        blo DecorFrises
        ; Réutiliser les données de la première vue comme motifs.
    TestPhase
        move.w TestX,d2
        lea Paysages+1020,a2
        lea Ecran,a1
        moveq #0,d7
        jsr DecaleCourse
        lea Paysages,a0
        moveq #0,d4
        moveq #123,d5
        jsr DecalePlan
        move.l a1,a0
        lea Paysages,a1
        jsr DecaleMaisons
        move.l #128+256+4608,d0
        bsr EcritFrises
        addq.w #1,TestX
        cmp.w #16,TestX
        blo TestPhase
        move.l #Ecran,Dos
        clr.w Bilan
        lea CasFrises,a0
    CasSuivant
        move.w (a0)+,d0
        bmi.s FinFrises
        move.w (a0)+,Camera+2
        move.l a0,-(sp)
        jsr FondEtape
        lea Ecran+138*160,a0
        move.l #45*160,d0
        bsr EcritZone
        move.l (sp)+,a0
        bra.s CasSuivant
    FinFrises
        ; Le sentier des champs est déjà prêt. En arène, les dernières
        ; arches peuvent le recouvrir en une fois ou par tranches de deux
        ; lignes. Revenir en forêt après chaque type d'écriture.
        move.l #1<<13,PontManquant
        moveq #13,d2
        jsr PhasePont
        bsr VerifieSentier
        move.l #1<<15,d1
        move.l d1,PontManquant
        jsr AnticipePont
        bsr VerifieSentier
        move.w CanalFrises,-(sp)
        move.w #$3e,-(sp)
        trap #1
        clr.w -(sp)
        trap #1
    VerifieSentier
        moveq #2,d0
        jsr FondEtape
        lea CacheChemin,a0
        move.l #16*512,d0
        bra EcritZone
    EcritFrises
        lea Ecran,a0
    EcritZone
        move.l a0,-(sp)
        move.l d0,-(sp)
        move.w CanalFrises,-(sp)
        move.w #$40,-(sp)
        trap #1
        lea 12(sp),sp
        rts
    CasFrises
        dc.w 1,0,1,2,1,4,1,6,1,1022,1,1024,1,1026
        dc.w 2,1026,2,1024,2,1022,2,1020
        dc.w 4,1020,4,1022,4,1024,4,1026,1,1026,-1
    TestX dc.w 0
    CanalFrises dc.w 0
    ResultatFrises dc.b 'C:\FRISES.BIN',0
        even
        include "salle/salle.s"
  ASM
  system(asm,'-quiet','-DROUTE=1','-DRAID=1','-DCONTINENT=1','-m68000','-Ftos','-nosym','-no-opt',
         '-o',"#{w}/c/RAID.PRG","#{w}/test.s",exception:true)
  root=ENV.fetch('NEOST_ROOT')
  _,log,status=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos104uk.img",
    '--machine','st','--mem','1m','--disk',disque,'--disk-ro','--gemdos',"#{w}/c",'--frames','1500')
  raise log unless status.success? && !log.include?('halted')
  plans=File.binread('out/val.plans')+File.binread('out/quai.plans')
  File.open("#{w}/c/FRISES.BIN",'rb') do |f|
    4.times do |i|
      data=plans.byteslice(i*8000,8000)
      256.times do |n|
        x=n*19%256
        raise "Mask mismatch: scenery #{i}, x=#{x}" unless f.read(14*160)==attendu(data,x)
      end
    end
    16.times do |phase|
      raise "Bad joined phase #{phase}" unless f.read(128)==decale(plans[1020,128],phase)
      raise "Bad shore phase #{phase}" unless f.read(256)==decale(plans[0,256],phase)
      32.times do |y|
        raise "Bad roof phase #{phase}" unless f.read(128)==decale(plans[128*y,128],phase)
      end
      16.times do |y|
        raise "Bad roof mask #{phase}" unless f.read(32)==decale(plans[4096+32*y,32],phase,1)
      end
    end
    vues=File.binread('out/val.vue')
    [[0,[0,2,4,6,1022,1024,1026]],[1,[1026,1024,1022,1020]],
     [2,[1020,1022,1024,1026]],[0,[1026]]].each do |i,positions|
      fond=vues[(i*128+122)*160,6*160]
      positions.each do |x|
        image=compose(plans[8000*i,8000],x,fond)
        raise "Layer mismatch: scenery #{i}, x=#{x}" unless f.read(image.size)==image
      end
    end
    sentier=File.binread('out/champs.dat',640,16640)
    %w[full incremental].each do |mode|
      16.times do |phase|
        lignes=16.times.map{|y|decale(sentier[y*40,32],phase)}.join
        raise "Corrupt path after #{mode} bridge update, phase #{phase}" unless f.read(512)==lignes
      end
    end
    raise 'Unexpected strip output' unless f.eof?
  end
  puts 'ST: 4 views, 256 offsets, 14 masked rows, 16 full phases, composed layers and bridge to forest OK'
end
