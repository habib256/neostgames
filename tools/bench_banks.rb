# Relire les blocs autonomes des archives construites, sans toucher aux jeux.
require_relative '../sdk/benchmarks/banks'

def archive(bytes,signature)
  raise 'Unexpected archive' unless bytes.start_with?(signature)
  pos = 512
  total,extra = bytes.unpack('@116N2')
  raise 'Expected a single batch' unless extra.zero?
  streams = bytes.unpack('@4N28').each_slice(2).filter_map do |length,checksum|
    next if length.zero?
    data = bytes.byteslice(pos,length)
    pos += length
    sum = data.each_byte.reduce(0){|s,b|(((s<<1)|(s>>31))+b)&0xffffffff}
    raise 'Invalid block checksum' unless sum==checksum
    data
  end
  raise 'Unexpected archive index' unless pos==512+total
  [streams,(pos+511)/512*512]
end

root = ARGV.empty? ? File.expand_path('../games/valbrume/out',__dir__) : File.expand_path(ARGV.fetch(0))
port = File.binread("#{root}/PORT.PAK")
main,offset = archive(port,port.start_with?('VBPC','VBPB') ? port[0,4] : 'VBPA')
phare = port.unpack('n10',offset:offset).each_slice(2).map{|start,n|port.byteslice(offset+start,n)}
mar = File.binread("#{root}/marees.dat")
raise 'Stale district bank' unless port.end_with?(mar)
pos = 0
districts = File.read("#{root}/marees.i").split('PlansBalade').first.scan(/dc\.w (\d+)/).flatten.map do |size|
  n = Integer(size)
  data = mar.byteslice(pos,n)
  pos += n+n%2
  data
end
raise 'Expected six districts' unless districts.size==6
valley = File.binread("#{root}/continent/VAL.PAK")
val,_ = archive(valley,valley.start_with?('VBV2') ? 'VBV2' : 'VBVA')
groups = {'Port'=>main,'Lighthouse'=>phare,'Districts'=>districts,'Val'=>val}
# Entête ou index, alignement par bloc et alignement final du lot.
layouts = {'Port'=>[512,1,512],'Lighthouse'=>[20,1,512],
           'Districts'=>[0,2,512],'Val'=>[512,1,512]}
if ENV['BATCH']
  name = ENV.fetch('BATCH')
  if name=='Market'
    groups[name]=[districts.first]
    layouts[name]=[0,2,2]
  end
  abort "BATCH expects one of #{groups.keys.join(', ')}" unless groups.key?(name)
  groups = {name=>groups.fetch(name)}
end
# Rejouer le même parseur de référence même si le jeu a déjà basculé
# sur les flux optimaux. Conserver les transformations propres au jeu.
if ENV['REFERENCE']=='1'
  groups.transform_values! do |streams|
    streams.map{|s|RaidPack.compresse(RaidPack.verifie(s),lazy:true,depth:256)}
  end
end
NgBankBench.run(groups,layouts:layouts)
