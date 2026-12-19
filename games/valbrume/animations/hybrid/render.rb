# Passerelle de compilation. Les dessins sources et les articulations
# restent sur l'hôte. Seuls les pixels planaires arrivent sur le ST.
require 'open3'
require 'json'
module Hybrid
  # La passerelle ne transmet aucune image de référence au moteur.
  def self.skin(ink,w,x,y)
    ink.map{|i,c|[i%w-x,i/w-y,c]}
  end

  def self.render(id,poses,meta={})
    raise 'Empty animation' if poses.empty?
    w=poses.first.w
    h=poses.first.h
    raise "Mixed dimensions #{id}" unless poses.all?{|t| t.w==w && t.h==h}
    input={id:id,w:w,h:h,meta:meta,n:poses.size}
    data,status=Open3.capture2('node',File.join(__dir__,'render.js'),stdin_data:JSON.generate(input))
    raise "Hybrid rendering failed: #{id}" unless status.success?
    result=JSON.parse(data)
    raise 'Frame count mismatch' unless result.size==poses.size
    poses.each_with_index do |t,k|
      f=result.fetch(k)
      t.l.replace(f.fetch('pixels').chars.map{|v|v=='.' ? -1 : v.hex}.each_slice(w).to_a)
      t.instance_variable_set(:@hybrid_points,f.fetch('points'))
      t.instance_variable_set(:@hybrid_engine,id)
    end
  end
end

# Le tracé de travail reste accessible aux collisions Ruby. À l'export,
# conserver uniquement les deux pivots du membre et son rayon par passe.
module HybridBones
  def membre(x,y,u,v,r,c)
    return super unless @strokes
    @strokes << [x,y,u,v,r,c]
    @drawing_bone=true
    super
  ensure
    @drawing_bone=false
  end

  def local_strokes(strokes,x,y)
    strokes.map do |a,b,*args|
      if args.size==1
        [a-x,b-y,*args]
      else
        u,v,r,c=args
        [a-x,b-y,u-x,v-y,r,c]
      end
    end
  end
end
