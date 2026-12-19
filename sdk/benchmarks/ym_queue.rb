# Étude sur l'hôte. Une demande attend deux trames au plus. Une voix
# commencée va à son terme. B ne peut être empruntée que si son volume
# reste nul pendant tout l'effet. Le partage du bruit est hors modèle.
def queue_trial(rows,requests,lengths,capacity)
  waiting = []
  busy = {c:0,b:0}
  started = []
  lost = 0
  rows.each_index do |i|
    expired,waiting = waiting.partition{|_,t| i-t>2}
    lost += expired.size
    requests.fetch(i,[]).each{|id| waiting << [id,i]}
    waiting.sort_by!{|id,t| [-id,t]}
    busy.each_key do |voice|
      next if busy[voice]>i
      index = waiting.index do |id,_|
        finish = i+lengths.fetch(id)
        finish<=rows.size && (voice==:c || rows[i...finish].all?{|r| r[9].zero?})
      end
      next unless index
      id,t = waiting.delete_at(index)
      busy[voice] = i+lengths.fetch(id)
      started << [voice,id,i-t]
    end
    if waiting.size>capacity
      lost += waiting.size-capacity
      waiting = waiting.take(capacity)
    end
  end
  [started,lost+waiting.size]
end

def study_queue(rows,effects)
  lengths = effects.transform_values{|steps| steps.sum(&:first)}
  # Deux rafales simultanées et des demandes juste avant libération de C.
  requests = {0=>[1,2,1,1],7=>[1],8=>[2],16=>[1],28=>[2,1]}
  free = Array.new(FRAMES){Array.new(11,0)}
  held = free.map{|r| r.dup.tap{|v|v[9]=16}}
  single = queue_trial(held,requests,lengths,2)
  raise 'Unexpected priority or expiry' unless single==[[[:c,2,0],[:c,2,1],[:c,1,2],[:c,2,0]],5]
  dual = queue_trial(free,requests,lengths,2)
  raise 'Missing simultaneous effects' unless dual.first.take(2)==[[:c,2,0],[:b,1,0]]
  puts "score frames=#{rows.size} silent_B=#{rows.count{|r|r[9]==0}} envelope=#{rows.count{|r|r[8,3].any?{|v| v>=16}}}"
  [0,2].each do |capacity|
    started,lost = queue_trial(rows.first(FRAMES),requests,lengths,capacity)
    raise 'Unaccounted request' unless started.size+lost==requests.values.sum(&:size)
    puts "queue=#{capacity} starts=#{started.size} dropped=#{lost} on_B=#{started.count{|v,_,_|v==:b}} delay_ticks=#{started.map(&:last).join(',')}"
  end
end
