require_relative 'sample'
require 'open3'

# Comparaisons avec des octets indépendants du producteur, sans ROM ni VASM.
tool = ARGV.empty? ? NGTOOL : File.absolute_path(ARGV.fetch(0))
version = '1.0.0'
out,status = Open3.capture2(tool,'--version')
raise 'Wrong NGTool version' unless status.success? && out.strip=="NGTool #{version}"
Dir.mktmpdir do |w|
  Dir.chdir(w) do
    check = lambda do |expected,*args|
      system(tool,*args,'-o','result',out:File::NULL,exception:true)
      raise "Incompatible #{args.first}" unless File.binread('result')==expected
    end
    # Une ligne de noir opaque suivie d'un pixel transparent en position 15.
    File.binwrite('sprite.png',indexed_png([[0]*15+[-1]]))
    phases = 16.times.map do |shift|
      bits = 0xfffe0000>>shift
      [~(bits>>16),0,0,0,0,~bits,0,0,0,0].pack('n*')
    end.join
    anim = ['NGA1',1,16,1,7,0,16,0,20].pack('a4n5CCN')+phases
    check.call(anim,'anim','sprite.png','--frame','16x1','--pivot','7,0')
    File.binwrite('actor.nga',anim)
    check.call(['NGD1',1,0,0,0,15,1].pack('a4n*'),'bounds','actor.nga')
    File.binwrite('move',"0 2 7 -3 2\n")
    check.call(['NGS1',1,0,0,2,7,-3,2].pack('a4n*'),'sequence','move','--anim','actor.nga')
    File.binwrite('effect',"2 513 9 15\n")
    check.call(['NGF1',1,0,2,513,9,15].pack('a4n4CC'),'fx','effect')
    File.binwrite('in.wav',wav([0,128,255,128].pack('C*')))
    check.call(['NGP1',1,0,6258,4,-128,0,127,0].pack('a4CCnNc*'),'sample','in.wav','--rate','6258')
    File.binwrite('line','ABC')
    bank = ['NGB1',1,40,'LINE',36,3].pack('a4N2a16N2')+"ABC\0"
    check.call(bank,'bank','LINE=line')
    File.binwrite('TEST.NGB',bank)
    list = "TEST LINE RAW 1\n"
    File.binwrite('list',list)
    File.binwrite('scene',"dialogue 1 LINE\nwait 1\n")
    check.call(['NGC1',Zlib.crc32(list),1,2,1,2,1,0,0,0,8,1,0,0,0].pack('a4N2n*'),
               'cutscene','scene','--manifest','list','--scene','1')
    File.binwrite('actor.nga',anim.sub('NGA1','NGA2'))
    raise 'Unknown version accepted' if system(tool,'bounds','actor.nga','-o','result',out:File::NULL,err:File::NULL)
  end
end
puts "NGTool #{version}: 7 binary formats and unknown version rejection OK"
