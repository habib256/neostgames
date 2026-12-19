require_relative 'ngfixture'
require_relative 'probe'
require 'open3'

def motion_tool(*args, reject: false)
  _,err,rc = Open3.capture3(NGTOOL,*args)
  raise "#{args}: #{err}" unless rc.exitstatus == (reject ? 1 : 0)
end

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    shape = Toile.new(32,13)
    shape.r(3,2,11,7,0)
    shape.p(17,9,13)
    File.binwrite('poses.png',indexed_png(shape.l+Toile.new(32,13).l))
    %w[masked sparse].each do |format|
      shifts = format=='masked' ? '8' : '16'
      motion_tool('anim','poses.png','--frame','32x13','--shifts',shifts,'--format',format,'-o',format)
      motion_tool('bounds',format,'-o','bounds')
      expected = ['NGD1',2,0,3,2,15,8,0,0,0,0].pack('a4n*')
      raise 'Incorrect bounds' unless File.binread('bounds')==expected
      raw = File.binread(format)
      File.binwrite('bad',raw[0...-2])
      motion_tool('inspect','bad',reject:true)
    end
    motion_tool('bank','HERO=sparse','IDLE=masked','-o','bank')
    raw = File.binread('bank')
    raw[60+24,2]=[31].pack('n')
    File.binwrite('badbank',raw)
    motion_tool('inspect','badbank',reject:true)
    File.binwrite('bad',raw[60,File.size('sparse')])
    motion_tool('bank','HERO=bad','-o','bank',reject:true)
    raise 'Output lost' if File.binread('bank')==raw
    File.write('script',"# pose duration event dx dy\n1 2 7 -3 2\n0 1 11 1 -2\n")
    motion_tool('sequence','script','--anim','sparse','--loop','-o','steps')
    raise 'Sequence encoding' unless File.binread('steps')==['NGS1',2,1,1,2,7,-3,2,0,1,11,1,-2].pack('a4n*')
    File.write('script',"2 0 0 0 0\n")
    motion_tool('sequence','script','--anim','sparse','-o','steps',reject:true)
    File.write('sound',"2 513 9 15\n1 0 0 0\n")
    motion_tool('fx','sound','-o','fx')
    raise 'FX encoding' unless File.binread('fx')==['NGF1',2,0,2,513,9,15,1,0,0,0].pack('a4n4CCn2CC')
    %w[0,10,1,1 1,4096,0,1 1,1,32,1 1,1,1,16].each do |row|
      File.write('sound',row.tr(',',' '))
      motion_tool('fx','sound','-o','fx',reject:true)
    end
    puts 'NGTool: rectangles, sequences, YM effects and nested validation OK'
  end
  next unless ARGV.include?('--video')
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    NG_BANK equ 1
    NG_SEQUENCE equ 1
    NG_YMFX equ 1
    NG_BOUNDS equ 1
        section text
        include "include/asm/neost.i"
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        move.w #119,d7
    Attend
        stop #\$2300
        dbra d7,Attend
        move.w #\$2700,sr
    Controle
        lea Banque,a0
        move.l ##{File.size("#{w}/bank")},d0
        bsr NgValideBanque
        tst.l d0
        bne Echec
        lea Mauvaise,a0
        move.l ##{File.size("#{w}/badbank")},d0
        bsr NgValideBanque
        tst.l d0
        bpl Echec
    Bornes
        lea Limites,a1
        lea Liste,a2
        moveq #1,d4
        moveq #0,d0
        moveq #0,d1
        bsr NgTracePose
        tst.w (a2)
        bne Echec
        moveq #0,d4
        moveq #16,d0
        moveq #1,d1
        bsr NgTracePose
        cmp.w #1,(a2)
        bne Echec
        cmp.w #488,2(a2)
        bne Echec
        cmp.w #2,4(a2)
        bne Echec
        cmp.w #8,6(a2)
        bne Echec
    Sequence
        lea Etapes,a0
        lea Curseur,a2
        moveq #28,d0
        moveq #2,d1
        bsr NgSequenceStart
        tst.l d0
        bne Echec
        lea Attendu,a3
        moveq #3,d7
    Pas
        bsr NgSequenceUpdate
        cmp.w (a3)+,d0
        bne Echec
        cmp.w (a3)+,d1
        bne Echec
        cmp.w (a3)+,d2
        bne Echec
        cmp.w (a3)+,d3
        bne Echec
        dbra d7,Pas
        clr.w Etapes+6
        bsr NgSequenceUpdate
        bsr NgSequenceUpdate
        bsr NgSequenceUpdate
        cmp.l #-1,d0
        bne Echec
    Son
        lea Effet,a0
        lea Voix,a2
        moveq #20,d0
        moveq #9,d1
        bsr NgPlayFx
        cmp.l #1,d0
        bne Echec
        moveq #20,d0
        moveq #8,d1
        bsr NgPlayFx
        tst.l d0
        bne Echec
        lea RegistresTest,a0
    Mix
        bsr NgYmFx
    Apres
        cmp.w #\$0102,4(a0)
        bne Echec
        cmp.b #5,6(a0)
        bne Echec
        cmp.b #\$c0,7(a0)
        bne Echec
        cmp.b #15,10(a0)
        bne Echec
        move.b #\$ff,7(a0)
        bsr NgYmFx
        cmp.b #9,6(a0)
        bne Echec
        cmp.b #\$db,7(a0)
        bne Echec
        bsr NgYmFx
        tst.b 10(a0)
        bne Echec
        move.b #7,10(a0)
        bsr NgYmFx
        cmp.b #7,10(a0)
        bne Echec
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
    Banque incbin "#{w}/bank"
    Mauvaise incbin "#{w}/badbank"
    Limites incbin "#{w}/bounds"
    Etapes incbin "#{w}/steps"
    Effet incbin "#{w}/fx"
    Attendu dc.w 1,7,-3,2,1,0,0,0,0,11,1,-2,1,7,-3,2
    RegistresTest dc.b 0,0,0,0,0,0,5,$c0,1,2,3,0
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    Curseur ds.b NG_SEQUENCE_BYTES
    Liste ds.b NG_TRACE_BYTES
    Voix ds.b NG_YMFX_BYTES
  ASM
  probe(w,%w[Controle Bornes Sequence Pas Son Mix Apres]) do |m,times|
    puts "#{m} nested NGA, bounds, loop, events and YM priority OK, mix cycles=#{times['Apres'][0]-times['Mix'][0]}"
  end
end
