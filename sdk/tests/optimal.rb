require_relative '../tools/pack'

# Oracle quadratique pour les petits cas. Énumérer tous les départs de
# séquence, toutes les distances et toutes les longueurs de copie.
def optimum(data)
  n = data.size
  cost = Array.new(n+1,n*2+10)
  cost[0] = 0
  (0..n).each do |j|
    prefix = (0..j).map{|i|cost[i]+j-i+(j-i+240)/255}.min
    return prefix+1 if j==n
    longest = 0
    j.times do |i|
      k = 0
      k += 1 while j+k<n && data.getbyte(i+k)==data.getbyte(j+k)
      longest = [k,longest].max
    end
    (4..longest).each do |length|
      cost[j+length] = [cost[j+length],prefix+3+(length+236)/255].min
    end
  end
end

# Rejouer les lectures et écritures dans un seul tampon, jusqu'au dernier
# jeton même si la dernière copie a déjà produit toute la sortie.
def inplace(stream,raw)
  size = RaidPack.in_place_bytes(stream)
  raise 'Invalid alignment' unless size%16==0 && size>=raw.size
  start = size-stream.size-stream.size%2
  memory = "\0".b*size
  memory[start,stream.size] = stream
  src = start
  dest = 0
  read = lambda do
    raise 'Decoder caught up' if dest>src
    byte = memory.getbyte(src)
    src += 1
    byte
  end
  count = lambda do |n|
    if n==15
      loop do
        x = read.call
        n += x
        break if x<255
      end
    end
    n
  end
  loop do
    token = read.call
    count.call(token>>4).times do
      memory.setbyte(dest,read.call)
      dest += 1
    end
    break if src==start+stream.size
    distance = read.call*256+read.call
    (4+count.call(token&15)).times do
      memory.setbyte(dest,memory.getbyte(dest-distance))
      dest += 1
    end
  end
  raise 'In-place mismatch' unless dest==raw.size && memory[0,dest]==raw
end

rng = Random.new(68000)
samples = [''.b,'abc'.b,'abcdabcdaabcdabc'.b]
samples += [14,15,16,18,19,20,269,270,271,274,275].flat_map{|n|[rng.bytes(n),'a'.b*n]}
samples += 40.times.map{Array.new(rng.rand(4..80)){rng.rand(4)}.pack('C*')}
RaidPack.with_optimal do |encode|
  samples.each do |data|
    stream = encode.call(data)
    inplace(stream,data)
    raise 'Nonoptimal parse' unless stream.size==optimum(data)
  end
  prefix = rng.bytes(65535)
  [prefix+prefix[0,4096],prefix+"!"+prefix[0,4096],"a"*131080,rng.bytes(1031)*80,'a'*4096+prefix].each do |data|
    stream = encode.call(data)
    inplace(stream,data)
    raise 'Regression against greedy' if stream.size>RaidPack.compresse(data,lazy:true).size
  end
end
puts "RaidPack: #{samples.size} exact parses, long runs and 65535-byte window OK"
