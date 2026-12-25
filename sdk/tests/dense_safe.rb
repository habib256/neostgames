require 'tmpdir'
require_relative 'probe'
require_relative '../tools/dense'
require_relative '../tools/prediction'
require_relative '../tools/toile'
require 'stringio'

# Arbres minimaux. Zéro donne la lettre A, un annonce une copie de
# trois octets. Les deux distances possibles sont un et deux.
def sample(bits=0x40000000,n=4,copy:256,distance:289,extra:false)
  lengths = Array.new(320,0)
  [65,copy,288,distance].each{|i|lengths[i]=1}
  [n].pack('n')+[lengths.map{|x|x.to_s(16)}.join].pack('H*')+[bits,0].pack('Nn')+(extra ? "\0\0".b : ''.b)
end

valid = [sample,sample(0x60000000,9,copy:260),[0x8001,0x4100,0].pack('n*'),"\0\0".b,
         [0x8002,0x4241].pack('n*')+sample(0x80000000,3)]
bad = [sample(0x80000000),sample(0x60000000),sample(0x40000001),sample(0x40000000,3),
       sample(0x7fff8000,4,distance:319,extra:true),sample(0x7fff0000,4,copy:287,extra:true),
       sample(0,40),sample[0...-4],sample+"\0\0",sample[0,80],
       [16385,0].pack('n*'),[0x8000,0].pack('n*'),[0x8001,1,0].pack('n*'),
       [0x8008,0].pack('n*')]
[[2,0xb0],[2,0x11],[34,0],[146,0x99],[146,0x10]].each do |off,value|
  bad << sample.dup.tap{|s|s.setbyte(off,value)}
end
bad.each do |stream|
  begin
    NgDense.unpack(stream)
  rescue RuntimeError
    next
  else
    raise 'Malformed Dense stream accepted'
  end
end

def run_cases(w,valid,bad,wide)
  cases = valid.map{|s|[s,NgDense.unpack(s)]}+bad.map{|s|[s,nil]}
  cases += [[sample,nil,3],[sample,nil,5],[sample,nil,4,'subq.l #1,d0'],
            [sample,nil,4,'addq.l #1,a0'],[sample,nil,4,'movea.l a0,a6'],
            [sample,nil,4,'movea.l a1,a6'],[sample,nil,4,'movea.l a0,a1'],
            [sample,nil,4,'moveq #-2,d0'],[sample,nil,4,'subq.l #5,a4']]
  data = []
  tests = cases.each_with_index.map do |(stream,result,cap,extra),i|
    cap ||= result ? result.size : 40
    File.binwrite("#{w}/#{i}",stream)
    data << "S#{i} incbin \"#{w}/#{i}\"\n    even"
    expected = result ? 0 : -1
    result_check = ''
    if result && !result.empty?
      data << "Result#{i} dc.b #{result.bytes.join(',')}\n    even"
      result_check = <<~ASM
            lea Result#{i},a0
            lea Output,a1
            moveq ##{cap-1},d0
        Compare#{i}
            cmpm.b (a0)+,(a1)+
            bne Echec
            dbra d0,Compare#{i}
      ASM
    end
    <<~ASM
      Test#{i}
          lea S#{i},a0
          move.l ##{stream.size},d0
          lea Output,a1
          lea Workspace,a6
          lea #{cap}(a1),a4
          move.b #90,(a4)
          #{extra}
          bsr NgDenseSafe
          cmp.l ##{expected},d0
          bne Echec
          cmp.b #90,Output+#{cap}
          bne Echec
          tst.l Before
          bne Echec
          tst.l After
          bne Echec
          tst.l Guard
          bne Echec
      #{result_check}
    ASM
  end
  # Couvrir les 256 couples et inverser les deux demi-octets.
  packed = (0..255).to_a.pack('C*')+Random.new(68).bytes(256)
  t = Toile.new(16,packed.size/8)
  t.l.replace(packed.unpack1('H*').chars.map(&:hex).each_slice(16).to_a)
  out = StringIO.new(''.b)
  t.export(out)
  File.binwrite("#{w}/pairs",packed)
  File.binwrite("#{w}/planes",out.string)
  ordered = Random.new(68000).bytes(4098)
  File.binwrite("#{w}/ordered",ordered)
  File.binwrite("#{w}/split",Prediction.split_words(ordered))
  bank = ['NGB1',1,36+sample.size,'TEST',36,sample.size].pack('a4N2a16N2')+sample
  File.binwrite("#{w}/bank",bank)
  File.write("#{w}/test.s",<<~ASM)
    NG_DENSE_SAFE equ 1
    NG_BANK equ 1
    NG_INTERLEAVE equ 1
    NG_PAIRS equ 1
    #{wide ? 'NG_PAIRS_WIDE equ 1' : ''}
    NG_PAL equ 1
    NG_SYSTEME equ 1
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
    #{tests.join("\n")}
    #{['moveq #1,d1','addq.l #1,a0','lea Bank,a3','lea Bank,a6','subq.l #2,d0'].map do |change|
      <<-TEST
            lea Bank,a0
            move.l ##{bank.size},d0
            moveq #0,d1
            lea Output,a3
            lea Workspace,a6
            #{change}
            lea 4(a3),a4
            bsr NgDenseResource
            cmp.l #-1,d0
            bne Echec
      TEST
    end.join}
        lea Output,a3
        lea Output+4,a4
        lea Workspace,a6
        lea Bank,a0
        move.l ##{bank.size},d0
        moveq #0,d1
        lea Output,a3
        lea Output+4,a4
        bsr NgDenseResource
        tst.l d0
        bne Echec
        cmp.l #\$41414141,Output
        bne Echec
        lea PairTable,a2
    Init
        bsr NgPairsInit
    EndInit
        lea Packed,a0
        lea Separate,a1
        moveq #63,d7
        bsr NgPairs
        lea Packed,a0
        movea.l a0,a1
        moveq #63,d7
    Convert
        bsr NgPairs
    EndConvert
        cmpa.l #Packed+512,a0
        bne Echec
        cmpa.l #Packed+512,a1
        bne Echec
        lea Packed,a0
        lea Separate,a1
        lea Planar,a3
        moveq #127,d0
    Check
        move.l (a3)+,d1
        cmp.l (a0)+,d1
        bne Echec
        cmp.l (a1)+,d1
        bne Echec
        dbra d0,Check
        lea Split,a0
        lea Workspace,a1
        move.w #63,d6
        moveq #1,d7
    Merge
        bsr NgInterleave
    EndMerge
        cmpa.l #Split+4096,a0
        bne Echec
        cmpa.l #Workspace,a1
        bne Echec
        lea Split,a0
        lea Ordered,a1
        move.w #2048,d0
    MatchWords
        cmpm.w (a0)+,(a1)+
        bne Echec
        dbra d0,MatchWords
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
    #{data.join("\n")}
    Packed incbin "#{w}/pairs"
    Planar incbin "#{w}/planes"
    Ordered incbin "#{w}/ordered"
    Split incbin "#{w}/split"
    Bank incbin "#{w}/bank"
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    Guard ds.l 1
    Output ds.b 48
    Before ds.l 1
    Workspace ds.b NG_DENSE_BYTES
    After ds.l 1
    PairTable ds.b NG_PAIRS_BYTES
    Separate ds.b 512
  ASM
  probe(w,%w[Init EndInit Convert EndConvert Merge EndMerge],190) do |m,times|
    init = times['EndInit'].first-times['Init'].first
    draw = times['EndConvert'].first-times['Convert'].first
    merge = times['EndMerge'].first-times['Merge'].first
    puts "#{m}: #{cases.size} bounded Dense cases, pairs wide=#{wide} init=#{init} cycles, 64 groups=#{draw} cycles, interleave 4096 bytes=#{merge} cycles"
  end
end

[false,true].each{|wide|Dir.mktmpdir{|w|run_cases(w,valid,bad,wide)}}
