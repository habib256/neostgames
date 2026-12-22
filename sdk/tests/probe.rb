require_relative '../tools/diagnostic'

# Repérage par le vecteur VBL installé par le programme de test.
def probe(w, labels, duration=150, ym: false, replay: nil, joystick: false, sound: false, profile: nil)
  root = ENV.fetch('NEOST_ROOT')
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c") unless Dir.exist?("#{w}/c")
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
         '-L',"#{w}/sym",'-o',"#{w}/c/TEST.PRG","#{w}/test.s",exception:true)
  sym = File.binread("#{w}/sym").scan(/^(\w+) +00:([0-9A-F]{8})$/).to_h.transform_values(&:hex)
  build = NgDiagnostic.identity("#{w}/c/TEST.PRG","#{w}/sym")
  length = File.binread("#{w}/c/TEST.PRG",4,2).unpack1('N')
  [['st',104,250],['ste',162,750]].each do |machine,rom,frame|
    cmd = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
           '--machine',machine,'--mem','1m','--disk',disk,'--disk-ro',
           '--gemdos',"#{w}/c",'--gemdos-ro','--auto','TEST.PRG','--frames',(frame+duration).to_s,
           '--trace-from',frame.to_s,'--trace','-','--irq']
    cmd += ["--ym-dump","#{w}/#{machine}.ym"] if ym
    cmd += ["--sound-dump","#{w}/#{machine}.wav"] if sound
    cmd += ["--joy-at",(frame+3).to_s,"08","--joy-at",(frame+220).to_s,"00"] if joystick
    # Les relevés facultatifs n'alourdissent pas les traces des bancs usuels.
    capture = replay && (!replay[:machine] || replay[:machine]==machine)
    profiler = profile&.call(sym)
    cmd << '--regs' if capture || profiler
    diagnostic = NgDiagnostic.new(sym,length,build)
    samples = []
    vbl = 0
    times = Hash.new{|h,k| h[k]=[]}
    irq = false
    addresses = {}
    base = nil
    IO.popen({'NEOST_TRACE_CYC'=>'1'},cmd,err:"#{w}/log") do |io|
      io.each_line do |line|
        if line.start_with?('>>> IRQ')
          irq = line.include?('niveau 4')
          diagnostic.interrupt
          profiler&.interrupt
        end
        next unless line.start_with?('cyc=')
        space = line.index(' ')
        pc = line[space+1,8].hex
        if irq
          vbl += 1
          base = pc-sym.fetch('Vertical')
          addresses = (labels+%w[Succes Echec]).to_h{|k|[base+sym.fetch(k),k]}
          irq = false
        end
        diagnostic.instruction(line,pc,base)
        profiler.instruction(line,pc-base) if profiler && base
        label = addresses[pc]
        next unless label
        cycle = line[4...space].to_i
        times[label] << cycle
        diagnostic.stop(label,vbl-1,samples.last) if label=='Succes' || label=='Echec'
        next unless capture && label==replay.fetch(:finish)
        start = times.fetch(replay.fetch(:start)).fetch(samples.size)
        regs = line.scan(/\b(D[0-7])=([0-9A-Fa-f]{8})/).to_h.transform_values(&:hex)
        samples << {machine:machine,seed:regs.fetch(replay.fetch(:seed)),tick:samples.size,
                    frame:vbl-1,trace_from:frame,cycle:cycle,cycles:cycle-start,
                    state:replay.fetch(:state).map{|reg,mask|regs.fetch(reg)&mask}}
      end
    end
    unless $?.success? && times['Succes'].size==1
      reason = $?.success? ? 'missing or repeated Succes' : 'emulator error'
      report = diagnostic.report(machine,reason,vbl-1,samples.last)
      dir = diagnostic.save(w,report)
      raise "Render failed: #{machine} #{report[:reason]} (#{dir}/failure.json) #{File.read("#{w}/log").lines.last(5).join}"
    end
    if capture
      delay = File.read("#{w}/log")[/timer IRQ max lateness = (\d+) cyc/,1]
      raise "Missing timer IRQ timing: #{machine}" unless delay
      raise 'Incomplete replay checkpoints' unless samples.size==times.fetch(replay.fetch(:start)).size &&
        samples.all?{|s|s[:cycles]>0}
      samples.each{|s|s[:timer_irq_max_cycles]=delay.to_i}
    end
    yield machine,times,samples,profiler
  end
end
