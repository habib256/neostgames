require_relative 'render'

# Conserver aussi les pixels masqués par le membre suivant. Le moteur peut
# alors articuler les pièces sans laisser de trous dans les textures.
module HybridParts
  attr_reader :parts

  def part(name,x,y,z)
    @ink={}
    (@parts ||= []) << [name,x,y,z,@ink]
  end

  def p(x,y,c)
    raise "Missing part or pixel outside #{self.class}: #{x},#{y}" unless @ink && x.between?(0,w-1) && y.between?(0,h-1)
    @ink[y*w+x]=c
    super
  end

  def self.render(id,poses)
    Hybrid.render(id,poses,{layers:poses.map(&:parts)})
  end
end
