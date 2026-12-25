# Deux ports IKBD simultanés. Seules les commandes du jeu font avancer
# les manches, y compris les KO, la relève et les changements de camp.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

class MatchDuo
  CHAMPS=%i[Panneau LigneMenu EnArene Epreuve Port LieuArene RangDuo MancheArene
            TirageArene X GX Coeurs Etat Charge PV PV2 PV3 PV4 Mode Mode2 Mode3
            Style Style2 Style3 Mana Tempete Record].freeze
  HAUT,BAS,GAUCHE,DROITE,FEU=1,2,4,8,128

  def commande(texte)
    @io.puts texte
    resultat=@io.gets
    raise "#{texte}: #{resultat}" unless resultat&.start_with?('ok')
    resultat
  end

  def avance(n,j1=0,j2=0)
    commande('joy %02x %02x'%[j1,j2])
    @f=commande("run #{n}").scan(/(\w+)=0x(\h+)/).to_h{|k,v| [k.to_sym,v.hex]}
  end

  def verifie(attendu)
    raise "Expected #{attendu}, got #{@f}" unless @f.slice(*attendu.keys)==attendu
  end

  def touche(code)
    commande("key make #{code}")
    avance(6)
    commande("key break #{code}")
    avance(18)
  end

  def approche(joueur)
    distance=@f[:GX]-@f[:X]
    duree=(distance.abs-32)/2
    direction=distance>0 ? GAUCHE : DROITE
    avance(duree,*(joueur==1 ? [direction,0] : [0,direction])) if duree>0
    avance(4)
    raise "Foe did not move into range #{@f}" unless (@f[:GX]-@f[:X]).abs.between?(24,40)
  end

  def frappe_lourde(joueur,vie)
    3.times do |i|
      approche(joueur)
      coup=HAUT|FEU
      avance(5,*(joueur==1 ? [coup,0] : [0,coup]))
      avance(78)
      verifie(Coeurs:[vie-2*(i+1),0].max,Tempete:0)
    end
    avance(72)
  end

  def cote
    # Le port remplace les gobelins du val par un marin et un mousse.
    4.times do
      avance(5,DROITE)
      avance(7)
    end
    verifie(LieuArene:5)
    touche('03')
    avance(220)
    verifie(Port:1,EnArene:2,Epreuve:5,RangDuo:1,GX:238,PV2:0,PV4:0)
    approche(2)
    avance(64,FEU)
    avance(65)
    verifie(RangDuo:2,PV2:0,PV4:0)
    approche(2)
    avance(6,0,BAS|FEU)
    verifie(@f[:PV]>0 ? {Mode:1,Style:1} : {Mode3:1,Style3:1})
    touche('01')
    verifie(Panneau:1,LigneMenu:1,EnArene:0,LieuArene:5)
  end

  def joue(s,io)
    @io=io
    commande("probe P2=#{(s.adresse(:MancheArene)+2).to_s(16)}:1")
    if s.saut_prologue
      avance(s.saut_prologue)
      avance(8,FEU)
    end
    avance(s.origine+29-(s.saut_prologue ? s.saut_prologue+8 : 0))
    avance(10,FEU)
    avance(51)
    avance(5,BAS)
    avance(16)
    verifie(Panneau:1,LigneMenu:1)
    avance(5,0,FEU)
    avance(65)
    verifie(Panneau:0,EnArene:2,Epreuve:5,RangDuo:1,MancheArene:0x100,P2:0,X:160,GX:238)
    tirage=@f[:TirageArene]
    raise "Invalid draw #{tirage}" unless [2,0x200].include?(tirage)
    vie=@f[:Coeurs]
    # J2 ne bouge pas tout seul. Reculer devant la charge de J1, puis
    # placer la frappe haute qui fait perdre deux gemmes à Bram.
    avance(14,FEU,DROITE|FEU)
    raise "Missing backstep #{@f}" unless @f[:GX]>255 && @f[:Charge]>0
    avance(50)
    frappe_lourde(2,vie)
    verifie(MancheArene:0x200,P2:1,TirageArene:tirage,RangDuo:1,Coeurs:vie)

    # Si J1 gagne avec le gobelin, retour à la distribution initiale.
    commande('save 1')
    frappe_lourde(1,vie)
    verifie(MancheArene:0x301,P2:1,TirageArene:tirage,RangDuo:1,Coeurs:vie)
    avance(10,HAUT|FEU)
    verifie(Etat:19)
    commande('load 1')
    avance(2)

    # Sans débrancher les manches, J1 amène chaque adversaire et J2
    # frappe au marteau. Le deuxième tombe pendant la même manche.
    2.times do |i|
      approche(1)
      avance(64,0,FEU)
      verifie(Charge:50)
      avance(58)
      if i.zero?
        verifie(RangDuo:2,MancheArene:0x200,P2:1,Coeurs:vie)
        raise "Wrong replacement #{@f}" unless @f.values_at(:PV,:PV2).sort==[0,tirage==2 ? 5 : 3]
      end
    end
    avance(92)
    verifie(Panneau:3,MancheArene:0x200,P2:2,Record:0)
    avance(6,0,FEU)
    avance(56)
    verifie(Panneau:0,EnArene:2,MancheArene:0x100,P2:0,RangDuo:1)
    touche('01')
    verifie(Panneau:1,LigneMenu:1,EnArene:0)
    touche('03')
    avance(50)
    verifie(EnArene:2,Panneau:0)
    # J appartient à J2, la direction physique de J1 reste au repos.
    touche('24')
    verifie(X:160)
    raise "Keyboard split failed #{@f}" unless @f[:GX]<238
    touche('39')
    verifie(Charge:0,Tempete:0)
    raise "Missing keyboard strike #{@f}" unless @f[:Mode]==1 || @f[:Mode2]==1
    touche('01')
    cote unless s.saut_prologue
    avance(6,FEU)
    avance(50)
    verifie(EnArene:1,Panneau:0)
    commande('quit')
  end
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,disquette:ARGV.first) do |s|
    s.serveur(MatchDuo::CHAMPS){|io| MatchDuo.new.joue(s,io)}
    puts "#{machine}: local duel, backstep, player scores, role swap, relay, rematch, keyboard and solo return OK"
  end
end
