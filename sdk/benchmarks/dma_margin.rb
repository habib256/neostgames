# Modèle hôte de la marge de lecture. Cadence PAL nominale sans variation
# d'horloge ni prélecture du DMA. Un octet par instant en mono signé.
def simulate(rate,policy,missed)
  block = (rate+49)/50
  capacity = 8*block
  target = 3*block
  written = target
  minimum = target
  maximum = 0
  underruns = 0
  first = nil
  10000.times do |i|
    read = (i+1)*rate/50
    ahead = written-read
    minimum = [minimum,ahead].min
    if ahead<0
      first ||= i+1
      underruns += 1
      written = read
    end
    next if missed.include?(i)
    count = policy==:fixed ? rate/50 : [read+target-written,2*block].min
    maximum = [maximum,count].max
    written += count
    raise 'Ring overwrite' if written-read>capacity
  end
  [minimum,maximum,underruns,first]
end

[6258,12517,25033,50066].each do |rate|
  [:fixed,:cursor].each do |policy|
    [[],[50]].each do |missed|
      low,peak,underruns,first = simulate(rate,policy,missed)
      if policy==:cursor
        raise 'Unexpected underrun' unless low>0 && underruns.zero?
      else
        raise 'Expected accumulated drift' unless first
      end
      puts "#{rate} #{policy} skipped=#{missed.size} min=#{low} max_write=#{peak} first_underrun=#{first || '-'}"
    end
  end
  raise 'Missing underrun alarm' unless simulate(rate,:cursor,[50,51,52])[2]>0
end
