# Le même plan fournit les planches visibles et les collisions en Q12.4.
# Les trois échelles relient les paliers dans le sens de la montée.
PLANCHES=[[59,303,178], [195,303,126],[63,164,126],
          [26,101,74],[130,205,74], [148,200,22],[226,303,22]]
ECHELLES=[[268,178,126],[74,126,74],[176,74,22]]
COQUILLES=[[156,149],[48,44],[213,-14]]
File.open('out/terrain.bin','wb') do |f|
  PLANCHES.each{|a,b,y|f.write([a-3,b+3,y].map{|i|i*16}.pack('n3'))}
  f.write([0].pack('n'))
  ECHELLES.each{|e|f.write(e.map{|i|i*16}.pack('n3'))}
  f.write([0].pack('n'))
  f.write(COQUILLES.flatten.pack('n*'))
end
require_relative 'crique'

# Silhouettes de seize pixels. Un décalage sur le 68000 couvre toutes
# les abscisses, quelle que soit la pose choisie à la génération.
def motif(t,x,y,lignes)
  lignes.each_with_index do |row,j|
    row.chars.each_with_index do |c,i|
      next if c=='.'
      raise "Sprite clipped at #{x+i},#{y+j}" unless (x+i).between?(0,t.w-1) && (y+j).between?(0,t.h-1)
      t.p(x+i,y+j,c.hex)
    end
  end
end

coquilles=[]
File.open('out/coquilles.bin','wb') do |f|
  3.times do |k|
    t=Toile.new(16,12)
    motif(t,2,1,%w[....0000.... ..00677600.. .0756556570. 075f6566f570
                    065f5ff5f560 0f5ff55ff5f0 .0efffffee0. ..0deeeed0..
                    ...056650... ....0000....])
    if k==0
      t.l.each{|row|row.map!{|c|c<=0 ? c : (c>=13 ? 8 : 2)}}
    elsif k==1
      t.l.each{|row|row.map!{|c|c==7 ? 5 : c}}
    end
    coquilles << t if k<2
    if k==2
      t.r(11,0,1,5,7);t.r(9,2,5,1,7)
    end
    t.export(f,true)
  end
end

# Les trois icônes fixes se copient d'un seul bloc opaque.
File.open('out/butin.bin','wb') do |f|
  8.times do |etat|
    t=Toile.new(64,12,0)
    3.times do |i|
      coquilles[etat[i]].l.each_with_index do |row,y|
        row.each_with_index{|c,x|t.p(x+i*18,y,c) if c>=0}
      end
    end
    t.export(f)
  end
end

# Au sommet, les brasiers lointains se détachent sur le chemin du col.
class Col < Gravure
  include Littoral

  def initialize
    super(320,200,0)
    dessine(:col,0,14,320,173)
    frise(self,187,'THE ROAD TO THE DWARVEN MINES','COAST CLEARED    FIRE TO ENTER THE MINES')
    r(207,2,52,9,0)
  end
end
col=Col.new
File.open('out/vallee.bin','wb'){|f|col.export(f)}
File.open('out/etincelles.bin','wb') do |f|
  16.times do |i|
    t=Toile.new(16,24)
    t.l.replace(col.l[96,24].map{|row|row[240,16]})
    5.times{|k|t.p(1+(k*3+i/4)%7,15-(k*5+i)%16,k.even? ? 7 : 5)}
    t.r(2,11,3,5,[5,6,7,6][i/4])
    t.export(f)
  end
end
