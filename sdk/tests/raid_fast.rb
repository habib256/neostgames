# Imposer toutes les entrées de la boucle déroulée, avec des adresses
# impaires et des copies qui se recouvrent. Produire le témoin en Ruby.
require 'tmpdir'
require_relative 'probe'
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
raise 'Invalid RaidPack fixture' unless RaidPack.verifie(source)==expected
Dir.mktmpdir do |w|
  File.binwrite("#{w}/raw",expected)
  File.binwrite("#{w}/lz",source)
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
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
        dc.b 0
    Source incbin "#{w}/lz"
    Reference incbin "#{w}/raw"
        even
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
        even
        ds.b 1
    Output ds.b #{expected.size}
    Limit ds.b 1
  ASM
  probe(w,%w[Start Finish]) do |m,times|
    cycles = times['Finish'].fetch(0)-times['Start'].fetch(0)
    puts "#{m}: RaidPack fast, #{lengths.size} runs, #{source.size} -> #{expected.size} bytes, #{cycles} cycles"
  end
end
