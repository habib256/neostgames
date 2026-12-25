# Même décollage que test.sh. Chronométrer la logique et le dessin sans
# inclure l'attente de la VBL. Les labels n'ajoutent aucune instruction.
require 'tmpdir'

Dir.chdir(__dir__)
root = File.absolute_path(ENV.fetch('NEOST_ROOT'))
Dir.mktmpdir do |w|
  Dir.mkdir("#{w}/c")
  prg = "#{w}/c/SPARK.PRG"
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-opt-size',
         '-L',"#{w}/sym",'-o',prg,'vol.s',exception:true)
  raw = File.binread(prg)
  raise 'Rebuild the game before measuring' unless raw==File.binread('out/SPARK.PRG')
  sym = File.binread("#{w}/sym").scan(/^(\w+) +00:([0-9A-F]{8})$/).to_h.transform_values(&:hex)
  puts "SPARK.PRG raw=#{raw.size} packed=#{File.size('out/packed/SPARK.PRG')} text+data+bss=#{raw.unpack('@2N3').sum}"
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  [['st',104,250],['ste',162,750]].each do |machine,rom,t|
    cmd = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",'--machine',machine,
           '--mem','1m','--disk',disk,'--disk-ro','--gemdos',"#{w}/c",'--gemdos-ro','--auto','SPARK.PRG',
           '--joy-at',(t+10).to_s,'80','--joy-at',(t+14).to_s,'00','--joy-at',(t+80).to_s,'09',
           '--joy-at',(t+92).to_s,'00','--frames',(t+94).to_s,'--trace-from',(t+20).to_s,'--trace','-','--irq']
    labels = %w[Boucle Dessine FinDessin]
    samples = labels.to_h{|key|[key,[]]}
    pcmap = {}
    vbl = false
    IO.popen({'NEOST_TRACE_CYC'=>'1'},cmd,err:"#{w}/log") do |io|
      io.each_line do |line|
        if line.start_with?('>>> IRQ')
          vbl = line.include?('niveau 4')
          next
        end
        next unless line.start_with?('cyc=')
        pos = line.index(' ')
        pc = line[pos+1,8].hex
        if vbl
          base = pc-sym.fetch('Vbl')
          pcmap = labels.to_h{|key|[base+sym.fetch(key),key]}
          vbl = false
        end
        label = pcmap[pc]
        samples[label] << line[4...pos].to_i if label
      end
    end
    raise File.read("#{w}/log") unless $?.success?
    raise 'Incomplete frame trace' unless samples.values.all?{|values|values.size==74}
    %w[Boucle Dessine].each do |key|
      cycles = samples['FinDessin'].zip(samples[key]).map{|a,b|a-b}
      raise 'Unexpected frame timing' unless cycles.min>0 && cycles.max<160256
      puts "%s %s frames=%d mean=%.2f max=%d" % [machine,key,cycles.size,cycles.sum.to_f/cycles.size,cycles.max]
    end
  end
end
