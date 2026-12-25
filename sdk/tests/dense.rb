# Format de construction réservé aux programmes TOS du lecteur autonome.
# Un bloc brut peut servir de dictionnaire au bloc comprimé qui suit.
require_relative '../tools/dense'
require_relative '../tools/pack'

rng=Random.new(68000)
bloc=NgDense::BLOCK
brut=rng.bytes(bloc)
melange=brut+rng.bytes(2*bloc)+brut+('a'*bloc)+rng.bytes(71)
def refuse(s)
  NgDense.unpack(s)
rescue RuntimeError
  return
else
  raise 'Invalid dense stream accepted'
end
[''.b,'abc'.b,'école'*17,brut,brut[0...-1],"\0".b*(bloc+1),melange].each do |data|
  flux=NgDense.compress(data)
  data=data.b
  raise 'Dense round trip failed' unless NgDense.unpack(flux)==data
  n=(data.size+bloc-1)/bloc
  raise 'Dense expansion' if flux.size>data.size+data.size%2+2*n+2
  raise 'Unaligned stream' unless flux.size.even?
  raise 'Raw flag missing' if data==brut && flux.unpack1('n')!=0x8000+bloc
  refuse(flux[0...-1])
  refuse(flux+"\0\0")
  next unless data==melange
  raise 'Missing dictionary reference' unless flux.size<4*bloc
  pos=3*(bloc+2)
  raise 'Expected a coded block' unless flux.unpack1('n',offset:pos)==bloc
  refuse(flux[0,pos+159])
  refuse(flux.dup.tap{|s|s.setbyte(pos+2,0xff)})
  refuse(flux.dup.tap{|s|s[pos+2,160]="\0"*160})
  refuse(flux[0...-6])
end
refuse([0x8000,0].pack('n*'))
refuse([0x8001,0x4142,0].pack('n*'))
refuse([16385,0].pack('n*'))

# Alphabet réduit, beaucoup de correspondances pour chaque préfixe.
# Vérifier aussi la coexistence des tranches brutes et codées.
data=brut+Array.new(bloc){rng.rand(4)}.pack('C*')+rng.bytes(97)
court=NgDense.compress(data)
long=NgDense.compress(data,deep:true)
raise 'Deep search regression' unless long.size<court.size && NgDense.unpack(long)==data

# Vérifier l'entête de l'exécutable et le contrat de mémoire du chargeur.
Dir.mktmpdir do |w|
  src=File.join(w,'SOURCE.PRG')
  cible=File.join(w,'JEU.PRG')
  outil=File.expand_path('../tools/pack.rb',__dir__)
  original=brut*2+('abcd'*8192)
  [[32768,'--dense'],[32768,'--dense-deep'],[8192,'--dense-deep']].each do |bss,mode|
    File.binwrite(src,[0x601a,original.size,0,bss,0,0,1,0].pack('nN6n')+original+"\0"*4)
    _,err,status=Open3.capture3(RbConfig.ruby,outil,ENV.fetch('VASM','vasmm68k_mot'),src,cible,mode)
    if bss==8192
      raise 'Small BSS accepted' if status.success? || !err.include?('Unsafe dense margin')
      next
    end
    raise err unless status.success?
    jeu=File.binread(cible)
    magic,t,d,b,s,_,opt,abs=jeu.unpack('nN6n')
    raise 'Dense header mismatch' unless [magic,d,s,opt,abs]==[0x601a,0,0,1,0] &&
      jeu.size==t+32 && t+b==original.size+bss && jeu.end_with?("\0"*4)
  end
  # Choix sur le PRG complet, y compris le cas où l'original est le
  # plus petit. La taille des secteurs ne doit ajouter aucun bourrage.
  pack=lambda do |data,bss,*options|
    raw=[0x601a,0,data.size,bss,0,0,1,0].pack('nN6n')+data+"\0"*4
    File.binwrite(src,raw)
    log,err,ok=Open3.capture3(RbConfig.ruby,outil,ENV.fetch('VASM','vasmm68k_mot'),src,cible,*options)
    raise err unless ok.success?
    prg=File.binread(cible)
    raise 'Unexpected RAM or flags' unless prg.unpack('@2N3').sum==data.size+bss && prg.unpack1('@22N')==1
    [log,prg,raw]
  end
  random=Random.new(68000)
  noise=random.bytes(8192)
  log,prg,raw=pack.call(noise,32768,'--best')
  raise 'Expanded executable' unless log.include?('Selected codec: raw') && prg==raw
  log,prg,raw=pack.call("abcd"*2048,1024,'--best')
  raise 'Unsafe BSS candidate' unless prg==raw && !log.include?('Filter ')
  small=Array.new(8192){random.rand(6)}.pack('C*')
  log,prg=pack.call(small,32768,'--best')
  raise 'Missing Dense winner' unless log.include?('Selected codec: dense-deep') &&
    prg.size==log.scan(/^Filter \S+ \S+: (\d+)/).flatten.map(&:to_i).min
  sequence=Array.new(4096){|n|n*129}.pack('n*')
  log,compact=pack.call(sequence,8192,'--best')
  raise 'Bad low-memory choice' if log.include?('dense') || !log.include?("Selected codec: optimal\n")
  log,quick=pack.call(sequence,8192,'--best','--sector=512')
  raise 'Expected fast reader in the same sector' unless log.include?('Selected codec: optimal-fast') &&
    compact.size<quick.size && quick.size<512 && quick==pack.call(sequence,8192,'--best','--fast-raid')[1]
end
puts 'Dense: raw and coded slices, shared history, padding, malformed streams and TOS header OK'
