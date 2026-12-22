# Fin des champs, fin du marché, puis sortie du val après la victoire.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  [28,29,30].each do |banc|
    SondeValbrume.essai(machine,'uk',banc) do |s|
      g=banc==30 ? {20=>128,30=>0} : {80=>8,126=>0}
      a=s.parcours(banc==30 ? 900 : 590,g,%i[X PauseRecit PasScene Pose Coeurs AgeObjet FilmMer SonActif NoteLieu])
      sortie=a.select{|f|f[:PasScene]==(banc==30 ? 3 : 1)}
      raise 'Missing right exit' unless sortie.any?{|f|f[:X].between?(350,356)} &&
        sortie.all?{|f|f[:PauseRecit]==0}
      note=(sortie.first[:NoteLieu]>>8).chr
      son=31+'CBAS'.index(note)
      raise "Missing rank sound #{note}" unless sortie.any?{|f|f[:SonActif]==son}
      debut=a.index{|f|f[:PasScene]==2 && f[:PauseRecit]==0}
      raise 'No left entrance' unless debut && a[debut][:X]>=65504
      if banc==30
        raise 'Missing ship' unless a.take(debut).any?{|f|f[:FilmMer]==1}
      else
        raise 'Early exit' unless a.take(80).all?{|f|f[:PasScene]==0}
        raise 'Missing chapter' unless a.take(debut).count{|f|f[:PauseRecit]>0}.between?(199,201)
      end
      entree=a.drop(debut).take_while{|f|f[:PasScene]==2}
      fin=a.fetch(debut+entree.size)
      raise 'Wrong center' unless fin[:X]==160 && fin[:PasScene]==0
      raise 'Lost walk' unless entree.map{|f|f[:Pose]}.uniq.size>=28
      raise 'Early action' unless entree.all?{|f|f[:Coeurs]==5 && f[:AgeObjet]==0}
      puts "#{machine}: scene #{banc} right exit, transition, walk to center OK"
    end
  end
end
