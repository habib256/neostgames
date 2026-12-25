require_relative 'ngfixture'
require_relative '../tools/columns'
require_relative '../tools/strips'
require_relative '../tools/runs'

# Le programme compare les rendus, marges de garde comprises.
# La première VBL après le démarrage sert de repère de relogement.
require_relative 'probe'
Dir.mktmpdir do |w|
  t = fixture
  File.binwrite("#{w}/sprite.png",indexed_png(t.l))
  [8,16].product([:plain,:cache,:compact,:direct]).each do |shifts,mode|
    cache = mode==:cache
    direct = mode==:direct
    compact = mode==:compact || direct
    ref = StringIO.new(''.b)
    t.decalages(ref,pas:16/shifts)
    File.binwrite("#{w}/ref.bin",ref.string)
    empty = StringIO.new(''.b)
    Toile.new(t.w,t.h).decalages(empty,pas:16/shifts)
    columns = NgColumns.encode([empty.string,ref.string],t.w,t.h,shifts:shifts)
    packed,bytes = NgColumns.pack(columns,shifts:shifts)
    File.binwrite("#{w}/columns.bin",columns)
    File.binwrite("#{w}/packed.bin",packed)
    strips,reserve,save = NgStrips.encode([empty.string,ref.string,ref.string],t.w,t.h,shifts:shifts,cache:cache,compact:compact)
    File.binwrite("#{w}/strips.bin",strips)
    # Lignes différentes, puis longues suites traversant plusieurs groupes.
    background = Array.new(200){|i|0x55aa1234+i*173}.pack('N*')+"\xff".b*800+"\0".b*800
    # Un pixel de couleur 7 suivi de l'alternance 5, 6 sur un départ
    # impair. Après franchissement du premier mot, la parité doit tenir.
    background[800,160] = [0xd555,0xaaaa,0xffff,0].pack('n4')+[0x5555,0xaaaa,0xffff,0].pack('n4')*19
    File.binwrite("#{w}/page.bin",background)
    File.binwrite("#{w}/runs.bin",NgRuns.encode(background))
    system(NGTOOL,'sprite',"#{w}/sprite.png",'--shifts',shifts.to_s,
           '--format','sparse','-o',"#{w}/sparse.bin",exception:true)
    xs = (80..95).to_a + [-48,-31,-16,-1,288,303,319,320]
    File.write("#{w}/test.s",<<~ASM)
      NG_SYSTEME equ 1
      NG_PAL equ 1
      NG_SPRITE equ 1
      NG_SPARSE equ 1
      NG_COLUMNS equ 1
      NG_COLUMNS_PACKED equ 1
      NG_STRIPS equ 1
      #{'NG_STRIPS_SAVE equ 1' unless direct}
      #{cache ? 'NG_STRIPS_CACHE equ 1' : ''}
      #{compact ? "NG_STRIPS_COMPACT equ 1\nNG_STRIPS_FULL equ #{direct ? 32 : t.h}" : (shifts == 16 ? 'NG_STRIPS_UNROLL equ 10' : '')}
      NG_RUNS equ 1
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
          lea Dictionary,a0
          lea Packed,a1
      Init
          bsr NgColumnsInit
      FinInit
          cmpa.l #EndDictionary,a0
          bne Echec
          tst.l EndDictionary
          bne Echec
          lea Dictionary,a0
          lea Direct+#{columns.size-bytes},a1
          move.w ##{bytes/4-1},d0
      CheckDictionary
          cmpm.l (a0)+,(a1)+
          bne Echec
          dbra d0,CheckDictionary
          lea Stream,a0
          lea StripsBank,a1
      Expand
          bsr NgStripsInit
      FinExpand
          cmpa.l #EndStream,a0
          bne Echec
          tst.l EndStream
          bne Echec
          ifd NG_STRIPS_COMPACT
          ; Une banque trop haute ne doit créer aucun pointeur de saut.
          lea TooTall,a1
          bsr NgStripsInit
          cmpa.l #EndStream,a0
          bne Echec
          tst.w TooTall
          bne Echec
          tst.l EndStream
          bne Echec
          ; Le jeu réutilise tous les pixels source pour le décor.
          lea StripsBank+NG_STRIPS_HEADER,a0
          move.w ##{strips.size/2}-NG_STRIPS_HEADER/2-1,d0
      Reuse
          not.w (a0)+
          dbra d0,Reuse
          endc
          lea Runs,a0
          lea PageE,a1
          bsr NgRuns
          cmpa.l #EndRuns,a0
          bne Echec
          cmpa.l #PageE+2400,a1
          bne Echec
          lea Saved,a4
          move.w #-1,(a4)+
          lea Positions,a5
          moveq ##{xs.size-1},d7
          move.w d7,Compteur
      Dessine
          lea Background,a0
          lea PageA,a1
          move.w #599,d0
      Remplit
          move.l (a0)+,d1
          move.l d1,2400(a1)
          move.l d1,4800(a1)
          move.l d1,7200(a1)
          ifnd NG_STRIPS_SAVE
          move.l d1,9600(a1)
          endc
          move.l d1,(a1)+
          dbra d0,Remplit
          move.w (a5),d0
          moveq #3,d1
          moveq #13,d2
          lea PageA+160,a0
          lea Reference,a1
      Normal
          bsr Silhouette
      FinNormal
          move.w (a5),d0
          moveq #3,d1
          moveq #13,d2
          lea PageB+160,a0
          lea Compact,a1
      Sparse
          bsr NgSparse
      FinSparse
          move.w (a5),d0
          moveq #1,d1
          lea PageC+160,a0
          lea Direct,a1
      Columns
          bsr NgColumns
      FinColumns
          move.w (a5),d0
          moveq #1,d1
          lea PageD+160,a0
          lea Packed,a1
          bsr NgColumns
          ; Ni une pose vide, ni un numéro invalide, ni un objet à
          ; l'extrême gauche ne doivent modifier la page ou son adresse.
          cmpa.l #PageD+160,a0
          bne Echec
          lea Packed,a1
          moveq #0,d0
          moveq #0,d1
          bsr NgColumns
          lea Direct,a1
          moveq #0,d0
          moveq #2,d1
          bsr NgColumns
          lea Direct,a1
          move.w #-32768,d0
          moveq #1,d1
          bsr NgColumns
          lea Saved+2,a4
          lea StripsBank,a1
          lea PageE+160,a0
          moveq #0,d1
          moveq #0,d0
          bsr NgStrips
          moveq #3,d1
          moveq #0,d0
          bsr NgStrips
          moveq #1,d1
          move.w #-32768,d0
          bsr NgStrips
          cmpa.l #Saved+2,a4
          bne Echec
          ifd NG_STRIPS_CACHE
          moveq #2,d1
          move.w (a5),d0
          subq.w #3,d0
          moveq #3,d2
      Predict
          bsr NgStripsPredict
      FinPredict
          move.w (a5),d0
          moveq #-5,d2
          bsr NgStripsPredict
          ; La première phase reste présente après la seconde prévision.
          endc
          moveq #2,d1
          move.w (a5),d0
      Strips
          bsr NgStrips
      FinStrips
          cmpa.l #PageE+160,a0
          bne Echec
          cmpa.l #Saved+2+#{save},a4
          bhi Echec
          lea PageA,a0
          lea PageB,a1
          lea PageC,a2
          lea PageD,a3
          lea PageE,a6
          move.w #599,d0
      Compare
          move.l (a0)+,d1
          cmp.l (a1)+,d1
          bne Echec
          cmp.l (a2)+,d1
          bne Echec
          cmp.l (a3)+,d1
          bne Echec
          cmp.l (a6)+,d1
          bne Echec
          dbra d0,Compare
          move.w (a5)+,d0
          ifd NG_STRIPS_SAVE
          ; Poser une seconde image en chevauchement puis dépiler les deux.
          addq.w #3,d0
          moveq #1,d1
          lea PageE+160,a0
          lea StripsBank,a1
          bsr NgStrips
          tst.l EndSaved
          bne Echec
      Restore
          bsr NgStripsRestore
      FinRestore
          cmpa.l #Saved+2,a4
          bne Echec
          lea PageE,a0
          lea Background,a1
          move.w #599,d0
      CheckPage
          cmpm.l (a0)+,(a1)+
          bne Echec
          dbra d0,CheckPage
          else
          cmpa.l #Saved+2,a4
          bne Echec
          endc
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
      Direct incbin "#{w}/columns.bin"
      Packed incbin "#{w}/packed.bin"
          ifd NG_STRIPS_COMPACT
      TooTall dc.w 1,1,0,0,(NG_STRIPS_FULL+1)*10
          endc
      StripsBank incbin "#{w}/strips.bin"
      Background incbin "#{w}/page.bin"
      Runs incbin "#{w}/runs.bin"
      EndRuns
          even
          section bss
      EtatSysteme ds.b NG_SYSTEM_BYTES
      Compteur ds.w 1
      PageA ds.b 2400
      PageB ds.b 2400
      PageC ds.b 2400
      PageD ds.b 2400
      PageE ds.b 2400
      Saved ds.b 2+2*#{save}
      EndSaved ds.l 1
      Stream ds.b #{reserve}
      EndStream ds.l 1
      Dictionary ds.b #{bytes}
      EndDictionary ds.l 1
    ASM
    labels = %w[Normal FinNormal Sparse FinSparse Columns FinColumns Init FinInit Expand FinExpand Strips FinStrips]
    labels += %w[Predict FinPredict] if cache
    labels += %w[Restore FinRestore] unless direct
    probe(w,labels,240) do |machine,times|
      means = %w[Normal Sparse Columns Strips].map do |k|
        raise 'Incomplete timing' unless times[k].size == xs.size && times['Fin'+k].size == xs.size
        times['Fin'+k].first(16).zip(times[k]).sum{|a,b|a-b}/16.0
      end
      init = times.fetch('FinInit').first-times.fetch('Init').first
      expand = times.fetch('FinExpand').first-times.fetch('Expand').first
      if cache
        prediction = times.fetch('FinPredict').zip(times.fetch('Predict')).map{|a,b|a-b}
        raise 'Missing cache hits' unless prediction.size==xs.size && means.last<5000
        puts "#{machine} prediction cycles=#{prediction.min}..#{prediction.max}"
      end
      unless direct
        restore = times.fetch('FinRestore').zip(times.fetch('Restore')).map{|a,b|a-b}
        raise 'Incomplete restore timing' unless restore.size==xs.size
        puts "#{machine} two overlapping sprites restore cycles=#{restore.first(16).sum/16.0}"
      end
      puts "#{machine} #{shifts} shifts #{mode}: #{xs.size} identical renders, cycles (masked/sparse/columns/strips#{'+save' unless direct}) #{means.join('/')}, init=#{init}/#{expand}"
    end
  end
end
