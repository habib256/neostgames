require_relative 'ngfixture'
require_relative 'probe'
require 'open3'

def motion_tool(*args, reject: false)
  out,err,rc = Open3.capture3(NGTOOL,*args)
  raise "#{args}: #{err}" unless rc.exitstatus == (reject ? 1 : 0)
  reject ? err : out
end

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    # Le dernier pixel coloré se trouve au-delà du premier mot de présence.
    tile = Toile.new(16,9)
    tile.r(0,0,16,1,0)
    tile.p(0,8,7)
    File.binwrite('mask.png',indexed_png(Toile.new(16,9).l+tile.l))
    %w[masked sparse].product([8,16]).each do |format,shifts|
      motion_tool('anim','mask.png','--frame','16x9','--shifts',shifts.to_s,'--format',format,'-o','mask')
      sparse = format=='sparse'
      header = "frame,shift,empty,mixed,opaque,bytes\n"
      rows = 2.times.map do |i|
        shifts.times.map do |k|
          mixed,opaque = i.zero? ? [0,0] : k.zero? ? [1,1] : [3,0]
          bytes = sparse ? 6+10*(mixed+opaque) : 180
          [i,k*16/shifts,18-mixed-opaque,mixed,opaque,bytes].join(',')+"\n"
        end.join
      end
      raise 'Phase layout' unless motion_tool('phases','mask')==header+rows.join
      raise 'Selected frame' unless motion_tool('phases','mask','--frame','1')==header+rows.last
      motion_tool('phases','mask','--frame','2',reject:true)
      raw = File.binread('mask')
      start = raw.unpack1('@20N')
      pos = start+(sparse ? raw.unpack1("@#{start+2}n")+4 : 180)
      # Altérer le masque ou le premier plan sans toucher aux longueurs.
      [pos,pos+2].each do |byte|
        bad = raw.dup
        bad.setbyte(byte,bad.getbyte(byte)^1)
        File.binwrite('bad',bad)
        err = motion_tool('phases','bad',reject:true)
        raise 'Missing corrupt phase' unless err.include?("frame=1 shift=#{16/shifts} group=0")
      end
      # La phase zéro est elle-même contrôlée. Ajouter une couleur sous
      # le masque de la ligne 8, puis remplir le débordement à droite.
      last = start+(sparse ? shifts*2+4+10 : 16*10)
      bad = raw.dup
      bad.setbyte(last+3,1)
      File.binwrite('bad',bad)
      raise 'Nonzero transparent pixel' unless motion_tool('phases','bad',reject:true).include?('shift=0 group=16 word=1')
      unless sparse
        bad = raw.dup
        bad.setbyte(start+10,0x7f)
        File.binwrite('bad',bad)
        raise 'Invalid padding' unless motion_tool('phases','bad',reject:true).include?('shift=0 group=1 word=0')
      end
      File.binwrite('bad',raw.chop)
      motion_tool('phases','bad',reject:true)
    end
    puts 'NGTool: phase masks, planes, sparse maps and byte counts OK'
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
  # 16 et 18 groupes utiles, tous présents. Les 14 bits de remplissage
  # de la dernière carte ne doivent pas compter, même lorsqu'ils valent 1.
  [8,9].each do |height|
    map = [65535].pack('n')*((height*2+15)/16)
    phase = map+"\0"*(height*20)
    header = ['NGA1',1,16,height,0,0,8,1,20].pack('a4n5CCN')
    index = 8.times.map{|i|16+i*phase.size}.pack('n*')
    File.binwrite("#{w}/full#{height}",header+index+phase*8)
  end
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
        lea FullWord,a0
        move.l #Tail-FullWord,d0
        bsr NgValideAnim
        tst.l d0
        bne Echec
        lea Tail,a0
        move.l #Fixed-Tail,d0
        bsr NgValideAnim
        tst.l d0
        bne Echec
        bclr #6,38(a0)
        move.l #Fixed-Tail,d0
        bsr NgValideAnim
        tst.l d0
        bpl Echec
        lea Fixed,a0
        move.l #EndFixed-Fixed-2,d0
        bsr NgValideAnim
        tst.l d0
        bpl Echec
        addq.l #2,20(a0)
        move.l #EndFixed-Fixed,d0
        bsr NgValideAnim
        tst.l d0
        bpl Echec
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
    FullWord incbin "#{w}/full8"
    Tail incbin "#{w}/full9"
    Fixed incbin "#{w}/masked"
    EndFixed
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
    puts "#{m} valid and malformed bank checks: #{times['Bornes'][0]-times['Controle'][0]} cycles"
    puts "#{m} nested NGA, bounds, loop, events and YM priority OK, mix cycles=#{times['Apres'][0]-times['Mix'][0]}"
  end
end
