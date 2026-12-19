require_relative 'render'

# Les poses dessinées à la main fournissent les pivots et les textures
# cachées. Ne jamais modifier les originaux partagés entre plusieurs gestes.
module DwarfLayers
  attr_reader :layers
  def section(name,x,y)
    @layers ||= []
    @layers << [name,x,y+(@hausse||0),@layers.size,{}]
    yield
  ensure
    @layers << ['body',32,28,@layers.size,{}]
  end

  def p(x,y,c)
    j=y+(@hausse||0)
    if x.between?(0,63) && j.between?(0,47)
      @layers ||= [['body',32,28,0,{}]]
      @layers.last.last[j*64+x]=c
    end
    super
  end

  # Reprendre les pièces de la garde, chacune avec son pivot. La découpe
  # à la ceinture suit le même déport que les articulations du buste.
  def reprise_pieces(modele,lignes,dy=0,&offset)
    @layers ||= []
    modele.layers.each do |name,x,y,_,ink|
      skin={}
      ink.each do |i,c|
        j=i/64
        next unless lignes.cover?(j)
        u=i%64+offset.call(j)
        v=j+dy
        next unless u.between?(0,63) && v.between?(0,47)
        skin[v*64+u]=c
        @l[v][u]=c
      end
      @layers << [name,x+offset.call(y),y+dy,@layers.size,skin] unless skin.empty?
    end
    @layers << ['body',32,28,@layers.size,{}]
  end

  def piece(name,x,y,*)
    section(name,x,y){super}
  end

  def marteau(x,y,u,v)
    section('hammer',u,v){super}
  end

  def soleret(x,y,slope=0,far=false)
    section(far ? 'rear' : 'front',x,y){super}
  end

  def membre(x,y,u,v,r,c)
    section('limb',u,v) do
      bone=@layers.last
      super
      # Le membre est reconstruit par ses deux extrémités, sans texture.
      bone << [x,y+(@hausse||0),r,c]
    end
  end
end

module Hybrid
  def self.dwarf(groups)
    cells=[]
    layers=[]
    starts=[]
    groups.each_value do |poses|
      poses.each_with_index do |t,k|
        starts << k.zero?
        layers << t.layers.reject{|a|a[4].empty?}.map do |name,x,y,z,ink,bone|
          [name,x,y,z,bone ? nil : Hybrid.skin(ink,64,x,y),bone]
        end
        cells << Toile.new(64,48)
      end
    end
    render('dwarf',cells,layers:layers,starts:starts)
    groups.transform_values{|poses|cells.shift(poses.size)}
  end
end
