# Le test n'ouvre ni ROM ni émulateur.
require 'tmpdir'
require 'stringio'
require_relative '../tools/pack'
require_relative '../tools/toile'
Dir.chdir(File.expand_path('..',__dir__))
r=Random.new(68000)
[''.b,'abc'.b,'abcd'*33000,r.bytes(65536),r.bytes(5000)*20].each do |raw|
  raise 'Round trip' unless RaidPack.verifie(RaidPack.compresse(raw))==raw
end
t=Toile.new(16,1)
t.p(0,0,9)
t.p(15,0,3)
buf=StringIO.new(''.b)
t.decalages(buf)
16.times do |x|
  blocs=buf.string.byteslice(x*20,20).unpack('n*')
  32.times do |i|
    mask,*plans=blocs.slice(i/16*5,5)
    b=15-i%16
    c=mask[b]==1 ? -1 : plans.each_with_index.sum{|v,j|v[b]<<j}
    raise 'Planar shift' unless c=={x=>9,x+15=>3}.fetch(i,-1)
  end
end
Dir.mktmpdir do |w|
  s=File.join(w,'test.s')
  File.write(s,<<~ASM)
        section text
        include "asm/common/systeme.i"
        include "asm/common/silhouette.i"
        include "asm/common/copie.i"
        include "asm/common/pack.i"
    Demarre
        rts
        section bss
    EtatSysteme ds.b 64
  ASM
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt','-o',File.join(w,'test.prg'),s,exception:true)
end
puts 'SDK: 68000, planar shifts and compression OK'
