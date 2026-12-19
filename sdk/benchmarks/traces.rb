require_relative '../tests/ngfixture'
require_relative '../tests/probe'
require_relative '../tools/pack'

# Deux poses de mêmes dimensions et de mêmes bornes, seize phases chacune.
# Les bandes regroupent les lignes consécutives de même intervalle opaque.
def regions(rows)
  lines = []
  bands = []
  rows.each_with_index do |row,y|
    x = row.index{|c| c >= 0}
    next unless x
    width = row.rindex{|c| c >= 0} - x + 1
    lines << [x,y,width,1]
    last = bands.last
    if last && last[0]==x && last[2]==width && last[1]+last[3]==y
      last[3] += 1
    else
      bands << lines.last.dup
    end
  end
  {'Rect'=>[[0,0,96,32]], 'Lines'=>lines, 'Bands'=>bands}
end

def measure(w,name,rows)
  File.binwrite("#{w}/pose.png",indexed_png(rows))
  system(NGTOOL,'anim',"#{w}/pose.png",'--frame','96x32','--format','sparse',
         '-o',"#{w}/pose.nga",exception:true)
  system(NGTOOL,'bounds',"#{w}/pose.nga",'-o',"#{w}/pose.ngd",exception:true)
  lists = regions(rows)
  raise 'Unexpected bounds' unless File.binread("#{w}/pose.ngd",8,8).unpack('n4') == lists['Rect'].first
  # Référence indépendante du 68000, identique au format de liste NG_TRACES.
  expected = lists.transform_values do |list|
    (80..95).map do |origin|
      list.map do |x,y,width,h|
        left = (origin+x)/16
        right = (origin+x+width-1)/16
        [(y+1)*160+left*8,right-left+1,h]
      end
    end
  end
  labels = []
  tests = lists.map do |kind,list|
    labels.concat(["Start#{kind}","Recorded#{kind}","Copy#{kind}","End#{kind}"])
    File.binwrite("#{w}/Ref#{kind}",expected[kind].flatten.pack('n*'))
    if kind=='Rect'
      record = <<~ASM
      RecordRect
          lea Bounds,a1
          moveq #0,d4
          move.w X,d0
          moveq #1,d1
          bsr NgTracePose
      ASM
    else
      File.binwrite("#{w}/#{kind}",list.flatten.pack('n*'))
      record = <<~ASM
          lea Table#{kind},a4
          move.w ##{list.size-1},d7
      Next#{kind}
          move.w (a4)+,d0
          add.w X,d0
          move.w (a4)+,d1
          addq.w #1,d1
          move.w (a4)+,d2
          move.w (a4)+,d3
          bsr NgTrace
          dbra d7,Next#{kind}
      ASM
    end
    <<~ASM
        lea Page+160,a0
        lea Bank,a1
        moveq #0,d0
        bsr NgPose
        move.w X,d0
        bsr NgSparse
        cmp.l #\$12345678,Page+200
        beq Echec
        lea Page,a0
        lea List,a2
    Start#{kind}
    #{record}
        lea Background,a1
    Recorded#{kind}
        cmp.w ##{list.size},(a2)
        bne Echec
        lea 2(a2),a3
        lea Ref#{kind},a4
        move.w X,d0
        sub.w #80,d0
        mulu ##{6*list.size},d0
        adda.w d0,a4
        move.w ##{3*list.size-1},d0
    Compare#{kind}
        cmpm.w (a3)+,(a4)+
        bne Echec
        dbra d0,Compare#{kind}
    Copy#{kind}
        bsr NgRestaureTraces
    End#{kind}
        tst.w (a2)
        bne Echec
        ; Comparer les 32 lignes et les deux lignes de garde.
        move.w #1359,d0
    Check#{kind}
        cmpm.l (a0)+,(a1)+
        bne Echec
        dbra d0,Check#{kind}
    ASM
  end
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    NG_ANIM equ 1
    NG_SPARSE equ 1
    NG_BOUNDS equ 1
    NG_TRACE_MAX equ 32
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
        lea Page,a0
        lea Background,a1
        move.w #7999,d0
    Fill
        move.l #\$12345678,(a0)+
        move.l #\$12345678,(a1)+
        dbra d0,Fill
        move.w #80,X
    Phase
    #{tests.join}
        addq.w #1,X
        cmp.w #96,X
        blo Phase
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
    RefRect incbin "#{w}/RefRect"
    RefLines incbin "#{w}/RefLines"
    RefBands incbin "#{w}/RefBands"
    Bank incbin "#{w}/pose.nga"
    Bounds incbin "#{w}/pose.ngd"
    TableLines incbin "#{w}/Lines"
    TableBands incbin "#{w}/Bands"
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    X ds.w 1
    List ds.b NG_TRACE_BYTES
    Page ds.b 32000
    Background ds.b 32000
  ASM
  probe(w,labels,190) do |machine,times|
    raise 'Missing samples' unless labels.all?{|label| times[label].size==16}
    lists.each do |kind,list|
      table = File.binread("#{w}/#{kind=='Rect' ? 'pose.ngd' : kind}")
      samples = 16.times.map do |i|
        start,recorded,copy,finish = %w[Start Recorded Copy End].map{|k| times[k+kind][i]}
        raise 'Invalid timing' unless start < recorded && recorded < copy && copy < finish
        bytes = expected[kind][i].sum{|_,groups,h| groups*8*h}
        [bytes,recorded-start,finish-copy,(recorded-start)+(finish-copy)]
      end
      means = samples.transpose.map{|v| v.sum/16.0}
      printf "%s %-6s %-5s regions=%2d table=%3d packed=%3d bytes=%6.1f record=%7.1f restore=%7.1f total=%7.1f worst=%d\n",
             machine,name,kind,list.size,table.size,RaidPack.compresse(table).size,*means,samples.map(&:last).max
    end
  end
end

Dir.mktmpdir do |w|
  measure(w,'dense',Array.new(32){Array.new(96,5)})
  measure(w,'sparse',Array.new(32) do |y|
    Array.new(96){|x| y%8 != 4 && x/12 == y/4 ? 5 : -1}
  end)
end
