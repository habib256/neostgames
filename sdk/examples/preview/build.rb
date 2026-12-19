require 'tmpdir'
require 'fileutils'
require_relative '../../tools/nga'

path, palette, sequence, boxes = ARGV
abort 'Use make preview ANIM=file.nga [PAL=file.pal] [SEQ=file.ngs] [BOXES=file.txt]' if path.to_s.empty?
data = File.binread(path)
raise 'Preview supports up to 512 KiB' if data.size>524288
bank = Nga.new(data)
bank.n.times{|i|bank.pose(i)}
colors = palette.to_s.empty? ? %w[012 777 700 070 007 770 707 077 444 222 555 753 357 537 375 666].map(&:hex).pack('n*') : File.binread(palette)
raise 'Expected a 32-byte palette' unless colors.size == 32
dest = ENV.fetch('PREVIEW_OUT','out/PREVIEW.PRG')
FileUtils.mkdir_p(File.dirname(dest))
raise 'Output aliases input' if ARGV.any?{|f|File.identical?(dest,f)}
Dir.mktmpdir(nil,File.dirname(File.expand_path(dest))) do |w|
  File.binwrite("#{w}/bank.nga",data)
  File.binwrite("#{w}/colors.pal",colors)
  flags = [bank.sparse==1 ? '-DNG_SPARSE=1' : '-DNG_SPRITE=1']
  size = data.size
  unless sequence.to_s.empty?
    seq = File.binread(sequence)
    magic,count,looping = seq.unpack('a4nn')
    raise 'Invalid sequence' unless magic=='NGS1' && count && count>0 && looping &&
      looping<=1 && seq.size==8+10*count
    count.times do |i|
      pose,ticks = seq.unpack('nn',offset:8+10*i)
      raise "Invalid sequence step #{i}" unless pose<bank.n && ticks>0
    end
    File.binwrite("#{w}/steps.ngs",seq)
    size += seq.size
    # Choisir une encre lisible même si la couleur 15 est identique au fond.
    palette_words = colors.unpack('n16')
    ink = (1..15).max_by do |index|
      [0,4,8].sum{|shift| (((palette_words[index] >> shift)&7)-((palette_words[0] >> shift)&7))**2}
    end
    flags << '-DPREVIEW_SEQ=1' << "-DPANEL_INK=#{ink}"
  end
  unless boxes.to_s.empty?
    # Index long par pose, puis listes de rectangles en coordonnées locales.
    lists = Array.new(bank.n){[]}
    File.foreach(boxes).with_index(1) do |line,i|
      fields = line.sub(/#.*/, '').split
      next if fields.empty?
      error = "Invalid collision box on line #{i}"
      raise error unless fields.size==5 && fields.all?{|v| /\A[0-9]+\z/.match?(v)}
      pose,x,y,width,height = fields.map(&:to_i)
      raise error unless pose<bank.n && width>0 && height>0 && x+width<=bank.width &&
        y+height<=bank.height && lists[pose].size<8
      lists[pose] << [x,y,width,height]
    end
    payload = ''.b
    offsets = lists.map do |list|
      offset = bank.n*4+payload.size
      payload << [list.size,*list.flatten].pack('n*')
      offset
    end
    table = offsets.pack('N*')+payload
    File.binwrite("#{w}/boxes.bin",table)
    size += table.size
    flags << '-DPREVIEW_BOXES=1'
  end
  raise 'Preview assets exceed 512 KiB' if size>524288
  # La visionneuse reste assemblable sans le convertisseur natif.
  tool = File.expand_path('../../out/bin/ngtool',__dir__)
  if File.executable?(tool) && size+8+8*bank.n<=524288
    system(tool,'bounds',"#{w}/bank.nga",'-o',"#{w}/bounds.ngd",exception:true)
    flags << '-DNG_BOUNDS=1'
  end
  flags << '-DNG_SPRITE_PAIRS=1' if bank.shifts==8
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
         *flags,"-I#{w}",'-o',"#{w}/preview.prg",'examples/preview/preview.s',exception:true)
  File.rename("#{w}/preview.prg",dest)
end
puts "#{dest}: #{bank.n} frames, #{bank.width}x#{bank.height}"
