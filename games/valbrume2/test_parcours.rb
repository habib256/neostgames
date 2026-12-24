require_relative 'etapes'

# Une traversée complète au joystick, sans écriture mémoire. Chaque ligne
# indique la trame du départ local et une suite d'entrées de neost-headless.
# On se recale sur les pas de la salle après chaque décompression.
class Parcours
  TRAJETS=[
    [12, 'R*32 [UR]*6 R*80 [UR]*6 R*36 .*20 U*48 .*12 L*28 [UL]*6 L*44 .*20 R*28 [UR]*6 R*60 .*20'],
    [3, 'L*40 [UL]*6 L*76 [UL]*6 L*36 .*20 U*44 .*12 R*28 .*20 D*50 .*4 F*6 .*36 R*24 [UR]*6 R*52 .*20 U*44 .*12 L*76 [UL]*6 L*36 .*20'],
    [16, 'R*24 [UR]*6 R*52 [UR]*6 R*40 .*20 U*44 .*12 L*20 [UL]*6 L*88 [UL]*6 L*28 .*20 R*16 [UR]*6 R*64 [UR]*6 R*72 .*20'],
    [13, 'R*28 [UR]*6 R*88 [UR]*6 R*40 .*20 D*84 .*12 L*76 [UL]*6 L*44 .*20 L*40 .*20 U*44 .*12 F*6 .*36 D*44 .*12 R*60 [UR]*6 R*30 [DF]*8 .*16 R*68 .*10'],
    [3, 'L*68 [UL]*6 L*56 [UL]*6 L*36 .*20 U*44 .*12 R*60 [UR]*6 R*56 .*20 L*20 .*20 U*44 .*12 L*6 .*6 [DF]*8 .*28 L*34 [UL]*6 L*36 .*20 R*12 [UR]*6 R*72 [UR]*6 R*60 .*20'],
    [15, 'R*20 [UR]*6 R*52 [UR]*6 R*52 [UR]*6 R*20 .*20 F*6 .*36 L*8 [UL]*6 L*48 .*20 L*20 [UL]*6 L*36 .*20 L*16 [UL]*6 L*24 .*20'],
    [2, 'L*40 [UL]*6 L*88 [UL]*6 L*32 .*20 U*44 .*12 R*16 .*20 U*44 .*12 L*12 .*20 F*6 .*36 R*28 [UR]*6 R*32 [DF]*8 .*28 R*24 [UR]*6 R*56 .*20 D*44 .*12 U*44 .*12 R*8 .*20'],
    [10, 'R*24 [UR]*6 R*56 [UR]*6 R*68 .*20 D*44 .*12 L*8 [UL]*6 L*48 [UL]*6 L*88 .*20 R*60 .*20 D*44 .*12 R*44 [UR]*6 R*40 .*20 L*20 [UL]*6 L*68 [UL]*6 L*32 .*20'],
    [13, 'R*24 [UR]*6 R*80 [UR]*6 R*56 .*20 U*44 .*12 L*20 [UL]*6 L*52 .*20 F*6 .*36 L*16 [UL]*6 L*52 .*20 U*44 .*12 R*12 [UR]*6 R*52 [UR]*6 R*48 [UR]*6 R*32 .*20'],
    [14, 'R*40 [UR]*6 R*56 [UR]*6 R*48 .*20 U*44 .*12 L*64 [UL]*6 L*52 [UL]*6 L*44 .*20 U*44 .*12 R*48 [UR]*6 R*60 [UR]*6 R*36 .*20'],
    [17, 'L*28 [UL]*6 L*48 [UL]*6 L*52 [UL]*6 L*16 .*20 R*4 [UR]*6 R*28 .*20 R*12 [UR]*6 R*72 [UR]*6 R*36 .*20 F*6 .*36 L*12 [UL]*6 L*92 [UL]*6 L*52 .*20'],
    [14, 'R*28 [UR]*6 R*60 [UR]*6 R*48 .*20 D*44 .*12 L*12 [UL]*6 L*56 [UL]*6 L*64 .*20 D*48 .*12 R*28 [UR]*6 R*48 [UR]*6 R*64 .*20'],
    [3, 'L*64 [UL]*6 L*56 [UL]*6 L*44 .*20 U*48 .*12 R*76 [UR]*6 R*36 .*20 F*6 .*36 R*16 [UR]*6 R*36 .*20 U*44 .*12 L*6 .*6 [DF]*8 .*28 L*34 [UL]*6 L*56 [UL]*6 L*40 .*20'],
    [10, 'R*20 [UR]*6 R*48 [UR]*6 R*72 [UR]*6 R*24 .*20 U*6 .*36 L*20 [UL]*6 L*36 .*30 L*4 [UL]*6 L*36 .*20 L*12 [UL]*6 L*36 .*20 R*20 [UR]*6 R*48 [UR]*6 R*36 .*32 R*4 [UR]*6 R*32 .*20'],
    [11, 'L*28 [UL]*6 L*44 [UL]*6 L*44 .*20 R*20 [UR]*6 R*44 [UR]*6 R*28 .*20 D*44 .*12 L*12 .*20 F*6 .*36 L*20 [UL]*6 L*52 [UL]*6 L*36 .*20 D*44 .*12 R*24 [UR]*6 R*48 [UR]*6 R*60 .*20 L*32 [UL]*6 L*52 [UL]*6 L*36 .*20'],
    [13, 'R*28 [UR]*6 R*44 [UR]*6 R*32 .*20 L*12 [UL]*6 L*32 .*20 U*68 .*12 L*16 [UL]*6 L*44 .*20 R*24 [UR]*6 R*48 [UR]*6 R*44 [UR]*6 R*24 .*20'],
    [3, 'R*8 [UR]*6 R*48 [UR]*6 R*64 [UR]*6 R*36 .*20 U*44 .*12 L*6 .*6 [DF]*8 .*28 L*32 [UL]*6 L*52 .*20 F*6 .*36 L*20 [UL]*6 L*32 .*20 U*44 .*12 R*20 [UR]*6 R*48 [UR]*6 R*88 .*20 L*52 .*20'],
    [15, 'R*12 [UR]*6 R*52 [UR]*6 R*44 [UR]*6 R*32 .*20 D*44 .*12 L*24 [UL]*6 L*40 .*20 F*6 .*36 L*16 [UL]*6 L*48 .*20 D*44 .*12 R*12 [UR]*6 R*48 [UR]*6 R*68 .*20'],
    [11, 'R*20 [UR]*6 R*52 .*10 [UR]*6 R*42 .*20 R*6 .*10 [UR]*6 R*32 .*10 U*44 .*8 L*6 .*38 [UL]*6 L*32 .*6 [DF]*8 .*28 L*18 .*10 [UL]*6 L*32 R*10 .*10 L*4 F*6 .*36 L*14 .*20 R*18 .*156 [UR]*6 R*32 [DF]*8 .*38 U*6 .*92 L*10 .*10 [UL]*6 L*56 .*10 [UL]*6 L*34 .*10 U*44 .*8 R*46 .*10 [UR]*6 R*32 [DF]*8 .*40 R*28 .*10 D*40 R*10 .*30 L*4 .*2 [DF]*8 .*28 L*18 .*110 [UL]*6 L*32 .*2 [DF]*8 .*28 L*24 .*10 [UL]*6 L*34 .*10 U*44 .*8 R*4 .*2 [DF]*8 .*28 R*42 .*10 [UR]*6 R*58 .*10 [UR]*6 R*42']
  ]
  def initialize(cmd,base,etat)
    @base=base
    @io=IO.popen([*cmd,'--load-state',etat,'--server'],'r+',err:File::NULL)
  end

  def envoie(ordre)
    @io.puts(ordre)
    reponse=@io.gets
    raise "Command failed: #{ordre} #{reponse}" unless reponse&.start_with?('ok')
    reponse.split.last
  end

  def mot(nom,decalage=0)
    envoie("peek #{(@base+SYM.fetch(nom)+decalage).to_s(16)} 2").hex
  end

  def attend
    100.times do
      return if yield
      envoie('run 1')
    end
    etat=%w[Etat Etape Suite BramX BramY Butin Levee].map{|k|[k,mot(k)]}.to_h
    raise "Route failed: #{etat}"
  end

  # Une même arrivée devant le scarabée du premier puits pour les deux
  # coups. On vérifie le retrait de l'adversaire et la poussée sur le sol.
  def attaques
    attend{mot('TempsPlage')==22 && mot('Trames')==0}
    envoie('play R*36 [UR]*6 R*28 .*6')
    raise 'Missed beetle ledge' unless mot('Sol')==176*16 && mot('Crabes',10)==0
    envoie('save 1')
    envoie('play [DF]*8 .*6')
    raise 'Low kick missed' unless mot('Pose').between?(296,299) && mot('Crabes',10)>180
    envoie('load 1')
    envoie('play F*52')
    raise 'Hammer did not arm' unless mot('Pose')==341 && mot('Tintement')>0
    avant=mot('BramX')
    envoie('play .*8')
    raise 'Charged smash missed' unless mot('Puissance')>=48 && mot('BramX')>avant &&
      mot('Crabes',10)>380 && mot('Blessures')==0
    puts 'Low kick and charged hammer contacts OK'
  end

  # À l'épave, rejouer la même volée depuis le coffre. Mesurer le
  # dommage, la parade et le passage du projectile au-dessus du casque.
  def tir(script)
    envoie('save 0')
    avant=script.split(' D*50 ',2).first
    envoie("play #{avant}")
    vies=mot('Blessures')
    raise 'No incoming arrow' unless mot('FlecheX')>mot('BramX') && mot('Tension')>=46
    envoie('save 1')
    envoie('play .*44')
    raise 'Arrow missed standing Bram' unless mot('Blessures')==vies+1 && mot('Protection')>0
    envoie('load 1')
    envoie('key make 2a')
    envoie('play .*44')
    raise 'Shield missed arrow' unless mot('Garde')!=0 && mot('FlecheX')==0 && mot('Blessures')==vies
    envoie('key break 2a')
    envoie('load 1')
    envoie('play D*40')
    raise 'Crouch failed' unless mot('Accroupi')!=0 && mot('FlecheX').between?(1,mot('BramX')-1) &&
      mot('FlecheY')<mot('BramY')-28*16 && mot('Blessures')==vies
    envoie('load 0')
    puts 'Archer hit, shield and crouch OK'
  end

  def joue(plage)
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    attend{mot('Etat')==4 && mot('TempsPlage')==40 && mot('Trames')==0}
    raise 'No cove' unless mot('Etape')==0 && mot('Etat')==4 && mot('Archer')==0
    instructions=plage.to_a.each_cons(2).map{|(a,j),(b,_)|"[$#{j}]*#{b-a}"}
    envoie("play #{instructions.join(' ')}")
    envoie('joy 00')
    TRAJETS.each_with_index do |(depart,script),i|
      if i==9
        attend{mot('Etat')==5 && mot('FinPlage')>=56}
        raise 'No mountain pass' unless mot('Etape')==9 && mot('Pose').between?(176,191)
        envoie('play F*6 .*6')
      end
      attend{mot('Etat')==4 && mot('Etape')==i+1 && mot('Suite')==0 && mot('TempsPlage')>0}
      instant=mot('TempsPlage')+mot('Trames')
      raise "Late start #{instant}" if instant>depart
      envoie("run #{depart-instant}") if instant<depart
      salle=Voyage::PLANS.fetch(i)
      raise "Bad start: #{salle.nom}" unless mot('Butin')==0 && mot('Levee')==0 &&
        [mot('BramX')/16,mot('Sol')/16]==salle.depart
      poste=[mot('Archer')/16,mot('Archer',8)/16]
      # À Deep Throne, le tireur n'entre qu'avec la troisième vague.
      attendu=i==18 ? [0,0] : salle.archer || [0,0]
      raise "Bad lookout in #{salle.nom}" unless poste==attendu &&
        poste.last<salle.depart.last && mot('FlecheX')==0
      tir(script) if i==1
      envoie("play #{script}")
      envoie('joy 00')
      attend{mot('Suite')!=0}
      suite=[9,19].include?(i+1) ? (i==8 ? 20 : 21) : i+2
      raise "Bad exit: #{salle.nom}" unless mot('Suite')==suite && mot('Butin')==7 && mot('Levee')==32
    end
    attend{mot('Etat')==6 && mot('FinPlage')>=56}
    raise 'Missing victory' unless mot('Pose').between?(176,191)
    envoie('play F*6 .*6')
    attend{mot('Etat')==0 && mot('EauEcrasee')==0}
    envoie('key make 04')
    envoie('run 6')
    envoie('key break 04')
    attend{mot('Etat')==4 && mot('Etape')==10}
    puts '10 coast rooms, pass, 10 mine rooms, ending and mine shortcut OK'
    attaques
  ensure
    @io.close
  end
end
