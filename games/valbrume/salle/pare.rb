require_relative '../../../sdk/tools/headless'
require_relative 'pierre'
require_relative 'garde'
dir=ARGV.fetch(0)
couleurs=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
# Identifier la pose et l'abscisse par les pixels verts propres au garde.
def signature(points)
  x=points.map(&:first).min
  [x,points.map{|u,v,c|[u-x,v,c]}]
end
poses={}
DEFENSE.merge(4=>AMORTI).each do |rang,images|
  images.each_with_index do |t,k|
    points=[]
    t.l.each_with_index{|l,y|l.each_with_index{|c,x|points << [x-34,y,c] if c.between?(12,14)}}
    x,cle=signature(points)
    poses[cle]=[rang,k,x]
  end
end
vert=Regexp.union(couleurs[12..14])
%w[st ste].each do |m|
  frames=(4500..4799).map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',dir,m,n))
    zone=NgHeadless.region(b,0,122,320,48)
    points=[]
    zone.scan(/(?=(#{vert}))/) do |(rgb)|
      i=Regexp.last_match.begin(0)
      points << [i/3%320,i/960,couleurs.index(rgb)] if i%3==0
    end
    x,cle=signature(points)
    r,k,u=poses.fetch(cle){raise "Unknown guard pose #{m} #{n}"}
    [x-u,r,k,zone.hash]
  end
  puts "#{m}: guard sprites verified"
  raise 'No shield' unless frames[120,32].any?{|x,r,k|(r==3 && k==8) || r==4}
  raise 'No advance' unless frames.last[0]<frames[170][0]
  raise 'No retreat' unless frames[110][0]>frames[60][0]
  [65,175].each{|i|raise "Dropped frames #{m} #{i}" unless frames[i,36].map(&:last).uniq.size==36}
end
