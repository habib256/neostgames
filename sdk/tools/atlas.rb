# Planches PNG indexées. L'entrée -1 est transparente, le noir ST reste opaque.
require 'base64'
require 'json'
require 'zlib'

module Atlas
  @clips = []
  def self.chunk(type, data)
    [data.bytesize].pack('N') + type + data + [Zlib.crc32(type + data)].pack('N')
  end

  def self.add(actor, action, frames, palette:, ticks: 3, boxes: nil, anchors: nil, bank: false, stowed: false, engine: nil)
    rows = frames.map { |f| f.respond_to?(:l) ? f.l : f }
    count = rows.size
    height = rows.first.size
    width = rows.first.first.size
    raise "Duplicate #{actor} / #{action}" if @clips.any? { |c| c[:actor]==actor && c[:action]==action }
    raise 'Invalid timing' unless ticks.positive? && (!boxes || boxes.size==count)
    colors = palette.flat_map do |word|
      value = word.is_a?(String) ? word.hex : word
      [8,4,0].map { |shift| ((value >> shift) & 7)*34 }
    end
    raw = Array.new(height) { "\0".b }
    rows.each do |frame|
      raise 'Invalid height' unless frame.size==height
      frame.each_with_index do |line,y|
        raise 'Invalid width' unless line.size==width
        lo,hi = line.minmax
        raise "Invalid ink #{actor} #{lo}..#{hi}" unless lo>=-1 && hi<palette.size
        raw[y] << line.map { |v| v+1 }.pack('C*')
      end
    end
    png = "\x89PNG\r\n\x1a\n".b +
      chunk('IHDR', [width*count,height,8,3,0,0,0].pack('N2C5')) +
      chunk('PLTE', [0,0,0,*colors].pack('C*')) + chunk('tRNS', "\0".b) +
      chunk('IDAT', Zlib.deflate(raw.join,9)) + chunk('IEND',''.b)
    # Codage par plages pour préserver les indices dans l’éditeur.
    runs = rows.map do |frame|
      bytes = +''.b
      frame.flatten.chunk(&:itself).each do |v, pixels|
        pixels.each_slice(255) { |group| bytes << group.size << (v+1) }
      end
      Base64.strict_encode64(bytes)
    end
    @clips << { actor: actor, action: action, w: width, h: height, n: count, ticks: ticks,
                engine: engine, boxes: boxes, runs: runs, anchors: anchors, bank: bank, stowed: stowed,
                palette: colors.each_slice(3).map { |rgb| '#' + rgb.pack('C*').unpack1('H*') },
                src: 'data:image/png;base64,' + Base64.strict_encode64(png) }
  end

  def self.write(path, title, edits: nil)
    data = JSON.generate(title: title, edits: edits, clips: @clips).gsub('<') { '\u003c' }
    html = File.read(File.join(__dir__,'atlas.html')).sub('/*ATLAS*/') { data }
    %w[pose studio].each do |name|
      html.sub!("/*#{name}*/") { File.read(File.join(__dir__, "#{name}.js")) }
    end
    File.write(path, html)
    puts "#{@clips.map { |c| c[:actor] }.uniq.size} characters, #{@clips.size} animations, #{@clips.sum { |c| c[:n] }} frames"
  end
end
