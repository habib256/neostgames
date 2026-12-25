# Règles de la clé et du levier. Les solutions complètes sont jouées par
# test_parcours.rb, et enigmes.rb prouve qu'aucun état n'est sans issue.
# Les pokes ne placent que Bram et la clé.
source=File.read(File.join(__dir__,'test_scarabee.rb')).split("\nENV.fetch('MACHINES'")
eval(source.first,binding,File.join(__dir__,'test_scarabee.rb'))
require './etapes'
require './enigmes'

class Scarabee
  def bram(x,y,regard=0)
    attend('step boundary'){mot('Trames')==0}
    {'BramX'=>x*16,'BramY'=>y*16,'Sol'=>y*16,'Elan'=>0,'Chute'=>0,'Regard'=>regard,'Protection'=>0}.each{|k,v|pose(k,v)}
    avance(4)
  end

  def cle = [0,2].map{|d|envoie("peek #{(envoie("peek #{adresse('Tresors')} 4").hex+8+d).to_s(16)} 2").hex}

  def enigme(k)
    plan=Voyage::PLANS[k]
    lx,ly=Voyage::ENIGMES[k]
    cx,cy=plan.butin[2]
    salle(k+1)
    pose('Crabes',0,Y)
    envoie('save 0')
    chez=[cx,cy-27]
    verifie('Key misplaced',cle==chez && mot('Couleur')==0)

    # Un coup, un échange, sur les deux pages et sans image lente.
    bram(lx+20,ly,1)
    @pages.clear
    coup('80')
    avance(44)
    verifie('Lever ignored',mot('Couleur')==1)
    cadence('lever')
    coup('80')
    avance(44)
    verifie('Lever stuck',mot('Couleur')==0)

    # Porteur : ni coup, ni échelle. Feu pose la clé, qui rentre seule.
    vide=icones(288,1,12,16)
    bram(cx,cy)
    avance(6)
    verifie('Key not taken',mot('PorteCle')!=0)
    verifie('Missing key icon',icones(288,1,12,16)!=vide)
    ech=plan.echelles.find{|x,b,h|plan.sols.any?{|a,c,y,_|y==b && x.between?(a,c)}}
    bram(ech[0],ech[1])
    envoie('joy 01')
    avance(20)
    envoie('joy 00')
    verifie('Climbed with the key',envoie("peek #{adresse('Echelle')} 4").hex==0)
    attend('landing',80){mot('Sol')!=0}
    coup('80',4)
    avance(4)
    verifie('Key not dropped',mot('PorteCle')==0 && mot('Geste')==0 && mot('RestaureCle')>480)
    verifie('Stale key icon',icones(288,1,12,16)==vide)
    verifie('Key lost its place',(cle[0]-mot('BramX')/16).abs<=2 && cle[1]==mot('Sol')/16-27)
    avance(30)
    verifie('Taken back at once',mot('PorteCle')==0)
    bram(lx,ly)
    attend('key goes home',520){cle==chez}
    verifie('Timer left over',mot('RestaureCle')==0)

    # Un choc fait perdre la clé.
    bram(cx,cy)
    avance(6)
    verifie('Key not taken again',mot('PorteCle')!=0)
    # Loin du départ, sinon Bram la reprendrait aussitôt.
    bram(lx,ly)
    pose('Protection',70)
    avance(4)
    verifie('Key kept after a hit',mot('PorteCle')==0 && mot('RestaureCle')==0)

    # Une clé posée sur un sol qui s'efface rentre aussitôt.
    envoie('load 0')
    rouge=plan.sols.find{|s|s[3]==:rouge}
    pose('Butin',0)
    bram(cx,cy)
    avance(6)
    bram(rouge[0]+32,rouge[2])
    coup('80',4)
    avance(6)
    verifie('Key not on the red floor',cle[1]==rouge[2]-27)
    bram(lx+20,ly,1)
    coup('80')
    avance(40)
    verifie('Key left in the air',mot('Couleur')==1 && cle==chez)

    # Sans les gemmes la porte attend. Avec elles, elle s'ouvre.
    envoie('load 0')
    bram(cx,cy)
    avance(6)
    bram(*plan.sortie)
    avance(20)
    verifie('Gate opened without gems',mot('Levee')==0 && mot('PorteCle')!=0)
    vue("enigme-#{k+1}")
    pose('Butin',3)
    attend('gate',60){mot('Levee')>0}
    # Revenir dans la salle : tout est remis en place.
    salle(k+1)
    verifie('Room not reset',mot('Couleur')==0 && cle==chez && mot('PorteCle')==0 && mot('Butin')==0)
    puts "#{@machine}: #{plan.nom}, lever, carry, drop, return, hit, vanishing floor and gate OK"
  end

  def joue
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    400.times{envoie('run 1');break if mot('Etat')==4 && mot('TempsPlage')>40}
    Voyage::ENIGMES.each_key{|k|enigme(k)}
  ensure
    @io.close
  end
end
Voyage::Enigme.verifie
eval("ENV.fetch('MACHINES'"+source.last,binding,File.join(__dir__,'test_scarabee.rb'))
