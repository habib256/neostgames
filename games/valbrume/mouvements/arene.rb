require_relative 'catalogue'
require_relative '../animations/apply'

# L'atelier conserve seize cases par geste. Pour les deux foulées il
# montre une image sur deux, comme la première moitié de la banque ST.
groupes=ValbrumeEdits::BASICS.zip(NAIN).to_h
sources=Hybrid.dwarf(groupes.reject{|nom,_|%w[Guard Walk Run].include?(nom)})
groupes.each_with_index do |(nom,poses),i|
  cycle=poses.map.with_index do |t,k|
    pixels=ValbrumeEdits.pixels(nom,%w[Walk Run].include?(nom) ? 2*k : k)
    pixels ? Toile.new(64,48).tap{|f|f.l.replace(pixels)} : sources.fetch(nom,poses)[k]
  end
  NAIN[i]=TOUS[i]=cycle
end

def arene
  t=Toile.new(160,48,1)
  t.instance_eval do
    160.times do |x|
      44.times do |y|
        v=(x+8*(y/5%2))%16
        p(x,y,y%5==4 || v.zero? ? 1 : (y%5==0 ? 3 : 2))
      end
      u=(x-80).abs
      if u<40
        h=33-Math.sqrt(40**2-u**2).round
        r(x,h,1,44-h,3)
        r(x,h+2,1,42-h,1)
        if u<36
          r(x,h+4,1,40-h,6)
          r(x,h+6,1,38-h,7)
          r(x,26+u/5,1,18-u/5,8)
          r(x,36+u/8,1,8-u/8,9)
          r(x,h+3,1,41-h,6) if x%7<2
        end
      end
    end
    [10,39,121,150].each do |x|
      [0,2,4,3,2,2,1,0].each_with_index{|c,i|r(x+i-4,0,1,44,c)}
      [1,8,36,41].each{|y|bande(x-6,y,12,[0,4,3,2,0])}
    end
    [25,135].each do |x|
      r(x-1,21,3,13,0);r(x,22,1,10,8)
      9.times{|i|disque(x+(i/3)%2,21-i,4-i/3,11)}
      disque(x,20,3,9);r(x,17,2,5,10)
      bande(x-5,23,11,[0,9,7,0])
    end
    bande(0,44,160,[5,3,2,0])
    10.times{|i|r(i*16,44,1,3,1);p(i*16+1,45,4)}
  end
  t
end

def monde(r,k,x)
  ZONES[r][k].transform_values{|u,v,w,h|[x+u,v,w,h]}
end

def contact(a,b)
  return unless a && b
  x,y,w,h=a;u,v,l,m=b
  i=[x,u].max;j=[y,v].max
  return [(i+[x+w,u+l].min)/2,(j+[y+h,v+m].min)/2] if i<[x+w,u+l].min && j<[y+h,v+m].min
end

# Deux parades, une riposte et le coup final. Les contacts déclenchent
# la réaction du défenseur au pas suivant. Un seul choc par attaque.
def duel(fond,debug)
  images=[]
  durees=[]
  # La respiration des deux combattants est déphasée.
  8.times do |k|
    images << scene(fond,[[12,k+8,37],[15,k+5,61]],debug,nil,k)
    durees << 3
  end
  [[6,18],[7,17],[12,17],[6,15]].each_with_index do |(n,g),tour|
    choc=nil
    16.times do |k|
      sprites=[[n,k,37],[g,k,61]]
      attaquant=n==6 ? 0 : 1
      if choc && choc[1]==:body
        sprites[1-attaquant][0,2]=[tour==2 ? 8 : 20,k-choc[0]-1]
      end
      boites=sprites.map{|s|monde(*s)}
      unless choc
        [:shield,:body].each do |type|
          point=contact(boites[attaquant][:attack],boites[1-attaquant][type])
          if point
            choc=[k,type,point]
            break
          end
        end
      end
      images << scene(fond,sprites,debug,choc,k)
      # Préparation, accélération vers la cible, arrêt du fer puis relâchement.
      rythme=[2,2,3,3,3,2,2,1,1,1,2,2,2,3,3,3]
      durees << (choc && k==choc[0] ? (tour<2 ? 3 : 4) : rythme[k])
    end
    raise 'Unexpected contact' unless choc && choc[1]==(tour<2 ? :shield : :body)
    case tour
    when 1
      8.times do |k|
        images << scene(fond,[[12,k,37],[15,k,61]],debug,nil,k)
        durees << 2
      end
    when 2
      # Terminer l'amorti avant la contre-attaque, sans sauter la remontée.
      8.times do |k|
        images << scene(fond,[[8,[15-choc[0]+k,15].min,37],[15,k,61]],debug,nil,k)
        durees << (k<4 ? 2 : 3)
      end
    when 3
      16.times do |k|
        i=[15-choc[0]+k,15].min
        images << scene(fond,[[12,k,37],[20,i,61]],debug,nil,k)
        durees << (k<8 ? 2 : 3)
      end
      # Reprise d'appui du gobelin pour fermer la boucle.
      [7,6,5,4,3,2,1,0].each_with_index do |i,k|
        images << scene(fond,[[12,k,37],[20,i,61]],debug,nil,k)
        durees << [3,3,2,2,2,2,3,3][k]
      end
    end
  end
  raise 'Invalid timeline' unless images.size==112 && durees.size==112
  File.binwrite('out/rythme.dat',durees.pack('C*')) unless debug
  images
end

def scene(fond,sprites,debug,choc,k)
  t=Toile.new(160,48)
  t.l.replace(fond.l.map(&:dup))
  sprites.each do |r,i,x|
    t.r(x+(r<15 ? 14 : 19),43,30,1,0)
    TOUS[r][i].l.each_with_index{|l,y|l.each_with_index{|c,j|t.p(x+j,y,c) if c>=0}}
  end
  if choc && k-choc[0]<5
    x,y=choc[2]
    age=k-choc[0]
    # Les éclats se séparent selon des arcs de longueurs différentes.
    [[-4,-2],[2,-4],[4,-1],[3,2],[-2,3],[-1,-3]].each do |dx,dy|
      u=x+dx*(age+1);v=y+dy*(age+1)+age*age/2
      t.fil(u-dx/2,v-dy/2,u,v,[10,9,9,8,7][age])
    end
    t.disque(x,y,2-age,10) if age<2
  end
  if debug
    sprites.each do |s|
      monde(*s).each do |type,(x,y,w,h)|
        c={body:5,attack:11,shield:14}.fetch(type)
        [x,x+w-1].each{|i|t.r(i,y,1,h,c)}
        [y,y+h-1].each{|j|t.r(x,j,w,1,c)}
      end
    end
  end
  t
end
