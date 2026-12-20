# Les trois coups du couple reviennent au port puis au mariage.
require_relative '../../../../assets/valbrume/lettres'
require_relative 'compagne'

FONT.merge!(
  '"'=>[10,10,10,0,0,0,0],
  '.'=>[0,0,0,0,0,0,4], ','=>[0,0,0,0,0,4,8],
  "'"=>[4,4,8,0,0,0,0], '!'=>[4,4,4,4,4,0,4],
  '?'=>[14,17,1,2,4,0,4]
)

module Recit
  MATIN = {
    0=>"BRAM'S WINDMILL ABOVE VALBRUME.",
    23=>"EIRA RAISES HER GOLD BRACELET.",
    36=>"THREE TAPS MEAN \"I'M HERE.\"",
    58=>"I HEAR YOU, EIRA!",
    86=>"THE KING'S MEN!",
    113=>"SEIZE THE PRINCESS!",
    140=>"TIE HER UP!",
    170=>"TO THE SHIP!",
    196=>"EIRA!",
    236=>"WHY STEAL A SMITH?",
    288=>"TO FORGE AN ARMY.",
    315=>"WHAT DID WE GET?",
    345=>"TROUBLE.",
    359=>"ACROSS THE FIELDS!"
  }.freeze

  ACTES = [
    ["THE KING'S ORDERS", "TAKE EIRA TO THE ASH MINES BY SEA.", "THE GOBLIN SHIP IS AT THE QUAY."],
    ["LAND AHEAD!", "BEYOND THE MEADOW AND MOUNTAIN PASS", "GOBLINS HOLD THE OLD DWARVEN MINES."],
    ["THE WEDDING OF BRAM AND EIRA", "EIRA CAST THE KING'S IRON INTO A BELL.", "AT DUSK THEY RING IT THREE TIMES."]
  ].freeze

  # Dans les Mines, le cartouche de démarrage (1 280 octets) ne sert
  # plus. Y ranger la princesse et le cœur du prologue, avec leurs masques.
  def self.retrouvailles(f)
    t=Toile.new(32,56)
    compagne(1).l.each_with_index{|row,j|t.l[j+8]=row.reverse[6,32]}
    COEUR.each_with_index{|row,j|t.l[j][2,8]=row}
    t.export(f,true)
  end

  COEUR=%w[.ff..ff. feffffff ffffffff .ffffff. ..ffff.. ...ff...].map do |ligne|
    ligne.chars.map{|c|c=='.' ? -1 : c.hex}
  end.freeze

  # Une enluminure de 32 pixels et 256 pixels de texte sur un seul plan.
  # Le panneau occupe 1 920 octets dans le bandeau de l'acte courant.
  def self.panneau(f,acte)
    icone=Toile.new(32,40,0)
    if acte==2
      # Le battant dépasse de la lèvre sombre, sous le ruban de noces.
      icone.disque(16,30,3,12)
      icone.disque(15,30,1,14)
      icone.disque(16,10,3,13)
      icone.disque(16,10,1,0)
      [3,5,6,7,7,8,8,8,8,8,8,9,9,10,11,12,12,11].each_with_index do |r,i|
        y=12+i
        icone.r(16-r,y,2*r+1,1,11)
        icone.r(16-r,y,r+3,1,12)
        icone.r(17-r,y,r-1,1,13)
        icone.r(18-r,y,2,1,14)
        icone.r(16-r,y,2*r+1,1,i==16 ? 14 : 10) if [4,13,16,17].include?(i)
      end
      [5,17].each do |x|
        icone.disque(x+4,8,4,8)
        icone.disque(x+4,7,2,9)
      end
      icone.disque(15,9,2,14)
    else
      visage=compagne(acte==0 ? 2 : 0)
      30.times{|j|icone.l[j+5]=visage.l[j][7,32].map{|c|[0,c].max}}
    end
    lettres=Toile.new(256,40,0)
    ACTES.fetch(acte).each_with_index do |ligne,i|
      raise "Caption too long: #{ligne}" if ligne.size>40
      texte(lettres.l,128-3*ligne.size,5+11*i,ligne,1,1)
    end
    [0,39].each do |y|
      icone.r(0,y,32,1,12)
      lettres.r(0,y,256,1,1)
    end
    icone.r(0,0,1,40,12)
    icone.r(31,0,1,40,12)
    lettres.r(255,0,1,40,1)
    icone.export(f)
    lettres.l.each{|row|f.write(row.each_slice(16).map{|g|g.reduce(0){|m,b|m*2+b}}.pack('n*'))}
  end
end
