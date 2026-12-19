# Vérifier la cadence, l'arrêt sur image et le retour à la pose précédente.
%w[st ste].each do |m|
  frames={}
  (4900..5259).each do |n|
    b=File.binread(format('%s/n%s%05d.ppm',ARGV.fetch(0),m,n))
    frames[n]=[0,112,224].map do |x|
      96.times.map{|y|b.byteslice(15+((38+52+y)*416+48+x)*3,96*3)}.join.hash
    end
  end
  [2,3,2].each_with_index do |t,i|
    changements=(4901..5098).select{|n|frames[n][i]!=frames[n-1][i]}
    raise "Timing error #{i}" unless changements.size>=65 && changements.each_cons(2).all?{|a,b|b-a==t}
    puts "#{m} panel=#{i} interval=#{t}"
  end
  raise 'Pause failed' unless frames[5105]==frames[5125] && frames[5135]==frames[5155] && frames[5105]==frames[5165]
  raise 'Single step failed' unless frames[5105].zip(frames[5135]).all?{|a,b|a!=b}
  raise 'Resume failed' if frames[5210]==frames[5215]
  puts "#{m} pause and stepping OK"
end

# Comparer les pixels affichés aux 32 images de marche, décor inclus.
# Une cadence correcte peut aussi masquer une lecture après le dernier rang.
require_relative 'catalogue'
couleurs=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
blocs=File.binread('out/blocs.dat').unpack('n*').each_slice(4).map do |plans|
  15.downto(0).map{|i|couleurs[plans.reverse.reduce(0){|v,p|2*v+p[i]}]}.join
end
poses=File.binread('out/poses.dat')
[[1,21,4900],[16,22,5280]].each do |rang,suite,debut|
  attendues=[rang,suite].flat_map do |r|
    16.times.map do |k|
      indices=poses.byteslice((r*16+k)*576,576).unpack('n*')
      indices.each_slice(6).map{|l|l.map{|i|blocs.fetch(i/2)}.join*2}.join
    end
  end
  %w[st ste].each do |m|
    cycle=96.times.map do |n|
      b=File.binread(format('%s/n%s%05d.ppm',ARGV.fetch(0),m,debut+n))
      image=96.times.map{|y|b.byteslice(15+((38+52+y)*416+48+112)*3,96*3)}.join
      attendues.index(image) or raise "Invalid walk pixels #{m} row #{rang} frame #{debut+n}"
    end
    phase=(0...96).find{|i|cycle==96.times.map{|j|((i+j)/3)%32}}
    raise "Invalid walk sequence #{m} row #{rang}" unless phase
    puts "#{m} walk row #{rang}: all 32 images match"
  end
end
