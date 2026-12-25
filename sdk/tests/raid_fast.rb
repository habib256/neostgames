# Imposer toutes les entrées de la boucle déroulée, avec des adresses
# impaires et des copies qui se recouvrent. Produire le témoin en Ruby.
require 'tmpdir'
require_relative '../tools/pack'

source = ''.b
expected = ''.b
lengths = (0..35).to_a + [254,255,256,269,270,271,524,525,526]
lengths.rotate(3).each_with_index do |count,i|
  literal = lengths[i]
  # Premier jeton sans copie antérieure. La longueur de copie dans le
  # jeton exclut les quatre premiers octets.
  literal = 3 if i.zero?
  bytes = Array.new(literal){|j|(i*7+j*3)&255}.pack('C*')
  distance = i%3+1
  source << ([literal,15].min*16+[count,15].min)
  RaidPack.longueur(source,literal-15) if literal>=15
  source << bytes << [distance].pack('n')
  RaidPack.longueur(source,count-15) if count>=15
  expected << bytes
  (count+4).times{expected << expected.getbyte(-distance)}
end
source << 0
raise 'Invalid RaidPack fixture' unless RaidPack.verifie(source,expected:expected.size)==expected
Dir.mktmpdir do |w|
  File.binwrite("#{w}/raw",expected)
  File.binwrite("#{w}/lz",source)
  # Dépasser le compteur 16 bits dans les littéraux puis lors d'une copie
  # à distance un. Garder les adresses impaires et la longueur exacte.
  literal = 65537
  count = 65540
  long = "\xff".b
  RaidPack.longueur(long,literal-15)
  long << "Z"*literal << [1].pack('n')
  RaidPack.longueur(long,count-19)
  long << 0
  raise 'Invalid long run' unless RaidPack.verifie(long,expected:literal+count)=='Z'*(literal+count)
  File.binwrite("#{w}/long",long)
  # Distance nulle ou avant la sortie, mot incomplet, extensions tronquées,
  # longueurs hors tampon et dernier jeton avec copie annoncée.
  bad = [[[],0],[[1],0],[[0,0],4],[[0,0,1,0],4],[[16,7,0,0,0],5],
         [[16,7,0,2,0],5],[[16,7,0,1,0],4],[[16,7,0,1,0],6],
         [[31,7,0,1,255],20],[[240,255],32],[[32,7],2],[[32,7,8],1],
         [[17,7],1],[[16,7,0,1],5],[[16,7,0],5]]
  bad.each do |bytes,capacity|
    begin
      RaidPack.verifie(bytes.pack('C*'),expected:capacity)
    rescue RuntimeError
      next
    end
    raise "Accepted invalid RaidPack stream: #{bytes.inspect}, expected #{capacity} bytes"
  end
  puts "RaidPack host: #{bad.size} rejections, overlapping copies and long runs OK"
  next if ARGV==['--host']
  require_relative 'probe'
  checks = bad.each_with_index.map do |(bytes,capacity),i|
    <<-ASM
          lea Bad#{i},a0
          moveq ##{bytes.size},d0
          lea Output,a1
          lea #{capacity}(a1),a4
          move.b #85,(a4)
          bsr DecompacteSur
          cmp.l #-1,d0
          bne Echec
          cmp.b #85,Output+#{capacity}
          bne Echec
          cmp.b #90,Output-1
          bne Echec
    ASM
  end
  File.write("#{w}/test.s",<<~ASM)
    NG_PACK equ 1
    NG_PACK_FAST equ 1
    NG_SYSTEME equ 1
    NG_PAL equ 1
        section text
        include "include/asm/neost.i"
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        moveq #119,d7
    Wait
        stop #\$2300
        dbra d7,Wait
        move.w #\$2700,sr
        lea Source,a0
        lea Output,a1
        move.b #90,-1(a1)
        move.b #90,Limit
        move.l ##{source.size},d0
    Start
        bsr Decompacte
    Finish
        bsr Compare
        ; Empoisonner la destination avant le second passage.
        lea Output,a1
        move.w ##{expected.size-1},d0
    Poison
        not.b (a1)+
        dbra d0,Poison
        lea Source,a0
        lea Output,a1
        lea Limit,a4
        move.l ##{source.size},d0
    Safe
        bsr DecompacteSur
    SafeEnd
        tst.l d0
        bne Echec
        bsr Compare
    #{checks.join}
        lea LongSource,a0
        move.l ##{long.size},d0
        lea Output,a1
        lea LongLimit,a4
        move.b #91,-1(a1)
        move.b #85,(a4)
        bsr DecompacteSur
        tst.l d0
        bne Echec
        cmpa.l #LongLimit,a1
        bne Echec
        cmp.b #85,(a1)
        bne Echec
        cmp.b #91,Output-1
        bne Echec
        lea Output,a1
    VerifyLong
        cmp.b #90,(a1)+
        bne Echec
        cmpa.l a4,a1
        blo.s VerifyLong
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
    Compare
        cmpa.l #Source+#{source.size},a0
        bne Echec
        cmpa.l #Limit,a1
        bne Echec
        cmp.b #90,(a1)
        bne Echec
        cmp.b #90,Output-1
        bne Echec
        lea Output,a0
        lea Reference,a1
        move.w ##{expected.size-1},d0
    Check
        cmpm.b (a0)+,(a1)+
        bne Echec
        dbra d0,Check
        rts
        section data
        dc.b 0
    Source incbin "#{w}/lz"
    Reference incbin "#{w}/raw"
    #{bad.each_with_index.map{|(bytes,_),i|"Bad#{i} dc.b #{(bytes+[0]).join(',')}"}.join("\n")}
        even
        dc.b 0
    LongSource incbin "#{w}/long"
        even
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
        even
        ds.b 1
    Output ds.b #{expected.size}
    Limit ds.b #{literal+count-expected.size}
    LongLimit ds.b 1
  ASM
  probe(w,%w[Start Finish Safe SafeEnd],230) do |m,times|
    cycles = times['Finish'].fetch(0)-times['Start'].fetch(0)
    safe = times['SafeEnd'].fetch(0)-times['Safe'].fetch(0)
    puts "#{m}: RaidPack fast, #{lengths.size} runs, #{source.size} -> #{expected.size} bytes, #{cycles} cycles, safe=#{safe}, #{bad.size} rejections, long runs OK"
  end
end
