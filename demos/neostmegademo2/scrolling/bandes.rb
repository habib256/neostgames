# Copie d'une bande circulaire précalculée sur 16 phases. D0.W contient
# la position en pixels. Les deux scènes fournissent Dos et Image<nom>.
# Détruit D0-D5/D7 et A0-A3. Cinq transferts de 32 octets par ligne.
module Bandes
  def self.ecrit(f,nom,w,h,y)
    raise 'Invalid scrolling strip' unless [128,256].include?(w) && h>0 && y>=0 && y+h<=200
    f.puts nom,"    move.l Dos,a0","    lea #{y*160}(a0),a0",
      "    lea Image#{nom},a1","    move.w d0,d1","    and.w #15,d1","    mulu ##{w*h/2},d1",
      "    adda.l d1,a1","    lsr.w #3,d0","    and.w ##{w/8-2},d0","    lea Table#{nom}(pc),a2",
      "    move.w 0(a2,d0.w),d0","    moveq ##{h-1},d7","    jmp 0(a2,d0.w)"
    f.puts "Table#{nom} dc.w "+(w/16).times.map{|i|"#{nom}#{i}-Table#{nom}"}.join(',')
    (w/16).times do |i|
      f.puts "#{nom}#{i}"
      # Les cinq blocs de 32 octets emploient MOVEM sauf au raccord.
      5.times do |bloc|
        offset=(i*8+bloc*32)%(w/2)
        if offset+32<=w/2
          f.puts "    movem.l #{offset}(a1),d0-d5/a2-a3","    movem.l d0-d5/a2-a3,#{bloc*32}(a0)"
        else
          8.times{|j|f.puts "    move.l #{(offset+j*4)%(w/2)}(a1),#{bloc*32+j*4}(a0)"}
        end
      end
      f.puts "    lea 160(a0),a0"
      f.puts "    lea #{w/2}(a1),a1","    dbra d7,#{nom}#{i}",'    rts'
    end
  end
end
