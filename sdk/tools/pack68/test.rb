require_relative 'bench'
# Données impaires, plage uniforme et octets de poids fort.
sample=(0..255).to_a.pack('C*')*5+"\0"*2001
Pack68.compare('sample',sample,Pack68::CODECS+['auto'])
Dir.mktmpdir do |dir|
  # Deux adresses à reloger, dont une avec saut étendu de 254.
  text=sample.byteslice(0,3200)
  text[4,4]=[18].pack('N')
  text[264,4]=[700].pack('N')
  prg=[0x601a,text.size,0,4096,0,0,0,0].pack('nN6n')+text+[4,1,6,0].pack('NCCC')
  expected=Pack68.image(prg)
  raise 'Relocation' unless [4,264].map{|i| expected[i,4].unpack1('N')}==[65554,66236]
  source="#{dir}/input.prg"
  File.binwrite(source,prg)
  %w[auto lz4 deflate zx0 strinkler].each do |codec|
    puts JSON.generate(Pack68.prg(codec,source,"#{dir}/#{codec}.prg").merge(prg:codec))
  end
  bundle="#{dir}/bank"
  info=Pack68.pack('arj7',sample,bundle)
  data=File.binread("#{bundle}/data.bin")
  raise 'Missing padding' unless data.size==info[:packed]+8 && data.end_with?("\0"*8)
  # Le cache contient exactement le flux envoyé au chargeur. Un hit ne
  # réécrit pas le bloc. Modifier ensuite chaque entrée indépendamment.
  path="#{dir}/sample.LZ"
  stream=Pack68.cached_stream('zx0',sample,path)
  sizes=Pack68.pack('zx0',sample,"#{dir}/reference")
  raise 'Cached stream padding' unless stream.size==sizes[:packed] &&
    File.binread("#{dir}/reference/data.bin")==stream+"\0"*8
  File.utime(0,0,path)
  raise 'Cache miss' unless Pack68.cached_stream('zx0',sample,path)==stream && File.mtime(path).to_i.zero?
  File.binwrite(path,stream.reverse)
  raise 'Stale stream' unless Pack68.cached_stream('zx0',sample,path)==stream && File.binread(path)==stream
  reversed=Pack68.cached_stream('zx0',sample.reverse,path)
  raise 'Stale input' if reversed==stream
  raise 'Stale codec' if Pack68.cached_stream('lz4-normal',sample.reverse,path)==reversed
  text='école'*80
  raise 'Invalid input byte count' unless Pack68.pack('zx0',text).fetch(:original)==text.bytesize
  File.binwrite("#{dir}/wrong",sample.reverse)
  raise 'Mismatch accepted' if system("#{Pack68::HOME}/probe","#{bundle}/decode.bin",
    "#{bundle}/data.bin","#{dir}/wrong",out:File::NULL,err:File::NULL)
end

require_relative 'choose'
# Deux petits fichiers amortissent un gros décodeur seulement si le
# débit justifie le gain de cycles.
rows=%w[a b].flat_map do |name|
  [{file:name,sha256:name,codec:'fast',decoder:80,packed:90,cycles:100,stack:10},
   {file:name,sha256:name,codec:'small',decoder:10,packed:100,cycles:8000100,stack:6}]
end
raise 'Decoder budget' unless Pack68.choose(rows,0,10)[:bytes]==226
raise 'Shared decoder' unless Pack68.choose(rows,30,10)[:bytes]==276
raise 'Stack limit' unless Pack68.choose(rows,30,6)[:bytes]==226
