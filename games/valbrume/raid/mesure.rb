# Mesure non intrusive du parcours de verify.sh. Le TOS reloge le PRG.
# Lire le vecteur VBL installé, puis appliquer le déplacement du listing.
require 'open3'
work,rom,machine,depart=ARGV
if depart
  asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
  asm='vasmm68k_mot' unless File.executable?(asm)
  prog="#{work}/c/RAID.PRG"
  listing="#{work}/mesure.lst"
  if machine=='st'
    system(asm,'-DROUTE=1','-DRAID=1','-m68000','-Ftos','-nosym','-no-opt',
           '-L',listing,'-o',"#{work}/mesure.prg",'salle/salle.s',out:File::NULL,exception:true)
    raise 'Build mismatch' unless File.binread(prog)==File.binread("#{work}/mesure.prg")
  end
  sym=File.binread(listing).scan(/^(\w+) +0[02]:([0-9A-F]{8})$/).to_h.transform_values(&:hex)
  trace,code=Open3.capture2e(File.join(ENV.fetch("NEOST_ROOT"),"build/neost-headless"),File.join(ENV.fetch("NEOST_ROOT"),"roms/tos#{rom}uk.img"),
    '--machine',machine,'--mem','1m','--disk',"#{work}/empty.st",'--disk-ro',
    '--gemdos',"#{work}/c",'--gemdos-ro','--auto','RAID.PRG','--frames',depart,
    '--probe','vector=70:4','--probe-every',depart)
  raise trace unless code.success?
  vecteur=trace.scan(/vector=0x(\h+)/).last.fetch(0).hex
  base=vecteur-sym.fetch('Vertical')+File.binread(prog,8,2).unpack('N2').sum
  raise 'Invalid VBL vector' unless base.between?(0,0xfffff)
  print '--probe-every 1'
  (%w[Page HorlogeJeu SignalVbl]+ARGV.drop(4)).each do |nom|
    print " --probe #{nom}=#{(base+sym.fetch(nom)).to_s(16)}:2"
  end
  exit
end

%w[st ste].each do |m|
  log=File.read("#{work}/#{m}.probe")
  valeurs=log.scan(/probe frame=(\d+) screen=\h+ Page=0x(\h+) HorlogeJeu=0x(\h+) SignalVbl=0x(\h+)/)
  trames=valeurs.to_h{|n,*v|[n.to_i,v.map(&:hex)]}
  debut=m=='st' ? 260 : 760
  fin=File.read("#{work}/resultats").match(/#{m} (\d+) "(win|loss)"/)[1].to_i
  mesures=(debut..fin).map{|n|trames.fetch(n)}
  raise 'Invalid page' unless mesures.all?{|p,_,_|[0,2,4,6].include?(p)}
  pages=mesures.each_cons(2).sum{|a,b|(b[0]-a[0])%8/2}
  ticks=mesures.last[1]-mesures.first[1]
  retard=mesures.map{|_,t,v|v-t}.max
  printf "%s frames=%d..%d pages=%d ticks=%d fps=%.2f max_lag=%d\n",m,debut,fin,pages,ticks,50.0*pages/(fin-debut),retard
end
