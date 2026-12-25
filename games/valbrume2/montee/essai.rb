# Pilote le prototype dans NeoST : lit l'état, tient le manche.
require_relative '../../../sdk/tools/prg'
require_relative '../../../sdk/tools/headless'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
class Essai
  PROGRAMME=NgPrg.read('out/CLIMB.PRG','out/montee.lst')
  SYM=PROGRAMME.labels
  attr_reader :durees,:base
  def initialize(m,dir)
    image="#{dir}/#{m}.st"
    FileUtils.cp('out/Montee.st',image)
    @io=NgHeadless.new(NgHeadless.command(m,'--disk',image,'--disk-ro'))
    @durees=[]
    @base,_=@io.wait_vbl(PROGRAMME,'Vertical',frames:6000,step:50)
    envoie('run 20')
  rescue StandardError
    @io&.close
    raise
  end
  def envoie(o) = @io.command(o)
  def lit(n,d=0) = @io.read(@base+SYM.fetch(n)+d)
  alias mot lit
  def signe(n,d=0) = @io.read(@base+SYM.fetch(n)+d,signed:true)
  def pose(n,v) = @io.write(@base+SYM.fetch(n),v)
  def tient(j)=(envoie("joy #{j}") if j!=@j;@j=j)
  def avance(n=1)
    n.times{envoie('run 1');@durees << mot('Duree')}
  end
  def photo(f)=envoie("shot #{f}")
  def ferme() = @io.close
end
