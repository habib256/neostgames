require_relative '../raid/generators/poses_roi'
require_relative '../raid/generators/kraken'
require_relative '../raid/generators/gardien'

# Les pièces sont repérées sur l'écran ST. Garder la même fenêtre pendant
# tout le mouvement, notamment lors de la chute du roi et du Gardien.
class BossAtlas
  def initialize(name, pieces, sky, heat = %w[012 133 712])
    @name = name
    @palette = %w[001 112 223] + sky + ['777', heat[0], heat[1], '362'] +
               %w[211 422 642 753 775] + [heat[2]]
    @pixels = {}
    @joints = {}
    pieces.each do |id, piece|
      points = []
      piece.l.each_with_index do |row, y|
        row.each_with_index { |c, x| points << [x-144, y-68, c] if c >= 0 }
      end
      bones=piece.instance_variable_get(:@hybrid_points)
      # Au choc, le marteau et le bras du roi forment une seule pièce.
      if id==:choc
        bones=@joints.fetch(3).merge('ball'=>{'x'=>24,'y'=>80,'z'=>4,'parent'=>'hand'})
      end
      @joints[id]=bones
      pivot=bones.values.first
      @pixels[id]=points.map{|x,y,c|[x-pivot.fetch('x'),y-pivot.fetch('y'),c]}
    end
  end

  def clip(action, count, ticks = 4)
    layers = count.times.map { |k| yield(k) }
    frames = Array.new(count) { Toile.new(160,120) }
    Hybrid.render('boss',frames,parts: @pixels, joints: @joints, layers: layers)
    ValbrumeAtlas.add(@name, action, frames, palette: @palette, ticks: ticks)
  end
end

pieces, poses = poses_roi
king = BossAtlas.new('Goblin King', pieces, %w[236 325 557])
poses.each_slice(16).with_index do |phase, i|
  king.clip(['Idle', 'Wind-up', 'Mace strike', 'Recovery', 'Defeat'][i], 16) { |k| phase[k] }
end

# Comme dans kraken.i, la queue et l'œil évoluent indépendamment du fouet.
kraken = BossAtlas.new('Iron Kraken', pieces_kraken.each_with_index.map { |p,i| [i,p] }, %w[246 467 677])
{
  'Idle' => [2]*16,
  'Wind-up' => [1]*5 + [0]*11,
  'Lash' => [0,0,1,1,2,3,4,4,4,4,4,4,3,3,2,2],
  'Recovery' => [1]*8,
  'Defeat' => [4]*8
}.each do |name, whip|
  kraken.clip(name, whip.size) do |k|
    eye = name == 'Defeat' ? 11 : (k < 2 ? 10 : 9)
    [0, [6,7,8,7][k/2%4], 1+whip[k], eye]
  end
end

# gardien.i, avec une phase fixe des encres de lave. La destruction retire
# le corps par tranches entières de huit lignes, du bas vers le haut.
guardian = BossAtlas.new('Crucible Guardian', pieces_gardien.each_with_index.map { |p,i| [i,p] },
                         %w[335 546 665], %w[710 762 731])
body = (0...15).to_a
guardian.clip('Idle', 16) do |k|
  d = [k,15-k].min
  body + [16+k%2, [15,0,14+d], [15,32,21-d]]
end
guardian.clip('Wind-up', 16) { |k| body + [[15,0,15-k], [15,32,20-k]] }
pistons = [5,2,0,1,3,7,13,21,31,41,41,41,39,35,30,26,22,19]
guardian.clip('Ground slam', 16) do |k|
  debris = k.between?(7,14) ? [21+(k-7)/2] : []
  body + debris + [[15,0,pistons[k+2]], [15,32,pistons[k]]]
end
guardian.clip('Armor damage', 16) do |k|
  body + [18,19,20].take(k/4) + [16+k%2, [15,0,14], [15,32,21]]
end
guardian.clip('Collapse', 18) do |k|
  if k < 3
    body + [25+k]
  else
    body.take(18-k).map { |i| [i,0,(k-3)*8] }
  end
end
