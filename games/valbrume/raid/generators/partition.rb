require_relative 'musique'

# Une double croche = six trames PAL. À chaque temps, le lecteur peut
# changer d'orchestration sans décaler le chant ni les appuis de basse.
module Partition
  # Les trois adversaires répondent aux trois coups du couple. Le roi
  # marche au pas, le Kraken balance sur les contretemps, le Gardien
  # martèle des octaves. Les huit mesures restent en place en furie.
  DUELS=[
    %i[d d b a g e d a],
    %i[g d g b c g e a],
    %i[d e d a b g e a]
  ].freeze
  APPELS=[
    [[0,3],[0,3],[0,2],[7,4],[12,2],[7,2]],
    [[7,2],[12,4],[15,2],[14,3],[12,3],[7,2]],
    [[0,2],[12,1],[0,3],[12,2],[7,2],[6,2],[7,4]]
  ].freeze
  REPONSE=[[12,4],[7,2],[3,2],[5,3],[3,1],[2,2],[0,2]].freeze

  def self.duel(mode,nom,mes)
    fond,tierce=Ballade::ACCORDS.fetch(nom)
    phrase=mes.odd? ? REPONSE : APPELS[mode]
    notes=phrase.flat_map do |intervalle,duree|
      intervalle+=tierce-3 if intervalle%12==3
      [fond+24+intervalle,duree]
    end
    Ballade.chant(notes,mode==2 ? 0 : 12,mode)
  end

  # Deux cadences en ré. Les premières notes de basse accompagnent
  # le signal de fin qui a priorité sur la voix C pendant une seconde.
  VICTOIRE=[
    [:d,74,3,74,3,74,2,77,4,81,4],
    [:b,82,6,81,2,77,4,74,4],
    [:a,76,4,73,4,69,4,73,4],
    [:d,74,12,0,4]
  ].freeze
  DEFAITE=[
    [:d,69,4,67,4,65,4,64,4],
    [:b,62,8,58,4,60,4],
    [:g,62,6,60,2,58,4,55,4],
    [:a,57,10,0,6]
  ].freeze

  def self.trame(fond,tierce,t,c,vc,style)
    case style
    when :calme,:victoire,:defaite
      a=Ballade.periode(fond+(t<48 ? 0 : 7))
      va=[11-t%48/7,5].max
      b=Ballade.periode(fond+24+[0,7,12,7,tierce,7,12,7][t/12])
      vb=11-t%12/2
      vc=[vc-2,0].max unless style==:calme
      bruit,mix=1,0x38
    when :danger,:duel,:furie
      rapide=style==:furie
      # Pulsation double quand la vie baisse, galop continu en furie.
      temps=rapide ? 6 : 12
      pas=t%temps
      note=fond+(rapide ? [0,12,7,0][t/6%4] : [0,7,0,12][t/12%4])
      a=Ballade.periode(note)
      va=[14,13,12,11,10,8][pas] || 6
      va=5 if style==:danger && (24..47).cover?(t%48)
      b,bruit,mix,vb=Ballade.cordes(rapide ? 2 : 0,[fond,tierce,7],t,2,0)
      if rapide && (t%24).between?(12,15)
        b,bruit,mix,vb=1,10,0x2a,13-t%12
      end
    end
    [a,b,c,bruit,mix,va,vb,vc].pack('v3C5')
  end

  def self.pistes(mode)
    theme=Ballade.partition(mode).bytes.each_slice(11).map{|r|r.pack('C*')}
    accords=Ballade::FORMES[mode].flatten(1).map(&:first)
    pistes=[theme]
    [:calme,:danger].each do |style|
      pistes << theme.map.with_index do |tr,i|
        fond,tierce=Ballade::ACCORDS.fetch(accords[i/96])
        trame(fond,tierce,i%96,tr.unpack1('v',offset:4),tr.getbyte(10),style)
      end
    end
    [:duel,:furie,:victoire,:defaite].each do |style|
      mesures={victoire:VICTOIRE,defaite:DEFAITE}.fetch(style,DUELS[mode])
      pistes << mesures.each_with_index.flat_map do |(nom,*phrase),mes|
        fond,tierce=Ballade::ACCORDS.fetch(nom)
        chant=phrase.empty? ? duel(mode,nom,mes) : Ballade.chant(phrase,0,0)
        chant.map.with_index{|(c,vc),t|trame(fond,tierce,t,c,vc,style)}
      end
    end
    pistes
  end

  # En-tête : début de piste et longueur en octets de chaque voix. Chaque pas
  # désigne trois motifs de six trames par leur décalage depuis Musique.
  # A et C partagent le dictionnaire, B porte aussi le bruit et le mixeur.
  # Parade, troisième frappe, rupture de garde. Quatre degrés par accord.
  REPONSES=[[],[2,3],[0,1,2,3],[3,2,1,0]].freeze
  def self.accords(mode)
    Ballade::FORMES.fetch(mode).flatten(1).map(&:first)+DUELS.fetch(mode)
  end

  def self.cloche(nom,degre)
    fond,tierce=Ballade::ACCORDS.fetch(nom)
    note=fond+36+[0,tierce,7,12].fetch(degre)
    [13,12,11,10,9,7].map{|v|[Ballade.periode(note),1,0x38,v].pack('vC3')}
  end

  def self.compile(mode)
    pistes=pistes(mode)
    raise 'Invalid form' unless pistes.map(&:size)==[2304,2304,2304,768,768,384,384]
    index=[]
    motifs={}
    debut=pistes.size*4
    # Trois index de deux octets par groupe de six trames.
    donnees=debut+pistes.sum(&:size)
    entete=pistes.flat_map do |piste|
      depart=debut+index.size*2
      pistes_voix=[[],[],[]]
      piste.each_slice(6) do |pas|
        [[0,1,8],[2,3,6,7,9],[4,5,10]].each_with_index do |colonnes,i|
          motif=pas.flat_map{|r|colonnes.map{|j|r.getbyte(j)}}.pack('C*')
          unless motifs.key?(motif)
            motifs[motif]=donnees
            donnees+=motif.bytesize
          end
          pistes_voix[i] << motifs.fetch(motif)
        end
      end
      index.concat(pistes_voix.flatten)
      [depart,piste.size/3]
    end
    flux=(entete+index).pack('n*')+motifs.keys.join
    # Fin de banque lue par RepliqueRaid. Chaque note B occupe 6 × 5 octets.
    noms=Ballade::ACCORDS.keys
    phrases=REPONSES.flat_map{|r|(r.map{|d|30*d}+[-1]*4).take(4)}.pack('c*')
    table=accords(mode).map{|nom|24384+120*noms.index(nom)}.pack('n*')
    sons=noms.map{|nom|4.times.map{|d|cloche(nom,d)}}.join
    banque=flux.ljust(24304,"\0")+phrases+table+sons
    raise 'Score overflow' unless banque.size==25344
    banque
  end
end

if $PROGRAM_NAME==__FILE__
  %w[pont port mines].each_with_index do |nom,i|
    File.binwrite("out/#{nom}.mus",Partition.compile(i))
  end
end
