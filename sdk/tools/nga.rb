# Contrôler aussi les données parcourues sans garde par les routines 68000.
class Nga
  attr_reader :n, :width, :height, :shifts, :sparse
  def initialize(bank)
    @bank = bank
    magic,n,width,height,px,py,shifts,sparse = bank.unpack('a4n5CC')
    raise 'Invalid animation header' unless magic=='NGA1' && [8,16].include?(shifts) &&
      [0,1].include?(sparse) && width.between?(16,320) && width%16==0 &&
      height.between?(1,200) && px<width && py<height && n>0
    offsets = bank.byteslice(16,4*n).unpack("N#{n}") << bank.size
    raise 'Invalid frame offsets' unless offsets.first==16+4*n &&
      offsets.each_cons(2).all?{|a,b|a && b && a.even? && a<b}
    @offsets = offsets
    @n, @width, @height, @shifts, @sparse = n, width, height, shifts, sparse
  end

  def pose(frame)
    raise 'Invalid frame number' unless frame.between?(0,n-1)
    pose = @bank.byteslice(@offsets[frame]...@offsets[frame+1])
    groups = (width/16+1)*height
    if sparse==1
      starts = pose.unpack("n#{shifts}") << pose.size
      raise 'Invalid phase offsets' unless starts.first==2*shifts && pose.size<=65536
      starts.each_cons(2) do |a,b|
        bytes = (groups+15)/16*2
        raise 'Invalid presence map' unless a && b && a+bytes<=b && b<=pose.size
        bits = pose.byteslice(a,bytes).unpack1('B*')
        raise 'Invalid sparse data' unless a+bytes+10*bits[0,groups].count('1')==b
      end
    else
      raise 'Invalid masked data' unless pose.size==groups*shifts*10
    end
    pose
  end
end
