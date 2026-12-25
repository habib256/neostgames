# Même décollage que test.sh. Chronométrer la logique et le dessin sans
# inclure l'attente de la VBL. Les labels n'ajoutent aucune instruction.
require_relative '../../sdk/tools/headless'
require_relative '../../sdk/tools/prg'

Dir.chdir(__dir__)
Dir.mktmpdir do |w|
  Dir.mkdir("#{w}/c")
  prg = "#{w}/c/SPARK.PRG"
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-opt-size',
         '-L',"#{w}/sym",'-o',prg,'vol.s',exception:true)
  raw = File.binread(prg)
  raise 'Rebuild the game before measuring' unless raw==File.binread('out/SPARK.PRG')
  program = NgPrg.new(raw,File.binread("#{w}/sym"))
  sym = program.text_labels
  puts "SPARK.PRG raw=#{raw.size} packed=#{File.size('out/packed/SPARK.PRG')} text+data+bss=#{program.ram}"
  disk = NgHeadless.blank_disk(w)
  [['st',250],['ste',750]].each do |machine,t|
    cmd = NgHeadless.program_command(machine,disk,prg,
           '--joy-at',(t+10).to_s,'80','--joy-at',(t+14).to_s,'00','--joy-at',(t+80).to_s,'09',
           '--joy-at',(t+92).to_s,'00','--frames',(t+94).to_s,'--trace-from',(t+20).to_s,'--trace','-','--irq')
    labels = %w[Boucle Dessine FinDessin]
    samples = labels.to_h{|key|[key,[]]}
    pcmap = {}
    status = NgHeadless.each_instruction(cmd,err:"#{w}/log") do |pc,cycle,irq|
      if irq==:vbl
        base = pc-sym.fetch('Vbl')
        pcmap = labels.to_h{|key|[base+sym.fetch(key),key]}
      end
      label = pcmap[pc]
      samples[label] << cycle if label
    end
    raise File.read("#{w}/log") unless status.success?
    raise 'Incomplete frame trace' unless samples.values.all?{|values|values.size==74}
    %w[Boucle Dessine].each do |key|
      cycles = samples['FinDessin'].zip(samples[key]).map{|a,b|a-b}
      raise 'Unexpected frame timing' unless cycles.min>0 && cycles.max<160256
      puts "%s %s frames=%d mean=%.2f max=%d" % [machine,key,cycles.size,cycles.sum.to_f/cycles.size,cycles.max]
    end
  end
end
