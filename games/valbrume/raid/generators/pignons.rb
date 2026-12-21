# Haut de la citadelle fixe, bas visible sous les girouettes et les toits.
# La moitié basse des façades est opaque. La lucarne du raccord se
# referme sur un pan de tuiles, jamais sur une pointe de pignon.
def pignons
  ciel=morceau('clairiere',0,837,1254,415,320,92,paysage(2))
  fond=StringIO.new(''.b)
  ciel.export(fond)
  File.binwrite('out/citadelle.ciel',fond.string[0,68*160])
  pixels,ok=Open3.capture2('magick','raid/art/pignons.png','-crop','1984x520+110+89',
    '+repage','-filter','Lanczos','-resize','256x32!','-unsharp','0x0.65+0.9+0.02',
    '-depth','8','rgba:-',binmode:true)
  raise 'Invalid roofs' unless ok.success? && pixels.size==256*32*4
  t=Toile.new(256,32)
  pixels.bytes.each_slice(4).with_index do |(r,g,b,a),p|
    y,x=p.divmod(256)
    next if a<88 && y<16
    t.p(x,y,PALETTE_ST.each_index.min_by do |c|
      u,v,w=PALETTE_ST[c]
      3*(u-r)**2+4*(v-g)**2+2*(w-b)**2
    end)
  end
  raise 'Clipped roofs' unless t.l.first.all?(&:negative?) && t.l[1..14].flatten.any?(&:negative?)
  File.open('out/maisons.pair','wb'){|f|ecrit_pignons(f,t,fond.string,8)}
end

# La rade et les toits partagent les mêmes seize lignes de découpe.
# Les décalages du port sont calculés une seule fois après la lecture.
def ecrit_pignons(f,t,fond,phases)
  raise 'Invalid skyline' unless t.w==256 && t.h==32 && fond.size==92*160
  raise 'Hole in shore' if t.l.drop(16).flatten.any?(&:negative?)
  phases.times do |phase|
    t.l.each{|l|l.rotate!(2)} unless phase.zero?
    t.export(f)
    t.l.take(16).each do |l|
      f.write(l.map{|c|c<0 ? '1' : '0'}.join.then{|bits|[bits].pack('B*')})
    end
    raise 'Invalid skyline stride' unless f.pos==(phase+1)*4608
  end
  f.write(fond[68*160,24*160])
  f.write("\0"*256) if phases==8
  raise 'Shore bank overflow' unless f.pos==(phases==8 ? 40960 : 8448)
end
