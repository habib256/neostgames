# Le lecteur ne fait que recopier des lignes déjà doublées horizontalement.
require 'json'
require_relative '../../../../assets/valbrume/lettres'
FONT['5']=[31,16,30,1,1,17,14]
def planar(line)
  line.each_slice(16).flat_map do |chunk|
    4.times.map { |plane| chunk.reduce(0){|m,p|m*2+p[plane]} }
  end.pack('n*')
end
def label(canvas,y,center,text,size,col)
  texte(canvas,center-text.size*3*size,y,text,size,col)
end
doc=JSON.parse(File.read('out/Hybrid.html').match(/^const data=(.*),get=id/)[1])
screen=Array.new(200){[1]*320}
gold=[10,10,9,9,8,7,9]
label(screen,6,160,'VALBRUME',2,gold.flat_map{|v|[v,v]})
label(screen,26,80,'KAYKIT',1,5)
label(screen,26,240,'HYBRID',1,9)
label(screen,187,160,'1-5 SELECT  F CHARGE  SPACE PAUSE  L/R STEP  ESC EXIT',1,5)
[0,36,159,180,199].each{|y|screen[y].fill(7)}
[13,146,173,306].each{|x| (38..158).each{|y|screen[y][x]=[7,9,8,6][y%4]}}
File.binwrite('out/h-frame',screen.map{|r|planar(r)}.join)
rows={}
index=[]
clips=[]
titles=[]
ticks=[]
doc['clips'].each do |clip|
  # Déplacer les indices de lignes sans dupliquer les dessins en mémoire.
  frames=clip['poses'].flat_map do |pose|
    next [pose] unless pose['descent']
    pose['descent'].map{|rise|pose.merge('rise'=>rise,'ticks'=>1)}
  end
  n=frames.size
  clips.concat([ticks.size,n])
  title=Array.new(16){[1]*320}
  label(title,1,160,clip['action'].upcase,2,gold.flat_map{|v|[v,v]})
  titles<<title.map{|r|planar(r)}.join
  frames.each_with_index do |pose,k|
    # Ralenti à demi-vitesse, durée cumulée arrondie au top PAL.
    ticks<<2*pose.fetch('ticks')
    %w[reference pixels].each do |id|
      60.times do |y|
        sy=y+pose.fetch(id=='pixels' ? 'rise' : 'lift')-12
        row=64.times.map do |x|
          pixel=pose[id][sy*64+x] if sy.between?(0,47)
          if pixel && pixel!='.'
            pixel.hex
          elsif y>=56
            speed={'Walk'=>1,'Run'=>2}.fetch(clip['action'],0)
            (x+k*speed)%16==0 ? 0 : [5,4,3,2][y-56]
          else
            y<38 ? 2 : 3
          end
        end
        index<<(rows[row]||=rows.size)
      end
    end
  end
end
raise 'Row overflow' if rows.size>65535
File.binwrite('out/h-meta',clips.pack('n*')+ticks.pack('n*'))
File.binwrite('out/h-titles',titles.join)
File.binwrite('out/h-index',index.pack('n*'))
File.binwrite('out/h-rows',rows.keys.map{|r|planar(r.flat_map{|v|[v,v]})}.join)
puts "Hybrid: #{ticks.size} frames, #{rows.size} unique rows"
