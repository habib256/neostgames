# La banque est intégrée au PRG. Les pointeurs sont relogés par TOS.
def compile_coast(dir,menu:false)
  tool = File.expand_path('../../out/bin/ngtool',__dir__)
  Dir.chdir(dir) do
    assets = %w[DAY NIGHT FADE].to_h{|name|[name,"#{name.downcase}.bin"]}
    orders = File.binread('orders.bin')
    messages = File.binread('messages.bin')
    6.times do |i|
      File.binwrite("wipe#{i}",orders.byteslice(i*1000,1000))
      length = 2+messages.unpack1('n')*4
      File.binwrite("text#{i}",messages.slice!(0,length))
      assets["WIPE#{i}"] = "wipe#{i}"
      assets["TEXT#{i}"] = "text#{i}"
    end
    File.write('assets.txt',assets.keys.map{|name|"COAST #{name} RAW 1"}.join("\n"))
    sources = assets.map{|name,file|"#{name}=#{file}"}
    system(tool,'bank',*sources,'-o','COAST.NGB',exception:true)
    system(tool,'verify-bank','COAST.NGB',*sources,out:File::NULL,exception:true)
    system(tool,'manifest','assets.txt','--format','asm','-o','ids.i',exception:true)
    # Le menu choisit le point de départ. Le temps de lecture réglable
    # fait alors partie du dialogue, avant sa notification de fin.
    count = menu ? 6 : 1
    count.times do |first|
      script = ["fade 1 FADE","wait 1"]
      id = 2
      (first...6).each do |i|
        script.push("backdrop #{id} #{i.even? ? 'DAY' : 'NIGHT'}",
                    "wipe #{id+1} WIPE#{i}","wait #{id+1}",
                    "dialogue #{id+2} TEXT#{i}","wait #{id+2}")
        script << 'delay 50' unless menu
        id += 3
      end
      script.push("fade #{id} FADE","wait #{id}")
      name = first.zero? ? 'coast' : "coast#{first}"
      File.write("#{name}.txt",script.join("\n"))
      system(tool,'cutscene',"#{name}.txt",'--manifest','assets.txt','--scene','1',
             '-o',"#{name}.ngc",out:File::NULL,exception:true)
    end
    File.open('scripts.i','w') do |f|
      f.puts 'CoastScripts'
      count.times{|i|f.puts "    dc.l Coast#{i},Coast#{i+1}-Coast#{i}"}
      count.times do |i|
        name = i.zero? ? 'coast' : "coast#{i}"
        f.puts %Q{Coast#{i} incbin "#{name}.ngc"}
      end
      f.puts "Coast#{count}"
    end
    bank = File.binread('COAST.NGB')
    File.open('pointers.i','w') do |f|
      assets.each_key.with_index do |name,i|
        offset = bank.unpack1("@#{12+i*24+16}N")
        f.puts "#{name.capitalize} equ CoastBank+#{offset}", "    dc.l #{name.capitalize}"
      end
    end
  end
end
