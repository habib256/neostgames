require_relative '../tools/font'
require_relative '../tools/ui'
require_relative '../tools/toile'
require 'tmpdir'
require 'stringio'

fixed = NgUI::Font.new(fixed:6)
font = NgUI::Font.new
pixels = Toile.new(24,14,9)
NgUI::Font.draw_5x7(pixels.l,0,0,'A!',(0..13).to_a,scale:2)
raise 'Glyph scale or gradient' unless pixels.l[0]==[9]*2+[0]*6+[9]*8+[0]*2+[9]*6 &&
  pixels.l[1][2,6]==[1]*6 && pixels.l[13][16,2]==[13]*2
raise 'Glyph override' unless NgUI::Font::FIVE_BY_SEVEN['I'].frozen?
out = StringIO.new(''.b)
pixels.export(out)
raise 'Planar buffer' unless Toile.planar(pixels.l)==out.string
raise 'Planar mask' unless Toile.planar([[0,-1,15]],true).unpack('n*')==[0x5fff,0x2000,0x2000,0x2000,0x2000]
raise 'Metrics' unless fixed.width('III')==18 && font.width('III')==12
dialog = font.layout("HI ST\nI!",x:8,y:4,width:20,center:true)
entries = dialog.bytes.each_slice(4).map{|a|a.pack('C*').unpack('nCC')}
raise 'Wrap or center' unless entries.map{|x,y,_|[x,y]}==[[13,4],[19,4],[12,13],[18,13],[15,22],[19,22]]
raise 'Long word' unless font.layout('WWW',width:12).getbyte(10)==9
raise 'Empty text' unless font.layout('').empty?
raise 'Right edge' unless font.layout('!',x:318,y:192,width:2).bytesize==4
raise 'Custom glyph' unless NgUI::Font.new(glyphs:NgUI::Font::DEFAULT.merge('É'=>[4,0,31,16,30,16,31])).width('É')==6
ste = NgUI.fade(:black,:white,steps:15,target: :ste)
st = NgUI.fade(:white,:black,steps:7)
raise 'ST shades' unless st.unpack('n*')==[7]+(0..7).to_a.reverse.flat_map{|v|[v*273]*16}
levels = [0,8,1,9,2,10,3,11,4,12,5,13,6,14,7,15]
raise 'STE shades' unless ste.unpack('n*')==[15]+levels.flat_map{|v|[v*273]*16}
a = (0..15).map{|i|i*273}.pack('n*')
b = a.unpack('n*').reverse.pack('n*')
cross = NgUI.fade(a,b,steps:4,target: :ste)
raise 'Fade endpoints' unless cross[2,32]==a && cross[-32,32]==b && cross[66,32]==[0x444].pack('n')*16
long = NgUI.fade(:black,:white,steps:1100)
raise 'Long fade' unless long.size==35234
orders = NgUI::WIPES.map{|pattern|NgUI.wipe(pattern)}
offsets = (0...25).flat_map{|y|20.times.map{|x|y*1280+x*8}}
raise 'Wipe coverage' unless orders.uniq.size==39 && orders.all?{|s|s.unpack('n*').sort==offsets}
raise 'Dissolve seed' unless orders[2]==NgUI.wipe(:dissolve) && orders[2]!=NgUI.wipe(:dissolve,seed:1)
[-> { NgUI.fade(a,:black,steps:3) },-> { NgUI.fade(:white,:black,steps:0) },
 -> { NgUI.wipe(:other) },-> { font.layout("A\nB",y:192) },-> { font.layout('M',width:4) },
 -> { NgUI::Font.new(fixed:4) }].each do |bad|
  begin
    bad.call
  rescue ArgumentError
    next
  end
  raise 'Invalid UI asset accepted'
end
packed=NgUI::WIPES.map{|mode|NgUI.wipe_compact(mode)}
raise 'Compact wipe coverage' unless packed.uniq.size==39
packed.zip(orders).each do |data,order|
  levels=data.unpack('H*').first.chars.map(&:hex)
  raise 'Invalid wipe size' unless levels.size==500
  raise 'Invalid reveal order' unless order.unpack('n*').map{|o|levels[offsets.index(o)]}==500.times.map{|i|i*16/500}
end
puts 'UI: font metrics, layout, palette steps and 39 wipe orders OK'
exit unless ARGV.include?('--video')
require_relative 'probe'

Dir.mktmpdir do |w|
  # Décoder le dessin indépendamment du décalage planaire du 68000.
  screen = Toile.new(320,200,9)
  draw = lambda do |bank,x,y,id,color|
    bank.data.byteslice(id*8,8).bytes.each_with_index do |bits,j|
      8.times{|i|screen.p(x+i,y+j,color) if x+i<320 && bits[7-i]==1}
    end
  end
  entries.each{|x,y,id|draw.call(font,x,y,id,6)}
  '4294967295'.each_char.with_index{|digit,i|draw.call(fixed,260+i*6,192,digit.to_i,12)}
  draw.call(font,319,100,0,5)
  ref = StringIO.new(''.b)
  screen.export(ref)
  source = Random.new(42).bytes(32000)
  partial = ref.string.dup
  orders[2].unpack('n*').first(13).each do |off|
    8.times{|i|pos=off+i*160;partial[pos,8]=source[pos,8]}
  end
  compact=packed[6]
  ranks=compact.unpack1('H*').chars
  expanded=offsets.each_with_index.sort_by{|_,i|[ranks[i],i]}.map(&:first).pack('n*')
  {compact:compact,expanded:expanded,font:font.data,fixed:fixed.data,dialog:dialog,reference:ref.string,partial:partial,
   source:source,order:orders[2],st:st,ste:ste,long:long}.each{|k,v|File.binwrite("#{w}/#{k}",v)}
  File.write("#{w}/test.s",File.read('tests/ui.s'))
  labels = %w[Letter EndLetter Score EndScore Tiles EndTiles]
  probe(w,labels,180) do |m,t|
    cycles = labels.each_slice(2).map{|start,stop|t[stop].fetch(0)-t[start].fetch(0)}
    puts "#{m} UI: planar comparison OK, cycles glyph/score/13 tiles #{cycles.join('/')}"
  end
end
