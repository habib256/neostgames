require_relative '../../../sdk/tools/headless'
require_relative 'pierre'
require_relative '../mouvements/catalogue'
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
fond=Toile.new(320,200,0).salle.l.map{|l|l.map{|c|rgb[c]}.join}
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  images=145.times.map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',ARGV.fetch(0),m,debut+n))
    200.times.map{|y|NgHeadless.line(b,y)}
  end
  # Suivre le sommet du sprite, puis repérer les deux silhouettes
  # grâce aux verts de la peau et à la différence avec le décor.
  haut=images.map{|im|(35..150).find{|y|im[y]!=fond[y]}}
  [0,75].each do |t|
    saut=haut[t+12,12].min
    contact=haut[t+24,9].max
    second=haut[t+35,16].min
    raise "No rebound #{m} #{t}" unless contact>=saut+6 && second<saut-4
    im=images[t+66]
    verts=[]
    corps=[]
    (122..165).each do |y|
      320.times do |x|
        c=im[y][x*3,3]
        next if c==fond[y][x*3,3]
        verts << x if rgb[12..14].include?(c)
        corps << x
      end
    end
    axe=verts.sum/verts.size
    ecart=t==0 ? corps.max-axe : axe-corps.min
    raise "Wrong landing #{m} #{t}" unless ecart.between?(42,75)
    puts "#{m} #{t}: helmet contact, second apex and side switch OK"
  end
end
