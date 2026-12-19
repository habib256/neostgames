# Mesure isolée sur disquette neuve : même position FAT, mêmes options,
# copie de la RAM du ST après restitution et avant tout relogement.
require 'tmpdir'
require 'open3'
Dir.chdir(__dir__)
root=File.absolute_path(ENV.fetch('NEOST_ROOT'))
asm=ENV.fetch('VASM',File.absolute_path('../../tools/bin/vasmm68k_mot'))
compare=ARGV.delete('--compare')
if compare
  ENV['PACK68_HOME'] ||= File.expand_path('~/.cache/pack68')
  require_relative 'scrolling/banques'
  require_relative '../../sdk/tools/pack68/pack'
end
noms=ARGV.empty? ? %w[NEON VALBRUME FORGES GIVRE INSIDE VIBE SPARK] : ARGV
noms.each do |nom|
  prg=File.binread("out/#{nom=='INSIDE' ? 'SHOW' : nom}.PRG")
  filtre=File.binread("out/mega/#{nom}.tbl")
  flux=File.binread("out/mega/#{nom}.LZ")
  codec=File.read("out/mega/#{nom}.codec")
  modes=[[codec,flux,filtre]]
  if compare
    autre=codec=='zx0' ? 'lz4-fastest' : 'zx0'
    data=prg
    if filtre.size>4
      prediction=predictions(nom,prg)
      raise 'Stale filter table' unless prediction.table==filtre
      data=prediction.encoder
    end
    Dir.mktmpdir do |tmp|
      info=Pack68.pack(autre,data,"#{tmp}/bloc")
      modes << [autre,File.binread("#{tmp}/bloc/data.bin",info[:packed]),filtre]
    end
  elsif filtre.size>4
    brut,rc=Open3.capture2('lz4','-q','-12','-B7','--no-frame-crc','-c',stdin_data:prg,binmode:true)
    raise 'LZ4 failed' unless rc.success?
    modes.unshift(['plain-lz4',brut[11...-4],"\0"*4])
  end
  modes.each do |mode,bloc,table|
    Dir.mktmpdir do |w|
      File.binwrite("#{w}/DATA.LZ",bloc)
      File.binwrite("#{w}/table",table)
      File.write("#{w}/mesure.i",<<~ASM)
        Fichiers dc.l 0,0,NomTest,#{bloc.size}
        Decodeurs dc.l 0,#{mode=='zx0' ? 'DeplieZX0' : 'DeplieLZ4'}
        Filtres dc.l 0,TableTest
        NomTest dc.b 92,"DATA.LZ",0
            even
        TableTest incbin "#{w}/table"
      ASM
      system(asm,'-DCOLLECTION=1','-DCONTROLE=1',"-I#{w}",'-m68000','-Ftos','-nosym','-no-opt',
             '-o',"#{w}/TEST.PRG",'scrolling/charge.s',out:File::NULL,exception:true)
      disk="#{w}/bench.st"
      system('sh','../../sdk/tools/disque.sh',disk,'BENCH',"#{w}/TEST.PRG","#{w}/DATA.LZ",exception:true)
      n=850+bloc.size/150
      system("#{root}/build/neost-headless","#{root}/roms/tos104uk.img",'--machine','st','--mem','1m',
             '--disk',disk,'--disk-ro','--frames',(n+1).to_s,'--dump-at',n.to_s,'0','1048576',"#{w}/ram",
             exception:true)
      ram=File.binread("#{w}/ram")
      pos=ram.index('CHRONO68') or raise 'Loader missing'
      addr,a,b,c,d=ram[pos+8,20].unpack('N5')
      raise "Not finished: #{nom} #{[a,b,c,d]}" unless d>0
      raise "RAM mismatch: #{nom}" unless ram[addr,prg.size]==prg
      puts "#{nom} #{mode} #{bloc.size} bytes: read #{b-a}, decode #{c-b}, filter #{d-c}, total #{d-a} frames, RAM OK"
      STDOUT.flush
    end
  end
end
