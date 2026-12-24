# Le banc 19 lit le vrai port et la séquence finale. Le banc 20 place
# une cible de huit points de vie à portée du premier coup de marteau.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'uk',20) do |s|
    # La VBL qui livre le paquet IKBD peut décaler le premier appui
    # d’un top selon le TOS et le coût du dessin du premier bandeau.
    ecart=s.parcours(70,{8=>128,30=>0},%i[Puissance]).map{|f|f[:Puissance]}.max-22
    # Le démarrage développe aussi l'ordre des rideaux : deux tops au plus.
    raise "Unexpected input latency #{ecart}" unless ecart.abs<=2
    {14=>2,22=>3,38=>4,47=>4,48=>8,66=>8}.each do |temps,degats|
      fin=8+temps-ecart
      a=s.parcours(125,{8=>128,fin=>0},%i[PV Charge Puissance SonActif])
      raise "Charge mismatch at #{temps}" unless a.map{|f|f[:Puissance]}.max==[temps,50].min
      raise "Damage mismatch at #{temps}" unless a.last[:PV]==8-degats
      raise "Charge sound mismatch at #{temps}" unless a.any?{|f|f[:SonActif]==24}==(temps>=48)
    end
    puts "#{machine}: charging, ready tone and damage thresholds OK"
  end
  {'uk'=>50,'us'=>60}.each do |zone,hz|
    SondeValbrume.essai(machine,zone,19) do |s|
      if hz==50
        # Trois impulsions pendant le premier mouvement, dont des pressions
        # joystick d'une seule VBL et des touches relâchées entre deux tops.
        taps={270=>128,271=>0,278=>128,279=>0,286=>128,287=>0}
        [[taps,{}],[{},{270=>0x39,278=>0x1d,286=>0x1c}],[{},{270=>0x10,278=>0x10,286=>0x10}]].each do |joy,touches|
          f=s.parcours(425,joy,%i[CleRade AppuisPhare CoupsPhare],clavier:touches,maintien:2)
          raise "Lost bell input #{touches}" unless f[305][:AppuisPhare]==3 &&
            f.last[:CoupsPhare]==3 && f.last[:CleRade]==8
        end
      end
      # Le premier maintien ne doit pas compter pour deux coups. Un autre
      # appui pendant le départ ne doit pas écourter la réponse.
      g={120=>128,260=>0,285=>128,333=>0,355=>128,362=>0,412=>128,420=>0,
         610=>128,640=>0}
      # À 60 Hz, deux appuis arrivent pendant le premier mouvement.
      if hz==60
        g={120=>128,260=>0,285=>128,290=>0,295=>128,300=>0,305=>128,310=>0,
           610=>128,640=>0,2580=>128,2600=>0,2680=>128,2690=>0}
      end
      a=s.parcours(hz==50 ? 3900 : 2740,g,%i[Generique FilmMer CleRade Traversee CoupsPhare PasCloche ReculEira
                            EchoPhare AppelEira SonActif SonPas Panneau Pose
                            GrosPlanTemps NumeroPlan])
      raise 'Missing entrance' unless a.take(200).map{|f|f[:Pose]}.uniq.size>=16
      raise 'Wrong order' unless a.map{|f|f[:CleRade]}.uniq==[0,4,8,12]
      raise 'Bell repeated' unless a[275][:CoupsPhare]==0 && (hz==60 || a[332][:CoupsPhare]==1) &&
        a[449][:CoupsPhare]==3
      # À cadence rapide, la note redémarre avant la fin de sa résonance.
      sons=a.each_cons(2).filter_map do |avant,f|
        f[:SonActif] if avant[:SonActif]!=f[:SonActif] || f[:SonPas]<avant[:SonPas]
      end
      raise 'Missing chime' unless sons.count(25)==3 && sons.count(26)==12
      mer=a.select{|f|f[:CleRade]==8 && f[:ReculEira]<660}
      # Treize secondes de mer, plus six gros plans de trois secondes.
      raise "Ship left early #{mer.size}" unless mer.size.between?(31*hz,32*hz)
      appels=mer.select{|f|f[:EchoPhare]>0}.map{|f|f[:AppelEira]}.uniq
      raise 'Missing echoes' unless appels==(1..12).to_a
      # Les trois chocs d'une réponse sonnent en entier entre deux portraits.
      plans=mer.select{|f|f[:GrosPlanTemps]>0}
      raise 'Chime under a portrait' if plans.any?{|f|f[:SonActif]==26}
      ordre=plans.map{|f|f.values_at(:NumeroPlan,:AppelEira)}.uniq
      raise "Split reply #{ordre}" unless ordre==[[1,3],[2,3],[3,6],[4,6],[5,9],[6,9]]
      raise 'Missing pause' unless a.count{|f|f[:CleRade]==8 && f[:ReculEira]>=660}>=hz
      raise 'Missing sequel or menu' unless a[1430+18*hz][:FilmMer]==4 && a.last[:Panneau]==1
      credits=a.select{|f|f[:Generique]==2}
      raise 'Missing credits' unless credits.size.between?(*(hz==50 ? [1391,1393] : [98,102]))
      raise 'Lost music' unless credits.all?{|f|f[:FilmMer]==4}
      puts "#{machine} #{hz} Hz: bell, four replies, ship for #{mer.size} VBL, end card, credits and menu OK"
    end
  end
end
