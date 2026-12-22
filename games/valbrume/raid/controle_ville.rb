# Après les ponts, contrôler séparément toutes les phases du rempart et
# du muret. Chaque ligne source possède un groupe de raccord de 16 pixels.
def verifie_ville(s,cmd)
  plans=File.binread('out/val.plans',8000,16000)
  [[1020,24],[5644,16]].each do |offset,lignes|
    source=plans.byteslice(offset,lignes*136).unpack('n*')
    16.times do |phase|
      base=if lignes==16
        s.adresse(:Arches)+phase*2048
      elsif phase<10
        s.adresse(:Village)+5120+phase*3072
      else
        s.adresse(:Berges)+3328+(phase-10)*3072
      end
      lu=[cmd.call("peek #{base.to_s(16)} #{lignes*128}").split.last].pack('H*')
      attendu=source.each_slice(68).flat_map do |ligne|
        Array.new(64){|i|((ligne[i]<<phase)|(ligne[i+4]>>(16-phase)))&65535}
      end.pack('n*')
      raise "Corrupt city layer #{offset}, phase #{phase}" unless lu==attendu
    end
  end
  puts 'City: 32 scrolling phases OK'
end
