# Carapace du scarabée et signal d'Eira, depuis une copie de la disquette.
# MACHINES=st ou ste. VUES=dossier garde des captures. Les pokes ne servent
# qu'à la mise en place ; tous les coups passent par le manche.
require_relative 'sonde'
Dir.chdir(__dir__)

class Scarabee < EssaiSalle
  Y=8
  TEMPS=10
  def verifie(texte,vrai)
    return if vrai
    etat=%w[Etape BramX BramY Sol Geste TempsGeste Protection Blessures Indice SignalEira Levee].to_h{|k|[k,signe(k)]}
    raise "#{@machine}: #{texte} #{etat} garde=#{6.times.map{|i|signe('Crabes',2*i)}} phase=#{mot('Reactions')}"
  end


  def vue(nom)
    envoie("shot #{File.join(File.expand_path(ENV['VUES']),"#{@machine}-#{nom}.ppm")}") if ENV['VUES']
  end

  def salle(n)
    envoie('joy 00')
    pose('Suite',n)
    300.times{envoie('run 1');break if mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>6}
    verifie("room #{n}",mot('Etape')==n)
    @pages.clear
  end

  # Bram à X tourné vers la droite, le garde à ECART pixels, en ronde.
  def scene(x,ecart,vitesse,phase=0,reste=0)
    envoie('load 0')
    attend('step boundary'){mot('Trames')==0}
    {'BramX'=>x*16,'BramY'=>176*16,'Sol'=>176*16,'Elan'=>0,'Chute'=>0,'Regard'=>0,'Protection'=>0,'Blessures'=>0}.each{|k,v|pose(k,v)}
    pose('Crabes',(x+ecart)*16)
    pose('Crabes',vitesse,2)
    pose('Reactions',phase)
    pose('Reactions',reste,2)
    pose('Reactions',vitesse,4)
    pose('Reactions',90,6)
    @pages.clear
  end

  def coup(manche,trames=6)
    envoie("joy #{manche}")
    avance(trames)
    envoie('joy 00')
  end

  def intact? = mot('Crabes',TEMPS)==0 && mot('Crabes',Y)!=0

  # X = gauche de la planche. Mêmes gestes face au crabe et au scarabée.
  def carapace(n,x,mine)
    salle(n)
    pose('Archer',0)
    pose('Crabes',0,12+Y)
    envoie('save 0')
    {marteau:'80',remontant:'81',estoc:'88'}.each do |nom,manche|
      scene(x,34,-6)
      coup(manche)
      if mine
        attend("#{nom} deflected",40){mot('Indice')>0}
        verifie("#{nom} went through",intact? && signe('Crabes',2)>0 && mot('Eclat',4)>0)
        vue("renvoi-#{nom}") if nom==:marteau
        avance(24)
        verifie("#{nom} deflection hurt Bram",mot('Blessures')==0 && intact?)
        cadence(nom)
      else
        attend("#{nom} on a crab",40){mot('Crabes',TEMPS)>0}
        verifie('Hint on the coast',mot('Indice')==0)
      end
    end
    return puts("#{@machine}: crabs still fall to any blow") unless mine

    # Faire toucher la carapace et le corps pendant le même pas de
    # frappe. Le renvoi du marteau doit compter une seule fois.
    scene(x,46,-6)
    coup('80')
    attend('active swing',30){mot('Geste')==64 && mot('TempsGeste')>=9 && mot('Trames')==0}
    pose('Crabes',(x+12)*16)
    attend('point blank deflection',6){mot('Indice')>0}
    verifie('double contact',mot('RangChocs')==0 && mot('Blessures')==0 && signe('Crabes',2)>0 && intact?)
    scene(x,34,-6)
    coup('82')
    attend('low kick',40){mot('Crabes',TEMPS)>0}
    verifie('Kick deflected',mot('Indice')==0)
    # De dos, le même marteau passe.
    scene(x,24,6)
    coup('80')
    attend('hit from behind',40){mot('Crabes',TEMPS)>0}
    # Dressé pour l'annonce, puis à bout de souffle après la charge.
    {windup:1,winded:3}.each do |nom,phase|
      scene(x,28,-6,phase,60)
      coup('80')
      attend("hit while #{nom}",40){mot('Crabes',TEMPS)>0}
      verifie("Deflected while #{nom}",mot('Indice')==0)
    end
    # La charge s'arrête net sur la carapace frappée, sans blesser Bram.
    scene(x,50,-9,2,56*16)
    coup('80')
    attend('charge met by the hammer',40){mot('Indice')>0 || mot('Blessures')>0}
    if mot('Indice')>0
      attend('broken charge',4){mot('Reactions')==3}
      avance(24)
      verifie('Broken charge hurt',mot('Blessures')==0)
    end
    scene(x,34,-6)
    pose('Crabes',0,2)
    pose('Reactions',90,6)
    envoie('play F*54')
    envoie('joy 00')
    attend('charged smash',30){mot('Crabes',Y)==0}
    puts "#{@machine}: shell deflects front blows, kick, back, belly and smash OK"
  end

  def eira
    {9=>true,14=>true,18=>true,13=>false}.each do |n,signal|
      salle(n)
      %w[Crabes Archer].each{|k|pose(k,0,Y)}
      pose('Archer',0)
      pose('Crabes',0,12+Y)
      avance(20)
      verifie("Signal before the gate, room #{n}",mot('SignalEira')==0)
      attend('step boundary'){mot('Trames')==0}
      pose('Verrou',0) # Le combat est joué dans test_parcours.
      pose('Butin',7)
      coups=[]
      @pages.clear
      200.times do |i|
        avant=mot('Note')
        avance
        coups << i if mot('Note')==71 && mot('Duree')>=17 && (coups.empty? || i-coups.last>10)
        vue("eira-#{n}") if coups.size==2 && i==coups.last+2
        verifie('Gate held back',mot('Levee')==32) if i==60
      end
      cadence("room #{n}")
      verifie("Chimes in room #{n}: #{coups}",signal ? coups.size==3 && coups.each_cons(2).all?{|a,b|(b-a).between?(28,32)} : coups.empty?)
      verifie('Signal repeats',mot('SignalEira')==0)
    end
    puts "#{@machine}: three chimes behind three gates OK"
  end

  def joue
    defis
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    400.times{envoie('run 1');break if mot('Etat')==4 && mot('TempsPlage')>40}
    carapace(2,118,false)
    carapace(10,143,true)
    eira
    pieges
    reperage
    retablissement
    barreaux
    pas_prudent
  ensure
    @io.close
  end
end

require_relative 'test_salles'
Scarabee.teste if $PROGRAM_NAME==__FILE__
