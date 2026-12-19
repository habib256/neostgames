# Le lecteur 68000 adresse quatre mots à partir d'un décalage pair.
# Superposer les suffixes et préfixes communs, sans changer le décodeur.
module RowPacking
  def self.pack(rows)
    streams = rows.map.with_index { |row,i| [row,[ [i,0] ]] }
    3.downto(1) do |n|
      heads = Hash.new { |h,k| h[k]=[] }
      streams.each_with_index { |(a,_),i| heads[a.first(n)] << i }
      streams = streams.each_index.filter_map do |i|
        next unless streams[i]
        a,ids = streams[i]
        streams[i] = nil
        loop do
          queue=heads[a.last(n)]
          queue.pop while !queue.empty? && streams[queue.last].nil?
          break if queue.empty?
          j=queue.pop
          b,refs=streams[j]
          streams[j]=nil
          shift=a.size-n
          refs.each { |id,offset| ids << [id,offset+shift] }
          a=a.dup if a.size==4
          a.concat(b.drop(n))
        end
        [a,ids]
      end
    end
    words=[]
    index=Array.new(rows.size)
    streams.each do |a,ids|
      ids.each { |id,offset| index[id]=words.size+offset }
      words.concat(a)
    end
    rows.each_with_index { |row,i| raise 'Corrupt row' unless words[index[i],4]==row }
    raise 'Row offset overflow' if index.max*2>32767*2
    [words,index]
  end
end
