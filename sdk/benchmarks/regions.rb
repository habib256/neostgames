# Les bandes regroupent les lignes consécutives de même intervalle opaque.
def regions(rows)
  lines = []
  bands = []
  rows.each_with_index do |row,y|
    x = row.index{|c| c >= 0}
    next unless x
    width = row.rindex{|c| c >= 0} - x + 1
    lines << [x,y,width,1]
    last = bands.last
    if last && last[0]==x && last[2]==width && last[1]+last[3]==y
      last[3] += 1
    else
      bands << lines.last.dup
    end
  end
  raise 'Empty pose' if lines.empty?
  x = lines.map(&:first).min
  right = lines.map{|a,_,w,_|a+w}.max
  rect = [x,lines.first[1],right-x,lines.last[1]-lines.first[1]+1]
  {'Rect'=>[rect], 'Lines'=>lines, 'Bands'=>bands}
end
