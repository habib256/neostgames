# Balaye la tour entière et garde les images les plus chères. Construire
# avant avec BANC=1 sh build.sh. Vingt-cinq dessins complets par position.
require_relative 'essai'
parts=4
Dir.mktmpdir do |dir|
  lus=parts.times.map do |k|
    lit,ecrit=IO.pipe
    fork do
      Dir.mkdir("#{dir}/#{k}")
      e=Essai.new('st',"#{dir}/#{k}")
      (0..30).to_a.product((0..15).to_a).each_with_index do |(z,a),i|
        next unless i%parts==k
        # Une image sur deux dessine : geler le jeu par un long rappel.
        {'Angle'=>a*4096+1024,'Cote'=>z*384,'Appui0'=>z*384,'Rappel'=>30000,'CameraFine'=>[z*24-44,0].max.clamp(0,27*24)*16}.each{|n,v|e.pose(n,v)}
        e.envoie('run 6')
        e.pose('BancPret',1)
        e.envoie('run 70')
        ecrit.puts [e.mot('Couts')*160256/25,z,a*2].join(' ')
        e.envoie('run 250')
      end
      e.ferme
    end
    ecrit.close
    lit
  end
  l=lus.flat_map{|f|f.read.lines.map{|x|x.split.map(&:to_i)}}.sort.reverse
  puts "#{l.size} views, worst #{l.first(8).map{|c,z,a|"#{c} at #{z}/#{a}"}.join(', ')}, median #{l[l.size/2][0]}"
end
