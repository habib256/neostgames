# Comparer les tailles sur les mêmes octets, même sans les jeux installés.
require_relative '../tools/pack'
r=Random.new(68000)
['abc123'*10000,r.bytes(3000)*20,r.bytes(60000)].each do |brut|
  code=RaidPack.compresse(brut)
  puts "LZ: #{brut.size} -> #{code.size} bytes"
end
