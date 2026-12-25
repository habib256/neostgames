# Mesure non intrusive du parcours de verify.sh. Le TOS reloge le PRG.
# Lire le vecteur VBL installé, puis appliquer le déplacement du listing.
require 'open3'
require_relative '../../../sdk/tools/prg'
require_relative '../../../sdk/tools/headless'
require_relative 'parcours'

# Le PRG de développement démarre après le bureau GEM. La version lancée
# depuis AUTO dispose de son propre étalonnage dans SondeValbrume.
class MesureRaid
  CADENCE = %w[Page HorlogeJeu SignalVbl].freeze
  PAS_CAPTURE = 40
  FIN = 10000
  attr_reader :dossier

  def self.essai(machine,*autres)
    NgHeadless.with_program('out/RAID.PRG','out/PORT.PAK','out/MER.PAK','out/MINES.PAK',*autres) do |disque,dir|
      yield new(machine,disque,dir)
    end
  end

  def initialize(machine,disque,dir)
    @machine,@disque,@dossier=machine,disque,dir
    @programme=File.join(dir,'RAID.PRG')
  end

  def commande(*args,ecriture:false)
    NgHeadless.program_command(@machine,@disque,@programme,*args,writable:ecriture)
  end

  def calibre(depart)
    asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
    asm='vasmm68k_mot' unless File.executable?(asm)
    programme=Dir.mktmpdir do |tmp|
      listing="#{tmp}/mesure.lst"
      system(asm,'-DROUTE=1','-DRAID=1','-m68000','-Ftos','-nosym','-no-opt',
             '-L',listing,'-o',"#{tmp}/mesure.prg",'salle/salle.s',out:File::NULL,exception:true)
      raise 'Build mismatch' unless FileUtils.compare_file(@programme,"#{tmp}/mesure.prg")
      NgPrg.read(@programme,listing)
    end
    trace,code=Open3.capture2e(*commande('--frames',depart.to_s,'--probe','vector=70:4','--probe-every',depart.to_s))
    raise trace unless code.success?
    vecteur=trace.scan(/vector=0x(\h+)/).last or raise 'Missing VBL vector'
    base=vecteur.first.hex-programme.text_labels.fetch('Vertical')
    raise 'Invalid VBL vector' unless base.even? && base>=0x100 && base+programme.ram<=1048576
    @adresses=programme.labels.transform_values{|offset|base+offset}
  end

  def lectures(noms)
    noms.flat_map do |nom|
      taille=nom=='Contre' ? 1 : 2
      ['--probe',"#{nom}=#{@adresses.fetch(nom).to_s(16)}:#{taille}"]
    end
  end

  # Le pas de capture de 40 VBL garde le volume du test à environ 170 Mio.
  # Le premier cliché précède Feu et contient le blason déployé.
  def campagne(depart,prefixe,mesure)
    dt=depart-250
    # Sur STE, laisser le roi gagner. Feu demande la revanche ou le port.
    gestes=traverse_continent(@machine,combat_roi:@machine=='st')
    gestes+=[[9450,128],[9456,0]]
    args=gestes.flat_map{|t,v|['--joy-at',(t+dt).to_s,'%02x'%v]}
    if mesure
      calibre(depart)
      args.concat(['--probe-every','1',*lectures(CADENCE)])
    end
    cmd=commande('--frames',(FIN+dt).to_s,*args,'--shot-from',(depart-PAS_CAPTURE).to_s,
                 '--shot-every',PAS_CAPTURE.to_s,prefixe)
    system(*cmd,out:"#{prefixe}.probe",exception:true)
  end

  # Une sonde peut tomber entre ADDQ #2,Page et CLR.W Page. Seule la
  # séquence 6,8,0 sur trois VBL consécutives vaut 6,0,0.
  def self.normalise_pages(trames)
    trames.each_cons(3) do |avant,ligne,apres|
      next unless ligne[2].hex==8 && avant[2].hex==6 && apres[2].hex==0
      n=ligne[0].to_i
      ligne[2]=apres[2] if avant[0].to_i==n-1 && apres[0].to_i==n+1
    end
  end

  def self.cadence(prefixe,debut,fin)
    log=File.read("#{prefixe}.probe")
    valeurs=log.scan(/^probe frame=(\d+) screen=(\h+) Page=0x(\h+) HorlogeJeu=0x(\h+) SignalVbl=0x(\h+)/)
    normalise_pages(valeurs)
    trames=valeurs.to_h{|n,_,*v|[n.to_i,v.map(&:hex)]}
    mesures=(debut..fin).map{|n|trames.fetch(n)}
    raise 'Invalid page' unless mesures.all?{|p,_,_|[0,2,4,6].include?(p)}
    pages=mesures.each_cons(2).sum{|a,b|(b[0]-a[0])%8/2}
    ticks=mesures.last[1]-mesures.first[1]
    retard=mesures.map{|_,t,v|v-t}.max
    printf "%s frames=%d..%d pages=%d ticks=%d fps=%.2f max_lag=%d\n",
           File.basename(prefixe),debut,fin,pages,ticks,50.0*pages/(fin-debut),retard
  end
end

if __FILE__==$PROGRAM_NAME
  machine,depart,work=ARGV
  MesureRaid.essai(machine) do |jeu|
    jeu.campagne(Integer(depart),"#{work}/#{machine}",ENV['MESURE']=='1')
    if machine=='st'
      # Le premier coup arrive au top 339. Ouvrir la parade quatre tops avant.
      cmd=jeu.commande('--joy-at','260','80','--joy-at','264','00','--joy-at','335','02','--joy-at','342','00',
                       '--joy-at','345','80','--joy-at','348','00','--frames','370',
                       '--shot-from','344','--shot-every','4',"#{work}/strike")
      system(*cmd,exception:true)
    end
  end
end
