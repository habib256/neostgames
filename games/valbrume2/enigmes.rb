require_relative 'etapes'
require_relative 'retour'

# Preuve des salles à énigme. Un état réunit le sol de Bram, la couleur
# solide, la place de la clé et les gemmes prises. Le parcours complet des
# états vérifie qu'une solution existe, qu'aucun état n'est sans issue et
# que ni le levier ni la pose de la clé ne peuvent être évités.
module Voyage
  module Enigme
    COULEURS={rouge:0,bleu:1}

    def self.solide?(sol,couleur)=!COULEURS.key?(sol[3]) || COULEURS[sol[3]]==couleur

    # Sols atteints depuis I avec les sols présents. Porteur : sans échelle.
    def self.voisins(plan,i,couleur,porteur)
      presents=plan.sols.each_index.select{|k|solide?(plan.sols[k],couleur)}
      a,b,y=plan.sols[i]
      a,b=a.clamp(32,287),b.clamp(32,287)
      issus=[]
      presents.each do |j|
        next if i==j
        c,d,h=plan.sols[j]
        c,d=c.clamp(32,287),d.clamp(32,287)
        next if (y-h).abs>Retour::MONTEE
        ecart=c>b ? c-b : (a>d ? a-d : (h<y ? 0 : nil))
        issus<<j if ecart && ecart<=Retour::PORTEE
      end
      # Un bord collé à la limite de l'écran ne laisse pas tomber.
      [[a,-1],[b,1]].each do |x,sens|
        next unless x.between?(33,286)
        cible=presents.filter_map do |j|
          c,d,h=plan.sols[j]
          next if h<=y
          arrivee=x+sens*Retour::MARCHE*Math.sqrt(2*(h-y)*16/3.0)
          [h,j] if arrivee.between?(c,d)
        end.min
        issus<<cible[1] if cible
      end
      unless porteur
        plan.echelles.each do |x,bas,haut|
          u,v=[bas,haut].map{|h|presents.find{|k|s=plan.sols[k];s[2]==h && x.between?(s[0],s[1])}}
          issus<<v if u==i
          issus<<u if v==i
        end
      end
      issus.compact.uniq
    end

    # Sols atteints par une clé lancée de I : le plus proche au-dessus, à
    # moins de 66 pixels, droit au-dessus de Bram ou jusqu'à 48 devant.
    def self.lancers(plan,i,couleur)
      a,b,y=plan.sols[i]
      hauts=plan.sols.each_index.select{|j|s=plan.sols[j];solide?(s,couleur) && (y-s[2]).between?(12,66)}
      ([a-3,16].max..[b+3,303].min).flat_map do |x|
        [16,-16].map do |d|
          4.times.lazy.filter_map do |k|
            u=x+d*k
            hauts.select{|j|u.between?(16,303) && u.between?(plan.sols[j][0]-3,plan.sols[j][1]+3)}.max_by{|j|plan.sols[j][2]}
          end.first
        end
      end.compact.uniq
    end

    # Un état : [sol, couleur, clé (sol ou :main), gemmes]. Chaque lien
    # porte le nom de l'action.
    def self.suites(plan,levier,etat,interdits)
      i,couleur,cle,gemmes=etat
      sur=->(x,y){plan.sols.index{|a,b,h,_|h==y && x.between?(a,b)}}
      origine=sur[*plan.butin[2]]
      porteur=cle==:main
      r=voisins(plan,i,couleur,porteur).map{|j|[:marche,[j,couleur,cle,gemmes]]}
      [0,1].each do |g|
        next if gemmes[g]==1 || g==1 && porteur && plan.coffre
        r<<[:gemme,[i,couleur,cle,gemmes|1<<g]] if sur[*plan.butin[g]]==i
      end
      r<<[:prend,[i,couleur,:main,gemmes]] if cle==i
      r<<[:pose,[i,couleur,i,gemmes]] if porteur && !interdits.include?(:pose)
      if porteur && !interdits.include?(:pose)
        lancers(plan,i,couleur).each{|j|r<<[:lance,[i,couleur,j,gemmes]]}
      end
      r<<[:rappel,[i,couleur,origine,gemmes]] if cle!=origine
      if sur[*levier]==i && !porteur && !interdits.include?(:levier)
        neuve=1-couleur
        posee=cle.is_a?(Integer) && !solide?(plan.sols[cle],neuve) ? origine : cle
        r<<[:levier,[i,neuve,posee,gemmes]]
      end
      r
    end

    def self.explore(plan,levier,interdits=[])
      sur=->(x,y){plan.sols.index{|a,b,h,_|h==y && x.between?(a,b)}}
      depart=[sur[*plan.depart],0,sur[*plan.butin[2]],0]
      porte=sur[*plan.sortie]
      but=->(e){e[0]==porte && e[2]==:main && e[3]==3}
      vus={depart=>nil}
      file=[depart]
      until file.empty?
        e=file.shift
        next if but[e]
        suites(plan,levier,e,interdits).each{|action,s|(vus[s]=[e,action];file<<s) unless vus.key?(s)}
      end
      fins=vus.keys.select(&but)
      [vus,fins]
    end

    def self.solution(plan,levier)
      vus,fins=explore(plan,levier)
      raise "#{plan.nom}: no solution" if fins.empty?
      # Tout état atteint doit encore mener à une fin.
      amont=Hash.new{|h,k|h[k]=[]}
      vus.each_key{|e|suites(plan,levier,e,[]).each{|_,s|amont[s]<<e}}
      bons=fins.to_h{|e|[e,true]}
      file=fins.dup
      until file.empty?
        amont[file.shift].each{|e|(bons[e]=true;file<<e) unless bons[e]}
      end
      perdu=vus.keys.find{|e|!bons[e]}
      raise "#{plan.nom}: dead end #{perdu}" if perdu
      %i[levier pose].each do |action|
        raise "#{plan.nom}: solved without #{action}" unless explore(plan,levier,[action])[1].empty?
      end
      suite=[]
      e=fins.first
      while vus[e]
        avant,action=vus[e]
        suite.unshift(action==:marche ? "#{e[0]}" : action.to_s)
        e=avant
      end
      [suite,vus.size]
    end

    def self.verifie
      ENIGMES.each do |k,levier|
        suite,n=solution(PLANS.fetch(k),levier)
        puts "#{PLANS[k].nom}: #{n} states, no dead end, #{suite.join(' ')}"
      end
    end
  end
end
Voyage::Enigme.verifie if __FILE__==$0
