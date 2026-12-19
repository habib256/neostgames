require_relative 'render'

# Les coordonnées de travail sont celles de l'arène. Le moteur ne reçoit
# que la fenêtre commune aux trois banques, avant le découpage en mots ST.
module BossLayers
  def self.paint(actor, pieces, rigs)
    cells = pieces.map do |piece|
      cell = Toile.new(160,120)
      cell.l.replace(piece.l[68,120].map { |row| row[144,160] })
      cell
    end
    Hybrid.render('boss', cells, actor: actor, rigs: rigs)
    pieces.zip(cells) do |piece,cell|
      cell.l.each_with_index { |row,y| piece.l[y+68][144,160] = row }
      piece.instance_variable_set(:@hybrid_points, cell.instance_variable_get(:@hybrid_points))
      piece.instance_variable_set(:@hybrid_engine, 'boss')
    end
    pieces
  end
end
