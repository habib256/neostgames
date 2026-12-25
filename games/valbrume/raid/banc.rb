# Profiler le programme 68000 sans le modifier. Les adresses proviennent du
# listing VASM et du vecteur VBL observé après chargement par le TOS.
require 'tmpdir'
require 'fileutils'
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))
$stdout.sync=true

def mesure(work,disk,machine,mode,extra,n)
  base=ENV['BASELINE']
  replay=base || ENV['REPLAY']
  continent=ENV['VALBRUME_I']=='1' && !replay
  asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
  asm='vasmm68k_mot' unless File.executable?(asm)
  prog="#{work}/c/RAID.PRG"
  listing="#{work}/sym"
  if base
    FileUtils.cp("#{base}/c/RAID.PRG",prog)
    FileUtils.cp("#{base}/sym",listing)
  else
    flags=replay ? [] : ["-DBENCH=#{mode}"]
    if continent
      flags.concat(%w[-DCONTINENT=1 -DPROFIL_CYCLES=1])
      unless File.exist?("#{work}/AMORCE.PRG")
        SondeValbrume.amorce(work,disk,asm)
        FileUtils.cp('out/PORT.PAK',"#{work}/c")
      end
    else
      flags << '-DDifficulteDepart=0'
    end
    flags << "-DEXTRA=#{extra}" if extra>0 && !replay
    system(asm,*flags,'-DROUTE=1','-DRAID=1','-m68000','-Ftos','-nosym','-no-opt',
           '-L',listing,'-o',prog,'salle/salle.s',out:File::NULL,exception:true)
  end
  programme=NgPrg.read(prog,listing)
  # Les JSR indirects rejoignent aussi les pièces compilées du roi dans DATA.
  sym=programme.text_labels.merge(programme.labels.select{|nom,_|nom.start_with?('Couronne')})
  t=machine=='st' ? 250 : 750
  # 36 trames après la pose du vecteur vertical par le programme AUTO.
  t=machine=='st' ? 229 : 730 if continent
  auto=continent ? [] : ['--auto','RAID.PRG']
  args=[]
  if replay
    2.times do |k|
      a=t+10+300*k
      a.step(a+195,15){|i| args+=['--joy-at',i.to_s,'80','--joy-at',(i+4).to_s,'00']}
      args+=['--joy-at',(a+205).to_s,'08','--joy-at',(a+295).to_s,'00']
    end
    t+=mode==1 ? 320 : 245
  elsif mode==2 && ENV["ATTACK"]
    # Course vers le roi puis pressions brèves en avançant.
    args+=["--joy-at",t.to_s,"08"]
    (t+38).step(t+n-5,15){|i| args+=["--joy-at",i.to_s,"88","--joy-at",(i+4).to_s,"08"]}
  end
  cmd=NgHeadless.command(machine,'--disk',disk,'--disk-ro','--gemdos',"#{work}/c",'--gemdos-ro',
       *auto,'--frames',(t+n).to_s,'--trace-from',t.to_s,'--trace','-','--irq',*args)
  log="#{work}/log"
  stats=Hash.new{|h,k|h[k]=[]}
  stack=[]
  resume=[]
  vbl=page=tick=0
  last=started=tickpc=startpc=nil
  labels={}
  tails={}
  statut=NgHeadless.each_instruction(cmd,err:log) do |pc,cycle,irq,s|
    if irq
      if irq==:vbl
        vbl+=1
        if labels.empty?
          offset=pc-sym.fetch('Vertical')
          labels=sym.to_h{|name,addr|[addr+offset,name]}
          tickpc=sym.fetch(base ? 'Commandes' : 'TickRaid')+offset
          startpc=base ? sym.fetch('Boucle')+offset : tickpc
          %w[PeintRoi PeintG].each{|key|tails[sym[key]+offset]=key if sym[key]}
        end
      end
      # Si l'interruption sépare un BSR ou RTS de la suite, l'adresse
      # suivante n'est connue qu'au retour de l'exception.
      resume << last
      last=nil
      stack << [irq==:vbl ? 'Vertical' : 'IRQ',cycle]
    end
    next if labels.empty?
    tick+=1 if pc==tickpc
    started||=cycle if pc==startpc
    operation=s.index(' ')+11
    op=s[operation,3]
    # Un RTE puis le retour suspendu peuvent coïncider sur le même PC.
    while last
      time=cycle
      if last=='bsr' || last=='jsr'
        stack << [labels[pc]||pc.to_s(16),time]
      elsif (call=stack.pop)
        name,stamp,tail,tail_start=call
        stats[tail] << time-tail_start if tail
        stats[name] << time-stamp
        if name=='Affiche' && started
          stats['TOTAL'] << time-started
          started=nil
        end
      end
      break unless last=='rte' && !resume.empty?
      last=resume.pop
    end
    # Un corps de routine partagé peut être rejoint par BRA ou par
    # continuité. Compter son entrée même en l'absence de nouveau BSR.
    if (tail=tails[pc]) && !stack.empty? && stack.last.first!=tail
      stack.last.push(tail,cycle)
    end
    page+=1 if op=='mov' && s[operation,7]=='movep.w'
    last=(op=='bsr'||op=='jsr'||op=='rts'||op=='rte') ? op : nil
  end
  output=File.read(log)
  raise output unless statut.success? && page>0 && page<=vbl && !output.include?('halted') && vbl>=n-1 && tick>0 && stats['TOTAL'].any?
  budget=Integer(output[/frame length: (\d+)/,1])
  printf "%s scene=%d extra=%d vbl=%d pages=%d fps=%.2f ticks=%d cycles/vbl=%d\n",machine,mode,extra,vbl,page,50.0*page/vbl,tick,budget
  puts "routine calls mean p95 max"
  stats.sort_by{|_,v|-v.sum}.each do |name,v|
    next if ENV['SHORT'] && !%w[TOTAL Affiche NainRapide PeintG DessineHorde PeintRoi PrepareFond PublieRoute PeintArcher PeintBombe VolBombe].include?(name)
    puts [name,v.size,v.sum/v.size,v.sort[(v.size*0.95).ceil-1],v.max].join(' ')
  end
end

Dir.mktmpdir do |w|
  Dir.mkdir("#{w}/c")
  disk=NgHeadless.blank_disk(w)
  replay=ENV['REPLAY'] || ENV['BASELINE']
  scenes=ENV.fetch('SCENES',replay ? '1 3' : '1 2 3').split.map{|i|Integer(i)}
  extras=ENV.fetch('EXTRA','0 1 2 3 4').split.map{|i|Integer(i)}
  frames=Integer(ENV.fetch('FRAMES',replay ? '30' : '40'))
  bancs=replay ? [1,3] : [1,2,3]
  bancs.concat((9..14).to_a) if !replay && ENV['VALBRUME_I']=='1'
  raise 'Invalid scene' unless (scenes-bancs).empty?
  raise 'Invalid sample' unless frames>=4 && extras.all?{|i|i.between?(0,6)}
  ENV.fetch('MACHINES','st ste').split.each do |m|
    raise 'Invalid machine' unless %w[st ste].include?(m)
    scenes.each do |mode|
      (mode==1 && !replay ? extras : [0]).each do |extra|
        mesure(w,disk,m,mode,extra,frames)
      end
    end
  end
end
