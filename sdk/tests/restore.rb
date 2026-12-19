require 'tmpdir'

# Format de Snapshot, sans dépendance aux adresses de SauveSysteme.
def differences(machine,before,after)
  fields = %w[HBL VBL timerC IKBD timerB timerA].flat_map{|name|[name]*4}
  masks = [255]*24
  16.times do |i|
    fields.concat(["palette#{i}"]*2)
    masks.concat(machine=='ste' ? [15,255] : [7,119])
  end
  fields.concat(%w[baseH baseM sync resolution IMRA IMRB VR IERA IERB TACR TBCR YMports])
  masks.concat([255,255,2,3,255,255,255,255,255,15,15,192])
  if machine=='ste'
    fields.concat(%w[baseL lineWidth scroll])
    masks.concat([254,255,15])
  end
  masks.each_index.filter_map do |i|
    fields[i] unless ((before.fetch(i)^after.fetch(i))&masks[i]).zero?
  end.uniq
end

Dir.mktmpdir do |w|
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f| f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c")
  root = ENV.fetch('NEOST_ROOT')
  desktop = {}
  [:normal,:escape,:mono,:load].each do |scenario|
    asm = [ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt']
    asm << '-DLOAD_ERROR=1' if scenario==:load
    system(*asm,'-o',"#{w}/c/TEST.PRG",'tests/restore.s',exception:true)
    [['st',104,250],['ste',162,750]].each do |machine,rom,t|
      name = "#{machine}/#{scenario}"
      mono = scenario==:mono
      log = "#{w}/#{machine}-#{scenario}"
      cmd = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
             '--machine',machine,'--mem','1m','--disk',disk,'--disk-ro',
             '--gemdos',"#{w}/c",'--gemdos-ro','--auto','TEST.PRG',
             '--frames',(t+225).to_s,'--console-log',log]
      cmd += ['--shot-from',(t+224).to_s,'--shot-every','1',log] unless mono
      cmd << '--mono' if mono
      cmd += ['--scancode-at',(t+12).to_s,'01'] if scenario==:escape
      system(*cmd,out:File::NULL,err:"#{w}/log",exception:true)
      unless mono
        shot = File.binread(Dir["#{log}*.ppm"].fetch(0))
        raise "#{name}: missing desktop" unless shot.start_with?("P6\n416 285\n255\n")
        # Ignorer la barre du bureau et les bords. Comparer à la fin normale.
        area = shot.byteslice(15+3*416*75,3*416*120)
        desktop[machine] ||= area
        raise "#{name}: desktop mismatch" unless area==desktop[machine]
      end
      hex = File.binread(log)[/RESTORE=([A-F0-9]+)/,1]
      raise "#{name}: missing report" unless hex && hex.size==312
      data = [hex].pack('H*').bytes
      expected = [machine=='ste' ? 1 : 0,mono ? 0 : 255,scenario==:escape ? 255 : 0,
                  scenario==:load ? 255 : 0,mono ? 0 : 1,mono || scenario==:load ? 0 : 1,
                  0xa5,0x5a,0x5a,0xa5]
      raise "#{name}: lifecycle #{data.first(10)}" unless data.first(10)==expected
      raise "#{name}: monochrome buffer modified" if mono && data[10]!=0x37
      raise "#{name}: overrun into padding" unless data[11]==0x76
      before,after = data.drop(12).each_slice(72).to_a
      changes = differences(machine,before,after)
      raise "#{name}: changed #{changes.join(', ')}" unless changes.empty?
      # Une corruption dans la copie seulement, jamais dans le vecteur réel.
      after[7] ^= 2
      after[24] ^= 8
      after[67] ^= 1
      wanted = machine=='ste' ? %w[VBL palette0] : %w[VBL]
      raise "#{name}: bad masks" unless differences(machine,before,after)==wanted
      puts "#{name}: registers, extension cleanup and guards OK"
    end
  end
end
