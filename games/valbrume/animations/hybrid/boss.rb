require_relative 'render'

# Les coordonnées de travail sont celles de l'arène. Le moteur ne reçoit
# que la fenêtre commune aux trois banques, avant le découpage en mots ST.
module BossLayers
  def self.paint(actor, pieces, rigs)
    # Chaque accessoire est défini autour de son articulation dans l'arène.
    sockets=pieces.each_index.map do |i|
      rig=rigs[i]
      case actor
      when 'king'
        rig.is_a?(Array) ? [:hand,*rig.first(2)] : {
          bas:[:hips,237,151],corps:[:chest,240,135],masse:[:head,168,167],
          tete:[:neck,227,119],vaincu:[:neck,227,119],or:[:crown,227,101],vide:[:empty,227,119]
        }.fetch(rig)
      when 'guardian'
        if i<15 then [:plate,241,72+i*8]
        elsif i==15 then [:wrist,176,121]
        else [:core,242,139]
        end
      when 'kraken'
        if rig then [:"link#{rig.size-1}",*rig.last]
        elsif i.zero? then [:shell,248,128]
        else [:eye,245,117]
        end
      end
    end
    skins=pieces.each_with_index.map do |piece,i|
      _,x,y=sockets[i]
      ink=[]
      piece.l[68,120].each_with_index do |row,v|
        row[144,160].each_with_index{|c,u|ink << [144+u-x,68+v-y,c] if c>=0}
      end
      ink
    end
    cells=Array.new(pieces.size){Toile.new(160,120)}
    Hybrid.render('boss',cells,actor:actor,rigs:rigs,sockets:sockets,skins:skins)
    pieces.zip(cells) do |piece,cell|
      cell.l.each_with_index { |row,y| piece.l[y+68][144,160] = row }
      piece.instance_variable_set(:@hybrid_points, cell.instance_variable_get(:@hybrid_points))
      piece.instance_variable_set(:@hybrid_engine, 'boss')
    end
    pieces
  end
end
