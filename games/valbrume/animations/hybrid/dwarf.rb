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
    section('limb',u,v){super}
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
        layers << t.layers.reject{|a|a.last.empty?}
        cells << Toile.new(64,48).tap{|copy|copy.l.replace(t.l)}
      end
    end
    render('dwarf',cells,layers:layers,starts:starts)
    groups.transform_values{|poses|cells.shift(poses.size)}
  end
end
