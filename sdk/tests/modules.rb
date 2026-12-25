# Le test n'ouvre ni ROM ni émulateur.
require 'tmpdir'
require 'stringio'
require_relative '../tools/pack'
require_relative '../tools/toile'
Dir.chdir(File.expand_path('..',__dir__))
# Une banque de plus de 65 536 mots doit se scinder sans perdre le
# voisin du bloc précédent. L'octet impair de fin appartient au PRG.
require_relative '../tools/prediction'
bytes=Random.new(68000).bytes(4097)
separate=Prediction.split_words(bytes)
raise 'Split tail' unless separate.bytesize==bytes.bytesize && separate[-1]==bytes[-1]
[0,2048].each do |base|
  1024.times do |i|
    raise 'Split order' unless separate.getbyte(base+i)==bytes.getbyte(base+i*2) &&
      separate.getbyte(base+i+1024)==bytes.getbyte(base+i*2+1)
  end
end
Prediction.each_layout(bytes,[],0,4096,auto:true,workspace:1024) do |tag,data,_,_|
  raise 'Oversized split buffer' if tag.start_with?('split-') && tag!='split-2048'
  raise 'Layout modified tail' unless data[-1]==bytes[-1]
end
[-5,0,4].each do |voisin|
  original=Random.new(68).bytes(150001)
  filtre=Prediction.new(original)
  filtre.ajouter(28,149972,640,voisin)
  raise 'Predictor segmentation' unless filtre.blocs.size==2 && filtre.table.size==24
  flux=filtre.encoder
  raise 'Predictor bounds' unless flux.size==original.size && flux[-1]==original[-1] && flux[0,28]==original[0,28]
end
filtre=Prediction.new(0.chr*64)
filtre.ajouter(0,32,12,-5)
[[16,24,8,0],[32,31,8,0],[32,34,8,0],[32,32,8,4]].each do |zone|
  begin
    filtre.ajouter(*zone)
  rescue RuntimeError
    next
  end
  raise 'Invalid prediction range accepted'
end
r=Random.new(68000)
[''.b,'abc'.b,'abcd'*33000,r.bytes(65536),r.bytes(5000)*20].each do |raw|
  [false,true].each do |lazy|
    raise 'Round trip' unless RaidPack.verifie(RaidPack.compresse(raw,lazy:lazy))==raw
  end
end
sample='abcd!bcdefghijklmnop?abcdefghijklmnop'
raise 'Missed longer copy' unless RaidPack.compresse(sample,lazy:true).size<RaidPack.compresse(sample).size
# Les tailles et les distances portent sur des octets, même pour du texte.
text='école'*80
raise 'Byte length' unless RaidPack.verifie(RaidPack.compresse(text),expected:text.bytesize)==text.b
raise 'Column bytes' unless Prediction.columns(text,6)==Prediction.columns(text.b,6)
raise 'Masked bytes' unless Prediction.masked_pairs(text)==Prediction.masked_pairs(text.b)
raise 'Split bytes' unless Prediction.split_words(text,block:32)==Prediction.split_words(text.b,block:32)
raise 'Shared bytes' unless Prediction.shared(text,474,text.b,0,6)==text.b.byteslice(0,474)
predictor=Prediction.new(text+'!')
predictor.ajouter(0,240,2,0)
first=predictor.encoder
raise 'Repeated prediction' unless predictor.encoder==first && first.end_with?('!')
predictor.ajouter(240,240,2,0)
raise 'New prediction range' unless predictor.encoder==first.byteslice(0,240)*2+'!'
raise 'Empty token' unless RaidPack.verifie("\0",expected:0).empty?
begin
  RaidPack.in_place_bytes("\x11a")
  raise 'Invalid stream used for sizing'
rescue RuntimeError => e
  raise unless e.message.include?('final RaidPack token')
end
# Un dernier groupe incomplet garde le noir opaque et les marges
# transparentes. Ne jamais emprunter les pixels de la ligne suivante.
[1,7,15,16,17,31,32,33].each do |width|
  rows=[Array.new(width){|x|x%3==0 ? 9 : 0}.freeze,Array.new(width,-1).freeze]
  [true,false].each do |mask|
    out=StringIO.new(''.b)
    Toile.export(out,rows,mask)
    groups=(width+15)/16
    words=mask ? 5 : 4
    raise 'Partial row size' unless out.size==rows.size*groups*words*2
    out.string.unpack('n*').each_slice(words).with_index do |record,i|
      flags=record.shift if mask
      16.times do |x|
        color=rows[i/groups].fetch(i%groups*16+x,-1)
        raise 'Partial row mask' if mask && flags[15-x]!=(color<0 ? 1 : 0)
        ink=record.each_with_index.sum{|bits,b|bits[15-x]<<b}
        raise 'Partial row color' unless ink==[0,color].max
      end
    end
  end
end
t=Toile.new(16,1)
t.p(0,0,9)
t.p(15,0,3)
buf=StringIO.new(''.b)
t.decalages(buf)
16.times do |x|
  blocs=buf.string.byteslice(x*20,20).unpack('n*')
  32.times do |i|
    mask,*plans=blocs.slice(i/16*5,5)
    b=15-i%16
    c=mask[b]==1 ? -1 : plans.each_with_index.sum{|v,j|v[b]<<j}
    raise 'Planar shift' unless c=={x=>9,x+15=>3}.fetch(i,-1)
  end
end
Dir.mktmpdir do |w|
  s=File.join(w,'test.s')
  File.write(s,<<~ASM)
        section text
        include "asm/common/systeme.i"
        include "asm/common/silhouette.i"
        include "asm/common/anim.i"
        include "asm/common/traces.i"
        include "asm/common/bounds.i"
        include "asm/common/sequence.i"
        include "asm/common/ymfx.i"
        include "asm/common/font.i"
        include "asm/common/fade.i"
        include "asm/common/wipe.i"
        include "asm/common/banque.i"
        include "asm/common/replay.i"
        include "asm/common/copie.i"
        include "asm/common/pack.i"
        include "asm/common/ligne.i"
        include "asm/common/nuage.i"
        include "asm/common/vague.i"
        include "asm/common/ruban.i"
    Demarre
        rts
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
  ASM
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt','-o',File.join(w,'test.prg'),s,exception:true)
end
puts 'SDK: 68000, planar shifts and compression OK'

# Huit positions paires du même motif. Contrôler aussi les pixels qui
# entrent par la gauche d’une fenêtre découpée dans une toile circulaire.
pairs=StringIO.new(''.b)
t.decalages(pairs,pas: 2)
raise 'Even phases' unless pairs.string==8.times.map{|i|buf.string.byteslice(i*40,20)}.join
ring=Toile.new(64,2)
ring.l.each_with_index{|line,y|64.times{|x|line[x]=(x+y)%17-1}}
window=StringIO.new(''.b)
ring.decalages(window,pas: 2,largeur: 32)
raise 'Sprite bank size' unless window.size==8*2*3*10
8.times do |phase|
  2.times do |y|
    48.times do |x|
      pos=((phase*2+y)*3+x/16)*10
      mask,*planes=window.string.byteslice(pos,10).unpack('n5')
      bit=15-x%16
      pixel=mask[bit]==1 ? -1 : planes.each_with_index.sum{|v,j|v[bit]<<j}
      raise 'Wrapped sprite' unless pixel==ring.l[y][(x-2*phase)%64]
    end
  end
end

# Chaque profil se construit sans données de jeu. Vérifier également que
# deux expansions de la macro PSG dans le même programme sont possibles.
Dir.mktmpdir do |w|
  s=File.join(w,'panorama.s')
  File.write(s,<<~ASM)
        section text
        include "include/asm/neost.i"
    Lecture
        NgYm11 Ports
        NgYm11 Ports
        bsr NgCylindre
        bsr NgBande
        bsr NgBloc
        bsr Silhouette
        ifd NG_CLIP
        bsr NgSpriteClip
        ifd NG_SPARSE
        bsr NgSparseClip
        endc
        endc
        ifd NG_COLUMNS
        ifd NG_COLUMNS_PACKED
        bsr NgColumnsInit
        endc
        bsr NgColumns
        endc
        ifd NG_STRIPS
        bsr NgStripsInit
        bsr NgStrips
        ifd NG_STRIPS_SAVE
        bsr NgStripsRestore
        endc
        endc
        ifd NG_RUNS
        bsr NgRuns
        endc
        rts
    Ports dc.b 0
  ASM
  [[], %w[NG_PANO_320=1 NG_SPRITE_GAUCHE=192 NG_SPRITE_SAUT_VIDE=1],
   %w[NG_PACK=1 NG_PACK_FAST=1 NG_DENSE_SAFE=1 NG_BANK=1 NG_PAIRS=1 NG_PAIRS_WIDE=1],
   %w[NG_PACK=1 NG_DENSE_SAFE=1 NG_PAIRS=1 NG_INTERLEAVE=1],
   %w[NG_PANO_GARDE_200=1 NG_SPRITE_GAUCHE=48 NG_SPRITE_PAIRS=1],
   %w[NG_COLUMNS=1],
   %w[NG_COLUMNS=1 NG_COLUMNS_PACKED=1],
   %w[NG_COLUMNS=1 NG_COLUMNS_PACKED=1 NG_SPRITE_PAIRS=1],
   %w[NG_STRIPS=1],
   %w[NG_STRIPS=1 NG_STRIPS_UNROLL=32],
   %w[NG_STRIPS=1 NG_STRIPS_FULL=1 NG_STRIPS_COMPACT=1],
   %w[NG_STRIPS=1 NG_STRIPS_FULL=32 NG_STRIPS_COMPACT=1 NG_STRIPS_SAVE=1 NG_SPRITE_PAIRS=1],
   %w[NG_STRIPS=1 NG_STRIPS_FULL=16 NG_STRIPS_CACHE=1],
   %w[NG_STRIPS=1 NG_STRIPS_CACHE=1 NG_STRIPS_SAVE=1 NG_STRIPS_UNROLL=16],
   %w[NG_STRIPS=1 NG_STRIPS_UNROLL=24 NG_STRIPS_SAVE=1 NG_RUNS=1],
   %w[NG_STRIPS=1 NG_STRIPS_SAVE=1 NG_RUNS=1 NG_SPRITE_PAIRS=1],
   %w[NG_CLIP=1 NG_SPRITE_SAUT_VIDE=1],
   %w[NG_CLIP=1 NG_SPARSE=1 NG_SPRITE_PAIRS=1]].each do |profile|
    flags=(%w[NG_PANORAMA=1 NG_SPRITE=1 NG_YM=1]+profile).map{|flag|"-D#{flag}"}
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',*flags,'-o',File.join(w,'panorama.prg'),s,exception:true)
  end
end
puts 'SDK: 320/512 scrolling, 8/16 sprite phases, clipping and YM macros OK'

# Le chemin complet doit tenir dans les branches du décodeur ACIA, y
# compris avec la demande d'état initial et le deuxième port.
Dir.mktmpdir do |w|
  handlers=[false,true].repeated_permutation(4).map do |fire,key,port,stick|
    args=['Keys','Keys+NG_INPUT_PACKET','Keys+NG_INPUT_STICK',
          fire && 'Fire',key && 'NgInputKey',port && 'Port0',stick && 'NgInputStick']
    "    NgReceptionIkbd "+args.map{|x|x||''}.join(',').sub(/,+$/,'')
  end
  File.write("#{w}/input.s",<<~ASM)
    NG_IKBD equ 1
    NG_INPUT equ 1
        section text
        include "include/asm/neost.i"
    Receive
        NgInputReceive Keys
    Variants
    #{handlers.join("\n")}
        section bss
    Keys ds.b NG_INPUT_BYTES
    Port0 ds.b 1
    Fire ds.b 1
  ASM
  [[],%w[-DNG_IKBD_COMPACT=1]].product([[],%w[-DNG_IKBD_ETAT=1]]).each do |decoder,report|
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',*decoder,*report,
           '-o',"#{w}/input.prg","#{w}/input.s",exception:true)
  end
end
puts 'SDK: logical actions, both joystick ports and initial report OK'

# Le profil minimal s'assemble hors de tout programme en superviseur.
Dir.mktmpdir do |w|
  command = [ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt','-o',"#{w}/save.prg"]
  system(*command,'tests/save.s',exception:true)
  File.write("#{w}/size.s",<<~ASM)
    NG_SAVE equ 1
        section text
        include "include/asm/neost.i"
        section bss
    State ds.b NG_SAVE_BYTES
  ASM
  [2,34,16368].each{|n|system(*command,"-DNG_SAVE_PAYLOAD=#{n}","#{w}/size.s",exception:true)}
  [0,3,16370].each do |n|
    raise "Accepted save size #{n}" if system(*command,"-DNG_SAVE_PAYLOAD=#{n}","#{w}/size.s",err:File::NULL)
  end
end
puts 'SDK: save payload and context bounds OK'

# Le module de restitution fonctionne aussi sans clavier installé et peut
# cohabiter avec le défilement STE dans les deux ordres d'inclusion.
Dir.mktmpdir do |w|
  includes = ['include/asm/neost.i','asm/ste/scroll.i']
  [includes,includes.reverse].each do |order|
    File.write("#{w}/restore.s",<<~ASM)
      NG_SYSTEME equ 1
      NG_PAL equ 1
      NG_RESTORE equ 1
          section text
          bra Depart
          include "#{order.first}"
          include "#{order.last}"
      Demarre
          NgEntreePAL Retour
          NgSortiePAL
      Retour
          rts
          section bss
      EtatSysteme ds.b NG_SYSTEM_BYTES
      EtatExtensions ds.b NG_RESTORE_BYTES
          ifd NG_DMA_MIX
      EtatBlitter ds.b NG_BLITTER_BYTES
      EtatDma ds.b NG_DMA_BYTES
      EtatMix ds.b NG_MIX_BYTES
          endc
          ifd NG_MIX_QUEUE
      EtatFile ds.b NG_MIX_QUEUE_BYTES
          endc
    ASM
    mixer = %w[-DNG_DMA=1 -DNG_DMA_MIX=1 -DNG_BLITTER=1]
    [[],mixer,mixer+%w[-DNG_MIX_QUEUE=1]].each do |flags|
      system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',*flags,
             '-o',"#{w}/restore.prg","#{w}/restore.s",exception:true)
    end
  end
end
puts 'SDK: restore with STE scroll, optional DMA mixer and Blitter OK'
