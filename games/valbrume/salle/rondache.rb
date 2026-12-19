require_relative 'garde'
# Coordonnées relatives au groupe de 16 pixels qui contient le bassin.
# Le pied avance de deux pixels par pose. Pour la marche, la position
# détermine aussi le décalage graphique, même en marche arrière.
def poses_garde
  [-1,1].each do |sens|
    16.times do |i|
      yield DEFENSE[1][(sens*i)%16],sens,i*2%16
    end
    [0,4,8,12].each{|k|8.times{|i|yield DEFENSE[0][k],sens,i*2}}
    (1..8).each{|k|8.times{|i|yield DEFENSE[3][k],sens,i*2}}
    AMORTI.each{|t|8.times{|i|yield t,sens,i*2}}
  end
end

def export_garde
  blocs={}
  index=[]
  File.open('out/garde.dat','wb') do |f|
    poses_garde do |pose,sens,dx|
      index << f.pos
      mots=[]
      pose.l.each_with_index do |ligne,y|
        groupes={}
        ligne.each_with_index do |c,i|
          next if c<0
          x=dx-sens*(i-34)
          (groupes[x.div(16)] ||= [-1]*16)[x%16]=c==15 ? 10 : c
        end
        groupes.each do |col,pixels|
          mots << (y*160+col*8) << (blocs[pixels] ||= blocs.size*3)
        end
      end
      f.write([mots.size/2-1,*mots].pack('n*'))
    end
  end
  raise 'Invalid goblin bank' unless index.size==272 && blocs.size*3<65536
  File.binwrite('out/garde.idx',index.pack('N*'))
  File.open('out/garde.blc','wb') do |f|
    blocs.each_key do |pixels|
      masque=pixels.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
      plans=4.times.map{|b|pixels.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
      f.write([masque,masque,*plans].pack('n6'))
    end
  end
  puts "Goblin: #{blocs.size} blocks, #{File.size('out/garde.dat')+12*blocs.size+index.size*4} bytes"
end
