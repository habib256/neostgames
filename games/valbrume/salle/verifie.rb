require_relative '../../../sdk/tools/headless'
require_relative 'reference'
require_relative 'assaut'
require_relative 'pierre'
require_relative 'coups'
require_relative 'puissance' 
garde=reference_nain('Guard',NAIN[12])
dir=ARGV.fetch(0)
couleurs=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
fond=Toile.new(320,200,0).salle.l.map{|l|l.map{|c|couleurs[c]}.join}.join
def capture(dir,m,n)
  b=NgHeadless.screen(format('%s/%s%05d.ppm',dir,m,n))
  NgHeadless.region(b)
end
manche=ARGV[1]=='joystick'
%w[st ste].each do |m|
  checks=if manche
    [[4510,160,1,12],[4605,35,-1,12],[4695,44,1,5,64],[4955,284,1,12],[4985,284,1,27],[5095,284,1,7],[5155,284,1,4],[5400,35,-1,12]]
  else
    [[4510,160,1,12],[4700,35,-1,12],[4790,35,-1,12],[4980,284,1,12],[5015,284,1,29],[5130,284,1,12],[5295,284,1,12],[5570,35,-1,12],[5625,35,-1,4]]
  end
  if manche
    [9,10,9,11,10,13,14,0,8].each_with_index{|r,i|checks << [5540+120*i,35,-1,r]}
  end
  checks.each do |n,x,sens,rang,h|
    b=capture(dir,m,n)
    ok=(rang==12 ? garde : rang==20 ? reference_nain('Charged smash',LOURD) : [27,29].include?(rang) ? ASSAUT[rang-27] : NAIN[rang]).any? do |pose|
      attendu=fond.dup
      pose.l.each_with_index do |l,j|
        l.each_with_index do |c,i|
          attendu[((122+j-(h||0))*320+x+(i-29)*sens)*3,3]=couleurs[c] if c>=0
        end
      end
      rang==20 ? attendu[0,176*960]==b[0,176*960] : attendu==b
    end
    raise "Unexpected screen: #{m} #{n}" unless ok
  end
  if manche
    raise 'Menu failed' if capture(dir,m,5070)[176*960,16*960]==fond[176*960,16*960]
  end
  raise 'Jump failed' if capture(dir,m,manche ? 4840 : 4588)[0,120*960]==fond[0,120*960]
  (manche ? [] : [4530,4840]).each do |n|
    frames=48.times.map{|i|capture(dir,m,n+i).hash}
    raise "Dropped frame: #{m} #{n}" unless frames.uniq.size==48
  end
  puts "#{m}: motion, jump, attack, crouch and both walls OK"
end

# Une pose différente à chaque VBL. La première marche vers la gauche
# et le début de la course vers la droite ont lieu loin des bords.
unless manche
  require_relative 'foulee'
  require_relative 'reprise'
  %w[st ste].each do |m|
    [[4520,159,-1,reference_nain('Walk',FOULEE[0])],[4831,47,2,reference_nain('Run',FOULEE[1])],[4950,284,0,REPRISE]].each do |t,x,dx,cycle|
      images=cycle.each_with_index.map do |pose,k|
        attendu=fond.dup
        pose.l.each_with_index do |l,j|
          l.each_with_index do |c,i|
            u=x+dx*k+(dx<0 ? 29-i : i-29)
            attendu[((122+j)*320+u)*3,3]=couleurs[c] if c>=0
          end
        end
        attendu
      end
      debut=(t..t+10).find{|n|capture(dir,m,n)==images.first}
      raise "Start mismatch #{m} #{t}" unless debut
      images.each_with_index do |image,i|
        raise "Pose mismatch #{m} #{t} step #{i}" unless capture(dir,m,debut+i)==image
      end
      puts "#{m} frame #{debut}: #{images.size} poses match"
    end
  end
end
