require_relative 'etapes'

# Temps de retour vers la porte depuis chaque plateforme. Un chemin le plus
# court relie les extrémités des sols, les échelles et la porte. Le jeu ajoute
# la distance jusqu'à la meilleure issue, à raison d'un pas par pixel.
module Voyage
  module Retour
    MARCHE=1.5                  # pixels par pas de 20 ms, sans sprint
    MARGE=1.4
    REACTION=40
    SAUT=36.0                   # vol complet à hauteur égale
    MONTEE=26                   # sous le sommet de 30 pixels
    PORTEE=54                   # portée d'un saut marché

    def self.chemins(plan)
      sols=plan.sols.map{|a,b,y,_|[a.clamp(32,287),b.clamp(32,287),y]}
      points=sols.each_with_index.flat_map{|(a,b,_),i|[[i,a],[i,b]]}
      liens=Hash.new{|h,k|h[k]=[]}
      sur=->(x,y){sols.index{|a,b,h|h==y && x.between?(a,b)} or raise "#{plan.nom}: no ground #{x},#{y}"}
      relie=lambda do |u,v,cout|
        points|=[u,v]
        liens[u]<<[v,cout]
      end
      plan.echelles.each do |x,bas,haut|
        u,v=[sur[x,bas],x],[sur[x,haut],x]
        relie[u,v,bas-haut]
        relie[v,u,bas-haut]
      end
      sols.each_with_index do |(a,b,y),i|
        sols.each_with_index do |(c,d,h),j|
          next if i==j
          # Saut vers une planche voisine, éventuellement un peu plus haute.
          if y-h<=MONTEE && h-y<=MONTEE
            if c>b && c-b<=PORTEE
              relie[[i,b],[j,c],SAUT]
            elsif a>d && a-d<=PORTEE
              relie[[i,a],[j,d],SAUT]
            elsif h<y && c<=b && d>=a
              [[a,c].max,[b,d].min].each{|x|relie[[i,x],[j,x],SAUT]}
            end
          end
        end
        # Quitter un bord en marchant et tomber sur la première planche.
        [[a,-1],[b,1]].each do |x,sens|
          cible=sols.each_with_index.filter_map do |(c,d,h),j|
            next if h<=y
            t=Math.sqrt(2*(h-y)*16/3.0)
            arrivee=x+sens*MARCHE*t
            [h,j,t,arrivee.round] if arrivee.between?(c,d) && arrivee.between?(32,287)
          end.min
          relie[[i,x],[cible[1],cible[3]],cible[2]] if cible
        end
      end
      # Un ressort mène à tout sol au-dessus, jusqu'à trente pixels de côté.
      if (rx,ry,bond=RESSORTS[PLANS.index(plan)])
        i=sur[rx,ry]
        sols.each_with_index do |(c,d,h),j|
          x=rx.clamp(c,d)
          relie[[i,rx],[j,x],70.0] if (ry-h).between?(1,bond-6) && (x-rx).abs<=30
        end
      end
      porte=[sur[*plan.sortie],plan.sortie[0]]
      points|=[porte]
      points.each do |u|
        points.each{|v|liens[u]<<[v,(u[1]-v[1]).abs/MARCHE] if u[0]==v[0] && u!=v}
      end
      # Partir de la porte et remonter les liens, sans file de priorité.
      temps=Hash.new(Float::INFINITY)
      temps[porte]=0.0
      loop do
        change=false
        points.each do |u|
          t=liens[u].map{|v,c|temps[v]+c}.min || Float::INFINITY
          (temps[u]=t; change=true) if t<temps[u]-1e-6
        end
        break unless change
      end
      [sols,points,temps]
    end

    # Une seule issue par sol, celle qui donne le plus court trajet moyen.
    # Les autres positions gagnent un peu de temps, elles n'en perdent jamais.
    def self.table(plan)
      sols,points,temps=chemins(plan)
      sols.each_with_index.map do |(a,b,_),i|
        x,t=points.select{|j,_|j==i}.map{|p|[p[1],temps[p]]}.
          min_by{|px,pt|pt+(a..b).sum{|q|(q-px).abs}/(b-a+1)/MARCHE}
        raise "#{plan.nom}: no way out of ground #{i}" unless t.finite?
        pas=((t*MARGE+REACTION)/4).ceil
        raise "#{plan.nom}: return too long #{pas*4}" unless pas.between?(1,249)
        [x/2,pas]
      end
    end

    def self.compile
      File.open('out/retour.i','w') do |f|
        f.puts 'DepartsRetour'
        PLANS.each{|p|f.puts "    dc.b #{p.sols.size}"}
        f.puts '    even','TempsRetour'
        PLANS.each{|p|f.puts "    dc.b #{table(p).flatten.join(',')} ; #{p.nom}"}
        f.puts '    even'
      end
    end
  end
end

Voyage::Retour.compile if File.directory?('out')
