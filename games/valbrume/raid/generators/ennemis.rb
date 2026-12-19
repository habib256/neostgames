require_relative '../../mouvements/gobelin'

# Les copies de raccord sont remplacées par une lecture circulaire.
[['village','rue',128],['berges','rive',256]].each do |src,dst,n|
  data=File.binread("out/#{src}.dat")
  File.binwrite("out/#{dst}.dat",(data.size/(n+160)).times.map{|i|data[i*(n+160),n]}.join)
end

# Un même bloc de seize pixels ne coûte que deux octets par réemploi.
encres=[0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14]
# Les groupes opaques sont copiés en deux longs, sans lecture écran.
opaques={}
blocs={}
index=[]
pas=(0...16).step(2).to_a
armee=Gobelin.hybride(7.times.flat_map{|r|16.times.map{|k|Gobelin.new.pose(r,k)}}).each_slice(16).to_a
File.open('out/horde.dat','wb') do |f|
  [[0,[0,8]],[1,pas],[2,pas],[4,[2,6,11]],[6,(0...16).to_a]].each do |rang,poses|
    poses.each do |k|
      pose=armee[rang][k]
      (rang==6 ? [-1] : [1,-1]).each do |sens|
        # Le pas est calé sur la position, sans stocker les décalages inutiles.
        (rang>=6 ? [0] : rang==1 ? [(sens*k)%16] : [0,4,8,12]).each do |dx|
          index << f.pos
          mots=[]; pleins=[]
          pose.l.each_with_index do |ligne,y|
            groupes={}
            ligne.each_with_index do |c,i|
              next if c<0
              x=32+dx+sens*(i-34)
              (groupes[x.div(16)] ||= [-1]*16)[x%16]=encres[c]
            end
            groupes.each do |col,pixels|
              if pixels.include?(-1)
                mots << (y*160+col*8) << (blocs[pixels] ||= blocs.size*10-32768)
              else
                pleins << (y*160+col*8) << (opaques[pixels] ||= opaques.size*8)
              end
            end
          end
          raise 'Empty masked sprite' if mots.empty?
          f.write([mots.size/2-1,*mots,pleins.size/2-1,*pleins].pack('n*'))
        end
      end
    end
  end
end
File.binwrite('out/fuite.idx',index.pop(16).pack('N*'))
raise 'Invalid bank' unless index.size==120 && blocs.size*10<=65536 && opaques.size*8+480<=15360
File.binwrite('out/horde.idx',index.pack('N*'))
File.open('out/horde.blc','wb') do |f|
  blocs.each_key do |pixels|
    masque=pixels.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
    plans=4.times.map{|b|pixels.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
    f.write([masque,*plans].pack('n5'))
  end
end
File.open('out/pleins.dat','wb') do |f|
  opaques.each_key do |pixels|
    f.write(4.times.map{|b|pixels.reduce(0){|m,c|m*2+c[b]}}.pack('n4'))
  end
end
# Conserver la première phase du pont et le groupe de raccord.
pont=File.binread('out/arches-route.dat')
File.binwrite('out/pont.dat',46.times.map{|i|pont[i*96,64]+pont[i*96,8]}.join)
