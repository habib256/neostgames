# Contrôler aussi les données parcourues sans garde par les routines 68000.
class Nga
  PREVIEW_PALETTE = %w[012 777 700 070 007 770 707 077 444 222 555 753 357 537 375 666].map(&:hex).freeze
  attr_reader :n, :width, :height, :px, :py, :shifts, :sparse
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
    @px, @py = px, py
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

  # Déplier la phase zéro, y compris les groupes absents de la forme sparse.
  def rows(frame)
    data = pose(frame)
    groups = (width/16+1)*height
    pos = 0
    if sparse==1
      size = 2*((groups+15)/16)
      bits = data.byteslice(2*shifts,size).unpack1('B*')
      pos = 2*shifts+size
    end
    blocks = groups.times.map do |j|
      next [65535,0,0,0,0] if bits && bits[j]=='0'
      pos += 10
      data.unpack('n5',offset:pos-10)
    end
    Nga.decode_rows(blocks,width)
  end

  def self.decode_rows(blocks,width)
    blocks.each_slice(width/16+1).map do |line|
      line.flat_map do |mask,*planes|
        15.downto(0).map{|b|mask[b]==1 ? -1 : planes.each_with_index.sum{|v,p|v[b]<<p}}
      end.take(width)
    end
  end
end
