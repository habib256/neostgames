# Choisir le jeu de décodeurs minimisant le coût de lecture et de calcul
# sur un passage complet. Chaque routine n'est chargée qu'une fois.
require 'json'

module Pack68
  def self.choose(rows,rate,stack)
    raise 'Invalid rate or stack budget' if rate<0 || stack<0
    by_file=rows.group_by{|r| r.fetch(:file)}
    sizes={}
    by_file.each do |name,variants|
      raise "Mixed input for #{name}" unless variants.map{|r| r.fetch(:sha256)}.uniq.size==1
      variants.each do |r|
        codec=r.fetch(:codec)
        sizes[codec] ||= r.fetch(:decoder)
        raise "Mixed decoder sizes for #{codec}" unless sizes[codec]==r[:decoder]
      end
      variants.select!{|r| r.fetch(:stack)<=stack}
      raise "No choice within stack budget for #{name}" if variants.empty?
    end
    raise 'Expected measurements for one to eight codecs' unless (1..8).cover?(sizes.size)
    best=nil
    # Coût exprimé en octets multipliés par la fréquence, sans arrondi.
    # Pour un sous-ensemble fixé, chaque fichier peut être optimisé seul.
    (1...(1<<sizes.size)).each do |mask|
      enabled=sizes.keys.select.with_index{|_,i| mask[i]==1}
      plan=by_file.transform_values do |variants|
        variants.select{|r| enabled.include?(r[:codec])}.min_by do |r|
          [r.fetch(:packed)*8_000_000+r.fetch(:cycles)*rate,r[:cycles]]
        end
      end
      next if plan.value?(nil)
      used=plan.values.map{|r| r[:codec]}.uniq
      bytes=used.sum{|c| sizes[c]}+plan.values.sum{|r| r[:packed]+8}
      cycles=plan.values.sum{|r| r[:cycles]}
      score=bytes*8_000_000+cycles*rate
      next if best && ([score,cycles]<=>best.first)>=0
      best=[[score,cycles],{bytes:bytes,cycles:cycles,plan:plan.transform_values{|r| r[:codec]}}]
    end
    best.last
  end
end

if $PROGRAM_NAME==__FILE__
  abort 'Usage: choose.rb BYTES_PER_SECOND MAX_STACK < results.jsonl' unless ARGV.length==2
  rows=STDIN.each_line.map{|line| JSON.parse(line,symbolize_names:true)}
  puts JSON.pretty_generate(Pack68.choose(rows,Integer(ARGV[0]),Integer(ARGV[1])))
end
