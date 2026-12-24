# Pilote le prototype dans NeoST : lit l'état, tient le manche.
require 'open3'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
class Essai
  TAILLES=File.binread('out/CLIMB.PRG',8,2).unpack('N2')
  SYM=File.read('out/montee.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h{|n,s,a|[n,a.hex+TAILLES.take(s.to_i).sum]}
  attr_reader :durees,:base
  def initialize(m,dir)
    image="#{dir}/#{m}.st"
    FileUtils.cp('out/Montee.st',image)
    @io=IO.popen(["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",'--machine',m,'--mem','1m',
      '--disk',image,'--disk-ro','--server'],'r+',err:File::NULL)
    @durees=[]
    # Attendre le programme : la VBL pointe alors hors de la ROM.
    v=nil
    120.times do
      envoie('run 50')
      v=envoie('peek 70 4').split.last.hex
      break if v<0xe00000 && v>0x8000
    end
    raise 'Program did not start' unless v<0xe00000
    @base=v-SYM.fetch('Vertical')
    envoie('run 20')
  end
  def envoie(o)
    @io.puts(o);r=@io.gets
    raise "#{o}: #{r}" unless r&.start_with?('ok')
    r
  end
  def mot(n)=envoie("peek #{(@base+SYM.fetch(n)).to_s(16)} 2").split.last.hex
  def lit(n,d=0)=envoie("peek #{(@base+SYM.fetch(n)+d).to_s(16)} 2").split.last.hex
  def signe(n,d=0)=lit(n,d).then{|v|v>32767 ? v-65536 : v}
  def pose(n,v)=envoie("poke #{(@base+SYM.fetch(n)).to_s(16)} #{'%04x'%(v&65535)}")
  def tient(j)=(envoie("joy #{j}") if j!=@j;@j=j)
  def avance(n=1)
    n.times{envoie('run 1');@durees << mot('Duree')}
  end
  def photo(f)=envoie("shot #{f}")
  def ferme() = @io.close
end
