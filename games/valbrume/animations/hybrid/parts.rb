require_relative 'render'

# Conserver aussi les pixels masqués par le membre suivant. Le moteur peut
# alors articuler les pièces sans laisser de trous dans les textures.
module HybridParts
  include HybridBones
  attr_reader :parts

  def part(name,x,y,z)
    @strokes=[]
    (@parts ||= []) << [name,x,y,z,@strokes]
  end

  def p(x,y,c)
    raise "Missing part or pixel outside #{self.class}: #{x},#{y}" unless @strokes && x.between?(0,w-1) && y.between?(0,h-1)
    @strokes << [x,y,c] unless @drawing_bone
    super
  end

  def self.render(id,poses)
    layers=poses.map do |pose|
      Array(pose.parts).map{|name,x,y,z,ink|[name,x,y,z,pose.local_strokes(ink,x,y)]}
    end
    Hybrid.render(id,poses,{layers:layers})
  end
end
