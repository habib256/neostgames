require_relative 'font'

module NgUI
  # Page NGM1 intégrée au PRG. Les décalages sont relatifs au début de la page.
  def self.menu(title:, items:, font:Font.new)
    raise ArgumentError,'Too many items' if items.size>16
    data = "\0".b*(8+12*items.size)
    text = lambda do |label,x,y,right|
      raise ArgumentError,'Invalid label' unless label.is_a?(String) && !label.strip.empty? &&
        !label.include?("\n") && font.width(label)<=right-x
      offset = data.size
      glyphs = font.layout(label,x:x,y:y,width:right-x,center:y==12)
      data << [glyphs.size/4].pack('n') << glyphs
      offset
    end
    data[0,8] = ['NGM1',items.size,text.call(title,0,12,320)].pack('a4nn')
    ids = []
    items.each_with_index do |row,i|
      kind = [:action,:choice,:slider].index(row.fetch(:kind))
      id,x,y = row.values_at(:id,:x,:y)
      flags = {normal:0,hidden:1,locked:2,ste:4}.fetch(row.fetch(:state,:normal))
      raise ArgumentError,'Invalid menu item' unless kind && [id,x,y].all?(Integer) &&
        id.between?(1,32767) && !ids.include?(id) && x.between?(0,319) && y.between?(24,192)
      ids << id
      values = case kind
               when 0 then []
               when 1 then row.fetch(:choices)
               when 2
                 max = row.fetch(:max)
                 raise ArgumentError,'Invalid slider' unless max.is_a?(Integer) && max.between?(1,15)
                 (0..max).map{|n| '+'*n+'-'*(max-n)}
               end
      raise ArgumentError,'Invalid choices' unless values.is_a?(Array) && (kind==0 || values.size.between?(2,16))
      initial = row.fetch(:initial,0)
      limit = [0,values.size-1].max
      raise ArgumentError,'Invalid initial value' unless initial.is_a?(Integer) && initial.between?(0,limit)
      label = text.call(row.fetch(:label),x,y,kind==0 ? 320 : 192)
      offsets = values.map{|v|text.call(v,200,y,320)}
      table = data.size
      data << offsets.pack('n*')
      raise ArgumentError,'Page too large' if data.size>32767
      data[8+12*i,12] = [kind,flags,id,initial,limit,label,table].pack('CCn5')
    end
    data
  end
end
