require 'open3'
require_relative '../../sdk/tools/prg'
require_relative '../../sdk/tools/headless'

# Les adresses de MER ne sont valides que pendant le premier acte.
class SondeMer
  SYM=NgPrg.read("#{__dir__}/out/MER.PRG","#{__dir__}/out/mer.lst").labels

  def self.demarrage(m)
    NgHeadless.with_disk('out/Beyond.st') do |image,dir|
      cmd=NgHeadless.command(m,'--disk',image,'--disk-ro')
      etat=File.join(dir,'boot')
      trace,log,rc=Open3.capture3(*cmd,'--frames',m=='st' ? '3800' : '4300',
        '--probe-every','100','--probe','v=70:4','--save-state',etat)
      raise log unless rc.success? && !log.include?('halted')
      vbl=trace.lines.grep(/^probe frame=/).last&.[](/v=0x(\h+)/,1)
      raise "Boot failed on #{m}" unless vbl
      base=vbl.hex-SYM.fetch('Vertical')
      raise "Invalid VBL on #{m}" unless base.between?(0x800,0x32400)
      yield cmd,base,etat
    end
  end

  def initialize(cmd,base,etat)
    @base=base
    @io=NgHeadless.new([*cmd,'--load-state',etat])
  end

  def envoie(ordre) = @io.command(ordre).split.last
  def adresse(nom,d=0) = (@base+SYM.fetch(nom)+d).to_s(16)
  def mot(nom,d=0) = @io.read(@base+SYM.fetch(nom)+d)
  def signe(nom,d=0) = @io.read(@base+SYM.fetch(nom)+d,signed:true)
  def pose(nom,n,d=0) = @io.write(@base+SYM.fetch(nom)+d,n)
end

# Dérouler les essais de combat une trame à la fois sur les deux machines.
class EssaiSalle < SondeMer
  def self.teste
    travaux=ENV.fetch('MACHINES','st ste').split.map do |m|
      fork do
        demarrage(m){|cmd,base,etat|new(cmd,base,etat,m).joue}
      end
    end
    abort "#{name} test failed" unless travaux.map{|pid|Process.wait2(pid)[1].success?}.all?
  end

  def initialize(cmd,base,etat,machine)
    super(cmd,base,etat)
    @machine=machine
    @pages=[]
  end

  def avance(n=1)
    n.times do
      envoie('run 1')
      @pages << @io.read(@base+SYM.fetch('Face'),4)
    end
  end

  def attend(texte,max=200)
    max.times{return if yield; avance}
    verifie("timeout, #{texte}",false)
  end

  def cadence(texte)
    durees=@pages.chunk_while{|a,b|a==b}.map(&:size)[1..-2]
    verifie("frame pacing #{texte} #{durees.tally}",durees.all?{|d|d==2})
    @pages.clear
  end
end
