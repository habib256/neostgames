require_relative 'etapes'
require_relative 'sonde'

# Observer le geste du gardien depuis la dernière plateforme. Le pilote
# ne modifie aucun registre du jeu et n'utilise que le manche.
module Duel
  def duel
    vies=mot('Etape')==9 ? 3 : 4
    raise "Missing guardian #{mot('RoiVie')}" unless mot('RoiVie')==vies && mot('Verrou')==1
    raise "Short jump #{mot('BramX')/16}" if mot('BramX')<240*16
    coups=mot('RangChocs')
    if ENV['CAPTURES']
      envoie("shot #{File.expand_path("guardian-#{mot('Etape')}.png",ENV['CAPTURES'])}")
    end
    500.times do
      break if mot('RoiVie')==0
      vertical=[1,3].include?(mot('RoiType'))
      if vertical && mot('RoiPose')==1 && mot('BramX')>=234*16
        commande_duel('[UL]',6)
        commande_duel('L',28)
        commande_duel('.',10)
      elsif vertical && mot('RoiOuvert')!=0 && mot('BramX')<234*16
        commande_duel('[UR]',6)
        commande_duel('R',38)
        commande_duel('.',4)
      elsif mot('RoiPose')==2 && mot('RoiOnde')>0 && mot('RoiOnde')>=mot('BramX')/16-12
        commande_duel(mot('RoiHaut')!=0 ? 'D' : '.')
      elsif mot('RoiPose')==2 && mot('RoiOuvert')!=0 && mot('Geste')==0 && mot('Sol')!=0
        commande_duel('F',6)
        commande_duel('.',22)
      elsif !vertical && mot('RoiPose')==1 && mot('RoiTemps')<=14
        commande_duel(mot('RoiHaut')!=0 ? 'D' : 'U',20)
      else
        commande_duel('.')
      end
    end
    raise "Guardian stuck #{%w[RoiVie RoiPose BramX BramY Regard].map{|k|mot(k)}}" unless mot('RoiVie')==0 && mot('Verrou')==0
    raise 'Wave not avoided' unless mot('RangChocs')==coups
    puts "Guardian: #{vies} openings, clean victory"
  end
end

# Une traversée complète au joystick, sans écriture mémoire. Chaque ligne
# indique la trame du départ local et une suite d'entrées de neost-headless.
# @>52 rejoint l'abscisse 52, tourné vers la droite, après un arrêt.
# ~212 attend que le premier adversaire s'éloigne vers la gauche de 212.
# On se recale sur les pas de la salle après chaque décompression.
class Parcours < SondeMer
  include Duel
  def commande_duel(j,n=2) = envoie("play #{j}*#{n}")
  TRAJETS=[
    [12, 'R*32 [UR]*6 R*80 [UR]*6 R*36 .*20 @>259 U*48 .*12 @>257 L*28 [UL]*6 L*44 .*20 @<140 R*28 [UR]*6 R*60 .*20'],
    [3, 'L*40 [UL]*6 L*76 [UL]*6 L*36 .*20 @<55 U*44 .*12 @<52 R*28 .*20 @>93 D*50 .*4 @>93 F*6 .*36 @>93 R*24 [UR]*6 R*52 .*20 @>216 U*44 .*12 @>213 L*76 [UL]*6 L*36 .*20'],
    [16, 'R*24 [UR]*6 R*52 [UR]*6 R*40 .*20 @>240 U*44 .*12 @>236 L*20 [UL]*6 L*88 [UL]*6 L*28 .*20 @<39 R*16 [UR]*6 R*64 [UR]*6 R*72 .*20'],
    [13, 'R*28 [UR]*6 R*88 [UR]*6 R*40 .*20 @>275 D*84 .*12 @>277 L*76 [UL]*6 L*44 .*20 @<113 L*40 .*20 @<53 U*44 .*12 @<53 F*6 .*36 @<53 D*44 .*12 @<53 R*60 [UR]*6 R*30 [DF]*8 .*16 @>197 R*68 .*10'],
    [3, '! L*68 [UL]*6 L*56 [UL]*6 L*36 .*20 @<41 U*44 .*12 @<43 ! R*60 [UR]*6 R*56 .*20 @>201 L*20 .*20 @<171 U*44 .*12 @<168 L*6 .*6 F*54 .*24 @<159 ! L*34 [UL]*6 L*36 .*20 @<47 ! R*12 [UR]*6 R*72 [UR]*6 R*60 .*20'],
    [15, 'R*20 [UR]*6 R*52 [UR]*6 R*52 [UR]*6 R*20 .*20 @>287 F*6 .*36 @>287 ~212 L*8 [UL]*6 L*48 .*20 @<218 L*20 [UL]*6 L*36 .*20 @<125 L*16 [UL]*6 L*24 .*20 L*14 .*20'],
    [2, 'L*40 [UL]*6 L*88 [UL]*6 L*32 .*20 @<41 U*44 .*12 @<43 R*16 .*20 @>67 U*44 .*12 @>64 L*12 .*20 @<46 F*6 .*36 @<46 R*28 [UR]*6 R*32 [DF]*8 .*28 @>142 R*24 [UR]*6 R*56 .*20 @>271 D*44 .*12 @>269 U*44 .*12 @>269 R*8 .*20'],
    [10, 'R*24 [UR]*6 R*56 [UR]*6 R*68 .*20 @>285 D*44 .*12 @>284 L*8 [UL]*6 L*48 [UL]*6 L*88 .*20 @<50 R*60 .*20 @>140 D*44 .*12 @>137 R*44 [UR]*6 R*40 .*20 @>254 L*20 [UL]*6 L*68 [UL]*6 L*32 .*20 L*14 .*20'],
    [13, 'R*24 [UR]*6 R*80 [UR]*6 R*56 .*20 @>252 U*4 .*66 @>258 L*4 [UL]*6 L*52 .*20 @<156 F*6 .*36 @<156 .*16 L*16 [UL]*6 L*52 .*20 @<45 U*44 .*12 @<46 R*12 [UR]*6 R*52 [UR]*6 R*48 [UR]*6 R*32 .*20'],
    [14, 'R*40 [UR]*6 R*56 [UR]*6 R*48 .*20 @>280 U*44 .*12 @>279 L*64 [UL]*6 L*52 [UL]*6 L*44 .*20 @<46 U*44 .*12 @<47 R*48 [UR]*6 R*60 [UR]*6 R*36 .*20'],
    [10, '@>282 U*48 .*12 @<281 [DF]*8 .*28 L*20 .*20 @>282 D*48 .*12 @<240 L*18 [UL]*6 L*34 .*20 @<144 [UL]*6 L*36 .*20 @<40 .*10 [UF]*4 .*60 @>72 U*48 .*12 @<62 F*6 .*36 @<36 @>84 [UR]*6 R*28 .*20 @>164 R*4 [UR]*6 R*30 .*20 @>240 @<208 L*4 [UL]*6 L*30 .*20 @<122 [UL]*6 L*24 .*20 L*24 .*20'],
    [14, 'R*28 [UR]*6 R*56 ~236 .*44 [UR]*6 R*28 D*84 .*6 L*12 [UL]*6 L*56 [UL]*6 L*64 .*20 @<49 D*48 .*12 @<52 R*28 [UR]*6 R*48 [UR]*6 R*64 .*20'],
    [3, 'L*64 [UL]*6 L*56 [UL]*6 L*44 .*20 @<41 U*48 .*12 @<44 R*76 [UR]*6 R*36 .*20 @>196 F*6 .*36 @>196 R*16 [UR]*6 R*36 .*20 @>283 U*44 .*12 @>282 L*6 .*6 [DF]*8 .*28 @<273 L*34 [UL]*6 L*84 [UL]*6 L*48 .*20'],
    [10, 'R*20 [UR]*6 R*48 [UR]*6 R*72 [UR]*6 R*24 .*20 @>287 U*6 .*36 @>287 L*20 [UL]*6 L*36 .*30 @<194 L*4 [UL]*6 L*36 L*8 [UL]*6 L*40 .*20 @<44 R*20 [UR]*6 R*48 [UR]*6 R*36 .*32 @>218 R*4 [UR]*6 R*32 .*20'],
    [11, 'L*40 [UL]*6 L*40 [UL]*6 L*32 .*20 @<87 U*46 .*12 @<89 R*6 [UR]*6 R*42 [UR]*6 R*24 .*20 @>224 F*6 .*36 @>242 U*46 .*12 @>242 R*16 .*12 @>263 L*34 [UL]*6 L*42 [UL]*6 L*40 .*18'],
    [10, '@>68 F*6 .*36 @>80 R*4 [UR]*6 R*36 .*20 @>180 R*6 [UR]*6 R*24 .*20 @>236 F*6 .*36 @>282 U*48 .*12 @<240 L*4 [UL]*6 L*34 .*20 @<140 L*4 [UL]*6 L*24 .*20 @<72 U*48 .*12 @<71 [DF]*8 .*28 @<40 @>74 R*16 .*30 @>118 [UR]*6 R*24 .*20 @>180 R*6 [UR]*6 R*30 .*20 @>262 F*4 .*10 @>282 D*48 .*12 @<268 F*6 .*36 @>282 U*48 .*12 @>264 @<232 U*6 .*40 @>234 [UR]*6 R*16 .*20 @>282 .*20'],
    [3, '.*50 R*8 [UR]*6 R*48 [UR]*6 R*64 [UR]*6 R*36 .*20 @>282 U*44 .*12 @>281 L*6 .*6 [DF]*8 .*28 @<272 L*32 [UL]*6 L*50 .*20 @<140 F*6 .*36 @<140 L*22 [UL]*6 L*32 .*20 @<50 U*44 .*12 @<56 .*18 R*20 [UR]*6 R*48 [UR]*6 R*88 .*20 @>283 L*50 [UL]*6 L*44 [UL]*6 L*50 .*20 L*14 .*20'],
    [15, '.*16 R*12 [UR]*6 R*52 [UR]*6 R*44 [UR]*6 R*32 .*20 @>279 D*44 .*12 @>281 L*24 [UL]*6 L*48 F*6 .*26 L*20 [UL]*6 L*48 .*20 @<71 D*44 .*12 @<70 R*12 [UR]*6 R*48 [UR]*6 R*68 .*20'],
    [11, 'R*20 [UR]*6 R*52 .*10 [UR]*6 R*42 .*20 R*6 .*10 [UR]*6 R*32 .*10 U*44 .*8 L*6 .*38 [UL]*6 L*32 .*6 [DF]*8 .*28 L*18 .*10 [UL]*6 L*32 R*10 .*10 L*4 F*6 .*36 L*14 .*20 R*18 .*156 [UR]*6 R*32 [DF]*8 .*38 U*6 .*92 L*10 .*10 [UL]*6 L*56 .*10 [UL]*6 L*34 .*10 U*44 .*8 R*46 .*10 [UR]*6 R*32 [DF]*8 .*40 R*28 .*10 D*40 .*12 R*10 .*30 L*4 .*2 [DF]*8 .*28 @<191 ? [UL]*6 L*32 .*10 L*24 .*10 [UL]*6 L*34 .*10 U*44 .*8 R*4 .*2 [DF]*8 .*28 R*42 .*10 [UR]*6 R*58 .*10 @>205 ! [UR]*6 R*46']
  ]
  def attend
    100.times do
      return if yield
      envoie('run 1')
    end
    etat=%w[Etat Etape Suite BramX BramY Butin Levee].map{|k|[k,mot(k)]}.to_h
    raise "Route failed: #{etat}"
  end

  # Suivre le trajet comme un joueur : quand un crabe arrive devant Bram
  # sur le même sol, avant + feu, puis la suite. L'estoc arrête la marche et
  # la reprise retrouve les mêmes appuis. Rien n'est écrit en mémoire.
  # Au bord d'une planche, ne pas attendre plus longtemps le saut prévu.
  PORTEE=32
  def suis(script)
    ordres=script.split
    ordres.each_with_index do |ordre,i|
      return if mot('Suite')!=0
      next rejoins(ordre) if ordre.start_with?('@')
      next guette(ordre[1..].to_i) if ordre.start_with?('~')
      next accalmie if ordre=='!'
      next frappe_au_bord if ordre=='?'
      touche,duree=ordre.split('*')
      avant={'R'=>1,'L'=>-1}[touche]
      duree.to_i.times do
        # Dès le franchissement, rendre la main aux contrôles de sortie.
        # Les dernières trames d'un ordre peuvent désormais dépasser
        # le chargement entier et masquer le passage à la salle suivante.
        return if mot('Suite')!=0
        # Les mains prises par une clé, feu la poserait.
        if avant && mot('Geste')==0 && mot('PorteCle')==0
          sol=mot('Sol')
          # La carapace des mines renvoie l'estoc : la botte passe dessous.
          envoie(mot('Etape')>=10 ? 'play [DF]*4 .*30' : "play [#{touche}F]*2 .*16") if sol!=0 && menace(avant)
          break if sol==0 && mot('BordSaut')>0 && ordres[i+1]&.start_with?('[U')
        end
        envoie("play #{touche}*1")
      end
    end
  end

  # Avant de sauter sur la planche d'une patrouille, attendre son départ.
  def guette(x)
    200.times do
      return if mot('Crabes',10)!=0 || (mot('Crabes')<=x*16 && mot('Crabes',2)>=32768)
      envoie('play .*1')
    end
  end

  # À Windmills, partir au début d'un cycle : la rafale ne souffle qu'à
  # partir du pas 176 et la manche à air l'annonce dès le pas 128.
  def accalmie
    # Avant le dernier saut, laisser passer le trait haut, puis
    # sauter la vague basse en même temps que le vide.
    if mot('Etape')==19
      return if mot('RoiVie')==0
      340.times do
        return if mot('RoiHaut')==0 && mot('RoiPose')==1 && mot('RoiTemps').between?(9,13)
        envoie(mot('RoiHaut')==0 ? 'play .*2' : 'play D*2')
      end
      raise 'Missing low wave'
    end
    260.times do
      return if (mot('TempsMeca')&255)<16
      envoie('play .*1')
    end
    raise 'No calm between gusts'
  end

  # Depuis la planche voisine, le garde ne charge pas. L'attendre au bord
  # du vide, à portée de botte (42 pixels), puis frapper devant soi.
  def frappe_au_bord
    # Une botte au bord peut toucher les deux gardes de la dernière
    # vague. Dans ce cas, continuer vers le tireur sans attendre un
    # adversaire déjà éliminé. Vérifier aussi les deux fiches du jeu.
    if mot('VagueNo')==3 && (mot('VagueReste')&3)==0
      raise 'Cleared guard still present' unless [8,20].all?{|i|mot('Crabes',i)==0}
      return
    end
    400.times do
      sens=mot('Regard')==0 ? 1 : -1
      a_portee=[0,12].any? do |i|
        mot('Crabes',i+8)==mot('Sol') && mot('Crabes',i+10)==0 &&
          ((mot('Crabes',i)-mot('BramX'))*sens).between?(0,41*16)
      end
      return envoie('play [DF]*8 .*28') if a_portee
      envoie('play .*1')
    end
    raise "No guard within reach, room #{mot('Etape')}, Bram #{mot('BramX')/16},#{mot('Sol')/16}, " \
      "guards #{[0,12].map{|i|[mot('Crabes',i)/16,mot('Crabes',i+8)/16,mot('Crabes',i+10)]}}"
  end

  # De petits pas jusqu'au repère, puis le regard dans le sens noté.
  def rejoins(repere)
    x=repere[2..].to_i*16
    12.times do
      return if mot('Suite')!=0
      ecart=x-mot('BramX')
      break if ecart.abs<=24
      envoie("play #{ecart>0 ? 'R' : 'L'}*#{[ecart.abs/24,2].max} .*16")
    end
    return if mot('Suite')!=0
    gauche=repere[1]=='<'
    envoie("play #{gauche ? 'L' : 'R'}*2 .*16") if gauche!=(mot('Regard')!=0)
  end

  # Pendant Protection les coups ne portent pas : continuer sa route.
  def menace(sens)
    return false if mot('Protection')>0
    [0,12].any? do |i|
      mot('Crabes',i+8)==mot('Sol') && mot('Crabes',i+10)==0 &&
        ((mot('Crabes',i)-mot('BramX'))*sens).between?(0,PORTEE*16)
    end
  end

  # Le scarabée du premier puits. Botte de près, puis marteau armé depuis
  # la planche voisine, d'où il ne peut pas charger Bram. Pour les deux
  # coups. On vérifie le retrait de l'adversaire et la poussée sur le sol.
  def attaques
    attend{mot('TempsPlage')==22 && mot('Trames')==0}
    envoie('save 0')
    envoie('play R*36 [UR]*6 R*28 .*6')
    raise 'Missed beetle ledge' unless mot('Sol')==176*16 && mot('Crabes',10)==0
    envoie('play [DF]*8 .*6')
    raise 'Low kick missed' unless mot('Pose').between?(296,299) && mot('Crabes',10)>180
    envoie('load 0')
    envoie('play R*26 .*16 F*52')
    raise 'Hammer did not arm' unless mot('Pose')==341 && mot('Charge')>=48
    100.times{break if (mot('Crabes')-mot('BramX')).between?(0,66*16);envoie('play F*1')}
    avant=mot('BramX')
    envoie('play .*12')
    raise 'Charged smash missed' unless mot('Puissance')>=48 && mot('BramX')>avant &&
      mot('Crabes',8)==0 && mot('Blessures')==0
    puts 'Low kick and charged hammer contacts OK'
  end

  # À l'épave, rejouer la même volée depuis le coffre. Mesurer le
  # dommage, la parade et le passage du projectile au-dessus du casque.
  def tir(script)
    envoie('save 0')
    avant=script.split(' D*50 ',2).first
    suis(avant)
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
    envoie('save 2')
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
      # Au premier passage, la crique vient de se terminer. Son bilan
      # est encore présent dans la salle suivante.
      raise 'Cove time star missed' if i==0 && mot('Insignes')&4==0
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
      suis(script)
      if [8,18].include?(i)
        duel
        40.times do
          break if mot('BramX')>=276*16 || mot('Suite')!=0
          envoie('play R*2')
        end
      end
      envoie('joy 00')
      attend{mot('Suite')!=0}
      (@temps||=[])<<mot('RangTemps')
      raise "Time star missed in #{salle.nom} (#{@temps.last} steps)" if mot('Insignes')&4==0
      suite=[9,19].include?(i+1) ? (i==8 ? 20 : 21) : i+2
      raise "Bad exit: #{salle.nom}" unless mot('Suite')==suite && mot('Butin')==7 && mot('Levee')==32
    end
    # Deep Throne rend la main au lanceur. test_passage.rb suit la montée.
    attend{envoie('peek 70 4').split.last.hex>=0xe00000}
    envoie('load 2')
    envoie('key make 04')
    envoie('run 6')
    envoie('key break 04')
    attend{mot('Etat')==4 && mot('Etape')==10}
    puts "Room steps: #{@temps.join(' ')}"
    puts '10 coast rooms, pass, 10 mine rooms, climb and mine shortcut OK'
    attaques
  ensure
    @io.close
  end
end
