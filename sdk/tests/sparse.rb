require_relative 'ngfixture'

# Le programme compare les deux rendus, marges de garde comprises.
# La première VBL après le démarrage sert de repère de relogement.
require_relative 'probe'
Dir.mktmpdir do |w|
  t = fixture
  File.binwrite("#{w}/sprite.png",indexed_png(t.l))
  [8,16].each do |shifts|
    ref = StringIO.new(''.b)
    t.decalages(ref,pas:16/shifts)
    File.binwrite("#{w}/ref.bin",ref.string)
    system(NGTOOL,'sprite',"#{w}/sprite.png",'--shifts',shifts.to_s,
           '--format','sparse','-o',"#{w}/sparse.bin",exception:true)
    xs = (80..95).to_a + [-48,-31,-16,-1,288,303,319,320]
    File.write("#{w}/test.s",<<~ASM)
      NG_SYSTEME equ 1
      NG_PAL equ 1
      NG_SPRITE equ 1
      NG_SPARSE equ 1
      #{shifts == 8 ? 'NG_SPRITE_PAIRS equ 1' : ''}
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
          lea Positions,a5
          moveq ##{xs.size-1},d7
          move.w d7,Compteur
      Dessine
          lea PageA,a0
          move.w #1199,d0
      Remplit
          move.l #\$55aa1234,(a0)+
          dbra d0,Remplit
          move.w (a5),d0
          moveq #3,d1
          moveq #13,d2
          lea PageA+160,a0
          lea Reference,a1
      Normal
          bsr Silhouette
      FinNormal
          move.w (a5)+,d0
          moveq #3,d1
          moveq #13,d2
          lea PageB+160,a0
          lea Compact,a1
      Sparse
          bsr NgSparse
      FinSparse
          lea PageA,a0
          lea PageB,a1
          move.w #599,d0
      Compare
          cmpm.l (a0)+,(a1)+
          bne Echec
          dbra d0,Compare
          subq.w #1,Compteur
          bpl Dessine
      Succes
          nop
      Echec
          NgSortiePAL
      Retour
          rts
      Vertical
          rte
      Positions
          dc.w #{xs.join(',')}
          section data
      Reference incbin "#{w}/ref.bin"
      Compact incbin "#{w}/sparse.bin"
          section bss
      EtatSysteme ds.b NG_SYSTEM_BYTES
      Compteur ds.w 1
      PageA ds.b 2400
      PageB ds.b 2400
    ASM
    probe(w,%w[Normal FinNormal Sparse FinSparse]) do |machine,times|
      means = %w[Normal Sparse].map do |k|
        raise 'Incomplete timing' unless times[k].size == xs.size && times['Fin'+k].size == xs.size
        times['Fin'+k].first(16).zip(times[k]).sum{|a,b|a-b}/16.0
      end
      puts "#{machine} #{shifts} shifts: #{xs.size} identical renders, cycles (masked/sparse) #{means.join('/')}"
    end
  end
end
