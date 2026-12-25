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
  delta = Array.new(10000){|i|i*87&65535}.pack('n*')
  pixels = Array.new(24000){[1,2,4,8].sample(random:hasard)}
  pairs = pixels.each_slice(16).flat_map do |row|
    4.times.map{|p|row.reduce(0){|v,c|v*2+c[p]}}
  end.pack('n*')
  split = hasard.bytes(18010).bytes.pack('n*')
  {'plain'=>image,'delta'=>delta,'pairs'=>pairs,'split'=>split,'optimal'=>hasard.bytes(66002)+'x'*66000+image}.each do |kind,image|
    File.binwrite("#{w}/sample.bin",image)
    system(assembleur,'-quiet','-m68000','-Ftos','-nosym','-no-opt',"-I#{w}",
           '-o',"#{w}/plain.prg","#{w}/sample.s",exception:true)
    root=ENV.fetch('NEOST_ROOT')
    lecteur=File.join(w,'c')
    Dir.mkdir(lecteur) unless Dir.exist?(lecteur)
    tool = File.expand_path('../tools/pack.rb',__dir__)
    args = [RbConfig.ruby,tool,assembleur,"#{w}/plain.prg","#{lecteur}/TEST.PRG"]
    args.concat(kind=='optimal' ? %w[--optimal --fast-raid] : %w[--dense])
    if kind=='delta'
      text = File.binread("#{w}/plain.prg",4,2).unpack1('N')
      args << "#{text}:#{image.size}:2:0" << '--rasters'
    elsif kind=='pairs' || kind=='split'
      args << '--auto-filters'
    end
    info,err,status = Open3.capture3(*args)
    raise err unless status.success?
    raise 'Pairs not selected' if kind=='pairs' && !info.include?('Selected filter: pairs')
    raise "Split not selected\n#{info}" if kind=='split' && !info.include?('Selected filter: split-')
    raise 'Delta not selected' if kind=='delta' && File.size("#{lecteur}/TEST.PRG")>=2000
    puts info
    [['st',104,540],['ste',162,1080]].each do |machine,rom,fin|
      _,log,ok=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
          '--machine',machine,'--mem','1m','--disk',disque,'--disk-ro',
          '--gemdos',lecteur,'--auto','TEST.PRG','--frames',fin.to_s)
      raise log.lines.last(8).join unless ok.success? && !log.include?('halted')
      copie=File.join(lecteur,'ROUND.BIN')
      donnees=File.binread(copie)
      raise "#{machine}: #{kind} TOS mismatch" unless donnees.size==image.size+4+32768 &&
        donnees[0,image.size]==image && donnees[-32768..]=="\0"*32768
      File.unlink(copie)
      puts "#{machine}: #{kind} data, relocation and cleared BSS OK"
    end
  end
end
