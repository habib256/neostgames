require_relative '../tools/selected_bank'
require_relative 'probe'

# Inclure le code réellement livré, relire l'index NGB1 depuis la banque
# et comparer chaque résultat à son original, avec deux gardes en RAM.
def probe_selected_bank(path,name,inputs)
  Dir.mktmpdir do |w|
    raw=[]
    calls=inputs.each_with_index.map do |(key,data),i|
      prefix="#{name}_#{key}"
      File.binwrite("#{w}/raw#{i}",data)
      raw << "Original#{i} incbin \"#{w}/raw#{i}\"\n    even"
      setup=<<-ASM
            lea Bank,a0
            move.l ##{name}Stored,d0
            move.l ##{prefix}_Index,d1
            bsr NgRessource
            tst.l d0
            bne Echec
            movea.l a1,a0
            move.l d1,d0
            lea Output,a1
            lea Output+#{prefix}_Bytes,a4
            lea #{prefix}_Load,a5
            lea Work,a6
      ASM
      <<~ASM
        #{setup}
            subq.l #1,d0
            jsr (a5)
            cmp.l #-1,d0
            bne Echec
        #{setup}
            subq.l #1,a4
            jsr (a5)
            cmp.l #-1,d0
            bne Echec
        #{setup}
            move.b #85,(a4)
        Start#{i}
            jsr (a5)
        End#{i}
            tst.l d0
            bne Echec
            cmp.b #85,Output+#{data.size}
            bne Echec
            tst.l Guard
            bne Echec
            lea Original#{i},a0
            lea Output,a1
            move.l ##{data.size},d0
        Compare#{i}
            cmpm.b (a0)+,(a1)+
            bne Echec
            not.b -1(a1)
            subq.l #1,d0
            bne.s Compare#{i}
      ASM
    end
    File.write("#{w}/test.s",<<~ASM)
      NG_BANK equ 1
      NG_PAL equ 1
      NG_SYSTEME equ 1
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
          include "#{path}.i"
          section data
      Bank incbin "#{path}.PAK"
      #{raw.join("\n")}
          section bss
      EtatSysteme ds.b NG_SYSTEM_BYTES
      Output ds.b #{name}Bytes+2
      Work ds.b #{name}Work
      Guard ds.l 1
    ASM
    labels=inputs.size.times.flat_map{|i|["Start#{i}","End#{i}"]}
    probe(w,labels,180+inputs.size*10+inputs.values.sum(&:size)/170) do |m,times|
      costs=inputs.keys.each_with_index.to_h do |k,i|
        [k,times.fetch("End#{i}").fetch(0)-times.fetch("Start#{i}").fetch(0)]
      end
      puts "#{m}: shared NGB1 loaders verified, cycles #{costs}"
      yield m,costs if block_given?
    end
  end
end

if __FILE__==$PROGRAM_NAME
  data=Random.new(76).bytes(2176)
  list=NgSelect.candidates(data,pitch:128,strides:[2])
  groups=list.group_by(&:layout).values.each_with_index.to_h{|v,i|["SCENE#{i}",[v[i%v.size]]]}
  tails={'ODD'=>"odd bytes".b,'END'=>"last entry".b}
  tails.each{|key,raw|groups[key]=NgSelect.candidates(raw,filters:['plain'],codecs:['raid'])}
  bank=NgSelect::Bank.new(groups,512).select
  inputs=groups.keys.to_h{|k|[k,tails.fetch(k,data)]}
  raise 'Missing word padding' unless bank.entries['END'].stored.odd? && bank.data.size.even? && bank.data.end_with?("\0")
  raise 'Expected shared code' unless bank.code.size<bank.entries.values.sum{|c|c.code.size}
  raise 'Wrong disk cost' unless bank.total==(bank.data.size+511)/512*512+bank.code.size
  raise 'Workspace should be shared' unless bank.work==NgDense::WORKSPACE
  raise 'RAM cap ignored' if NgSelect::Bank.new(groups,512).select(ram:bank.metrics[:ram]-1)
  Dir.mktmpdir do |w|
    bank.write("#{w}/story",'Story')
    args=bank.entries.map do |key,c|
      File.binwrite("#{w}/#{key}",c.stream)
      "#{key}=#{w}/#{key}"
    end
    system('out/bin/ngtool','bank',*args,'-o',"#{w}/ref",exception:true) if File.executable?('out/bin/ngtool')
    raise 'NGB1 mismatch' if File.exist?("#{w}/ref") && File.binread("#{w}/ref")!=bank.data
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Fbin','-no-opt',
           '-o',"#{w}/reader","#{w}/story.i",exception:true)
    raise 'Shared binary' unless File.binread("#{w}/reader")==bank.code
    probe_selected_bank("#{w}/story",'Story',inputs) if ARGV.include?('--video')
  end

  # Une seule banque de deux ressources. Pour chaque famille de lecteurs,
  # le premier bloc paie le code complet et le second seulement son entrée.
  choices=list.select{|c|c.layout.name=='plain' && %w[optimal optimal-fast dense].include?(c.codec)}
  choices.each_with_index{|c,i|c.cycles={'st'=>[250,50,400][i],'ste'=>[255,50,500][i]}}
  groups={'FIRST'=>choices,'LAST'=>choices}
  builder=NgSelect::Bank.new(groups,512)
  best=builder.select
  single=choices.map{|c|NgSelect::Bank.new(groups.transform_values{[c]},512).select}
  raise 'Wrong shared cost' unless best.total==single.map(&:total).min
  raise 'No exact fit' unless builder.select(ram:best.metrics[:ram])
  raise 'Time cap ignored' if builder.select(max_ms:choices[1].ms*0.99)
  capped=builder.select(limits:{'FIRST'=>choices[1].ms})
  raise 'Per-asset time cap ignored' unless capped.entries.fetch('FIRST')==choices[1]
  raise 'Per-asset cap relaxed global limit' if builder.select(max_ms:choices[1].ms*0.99,limits:{'FIRST'=>10})
  raise 'Missing total time' unless capped.metrics[:ms]==capped.entries.values.sum(&:ms)
  raise 'Wrong fastest' unless builder.select(fastest:true).entries.values==[choices[1]]*2
  raise 'Missing disk model' unless builder.select(rate:12)

  # Le second bloc impose Dense. Son lecteur déjà payé fait basculer le
  # premier bloc, qui coûterait moins cher en RaidPack dans un fichier seul.
  raise 'Unexpected standalone choice' unless NgSelect.choose(choices)==choices[0]
  tied=NgSelect::Bank.new({'FIRST'=>choices,'LAST'=>[choices[2]]},512)
  raise 'Duplicate decoder cost' unless tied.select.entries.values==[choices[2]]*2
  mixed=tied.select(limits:{'FIRST'=>choices[1].ms})
  raise 'Mixed selection' unless mixed.entries.values==choices[1..]

  # Quatre littéraux et une copie de 18 octets donnent le jeton $4e.
  # Avec les lettres suivantes, le flux imite un en-tête d'animation.
  clash=NgSelect.candidates("GA1!"*5+"GA",filters:['plain'],codecs:%w[raid dense])
  raise 'Missing NGA1 fixture' unless clash.first.stream.start_with?('NGA1')
  safe=NgSelect::Bank.new({'DATA'=>clash},1).select
  raise 'Compressed entry taken for raw animation' unless safe.entries['DATA'].codec=='dense'
  puts 'Shared loaders: NGB1, alignment, memory, timing and filters OK'
end
