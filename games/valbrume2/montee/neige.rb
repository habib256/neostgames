# La neige gagne le pilier en cinq niveaux, un par porte franchie. Chaque
# assise de pierre porte une congère qui s'épaissit et coule. Le 68000
# applique ces passes sur place (givre.i) : une ligne de pierre, un ton,
# soixante-quatre bits. Le pilier complet de chaque niveau sert au test.
module Neige
  ASSISES=[[0,12],[12,12],[24,22]]
  # Part de pierre couverte sur chaque assise : seuil moyen, ampleur des
  # vagues, longueur des glaçons.
  FORCES={2=>[1.4,1.0,1],3=>[3.0,2.6,3],4=>[4.4,2.4,3],5=>[6.5,2.2,3]}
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
  # 0 pierre, 1 neige au jour, 2 neige à l'ombre. Sur les entrelacs,
  # faire une corniche d'un seul tenant. Évider chaque pixel sombre
  # séparément faisait scintiller les runes pendant la rotation.
  def self.carte(niveau)
    c=Array.new(48){[0]*64}
    return c if niveau==1
    force,ampleur,glace=FORCES[niveau]
    ASSISES.each_with_index do |(haut,taille),k|
      64.times do |u|
        h=force*(taille>12 ? 1.6 : 1.0)+ampleur*houle(u,k)+glace*glacon(u,k)
        # Laisser le joint inférieur de chaque assise et la gravure.
        # La tranche de pierre à gauche et à droite du relief sert de rive.
        bord=[(u-31.5).abs-9,0].max
        h*=0.22+0.78*[bord/4,1].min
        n=h.round.clamp(1,taille-2)
        n.times{|y|c[haut+y][u]=ton(haut+y)}
      end
    end
    c
  end
  def self.passes
    avant=carte(1)
    (2..5).map do |n|
      apres=carte(n)
      # La neige ne fond jamais d'un niveau au suivant.
      apres.each_with_index{|l,y|l.each_index{|u|l[u]=avant[y][u] if l[u]==0}}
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
