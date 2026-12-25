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
        include "moves.i"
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
        ds.b Reserve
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
  # Écarts sur un octet avec retenues sur le mot. Le dernier bloc
  # incomplet et les restes du déroulage doivent aussi être restitués.
  walks = [2,8].to_h do |stride|
    rng=Random.new(68000)
    fields=Array.new(stride/2,0)
    data=Array.new(8203) do |i|
      j=i%fields.size
      fields[j]=(fields[j]+rng.rand(256))&65535
    end
    ["walk#{stride}",data.pack('n*')]
  end
  reduced=Random.new(68000)
  alphabet=Array.new(8192){reduced.rand(6)}.pack('C*')
  {'plain'=>image,'delta'=>delta,'pairs'=>pairs,'split'=>split,'alphabet'=>alphabet,
   'optimal'=>hasard.bytes(66002)+'x'*66000+image,**walks}.each do |kind,image|
    # Vérifier le nettoyage MOVEM avec un reste de quinze mots.
    bss=kind=='optimal' ? 32798 : 32768
    File.binwrite("#{w}/sample.bin",image)
    # Tester aussi le déplacement seul. Un mot d'écart force un
    # recouvrement dès le premier long. Comparer les gardes avec le reste.
    expected=image.dup
    File.open("#{w}/moves.i",'w') do |f|
      next unless kind=='optimal'
      f.puts '    include "pack_move.i"'
      [0,2,30,32,34,62,64,66].each_with_index do |n,i|
        pos=128*i+8
        expected[pos+2,n]=image.byteslice(pos,n)
        f.puts "    lea Source+#{pos+n},a0","    lea 2(a0),a1","    NgPackMove #{n}"
        # A0 et A1 doivent aussi revenir aux deux débuts de zone.
        f.puts '    move.b #$55,-1(a0)','    move.b #$aa,-2(a1)'
        expected[pos-1,2]="\x55\xaa".b
      end
    end
    system(assembleur,'-quiet','-m68000','-Ftos','-nosym','-no-opt',"-DReserve=#{bss}","-I#{w}",
           "-I#{File.expand_path('../asm/common',__dir__)}",
           '-o',"#{w}/plain.prg","#{w}/sample.s",exception:true)
    root=ENV.fetch('NEOST_ROOT')
    lecteur=File.join(w,'c')
    Dir.mkdir(lecteur) unless Dir.exist?(lecteur)
    tool = File.expand_path('../tools/pack.rb',__dir__)
    args = [RbConfig.ruby,tool,assembleur,"#{w}/plain.prg","#{lecteur}/TEST.PRG"]
    args.concat(case kind
                when 'optimal' then %w[--optimal --fast-raid]
                when 'walk2' then %w[--best]
                when 'walk8' then %w[--best --fast-raid]
                when 'alphabet' then %w[--best --sector=1024]
                else %w[--dense]
                end)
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
    if kind=='alphabet' && !info.include?('Selected codec: dense-deep-fast')
      raise "Fast Dense loader not selected\n#{info}"
    end
    if walks.key?(kind)
      stride=kind.delete_prefix('walk')
      raise "Combined filter not selected\n#{info}" unless info.include?("Selected filter: delta-#{stride}+split-8192")
    end
    puts info
    [['st',104,540],['ste',162,1080]].each do |machine,rom,fin|
      _,log,ok=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
          '--machine',machine,'--mem','1m','--disk',disque,'--disk-ro',
          '--gemdos',lecteur,'--auto','TEST.PRG','--frames',fin.to_s)
      raise log.lines.last(8).join unless ok.success? && !log.include?('halted')
      copie=File.join(lecteur,'ROUND.BIN')
      donnees=File.binread(copie)
      raise "#{machine}: #{kind} TOS mismatch" unless donnees.size==image.size+4+bss &&
        donnees[0,image.size]==expected && donnees[-bss..]=="\0"*bss
      File.unlink(copie)
      puts "#{machine}: #{kind} data, relocation and cleared BSS OK"
    end
  end
end
