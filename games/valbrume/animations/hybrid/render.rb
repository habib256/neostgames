# Passerelle de compilation. Les dessins sources et les articulations
# restent sur l'hôte. Seuls les pixels planaires arrivent sur le ST.
require 'open3'
require 'json'
module Hybrid
  INK='.0123456789abcdef'.freeze
  def self.source(toile)
    toile.l.flatten.map{|c|INK[c+1] if c.between?(-1,15)}.join.tap do |s|
      raise 'Invalid sprite colors' unless s.size==toile.w*toile.h
    end
  end

  def self.render(id,poses,meta={})
    raise 'Empty animation' if poses.empty?
    w=poses.first.w
    h=poses.first.h
    raise "Mixed dimensions #{id}" unless poses.all?{|t| t.w==w && t.h==h}
    input={id:id,w:w,h:h,meta:meta,frames:poses.map{|t|source(t)}}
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
