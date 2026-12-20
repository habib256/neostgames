require_relative 'panorama'

# Seize encres pour l'aube. Les bracelets et la peau partagent les
# tons des blés. Le rouge des nattes reste distinct du cuivre du toit.
module Moulin
  ENCRES=[0x001,0x112,0x223,0x335,0x457,0x657,0x777,0x023,
          0x144,0x375,0x211,0x421,0x632,0x753,0x775,0x712].freeze
  SEUIL=155
  AXE=61
  SOMMET=110
  def self.paysage
    # Isoler le signal et les personnages du rouge des nuages.
    palette=ENCRES.take(15).map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
    t=Toile.new(320,200,0)
    t.l[12,166]=morceau('moulin',0,0,1744,902,320,166,palette).l
    t
  end

  def self.ouverture(x,y)
    y.between?(SOMMET,SEUIL-1) && (x-AXE)**2+[SOMMET+16-y,0].max**2<=16**2
  end

  # Les deux battants rentrent dans la pièce. Conserver l'arc en
  # pierre devant Bram tant qu'il n'a pas franchi le seuil.
  def self.porte(k)
    t=Toile.new(33,SEUIL-SOMMET)
    t.h.times do |j|
      (-16..16).each do |dx|
        next unless ouverture(AXE+dx,SOMMET+j)
        a=dx.abs
        next if a>k*4+2
        c=a==k*4+2 ? 10 : a>=k*4 ? 11 : j>40 ? 10 : 0
        if k==4
          c=1 if a<14 && j>17 && j<38
          c=10 if a>=14
          c=11 if j>40 && a<=14
          c=12 if j==44
          c=2 if j==21 && a<14
        end
        t.p(16+dx,j,c)
      end
    end
    if k==4
      t.r(3,14,7,6,0)
      t.r(4,15,5,4,11)
      t.r(5,16,3,2,13)
      t.p(6,16,14)
    end
    t.l
  end
end
