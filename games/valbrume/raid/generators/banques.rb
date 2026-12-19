require_relative '../../../../sdk/tools/pack'
require_relative 'kraken'
require_relative 'gardien'
# Le socle est peint une seule fois. Tous les autres calques sont
# indexés en groupes de seize pixels avec une liste opaque séparée.
def assemble_corps(pieces)
  flux=pieces.map do |t|
    masques=[];pleins=[]
    t.l.each_with_index do |l,y|
      l.each_slice(16).with_index do |bloc,x|
        next if bloc.all?(&:negative?)
        masque=bloc.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
        plans=4.times.map{|b|bloc.reduce(0){|v,c|v*2+(c<0 ? 0 : c[b])}}
        adr=y*160+x*8
        masque.zero? ? pleins << [adr,*plans] : masques << [adr,masque,*plans]
      end
    end
    [masques.length-1,*masques.flatten,pleins.length-1,*pleins.flatten].pack('n*')
  end
  pos=flux.size*2
  index=flux.map{|s|debut=pos;pos+=s.size;debut}
  corps=index.pack('n*')+flux.join
  raise 'Boss overflow' if corps.size>24576
  corps.ljust(24576,"\0")
end

pieces=pieces_kraken
# Les trois pièces mobiles sont restaurées sur la page qui les a portées.
bandes=[]
(1..5).each do |bras|
  (6..8).each do |queue|
    lignes=(84...188).map do |y|
      [bras,queue,9,10,11].flat_map{|i|pieces[i].l[y].each_index.select{|x|pieces[i].l[y][x]>=0}}
    end
    y=84
    plan=[]
    lignes.each_slice(4).map{|l|l.flatten.minmax}.chunk_while{|a,b|a==b}.each do |g|
      a,b=g.first
      if a
        n=(b/16-a/16+1)*8
        plan.concat([y*160+a/16*8,g.size*4-1,160-n,-n/2])
      end
      y+=4*g.size
    end
    bandes << [*plan,-1].pack('n*')
  end
end
pos=bandes.size*2
table=bandes.map{|s|debut=pos;pos+=s.size;debut}.pack('n*')+bandes.join
raise 'Kraken masks overflow' if table.size>File.size('out/roi.dat')
# Les phases suivantes du panorama sont produites sur le 68000.
def decor(rep)
  %w[horizon rue rive pont rempart].map do |nom|
    taille=File.size("out/#{nom}.dat")
    taille/=16 if %w[rue rive rempart].include?(nom)
    data=File.binread("out/#{rep}/#{nom}.dat",taille)
    raise "Invalid size #{nom}" unless data.size==taille
    data
  end
end

def archive(rep,signature,blocs,table,pieces)
  hud=File.binread("out/#{rep}/raid-hud.dat")
  raise 'Invalid HUD' unless hud.size==File.size('out/raid-hud.dat')
  n=File.size('out/roi.dat')
  raise 'Boss masks overflow' if table.size>n
  blocs.push(hud,table.ljust(n,"\0"),assemble_corps(pieces))
  # Partition interactive, directement exploitable dans la zone Musique.
  musique=File.binread("out/#{rep}.mus")
  raise 'Invalid score' unless musique.size==2304*11
  blocs << musique
  File.open("out/#{rep.upcase}.PAK",'wb') do |f|
    index=signature.b
    f.seek(512)
    blocs.each do |brut|
      code=RaidPack.compresse(brut)
      raise 'Input buffer overflow' if code.size>128000
      somme=code.each_byte.reduce(0){|s,b|(((s<<1)|(s>>31))+b)&0xffffffff}
      index << [code.size,somme].pack('N2')
      f.write(code.ljust((code.size+511)&~511,"\0"))
    end
    f.rewind
    f.write(index.ljust(512,"\0"))
    f.seek(0,IO::SEEK_END)
    puts "#{rep} #{blocs.sum(&:size)} -> #{f.pos} bytes"
  end
end

blocs=decor('port')
[%w[horde.dat],%w[horde.blc],%w[horde.idx pleins.dat],%w[chute.dat],%w[chute.blc]].each do |noms|
  blocs << noms.map do |nom|
    data=File.binread("out/port/#{nom}")
    raise "Invalid size #{nom}" unless data.size==File.size("out/#{nom}")
    data
  end.join
end
archive('port','VBP4',blocs,table,pieces)
monstres=File.binread('out/mines/monstres.dat')
raise 'Invalid bestiary' unless monstres.size==6*8*1440
tirs=File.binread('out/mines/tirs.dat')
raise 'Invalid shots' unless tirs.size==3840
archive('mines','VBM4',decor('mines')+[monstres,tirs],table_gardien,pieces_gardien)
