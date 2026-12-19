# Rechercher les lignes opaques du dos dans les captures. Le bras avant
# peut être masqué par la rondache. L'altitude du plongeon est inconnue.
def position(image,t,rgb)
  lignes=[]
  t.l.each_with_index do |l,y|
    x=0
    while x<28
      if l[x]<0
        x+=1
        next
      end
      debut=x
      x+=1 while x<28 && l[x]>=0
      lignes << [y*960+debut*3,l[debut...x].map{|i|rgb[i]}.join] if x-debut>=4
    end
  end
  lignes.sort_by!{|i,b|-b.size}
  origine,cle=lignes.shift
  i=0
  while i=image.index(cle,i)
    base=i-origine
    if base>=0 && base%3==0 && lignes.all?{|offset,b|image[base+offset,b.size]==b}
      return [base%960/3+29,122-base/960]
    end
    i+=1
  end
  nil
end
