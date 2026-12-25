# Mesure isolée sur le 68000 de Pack68, sans interruptions ni contention.
# Le banc compare les quatre plans à un dessin de référence produit en Ruby.
require 'tmpdir'
require 'open3'
Dir.chdir(__dir__)
VASM=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
PROBE=File.join(ENV.fetch('PACK68_HOME',File.expand_path('~/.cache/pack68')),'probe')
N=576
FOND=[0xa53c,0xc369]*2
VIDE=FOND.pack('n*')*20
BANQUES=%w[bram lignes motifs masques].map{|n|File.binread("out/#{n}.bin")}
IMAGES,LIGNES=BANQUES.take(2).map{|s|s.unpack('n*')}
MIROIR=File.binread("out/miroir.bin")
PLEINS=File.read('out/pleins.i').split.last.to_i
MOTIFS=BANQUES[2].bytes.each_slice(4).with_index.map do |plans,i|
  [i<PLEINS ? 0 : BANQUES[3].getbyte(i-PLEINS),*plans]
end

# Reconstituer des lignes de 64 pixels indépendantes de la disposition ST.
def ligne(pos,gauche)
  code=3.times.sum{|i|(LIGNES[pos+i]>>14)<<(2*i)}
  motifs=Array.new(8,[255,0,0,0,0])
  motifs[code>>3,1+(code&7)]=LIGNES[pos,1+(code&7)].map{|n| MOTIFS.fetch(n&16383)}
  motifs.transpose.map do |octets|
    octets=octets.reverse.map{|n|MIROIR.getbyte(n)} if gauche
    octets.pack('C*').unpack1('Q>')
  end
end

def reference(decalage,gauche)
  cache={}
  image=VIDE*(48*N)
  N.times do |pose|
    p=N+IMAGES[pose]/2
    haut,n=IMAGES[p,2]
    miroir=gauche && !(224..239).cover?(pose)
    IMAGES[p+2,n+1].each_with_index do |pos,y|
      rangee=cache[[pos,miroir]] ||= begin
        masque,*plans=ligne(pos,miroir)
        encre=masque ^ 0xffffffffffffffff
        5.times.flat_map do |i|
          bits=48+decalage-i*16
          4.times.map{|j| (FOND[j]&~(encre>>bits))|(plans[j]>>bits)}
        end.pack('n*')
      end
      image[(48*pose+haut+y)*160+64,40]=rangee
    end
  end
  image
end

def mesure(dir,decalage,gauche,vide=false)
  File.binwrite("#{dir}/attendu",vide ? VIDE*(48*N) : reference(decalage,gauche))
  # Contrat de tools/pack68/probe.cpp. Les variables locales sont
  # dans la réserve de pile, les banques successives commencent en $20000.
  adr=0x20000
  File.write("#{dir}/test.s",<<~ASM)
        org $10000
        include "out/pleins.i"
    #{%w[Images Lignes Motifs Masques].zip(BANQUES).map{|n,b|a=adr; adr+=b.bytesize; "#{n} equ #{a}"}.join("\n")}
    Dos         equ $ef8000
    Regard      equ Dos+4
    Pose        equ Dos+6
    DepartBram  equ Dos+12
    LignesBram  equ Dos+16
    Indice      equ Dos+18
    Debut
        move.l a1,Dos
        move.l \#$a53cc369,d0
        move.w #48*576-1,d7
    .fond
        rept 40
        move.l d0,(a1)+
        endr
        dbra d7,.fond
        move.w ##{gauche ? 1 : 0},Regard
        clr.w Indice
    .pose
        move.w Indice,d0
        move.w ##{160+decalage},d1
        moveq #44,d2
        bsr DessineBram
        add.l #160*48,Dos
        addq.w #1,Indice
        cmp.w #576,Indice
        blo .pose
        rts
    #{vide ? "DessineBram\n    rts" : '    include "bram.i"'}
  ASM
  system(VASM,'-quiet','-m68000','-Fbin','-no-opt','-o',"#{dir}/test.bin","#{dir}/test.s",exception:true)
  sortie,etat=Open3.capture2e(PROBE,"#{dir}/test.bin","#{dir}/banques","#{dir}/attendu")
  raise "Offset #{decalage}, left #{gauche}: #{sortie}" unless etat.success?
  sortie.split.first.to_i
end

Dir.mktmpdir('bram') do |dir|
  File.binwrite("#{dir}/banques",BANQUES.join)
  cout=mesure(dir,0,false,true)
  positions=ARGV.empty? ? (0..15).to_a : ARGV.map{|a|Integer(a,10)}
  abort 'Expected offsets between 0 and 15' unless positions.all?{|x|x.between?(0,15)}
  total=0
  positions.each do |x|
    droite,gauche=[false,true].map{|g|(mesure(dir,x,g)-cout)/N}
    total+=droite+gauche
    puts "x %2d: right %6d left %6d cycles (%d poses each)"%[x,droite,gauche,N]
    STDOUT.flush
  end
  puts "%d drawings match, %d cycles on average" % [2*N*positions.size,total/(2*positions.size)]
end
