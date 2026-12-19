# La mesure porte sur une pose de la banque réelle. Isoler la pose permet
# de tester aussi des animations qui ne tiendraient pas en entier en RAM.
require 'tmpdir'
require_relative '../tests/probe'

path = ARGV.fetch(0)
frame = Integer(ENV.fetch('FRAME','0'),10)
require_relative '../tools/nga'
anim = Nga.new(File.binread(path))
pose = anim.pose(frame)
width,height,shifts,sparse = anim.width,anim.height,anim.shifts,anim.sparse
groups = (width/16+1)*height

Dir.mktmpdir do |w|
  File.binwrite("#{w}/frame.bin",pose)
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    #{sparse==1 ? 'NG_SPARSE' : 'NG_SPRITE'} equ 1
    #{shifts==8 ? 'NG_SPRITE_PAIRS equ 1' : ''}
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
        moveq #0,d0
        move.w d0,Phase
    Boucle
        lea Pixels,a0
        lea Pose,a1
        move.w Phase,d0
        move.w ##{width/16+1},d1
        move.w ##{height},d2
    Dessin
        bsr #{sparse==1 ? 'NgSparse' : 'Silhouette'}
    FinDessin
        addq.w ##{16/shifts},Phase
        cmp.w #16,Phase
        blo Boucle
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
    Pose incbin "#{w}/frame.bin"
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    Phase ds.w 1
    Pixels ds.b 32000
  ASM
  probe(w,%w[Dessin FinDessin],150+groups*shifts/400) do |m,times|
    raise 'Incomplete timing' unless times['Dessin'].size==shifts && times['FinDessin'].size==shifts
    samples = times['FinDessin'].zip(times['Dessin']).map{|a,b|a-b}
    puts "#{m} frame=#{frame} shifts=#{shifts} cycles min=#{samples.min} mean=#{samples.sum.to_f/shifts} max=#{samples.max}"
  end
end
