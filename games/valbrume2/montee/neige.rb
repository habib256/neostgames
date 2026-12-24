# La neige gagne le pilier en cinq niveaux, un par porte franchie. Chaque
# assise de pierre porte une congère qui s'épaissit et coule. Le 68000
# applique ces passes sur place (givre.i) : une ligne de pierre, un ton,
# soixante-quatre bits. Le pilier complet de chaque niveau sert au test.
module Neige
  ASSISES=[[0,12],[12,12],[24,22]]
  # Part de pierre couverte sur chaque assise : seuil moyen, ampleur des
  # vagues, longueur des glaçons.
  FORCES={2=>[1.4,1.0,1],3=>[3.0,2.6,3],4=>[6.4,4.6,4],5=>[11.5,5.5,4]}
  BLANC=[1,2,12,3,3,10]     # jamais 7 : les dalles restent plus claires
  BLEU=[1,8,2,12,3,3]

  # Houle douce qui se referme sur les soixante-quatre crans.
  def self.houle(u,k)
    a=2*Math::PI*u/64
    (Math.sin(2*a+k*1.7)+0.8*Math.sin(3*a+k*2.9)+0.5*Math.sin(5*a+k*0.8))/2.0
  end
  # Glaçons effilés, trois crans de large, à des places fixes.
  POINTES=[[3,10,17,25,38,46,52,60],[1,8,14,31,45,50,58],[5,12,19,28,35,48,55,62]]
  def self.glacon(u,k)
    POINTES[k].each_with_index.map do |c,i|
      d=[(u-c)%64,(c-u)%64].min
      [1.0,0.45][d].to_f*[1.0,0.6,0.8][i%3]
    end.max
  end
  # Un ton par ligne : le haut de chaque congère prend le jour, le bas
  # bleuit. Une pierre blanchie ne change donc plus jamais.
  def self.ton(y)
    haut,taille=ASSISES.reverse.find{|h,_|y>=h}
    y-haut<taille*0.5 ? 1 : 2
  end
  # 0 pierre, 1 neige au jour, 2 neige à l'ombre. Une congère assez grosse
  # passe par-dessus le joint et rejoint l'assise suivante.
  def self.carte(niveau,gris)
    c=Array.new(48){[0]*64}
    return c if niveau==1
    force,ampleur,glace=FORCES[niveau]
    ASSISES.each_with_index do |(haut,taille),k|
      64.times do |u|
        tresse=u.between?(21,42)
        h=force*(taille>12 && niveau>2 ? 1.6 : 1.0)*(tresse ? 0.8 : 1.0)+ampleur*houle(u,k)+glace*glacon(u,k)
        n=[h.round,niveau>2 && h<0.5 ? 0 : 1].max
        n=n>=taille ? taille+(k==2 ? 2 : 0) : n
        n.times do |y|
          # Le creux sombre des entrelacs reste lisible jusqu'au bout.
          next if y>0 && tresse && gris[haut+y][u]<4
          c[haut+y][u]=ton(haut+y)
        end
      end
    end
    c
  end
  def self.passes(gris)
    avant=carte(1,gris)
    (2..5).map do |n|
      apres=carte(n,gris)
      # La neige ne fond jamais d'un niveau au suivant.
      apres.each_with_index{|l,y|l.each_index{|u|l[u]=1 if l[u]==0 && avant[y][u]!=0}}
      liste=48.times.flat_map do |y|
        [1,2].filter_map do |ton|
          bits=64.times.map{|u|apres[y][u]==ton && avant[y][u]!=ton ? 1 : 0}
          # Une ligne presque entière est réécrite d'un trait.
          bits=[1]*64 if apres[y].all?(ton) && bits.include?(1)
          [y,ton,bits] if bits.include?(1)
        end
      end
      avant=apres
      liste
    end
  end
  # Encre du ton T en X, Y sous la lumière du fût.
  def self.encre(ton,lumiere,x,y,seuils)
    rampe=ton==1 ? BLANC : BLEU
    n=(lumiere*1.05).clamp(0,1)*(rampe.size-1)
    i=n.floor
    i+=1 if ((n-i)-0.5)*2.2+0.5>(seuils[y&3][x&3]+0.5)/16
    rampe[[i,rampe.size-1].min]
  end
end
