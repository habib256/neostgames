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
[''.b,'abc'.b,brut,brut[0...-1],"\0".b*(bloc+1),melange].each do |data|
  flux=NgDense.compress(data)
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
end
puts 'Dense: raw and coded slices, shared history, padding, malformed streams and TOS header OK'
