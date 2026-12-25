require_relative '../tools/select'

storage=NgSelect::Storage
sizes=[10,10,10]
limits=[14,14,10]
p=storage.place(sizes,limits,variable:2,fragment:true)
raise 'Unexpected fragmentation' unless p.used==[14,14,2] && p.parts.count{|r|r.size>1}==1
raise 'Unsplittable resource' if storage.place(sizes,[14,14,2])
raise 'Bank overflow' if storage.place(sizes,[14,12,2],fragment:true)
memory=limits.map{|n|"\0"*n}
data=sizes.map.with_index{|n,i|Random.new(10+i).bytes(n)}
p.parts.each_with_index do |parts,i|
  pos=0
  parts.each do |b,start,n|
    memory[b][start,n]=data[i][pos,n]
    pos+=n
  end
end
p.parts.each_with_index do |parts,i|
  raise 'Invalid offsets' unless parts.map{|b,start,n|memory[b][start,n]}.join==data[i]
end
variants={a:[{bytes:500,ms:100},{bytes:530,ms:50}],b:[{bytes:500,ms:90},{bytes:540,ms:10}],
          c:[{bytes:500,ms:1}]}
files={one:[[0,[:a]],[0,[:b]]],two:[[12,[:c]]]}
small=storage.select(variants,files:files)
raise 'FAT allocation' unless small.allocated==2048 && small.files=={one:1024,two:512}
fast=storage.select(variants,files:files,weights:{a:2},budget:3072){|rows|rows.values.sum{|v|v[:bytes]}<=1540}
raise 'Weighted timing' unless fast.time==191 && fast.allocated==3072
raise 'Impossible budget' if storage.select(variants,files:files,budget:1024)
raise 'Empty selection' if storage.select(variants,files:files){false}
data=Random.new(68).bytes(800)
filtered=Prediction.columns(data,4,delta:4)
values=filtered.bytes.each_slice(200).to_a.transpose.flatten.pack('C*').unpack('n*')
(2...values.size).each{|i|values[i]=(values[i]+values[i-2])&65535}
raise 'Lossy filter' unless values.pack('n*')==data
split=Prediction.masked_pairs(data,split:true)
raise 'Mask transpose' unless split[0,160]==data.bytes.each_slice(10).to_a.transpose.take(2).flatten.pack('C*')
raise 'Color transpose' unless split[160..]==Prediction.pairs(data.scan(/.{10}/mn).map{|r|r[2..]}.join)
raise 'Shared records' unless Prediction.shared(data,6,data[2..],4,70)==data[0,6]+data[76..]
begin
  Prediction.shared(data,6,data,1,70)
  raise 'Different records accepted'
rescue ArgumentError
end
puts 'Storage: batches, FAT, timing, split banks and reversible filters OK'

if ARGV.include?('--video')
  require_relative 'probe'
  Dir.chdir(File.expand_path('..',__dir__))
  Dir.mktmpdir do |w|
    bytes=Random.new(68).bytes(65539)
    File.binwrite("#{w}/data",bytes)
    # Inclure un départ impair, un groupe vide, les sept restes courts
    # et une taille dont le mot bas ne suffit pas au compteur.
    checks=((0..17).to_a+[65539]).map do |n|
      expected=bytes[0,n].each_byte.reduce(0){|s,b|(((s<<1)|(s>>31))+b)&0xffffffff}
      <<-ASM
            lea DataStart+1,a1
            move.l ##{n},d0
            bsr NgChecksum
            cmp.l ##{expected},d1
            bne Echec
            cmpa.l #DataStart+1+#{n},a1
            bne Echec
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
      #{checks.join}
      Succes
          stop #\$2700
      Echec
          NgSortiePAL
      Retour
          rts
      Vertical
          rte
          include "asm/common/checksum.i"
          section data
      DataStart dc.b 0
          incbin "#{w}/data"
          even
          section bss
      EtatSysteme ds.b NG_SYSTEM_BYTES
    ASM
    probe(w,[],200){|machine|puts "#{machine}: checksums, odd addresses and tails OK"}
  end
end
