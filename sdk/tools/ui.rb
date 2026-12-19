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

  WIPES = [:curtain,:checker,:dissolve,:center,:blinds,:diagonal].freeze
  def wipe(pattern,seed:68000)
    raise ArgumentError,'Unknown wipe' unless WIPES.include?(pattern)
    order = (0...500).to_a
    if pattern==:dissolve
      order.shuffle!(random:Random.new(seed))
    else
      order.sort_by! do |i|
        y,x = i.divmod(20)
        case pattern
        when :curtain  then [[x,19-x].min,y,x]
        when :checker  then [(x+y)%2,y,x]
        when :center   then [((2*x-19)*8)**2+((y-12)*8)**2,y,x]
        when :blinds   then [y%5,x,y]
        when :diagonal then [x+y,y]
        end
      end
    end
    order.map{|i| (i/20)*1280+(i%20)*8}.pack('n*')
  end
end
