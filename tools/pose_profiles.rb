# Compter les appels par adresse de pose ou par banque et index, puis
# retrouver les seize phases masquées d'origine pour le banc commun.
require 'tmpdir'

def sample(w,dir,source,vertical,banks)
  root = ENV.fetch('NEOST_ROOT')
  prg = "#{w}/c/GAME.PRG"
  system(ENV.fetch('VASM'),'-quiet','-m68000','-Ftos','-nosym','-no-opt','-L',"#{w}/sym",
         '-o',prg,source,chdir:dir,exception:true)
  text_size = File.binread(prg,4,2).unpack1('N')
  symbols = File.binread("#{w}/sym").scan(/^(\w+) +0([01]):([0-9A-F]{8})$/).to_h do |name,section,offset|
    [name,offset.hex+(section=='1' ? text_size : 0)]
  end
  renderer = %w[NgStrips NgColumns Silhouette].find{|name|symbols.key?(name)}
  indexed = renderer!='Silhouette'
  draw = symbols.fetch(renderer)
  poses = {}
  banks.each do |label,(path,width,height)|
    data = File.binread("#{dir}/out/#{path}")
    stride = (width/16+1)*height*160
    raise 'Unexpected pose bank' unless data.size%stride==0
    (data.size/stride).times do |i|
      base = symbols.fetch(label)
      key = indexed ? [base,i] : base+stride*i
      poses[key] = ["#{label}#{i}",width,height,data.byteslice(i*stride,stride)]
    end
  end
  cmd = ["#{root}/build/neost-headless","#{root}/roms/tos104uk.img",'--machine','st','--mem','1m',
         '--disk',"#{w}/empty.st",'--disk-ro','--gemdos',"#{w}/c",'--gemdos-ro','--auto','GAME.PRG',
         '--trace-from','280','--frames','328','--trace','-','--irq','--regs']
  counts = Hash.new(0)
  base = nil
  irq = false
  IO.popen({'NEOST_TRACE_CYC'=>'0'},cmd,err:"#{w}/log") do |io|
    io.each_line do |line|
      if line.start_with?('>>> IRQ')
        irq = line.include?('niveau 4')
        next
      end
      next unless line[8]==':'
      if irq
        base = line[0,8].hex-symbols.fetch(vertical)
        irq = false
      end
      next unless base && line[0,8].hex==base+draw
      address = line[/\bA1=(\h+)/,1].hex-base
      key = indexed ? [address,line[/\bD1=(\h+)/,1].hex&65535] : address
      counts[key] += 1 if poses.key?(key)
    end
  end
  raise "No pose trace for #{source}" unless $?.success? && !counts.empty?
  puts "#{source}: "+counts.map{|a,n|"#{poses[a].first}=#{n}"}.join(' ')
  label,width,height,bytes = poses.fetch(counts.max_by{|_,n|n}.first)
  bank = ['NGA1',1,width,height,width/2,height-1,16,0,20].pack('a4n5CCN')+bytes
  File.binwrite("#{w}/#{label}.nga",bank)
  "#{w}/#{label}.nga"
end

Dir.mktmpdir do |w|
  Dir.mkdir("#{w}/c")
  File.open("#{w}/empty.st",'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',"#{w}/empty.st",'-a','-t','80','-h','2','-s','9','::',exception:true)
  poses = [sample(w,'games/etincelle','vol.s','Vbl',{'Dragon'=>['wings',32,24],'Obus'=>['drops',16,16]}),
           sample(w,'demos/neostmegademo2','givre/neige.s','Vertical',
                  {'Cabine'=>['gCabine.bin',32,28],'Pylone'=>['gPylone.bin',32,64],'Sapins'=>['gSapins.bin',112,58]})]
  if ENV['COLUMNS']=='1' || ENV['STRIPS']=='1'
    poses.each do |path|
      puts File.basename(path)
      system({'FRAME'=>'0'},'ruby','benchmarks/anim.rb',path,chdir:'sdk',exception:true)
    end
  else
    system({'FRAME'=>'0'},'ruby','benchmarks/compiled.rb',*poses,chdir:'sdk',exception:true)
  end
end
