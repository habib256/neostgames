# Trois arrangements originaux du signal de Bram et Eira. Génération hors
# ligne pour le YM2149 à 2 MHz. Un pas de la partition dure six VBL PAL.
module Ballade
  # Fondamentale MIDI de la basse, tierce, quinte.
  ACCORDS = {
    d: [38,3,7], b: [34,4,7], f: [41,4,7], c: [36,4,7],
    g: [31,3,7], a: [33,4,7], m: [33,3,7], e: [39,4,7]
  }.freeze

  # Une ligne par mesure. Le premier chiffre d'un couple est la note,
  # le second sa durée en doubles croches. Zéro laisse résonner l'écho.
  PONT = [
    [:d,74,3,74,3,74,2,69,2,72,2,77,4],
    [:b,77,3,76,1,74,4,70,2,69,2,65,2,0,2],
    [:f,69,3,72,3,77,4,79,2,81,4],
    [:c,79,6,76,2,72,3,74,1,76,2,0,2],
    [:g,67,2,70,2,74,3,77,1,79,4,77,2,74,2],
    [:d,76,2,77,3,76,1,74,4,69,2,65,2,64,2],
    [:b,62,4,65,2,70,2,74,3,72,1,70,2,67,2],
    [:a,69,6,0,2,64,2,67,2,69,2,73,2]
  ].freeze
  HAUTEURS = [
    [:f,81,6,77,2,72,4,69,2,72,2],
    [:c,79,3,77,1,76,4,72,2,76,2,79,4],
    [:d,77,3,76,1,74,2,69,2,74,6,0,2],
    [:m,72,4,71,2,69,2,64,4,67,2,69,2],
    [:b,70,3,74,3,77,4,74,2,70,4],
    [:g,67,2,69,2,70,2,74,2,79,6,77,2],
    [:e,75,4,70,4,67,4,63,4],
    [:a,64,2,69,2,73,2,76,2,81,3,79,1,76,2,73,2]
  ].freeze
  HOULE = [
    [:g,67,3,70,1,74,2,79,2,77,3,74,1,70,4],
    [:c,72,3,76,1,79,2,76,2,72,3,67,1,64,4],
    [:f,65,3,69,1,72,2,77,2,81,4,79,2,77,2],
    [:b,74,3,74,3,74,4,70,2,65,2,0,2],
    [:g,67,3,69,1,70,2,74,2,77,3,79,1,82,4],
    [:d,81,4,77,2,74,2,69,3,65,1,62,4],
    [:a,64,3,67,1,69,2,73,2,76,4,73,2,69,2],
    [:d,74,6,69,2,74,4,0,2,65,2]
  ].freeze
  FOURNAISE = [
    [:d,62,3,62,3,62,2,0,2,69,2,68,2,69,2],
    [:e,70,6,67,2,63,4,0,2,60,2],
    [:d,62,3,65,1,69,4,74,3,72,1,69,2,65,2],
    [:a,64,4,61,2,57,2,64,4,0,4],
    [:g,67,3,67,3,67,2,70,3,69,1,67,2,62,2],
    [:b,65,2,70,2,74,4,77,4,74,2,70,2],
    [:e,75,6,74,2,70,3,67,1,63,4],
    [:a,64,3,67,3,73,2,76,4,0,2,73,2]
  ].freeze
  # Reprise du thème dans un autre registre, avec des accords brisés
  # plus serrés. Une mesure dure 96 tops, soit 125 noires par minute.
  FORMES = [[PONT,HAUTEURS,PONT],[HOULE,PONT,HOULE],[FOURNAISE,HOULE,FOURNAISE]].freeze

  def self.periode(note)
    (125_000.0/(440*2**((note-69)/12.0))).round
  end

  # C : attaque de chalumeau, appoggiature sur les grands intervalles,
  # vibrato retardé. Les silences laissent une réponse à mi-volume.
  def self.chant(phrase,octave,mode)
    precedent=nil
    phrase.each_slice(2).flat_map do |note,pas|
      duree=pas*6
      if note.zero?
        Array.new(duree){|t|[periode(precedent),[8-t/3,0].max]}
      else
        note+=octave
        saut=precedent ? note-precedent : 0
        precedent=note
        Array.new(duree) do |t|
          hauteur=note
          hauteur-=saut.clamp(-2,2)*(2-t)*0.45 if t<2 && saut.abs>=5
          hauteur+=0.16*Math.sin((t-8)*Math::PI/4) if t>8
          volume=[12,14,13,13,12,12,12,12,11][t] || (t<24 ? 11 : 10)
          case mode
          when 1
            # Flûte du port : souffle doux, puis trille sur les tenues.
            volume=[9,11,12,13,13,12][t] || 12
            hauteur+=2 if duree>=24 && (duree-8...duree-5).cover?(t)
          when 2
            # Le choc d'enclume attaque une octave au-dessus du chant.
            hauteur+=12 if t.zero?
            volume=[14,13,13,12,12,11,10,10,10][t] || 10
          end
          [periode(hauteur),[volume,(duree-t)*3+2].min]
        end
      end
    end
  end

  # A : le pied partage la fondamentale. La chute de hauteur précède
  # l'entrée de la basse, qui reste donc audible pendant les bruitages.
  BASSES = [
    [[0,0],[12,12],[18,7],[30,12],[36,0],[48,0],[60,7],[66,12],[78,7],[84,12]],
    [[0,0],[18,7],[24,12],[36,7],[48,0],[66,12],[72,7],[84,12]],
    [[0,0],[12,0],[18,12],[24,0],[36,7],[42,0],[48,0],[60,12],[66,0],[72,7],[84,0],[90,12]]
  ].freeze
  def self.basse(mode,fond,t,mes,section)
    debut,intervalle=BASSES[mode].reverse_each.find{|pas,_|pas<=t}
    age=t-debut
    # Une respiration au pont central. Dans les Mines, le deuxième
    # coup de grosse caisse anticipe le temps fort.
    pieds=case mode
          when 0 then mes.odd? ? [0,36,60] : [0,48]
          when 1 then [0]
          when 2 then [0,18,42,66]
          end
    pieds=[] if section==1 && mes<4
    i=t-(pieds.reverse_each.find{|p|p<=t} || -10)
    return [[490,1050,1820][i],[15,14,13][i]] if i<3

    note=fond+intervalle
    note+=12 if age.zero? && intervalle.zero?
    volume=[14,13,13,12,12,11,10,10,9,9,8,7][age] || 6
    if mode==1
      volume=[12-age/5,7].max
    elsif mode==2
      note+=12 if age==3
      volume=[14,14,13,12,12,10][age%6]
    end
    [periode(note),volume]
  end

  # B : partager la voix entre caisse claire, charleston et cordes.
  # Le mélangeur coupe la tonalité sur les frappes de bruit seul.
  def self.cordes(mode,accord,t,section,mes)
    fond,tierce,quinte=accord
    calme=section==1 && mes<4
    roulement=mes==7 && t>=84
    if !calme && (roulement || (mode==0 && (24..29).cover?(t%48)) || (mode==2 && (48..53).cover?(t)))
      i=t%6
      return [1,[5,12,18,14,10,6][i],0x2a,[13,12,11,10,9,7][i]]
    end
    if mode==1 && !calme && (24..26).cover?(t%48)
      return [1,5,0x2a,[11,9,7][t%48-24]]
    end
    if !calme && (t%24==12 || (mode==2 && t%12==6))
      return [1,2,0x2a,10]
    end

    # Les cordes du port montent et retombent comme la houle. Dans
    # les Mines, alterner deux octaves pour faire sonner le métal.
    base=fond+(fond<36 ? 24 : 12)
    if calme || mode==1
      motif=[0,quinte,12,12+tierce,quinte,12,tierce,quinte]
      pas=calme ? 12 : 6
      note=base+motif[(t/pas)%8]
      volume=[12,11,10,9,8,7][t%6]-(t%pas>=6 ? 3 : 0)
    elsif mode==2
      note=base+[0,12,quinte,12,tierce,12,quinte,tierce][t/2%8]
      volume=[12,11,10,9,8,6][t%12/2]
    else
      pas=section==2 ? 2 : 3
      note=base+[0,tierce,quinte,12,quinte,tierce,quinte,tierce][(t/pas)%8]
      volume=[11,10,10,9,9,8][t%12/2]
    end
    [periode(note),1,0x38,volume]
  end

  def self.partition(mode)
    flux=''.b
    FORMES.fetch(mode).each_with_index do |partie,section|
      partie.each_with_index do |(nom,*phrase),mes|
        accord=ACCORDS.fetch(nom)
        octave=section==1 && mode!=2 ? -12 : 0
        octave=12 if mode==2 && section==2 && mes<4
        melodie=chant(phrase,octave,mode)
        raise "Invalid bar #{nom}" unless melodie.size==96
        melodie.each_with_index do |(c,vc),t|
          a,va=basse(mode,accord.first,t,mes,section)
          b,bruit,mix,vb=cordes(mode,accord,t,section,mes)
          flux << [a,b,c,bruit,mix,va,vb,vc].pack('v3C5')
        end
      end
    end
    raise 'Invalid score length' unless flux.bytesize==2304*11
    flux
  end
end
