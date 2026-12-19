# Repérage par le vecteur VBL installé par le programme de test.
def probe(w, labels, duration=150, ym: false)
  root = ENV.fetch('NEOST_ROOT')
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c") unless Dir.exist?("#{w}/c")
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
         '-L',"#{w}/sym",'-o',"#{w}/c/TEST.PRG","#{w}/test.s",exception:true)
  sym = File.binread("#{w}/sym").scan(/^(\w+) +00:([0-9A-F]{8})$/).to_h.transform_values(&:hex)
  [['st',104,250],['ste',162,750]].each do |machine,rom,frame|
    cmd = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
           '--machine',machine,'--mem','1m','--disk',disk,'--disk-ro',
           '--gemdos',"#{w}/c",'--gemdos-ro','--auto','TEST.PRG','--frames',(frame+duration).to_s,
           '--trace-from',frame.to_s,'--trace','-','--irq']
    cmd += ["--ym-dump","#{w}/#{machine}.ym"] if ym
    times = Hash.new{|h,k| h[k]=[]}
    irq = false
    addresses = {}
    IO.popen({'NEOST_TRACE_CYC'=>'1'},cmd,err:"#{w}/log") do |io|
      io.each_line do |line|
        irq = line.include?('niveau 4') if line.start_with?('>>> IRQ')
        next unless line.start_with?('cyc=')
        space = line.index(' ')
        pc = line[space+1,8].hex
        if irq
          base = pc-sym.fetch('Vertical')
          addresses = (labels+%w[Succes Echec]).to_h{|k|[base+sym.fetch(k),k]}
          irq = false
        end
        label = addresses[pc]
        times[label] << line[4...space].to_i if label
      end
    end
    raise "Render failed: #{machine} #{times.transform_values(&:size)} #{File.read("#{w}/log").lines.last(5).join}" unless $?.success? && times['Succes'].size==1
    yield machine,times
  end
end
