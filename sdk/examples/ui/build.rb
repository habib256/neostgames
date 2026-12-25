require_relative '../../tools/ui'
require_relative '../../tools/font'
require_relative '../../tools/toile'
require 'fileutils'

# Deux paysages utilisant les mêmes seize encres.
def coast(day)
  t = Toile.new(320,200,0)
  rng = Random.new(68000)
  t.r(0,22,320,124,day ? 8 : 1)
  [35,55,72,86,98].each_with_index{|y,i|t.r(0,y,320,110-y,day ? 9+i : 2+i)}
  if day
    t.disque(206,84,21,15)
    12.times do
      x = rng.rand(320)
      y = rng.rand(32..76)
      t.r(x,y,rng.rand(12..48),1,14)
      t.r(x+4,y-2,12,2,14)
    end
  else
    62.times{t.p(rng.rand(320),rng.rand(24..65),14)}
    t.disque(104,51,13,15)
    t.disque(110,47,12,2)
  end
  320.times do |x|
    y = (94+8*Math.sin(x*0.042)+6*Math.sin(x*0.076)).to_i
    t.r(x,y,1,112-y,day ? 6 : 2)
  end
  t.r(0,110,320,36,day ? 7 : 1)
  145.times do
    x = rng.rand(320)
    y = rng.rand(111..145)
    t.r(x,y,rng.rand(1..13),1,day ? 8 : 3)
  end
  # Phare et falaise au premier plan.
  x = day ? 62 : 254
  48.times do |i|
    w = 5+i/10
    t.r(x-w,64+i,2*w,1,day ? 15 : 4)
    t.r(x-w,64+i,w/2,1,day ? 5 : 2)
    t.r(x-w,64+i,2*w,1,day ? 12 : 1) if i%20<7
  end
  t.r(x-6,52,13,11,0)
  t.r(x-4,54,9,7,14)
  t.r(x,54,1,7,0)
  t.r(x-9,62,19,3,0)
  8.times{|i| t.r(x-i,44+i,2*i+1,1,0)}
  t.r(x,39,1,7,0)
  137.times do |i|
    y = (100+i/6+3*Math.sin(i/9.0)+rng.rand(3)).to_i
    t.r(day ? i : 319-i,y,1,146-y,0)
  end
  t.r(0,146,320,1,5)
  t.r(0,21,320,1,5)
  t.r(12,183,296,1,3)
  t
end

target = ENV.fetch('TARGET','st').to_sym
palette = %w[001 012 123 134 245 356 367 147 257 467 577 676 743 764 775 777].map(&:hex)
menu = ENV['COAST_MENU']=='1'
target = :st if menu
palette.map!{|v| v|0x888} if target==:ste
out = ENV.fetch('UI_OUT','out')
dir = File.join(out,'ui')
FileUtils.mkdir_p(dir)
[true,false].each do |day|
  File.open("#{dir}/#{day ? 'day' : 'night'}.bin",'wb'){|f|coast(day).export(f)}
end
File.binwrite("#{dir}/fade.bin",NgUI.fade(:black,palette.pack('n*'),steps:24,target:target))
File.binwrite("#{dir}/orders.bin",NgUI::CLASSIC_WIPES.map{|pattern|NgUI.wipe(pattern)}.join)
font = NgUI::Font.new
File.binwrite("#{dir}/font.bin",font.data)
File.binwrite("#{dir}/fixed.bin",NgUI::Font.new(fixed:6).data)
File.binwrite("#{dir}/header.bin",font.layout('COASTAL RADIO',x:12,y:7,width:150)+
  font.layout('SCORE',x:233,y:7,width:40)+font.layout('SPACE TO EXIT',y:189,center:true))
File.open("#{dir}/messages.bin",'wb') do |f|
  NgUI::CLASSIC_WIPES.each_with_index do |pattern,i|
    message = i.even? ? 'THE TIDE IS TURNING. FOLLOW THE COAST.' : 'LIGHT ON THE HORIZON. KEEP IT TO STARBOARD.'
    text = font.layout("#{i+1} / #{pattern.to_s.upcase}\n#{message}",y:155,center:true,leading:13)
    f.write([text.size/4].pack('n')+text)
  end
end
scripted = menu || ENV["COAST_SCRIPT"]=="1"
if menu
  require_relative 'menu'
  # Une clé stable par scène, indépendante de l'ordre des ressources.
  keys = {curtain:'CU',checker:'CH',dissolve:'DS',center:'CE',blinds:'BL',diagonal:'DG'}
  File.binwrite("#{dir}/keys.bin",NgUI::CLASSIC_WIPES.map{|scene|keys.fetch(scene)}.join)
  %w[settings scenes].zip(coast_pages){|name,data| File.binwrite("#{dir}/#{name}.ngm",data)}
  help = font.layout('ARROWS / ENTER / ESC',y:184,center:true)
  File.binwrite("#{dir}/help.bin",help)
  results = font.layout('COASTAL RADIO / RESULTS',y:24,center:true)+
    font.layout('SCENE  SCORE',x:32,y:60,width:128)+font.layout('SCENE  TIME IN VBL',x:168,y:60,width:152)+
    font.layout('SPACE TO EXIT',y:176,center:true)
  File.binwrite("#{dir}/results.bin",results)
  colors = palette.map{|v|v|0x888}.pack('n*')
  File.binwrite("#{dir}/enhanced.bin",NgUI.fade(:black,colors,steps:24,target: :ste))
end
if scripted
  require_relative "script"
  compile_coast(dir,menu:menu)
end
system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-no-opt','-nosym',
       "-I#{dir}",*(menu ? ["-DCOAST_MENU=1"] : []),*(scripted ? ["-DCOAST_SCRIPT=1"] : []),'-o',File.join(out,'UI.PRG'),'examples/ui/ui.s',exception:true)
