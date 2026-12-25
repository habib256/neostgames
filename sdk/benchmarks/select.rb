require 'tmpdir'
require_relative '../tests/probe'

# Chronométrer exactement le code qui sera écrit dans l'include. Le flux
# et le décodeur sont alignés. Les contrôles après retour restent hors mesure.
module NgSelectBench
  module_function

  def measure(data,list)
    Dir.chdir(File.expand_path('..',__dir__)) do
      batch=[]
      bytes=0
      list.each do |c|
        needed=c.total+256
        if !batch.empty? && bytes+needed+2*data.size>750000
          probe_batch(data,batch)
          batch=[]
          bytes=0
        end
        raise 'Split this asset to measure on 1 MiB' if needed+2*data.size>750000
        batch << c
        bytes+=needed
      end
      probe_batch(data,batch) unless batch.empty?
    end
  end

  def probe_batch(data,batch)
    Dir.mktmpdir do |w|
      File.binwrite("#{w}/raw",data)
      assets=[]
      calls=batch.each_with_index.map do |c,i|
        File.binwrite("#{w}/asset#{i}",c.stream.ljust(c.stored,"\0"))
        File.binwrite("#{w}/code#{i}",c.code)
        assets << "Reader#{i} incbin \"#{w}/code#{i}\"\nBlock#{i} incbin \"#{w}/asset#{i}\"\n    even"
        <<~ASM
              lea Reader#{i},a5
              lea Block#{i},a0
              move.l ##{c.stored},d0
              lea Output,a1
              lea Output+#{data.size},a4
              lea Work,a6
              move.b #85,(a4)
              move.b #90,Work+#{c.work}
          Start#{i}
              jsr (a5)
          End#{i}
              tst.l d0
              bne Echec
              cmp.b #85,Output+#{data.size}
              bne Echec
              cmp.b #90,Work+#{c.work}
              bne Echec
              bsr Check
        ASM
      end
      File.write("#{w}/test.s",<<~ASM)
        NG_SYSTEME equ 1
        NG_PAL equ 1
            section text
            include "include/asm/neost.i"
        Demarre
            NgEntreePAL Retour
            move.l #Vertical,$70.w
            move.w #119,d7
        Wait
            stop #\$2300
            dbra d7,Wait
            move.w #\$2700,sr
        #{calls.join}
        Succes
            stop #\$2700
        Echec
            NgSortiePAL
        Retour
            rts
        Vertical
            rte
        Check
            tst.l Guard
            bne Fail
            lea Expected,a0
            lea Output,a1
            move.l ##{data.size},d0
        Compare
            cmpm.b (a0)+,(a1)+
            bne Fail
            not.b -1(a1)
            subq.l #1,d0
            bne.s Compare
            rts
        Fail
            addq.l #4,sp
            bra Echec
            section data
        Expected incbin "#{w}/raw"
            even
        #{assets.join("\n")}
            section bss
        EtatSysteme ds.b NG_SYSTEM_BYTES
        Guard ds.l 1
        Output ds.b #{data.size+2}
            even
        Work ds.b #{batch.map(&:work).max+2}
      ASM
      labels=batch.each_index.flat_map{|i|["Start#{i}","End#{i}"]}
      probe(w,labels,180+batch.size*(6+data.size/170)) do |machine,times|
        batch.each_with_index do |c,i|
          starts=times.fetch("Start#{i}")
          stops=times.fetch("End#{i}")
          raise 'Incomplete timing' unless starts.size==1 && stops.size==1 && stops.first>starts.first
          c.cycles ||= {}
          c.cycles[machine]=stops.first-starts.first
        end
        warn "#{machine}: #{batch.size} complete asset loaders verified"
      end
    end
  end
end
