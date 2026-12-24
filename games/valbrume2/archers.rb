# Les tireurs du premier épisode gardent leurs pixels et leurs appuis.
require_relative '../valbrume/mouvements/archer'
require_relative '../../sdk/tools/dense'
require 'stringio'

module Guet
  # La peau, encres c à f, ne prend que des encres communes aux palettes :
  # 11 et 12 appartiennent aux fonds et changent d'une salle à l'autre.
  ENCRES=[0,1,8,2,3,10,1,13,14,15,7,6,13,14,15,5]
  def self.compile
    poses=Gobelin.hybride([0,1,2,3,5,6,7,8,9,10].map{|i|ArcherGobelin.new.bande(i)})
    # Seules les lignes de 2 à 44 sont occupées. Les poses partagent
    # les groupes de seize pixels. L'index zéro reste transparent.
    motifs={}
    cadres=poses.map.with_index do |t,i|
      t.l.each{|l|l.map!{|c| c<0 ? -1 : ENCRES.fetch(c)}}
      if (3..6).cover?(i)
        x=[1,5,8,10][i-3]
        t.r(x,20,3,1,7)
        if i==6
          t.fil(x+1,18,x+1,22,7)
          t.fil(x-1,20,x+3,20,7)
        end
      end
      raise 'Archer crop' unless (t.l.take(2)+t.l.drop(45)).flatten.max<0
      flux=StringIO.new(''.b)
      t.export(flux,true)
      flux.string[80,43*40].scan(/.{10}/mn).map do |g|
        g.start_with?("\xff\xff".b) ? 0 : (motifs[g] ||= 10+motifs.size*10)
      end
    end
    index=cadres.flatten.pack('n*')
    banque=motifs.keys.join
    raise 'Archer bank overflow' if banque.size>32760 || index.size!=3440
    File.write('out/archers.i',"ProfilArc equ #{banque.size}\n")
    File.binwrite('out/archers.bin',NgDense.compress(index+banque))
    File.open('out/fleches.bin','wb') do |f|
      2.times do |sens|
        t=Toile.new(16,12)
        t.membre(1,5,14,5,1,0)
        t.fil(1,5,14,5,5)
        [-1,1].each do |s|
          t.fil(0,5,4,5+2*s,7)
          t.fil(11,5,15,5+2*s,14)
        end
        t.r(0,5,5,1,7)
        t.l.each(&:reverse!) if sens==1
        t.export(f,true)
      end
    end
  end
end

Guet.compile
