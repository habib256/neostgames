require_relative '../tests/probe'
require_relative '../tools/pack'
require_relative '../tools/dense'
require 'tmpdir'

# Une série de blocs indépendants par lot. Les deux décodeurs reçoivent
# la même zone de sortie et les mêmes longueurs exactes. La comparaison
# intégrale s'effectue après le chronométrage de chaque bloc.
module NgBankBench
  module_function

  def run(groups,layouts: {})
    $stdout.sync = true
    optimal = ENV['OPTIMAL']=='1'
    puts 'bank,blocks,raw,raidpack,dense,output_ram,dense_workspace,raid_peak,dense_peak'+(optimal ? ',optimal' : '')
    batches = NgDense.with_encoder do |encode|
      groups.map do |name,streams|
        blocks = streams.map do |raid|
          data = RaidPack.verifie(raid)
          raise 'Invalid benchmark block' unless data.size.between?(1,262144)
          [data,raid,encode.call(data)]
        end
        report = [name,blocks.size,*blocks.transpose.map{|set|set.sum(&:size)},
                  blocks.map{|b|b[0].size}.max,NgDense::WORKSPACE,
                  blocks.map{|raw,raid,_|raw.size+raid.size}.max,
                  blocks.map{|raw,_,dense|raw.size+dense.size}.max+NgDense::WORKSPACE]
        if optimal
          RaidPack.with_optimal{|pack|blocks.each{|b|b << pack.call(b.first)}}
          report << blocks.sum{|b|b.last.size}
        end
        puts report.join(',')
        [name,blocks]
      end
    end
    unless layouts.empty?
      codecs = optimal ? %w[raidpack dense optimal] : %w[raidpack dense]
      puts (['bank','header','block_alignment','sector']+codecs).join(',')
      rows = batches.map do |name,blocks|
        header,alignment,sector = layouts.fetch(name)
        sizes = codecs.each_index.map do |i|
          bytes = header+blocks.sum{|b|n=b[i+1].size; n+(-n%alignment)}
          bytes+(-bytes%sector)
        end
        puts [name,header,alignment,sector,*sizes].join(',')
        sizes
      end
      puts ['Total','','','',*rows.transpose.map(&:sum)].join(',')
    end
    return if ENV['SIZES_ONLY']=='1'
    puts 'bank,machine,codec,bytes,cycles,ms,frames_50hz,KiB_per_s,packed'
    Dir.chdir(File.expand_path('..',__dir__)) do
      batches.each{|name,blocks|measure(name,blocks)}
    end
  end

  def measure(name,blocks)
    fast = ENV['FAST']=='1'
    optimal = blocks.first.size==4
    labels = %w[Raid Dense]
    labels << 'Optimal' if optimal
    size = blocks.sum{|b|b[0].size}
    capacity = blocks.map{|b|b[0].size}.max
    raise 'Split this batch for 1 MiB' if blocks.flatten.sum(&:size)+capacity>750000
    Dir.mktmpdir do |w|
      table = []
      files = []
      blocks.each_with_index do |block,i|
        block.each_with_index do |bytes,j|
          key = "B#{i}Data#{j}"
          File.binwrite("#{w}/#{key}",bytes)
          table << "    dc.l #{key},#{bytes.size}"
          files << "#{key} incbin \"#{w}/#{key}\"\n    even"
        end
      end
      File.write("#{w}/test.s",<<~ASM)
        NG_PACK equ 1
        #{fast ? 'NG_PACK_FAST equ 1' : ''}
        NG_DENSE_SAFE equ 1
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
            lea Table,a5
            lea Scratch,a6
        Block
            move.l a5,Current
        #{labels.each_with_index.map do |codec,i|
          offset = (i+1)*8
          <<~CODE
                lea Out,a1
                movea.l a1,a4
                adda.l 4(a5),a4
                movea.l #{offset}(a5),a0
                move.l #{offset+4}(a5),d0
            #{codec}
                bsr #{codec=='Dense' ? 'NgDenseSafe' : 'DecompacteSur'}
            End#{codec}
                bsr Check
          CODE
        end.join}
            lea #{8*(1+labels.size)}(a5),a5
            cmpa.l #EndTable,a5
            blo Block
        Succes
            stop #\$2700
        Echec
            NgSortiePAL
        Retour
            rts
        Vertical
            rte
        Check
            tst.l d0
            bne Fail
            movea.l Current,a5
            movea.l (a5),a0
            lea Out,a1
            move.l 4(a5),d0
        Compare
            cmpm.b (a0)+,(a1)+
            bne Fail
            subq.l #1,d0
            bne.s Compare
            rts
        Fail
            addq.l #4,sp
            bra Echec
            section data
        Table
        #{table.join("\n")}
        EndTable
        #{files.join("\n")}
            section bss
        EtatSysteme ds.b NG_SYSTEM_BYTES
        Current ds.l 1
        Scratch ds.b NG_DENSE_BYTES
        Out ds.b #{capacity}
      ASM
      probe(w,labels.flat_map{|l|[l,"End#{l}"]},170+size/(optimal ? 140 : 175)+blocks.size*4) do |m,times|
        labels.each_with_index do |label,index|
          a,b = times.fetch(label),times.fetch("End#{label}")
          raise 'Incomplete block timing' unless a.size==blocks.size && b.size==blocks.size
          costs = b.zip(a).map{|stop,start|stop-start}
          codec = fast && label!='Dense' ? label+'Fast' : label
          report(name,m,codec,size,costs.sum,blocks.sum{|block|block[index+1].size})
          if ENV['DETAIL']=='1'
            blocks.each_with_index do |block,i|
              report("#{name}[#{i}]",m,codec,block.first.size,costs[i],block[index+1].size)
            end
          end
        end
      end
    end
  end

  def report(name,machine,codec,size,cycles,packed)
    frames = cycles/160256.0
    puts '%s,%s,%s,%d,%d,%.2f,%.2f,%.1f,%d'%[name,machine,codec,size,cycles,frames*20,frames,size*50.0/(1024*frames),packed]
  end
end

if __FILE__==$PROGRAM_NAME
  abort 'Usage: ruby benchmarks/banks.rb file.bin ...' if ARGV.empty?
  NgBankBench.run(ARGV.to_h{|path|[File.basename(path),[RaidPack.compresse(File.binread(path),lazy:true,depth:256)]]})
end
