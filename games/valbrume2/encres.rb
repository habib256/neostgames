# Choisit les encres des dix-neuf salles d'après leurs illustrations.
#   ruby encres.rb            affiche les palettes et l'écart moyen
#   ruby encres.rb ecrit      les reporte dans paysage.rb
# À relancer seulement quand une image change : la construction du jeu lit
# les palettes notées dans paysage.rb et n'en dépend pas.
require_relative 'paysage'

module Encres
  # Noir, or, cuir et rouge sont communs à Bram, au butin et aux interfaces.
  # L'acier de Bram (2, 3, 8, 10) suit la lumière de la salle, sans excès.
  LIBRES=[4,9,11,12]
  ACIER={2=>'224',3=>'436',8=>'113',10=>'567'}
  ECART=1
  # Palettes arrêtées à l'œil. La jungle y garde ses verts francs.
  MAIN={2=>%w[000 102 234 446 045 763 776 777 122 231 567 356 452 312 521 732]}
  TOUTES=512.times.map{|n|[n>>6,n>>3&7,n&7]}

  def self.cout(a,b)
    r,v,z=3.times.map{|i|a[i]-b[i]*255.0/7}
    3*r*r+5*v*v+2*z*z+(r+2*v+z)**2/4
  end

  # Regrouper les teintes voisines. Les petites zones vives comptent plus
  # que leur surface, sinon une fenêtre allumée ou l'herbe disparaît.
  def self.teintes(flux)
    flux.bytes.each_slice(3).group_by{|p|p.map{|c|c/14}}.map do |_,l|
      m=l.transpose.map{|c|c.sum.fdiv(l.size)}
      [m,l.size**0.8*(1+(m.max-m.min)/160)]
    end
  end

  def self.choisis(flux,depart,main=nil)
    encres=depart.map{|s|s.chars.map(&:to_i)}
    points=teintes(flux)
    table=TOUTES.to_h{|e|[e,points.map{|m,_|cout(m,e)}]}
    poids=points.map(&:last)
    total=->(l){points.each_index.sum{|i|poids[i]*l.map{|e|table[e][i]}.min}}
    bilan=->(l){total.(l[1..].map{|s|s.chars.map(&:to_i)})/poids.sum}
    return [main,bilan.(main),bilan.(depart)] if main
    ACIER.each{|i,s|encres[i]=s.chars.map(&:to_i)}
    8.times do
      avant=encres.map(&:dup)
      (LIBRES+ACIER.keys).each do |i|
        autres=(1..15).reject{|j|j==i}.map{|j|table[encres[j]]}
        reste=points.each_index.map{|n|autres.map{|t|t[n]}.min}
        choix=TOUTES
        if (base=ACIER[i])
          b=base.chars.map(&:to_i)
          choix=choix.select do |e|
            # Garder l'ordre des ombres : 8, 2, 3 puis 10.
            clair=e[0]+2*e[1]+e[2]
            voulu=b[0]+2*b[1]+b[2]
            e.zip(b).all?{|x,y|(x-y).abs<=ECART} && (clair-voulu).abs<=2
          end
        end
        encres[i]=choix.min_by do |e|
          t=table[e]
          reste.each_index.sum{|n|poids[n]*(t[n]<reste[n] ? t[n] : reste[n])}
        end
      end
      break if encres==avant
    end
    [encres.map(&:join),bilan.(encres.map(&:join)),bilan.(depart)]
  end

  def self.toutes
    fonds=Paysage.source('littoral',3,3)+Paysage.source('souterrains',2,5)
    lots=fonds.each_with_index.map do |flux,k|
      lit,ecrit=IO.pipe
      fork{lit.close;ecrit.write(Marshal.dump(choisis(flux,Paysage::SALLES[k],MAIN[k])));ecrit.close;exit!(0)}
      ecrit.close
      lit
    end
    lots.map{|io|Marshal.load(io.read)}
  end
end

if $0==__FILE__
  Dir.chdir(__dir__)
  salles=Encres.toutes
  salles.each_with_index{|(e,apres,avant),k|puts "#{k+1} #{e.join(' ')}  #{avant.round} -> #{apres.round}"}
  if ARGV[0]=='ecrit'
    source=File.read('paysage.rb')
    debut=source.index('  SALLES=[')
    tete,corps=source[0...debut],source[debut..]
    n=-1
    corps=corps.gsub(/%w\[(?:\d{3} ){15}\d{3}\]/){"%w[#{salles[n+=1][0].join(' ')}]"}
    raise 'Bad room count' unless n==18
    File.write('paysage.rb',tete+corps)
  end
end
