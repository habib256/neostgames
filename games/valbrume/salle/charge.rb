require_relative 'reference'
require_relative 'assaut'
require_relative 'pierre'
require_relative 'coups'
require_relative 'puissance'
lourd=reference_nain('Charged smash',LOURD)
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
dir=ARGV.fetch(0)
%w[st ste].each do |m|
  def ecran(dir,m,n)
    b=File.binread(format('%s/%s%05d.ppm',dir,m,n))
    200.times.map{|y|b.byteslice(15+((38+y)*416+48)*3,960)}.join
  end
  images=(4500..4799).map{|n|ecran(dir,m,n)}
  jaune=rgb[9]
  jauge=[25,44,66].map{|i|images[i][182*960+135*3,80*3].scan(jaune).size}
  raise "Power bar #{jauge}" unless jauge[0]<jauge[1] && jauge[1]<jauge[2]
  # Retrouver la pose à partir du dos, des appuis et du casque. L'avant
  # peut être recouvert par le bouclier et les étincelles.
  def reconnait(image,pose,x,rgb)
    pose.l.each_with_index.all? do |l,y|
      (0..32).all? do |i|
        l[i]<0 || image[(122+y)*960+(x-29+i)*3,3]==rgb[l[i]]
      end
    end
  end
  x=(160..184).find{|u|(77..90).any?{|n|reconnait(images[n],lourd[8],u,rgb)}}
  raise 'Heavy swing missing' unless x
  pause=(77..92).count{|n|reconnait(images[n],lourd[8],x,rgb)}
  raise "No hit stop #{pause}" if pause<9
  [[COUPS[0],130],[COUPS[1],164],[ASSAUT[0],205],[ASSAUT[1],220],[NAIN[6],241]].each do |poses,t|
    raise "Missing move #{m} #{t}" unless (t...t+30).any?{|i|reconnait(images[i],poses[poses.size==8 ? 4 : 9],x+(t>=220 ? 4 : 0),rgb)}
  end
  puts "#{m}: charge, impact (#{pause} frames), low, rising and chain OK"
end
