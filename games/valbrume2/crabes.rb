# Les sept poses originales du port. Conserver les 64 x 48 pixels,
# l'axe en 32 et les pieds à la ligne 47. Le crabe regarde à gauche.
require_relative '../valbrume/raid/generators/marins'
require 'stringio'

module Pinces
  ENCRES=[0,1,2,3,10,6,7,8,9,12,1,13,14,15,5,6]
  def self.compile
    poses=Marin.hybrid.last(7)
    blocs={}
    # Lors de la copie des 173 lignes, reprendre les quatre décalages
    # de marche du port pour éviter les rotations de masques en temps réel.
    variantes=poses.map{|pose|[pose,0]}+[4,8,12].flat_map{|dx|poses.take(2).map{|pose|[pose,dx]}}
    colonnes=variantes.flat_map do |pose,dx|
      [false,true].map do |miroir|
        t=Toile.new(80,48)
        pose.l.each_with_index do |l,y|
          t.l[y][dx,64]=(miroir ? l.reverse : l).map{|c|c<0 ? -1 : ENCRES.fetch(c)}
        end
        flux=StringIO.new(''.b)
        t.export(flux,true)
        raise 'Invalid crab frame' unless t.l.take(22).flatten.max<0
        # Chaque groupe non vide porte son adresse dans la boîte de 80 x 26.
        groupes=[]
        flux.string.bytes.each_slice(10).with_index do |bloc,i|
          next if bloc.take(2)==[255,255]
          y,x=i.divmod(5)
          groupes << (y-22)*160+x*8 << (blocs[bloc] ||= blocs.size*10)
        end
        (groupes+[-1]).pack('n*')
      end
    end
    index=colonnes.size*2
    table=colonnes.map{|g|p=index;index+=g.bytesize;p}
    raise 'Crab bank overflow' if index>32767 || blocs.size*10>32767
    File.binwrite('out/pinces.bin',table.pack('n*')+colonnes.join)
    File.binwrite('out/crabe.bin',blocs.keys.flatten.pack('C*'))
  end
end

Pinces.compile
