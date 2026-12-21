# Décompresser en place sur 68000, reloger deux adresses de part et
# d'autre d'une longue zone, puis relire l'image et toute la BSS via TOS.
require 'open3'
require 'tmpdir'

Dir.mktmpdir do |w|
  disque=File.join(w,'empty.st')
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  hasard=Random.new(68000)
  brut=hasard.bytes(16384)
  image=brut+hasard.bytes(32768)+brut+("ABC"*8192)+hasard.bytes(1038)
  File.binwrite("#{w}/sample.bin",image)
  File.write("#{w}/sample.s",<<~'ASM')
        text
        clr.w -(sp)
        pea Nom(pc)
        move.w #$3c,-(sp)
        trap #1
        addq.l #8,sp
        tst.l d0
        bmi.s .fin
        move.w d0,d4
        move.l #Source,-(sp)
        move.l Pointeur,d1
        sub.l (sp),d1
        move.l d1,-(sp)
        move.w d4,-(sp)
        move.w #$40,-(sp)
        trap #1
        lea 12(sp),sp
        move.w d4,-(sp)
        move.w #$3e,-(sp)
        trap #1
        addq.l #4,sp
  .fin
        clr.w -(sp)
        trap #1
  Nom   dc.b 'ROUND.BIN',0
        even
        data
  Source incbin "sample.bin"
  Pointeur dc.l Fin
        bss
        ds.b 32768
  Fin
  ASM
  # Fin et Source sont dans deux sections. Vérifier également une
  # référence absolue distante, après le fichier incorporé.
  assembleur=ENV.fetch('VASM','vasmm68k_mot')
  system(assembleur,'-quiet','-m68000','-Ftos','-nosym','-no-opt',"-I#{w}",
         '-o',"#{w}/plain.prg","#{w}/sample.s",exception:true)
  root=ENV.fetch('NEOST_ROOT')
  lecteur=File.join(w,'c')
  Dir.mkdir(lecteur)
  system(RbConfig.ruby,File.expand_path('../tools/pack.rb',__dir__),assembleur,
         "#{w}/plain.prg","#{lecteur}/TEST.PRG",'--dense',exception:true)
  [['st',104,540],['ste',162,1080]].each do |machine,rom,fin|
    _,log,ok=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
        '--machine',machine,'--mem','1m','--disk',disque,'--disk-ro',
        '--gemdos',lecteur,'--auto','TEST.PRG','--frames',fin.to_s)
    raise log.lines.last(8).join unless ok.success? && !log.include?('halted')
    copie=File.join(lecteur,'ROUND.BIN')
    donnees=File.binread(copie)
    raise "#{machine}: dense TOS mismatch" unless donnees.size==image.size+4+32768 &&
      donnees[0,image.size]==image && donnees[-32768..]=="\0"*32768
    File.unlink(copie)
    puts "#{machine}: dense data, relocation and cleared BSS OK"
  end
end
