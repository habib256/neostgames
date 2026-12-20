# Préparation hors ligne des tables pour l'écran PAL 320 x 200.
module NgUI
  module_function

  def palette(source, target)
    max = {st:7, ste:15}.fetch(target)
    return Array.new(48,source==:white ? max : 0) if [:white,:black].include?(source)
    raise ArgumentError,'Expected a 32-byte palette' unless source.bytesize==32
    source.unpack('n16').flat_map do |word|
      raise ArgumentError,'Invalid palette bits' unless (word & (target==:st ? 0xf888 : 0xf000)).zero?
      [8,4,0].map do |shift|
        v = (word>>shift)&15
        target==:ste ? ((v&7)*2+(v>>3)) : v
      end
    end
  end

  # Nombre d'intervalles, extrémités incluses dans le résultat.
  def fade(from,to,steps:,target: :st)
    raise ArgumentError,'Expected 1..65535 steps' unless steps.is_a?(Integer) && steps.between?(1,65535)
    pairs = palette(from,target).zip(palette(to,target))
    data = [steps].pack('n')
    (0..steps).each do |i|
      values = pairs.map do |a,b|
        v = (a*(steps-i)+b*i+steps/2)/steps
        target==:ste ? ((v>>1)|((v&1)<<3)) : v
      end
      data << values.each_slice(3).map{|r,g,b| r<<8|g<<4|b}.pack('n*')
    end
    data
  end

  # Les six scènes de Coastal Radio conservent leurs identifiants.
  CLASSIC_WIPES = [:curtain,:checker,:dissolve,:center,:blinds,:diagonal].freeze
  WIPES = (CLASSIC_WIPES + %i[
    diamond box spiral pinwheel cross hourglass zigzag rings bowtie fan
    teeth waves star eclipse lattice iris venetian vortex lightning rain
    waterfall mosaic burst tunnel sandglass petals curtain_wave vortex_pair
    ripples split sunburst x_cross snake
  ]).freeze

  # Une clé de priorité par pavé. Les coordonnées centrées tiennent
  # compte du rapport 2:1 entre largeur et hauteur d'un pavé ST.
  def wipe_key(pattern,x,y)
    u=2*x-19
    v=y-12
    a,b=u.abs,v.abs
    r=Math.hypot(u,v)
    angle=Math.atan2(v,u)
    case pattern
    when :curtain  then [[x,19-x].min,y,x]
    when :checker  then [(x+y)%2,y,x]
    when :center   then [u*u+v*v,y,x]
    when :blinds   then [y%5,x,y]
    when :diagonal then [x+y,y]
    when :diamond then a+b
    when :box then [a*12,b*19].max
    when :spiral then [x,19-x,y,24-y].min*100 + (angle+Math::PI)*10
    when :pinwheel then angle%(Math::PI/2)
    when :cross then [a,b].min
    when :hourglass then a-b
    when :zigzag then x+(y%8-4).abs*2
    when :rings then r%6
    when :bowtie then b*3-a
    when :fan then Math.atan2(u,25-y)
    when :teeth then y.even? ? x : 19-x
    when :waves then y+4*Math.sin(x*0.65)
    when :star then r/(1+0.38*Math.cos(5*angle))
    when :eclipse then -r
    when :lattice then [(x+y)%6,(x-y)%6].min
    when :iris then (r+3*Math.sin(6*angle))
    when :venetian then x%5
    when :vortex then (angle+r*0.35)%(2*Math::PI)
    when :lightning then (u-6*Math.sin(y*0.7)-3*Math.cos(y*2)).abs
    when :rain then y+((x*43+x*x*7)%17)
    when :waterfall then y+0.04*u*u
    when :mosaic then ((x/3)*17+(y/3)*29)%47
    when :burst then Math.sin(angle*5).abs*8+r*0.5
    when :tunnel then [a,b].max%5
    when :sandglass then (a+b-12).abs
    when :petals then r-6*Math.sin(3*angle)
    when :curtain_wave then 19-a+4*Math.sin(y*0.55)
    when :vortex_pair then (Math.atan2(v,a-10)+Math.hypot(a-10,v)*0.41)%(Math::PI*2)
    when :ripples then Math.hypot(x%10-4.5,y%8-3.5)
    when :split then v<0 ? x : 19-x
    when :sunburst then angle%(Math::PI/5)
    when :x_cross then (a*12-b*19).abs
    when :snake then y*20+(y.even? ? x : 19-x)
    end
  end

  def wipe(pattern,seed:68000)
    raise ArgumentError,'Unknown wipe' unless WIPES.include?(pattern)
    order = (0...500).to_a
    if pattern==:dissolve
      order.shuffle!(random:Random.new(seed))
    else
      order.sort_by!{|i|[wipe_key(pattern,i%20,i/20),i]}
    end
    order.map{|i| (i/20)*1280+(i%20)*8}.pack('n*')
  end

  # Seize vagues de révélation. NgWipeExpand résout les égalités dans
  # l'ordre du balayage et redonne une table de 500 offsets à NgWipe.
  def wipe_compact(pattern,seed:68000)
    ranks=Array.new(500)
    wipe(pattern,seed:seed).unpack('n*').each_with_index do |offset,i|
      ranks[offset/1280*20+offset%1280/8]=i*16/500
    end
    ranks.each_slice(2).map{|a,b|a*16+b}.pack('C*')
  end
end
