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
    raise 'Expected 1 to 16 inks' unless palette.size.between?(1,16)
    colors = palette.flat_map do |word|
      value = word.is_a?(String) ? word.hex : word
      [8,4,0].map { |shift| ((value >> shift) & 7)*34 + value[shift+3]*17 }
    end
    raw = Array.new(height) { "\0".b }
    rows.each do |frame|
      raise 'Invalid height' unless frame.size==height
      frame.each_with_index do |line,y|
        raise 'Invalid width' unless line.size==width
        lo,hi = line.minmax
        raise "Invalid ink #{actor} #{lo}..#{hi}" unless lo>=-1 && hi<palette.size
        raw[y] << line.map { |v| v==-1 ? palette.size : v }.pack('C*')
      end
    end
    png = "\x89PNG\r\n\x1a\n".b +
      chunk('IHDR', [width*count,height,8,3,0,0,0].pack('N2C5')) +
      chunk('PLTE', [*colors,0,0,0].pack('C*')) + chunk('tRNS', "\xff".b*palette.size+"\0".b) +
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

  def self.write(path, title, edits: nil, nga: nil)
    data = JSON.generate(title: title, edits: edits, clips: @clips, nga: nga).gsub('<') { '\u003c' }
    html = File.read(File.join(__dir__,'atlas.html')).sub('/*ATLAS*/') { data }
    %w[pose sprite studio].each do |name|
      html.sub!("/*#{name}*/") { File.read(File.join(__dir__, "#{name}.js")) }
    end
    File.write(path, html)
    return if nga
    counts = {character:@clips.map { |c| c[:actor] }.uniq.size, animation:@clips.size, frame:@clips.sum { |c| c[:n] }}
    puts counts.map{|label,n|"#{n} #{label}#{'s' unless n==1}"}.join(', ')
  end
end

if $PROGRAM_NAME==__FILE__
  require_relative 'nga'
  require 'fileutils'
  path,palette,frame = ARGV
  abort 'Use make atlas ANIM=file.nga [PAL=file.pal] [FRAME=N]' if path.to_s.empty?
  dest = ENV.fetch('ATLAS_OUT','out/Atlas.html')
  abort 'Output aliases input' if [path,palette].compact.any?{|f|File.identical?(dest,f)}
  # Contrôler les phases stockées avant de simuler leurs masques dans la page.
  tool = File.expand_path('../out/bin/ngtool',__dir__)
  single = !frame.to_s.empty?
  args = single ? ['--frame',frame] : []
  system(tool,'phases',path,*args,out:File::NULL,exception:true)
  bank = Nga.new(File.binread(path))
  abort 'Strip exceeds 4096 pixels, select one frame with FRAME=N' if !single && bank.n*bank.width>4096
  colors = Nga::PREVIEW_PALETTE
  unless palette.to_s.empty?
    bytes = File.binread(palette)
    abort 'Expected a 32-byte palette' unless bytes.size==32
    colors = bytes.unpack('n16')
  end
  indices = single ? [Integer(frame,10)] : (0...bank.n)
  Atlas.add(File.basename(path),single ? "Frame #{frame}" : 'All frames',
            indices.map{|i|bank.rows(i)},palette:colors)
  FileUtils.mkdir_p(File.dirname(dest))
  info = {shifts:bank.shifts, format:bank.sparse==1 ? 'Sparse' : 'Masked', pivot:[bank.px,bank.py]}
  Atlas.write(dest,'NGA1',nga:info)
  puts "#{dest} (#{bank.width}x#{bank.height}, #{info[:format]}, #{bank.shifts} shifts)"
end
