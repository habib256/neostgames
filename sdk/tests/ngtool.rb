require_relative 'ngfixture'

def unpack_sparse(bytes, shifts, count)
  offsets = bytes.unpack("n#{shifts}") << bytes.size
  raise 'Invalid index' unless offsets.first == shifts*2
  offsets.each_cons(2).map do |start,stop|
    pos = start + 2*((count+15)/16)
    blocks = count.times.map do |i|
      if bytes.getbyte(start+i/8)[7-i%8] == 1
        pos += 10
        bytes.byteslice(pos-10,10)
      else
        [65535,0,0,0,0].pack('n5')
      end
    end
    raise 'Invalid phase size' unless pos == stop
    blocks.join
  end.join
end

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    run = lambda do |*args|
      system(NGTOOL,args.shift,'in.png',*args,'-o','out.bin',out:File::NULL,exception:true)
      File.binread('out.bin')
    end
    [1,2,4,8].each do |depth|
      t = Toile.new(16,3)
      t.l.each_with_index{|row,y|16.times{|x|row[x]=(x+y)%[16,1<<depth].min}}
      rowmax = (1<<depth)-1
      t.l.each{|row|row.map!{|v|v==rowmax ? -1 : v}}
      File.binwrite('in.png',indexed_png(t.l,depth))
      ref = StringIO.new(''.b)
      t.export(ref)
      raise 'Image mismatch' unless run.call('image') == ref.string
    end
    t = fixture
    File.binwrite('in.png',indexed_png(t.l))
    system(NGTOOL,'inspect','in.png',exception:true)
    raise 'ST palette' unless run.call('palette').unpack('n*')[1] == 0x070
    raise 'STE palette' unless run.call('palette','--target','ste').unpack('n*')[1] == 0x870
    [8,16].each do |n|
      ref = StringIO.new(''.b)
      t.decalages(ref,pas:16/n)
      args = ['sprite','--shifts',n.to_s]
      raise 'Masked mismatch' unless run.call(*args) == ref.string
      sparse = run.call(*args,'--format','sparse')
      raise 'Sparse mismatch' unless unpack_sparse(sparse,n,3*t.h) == ref.string
      puts "#{n} shifts: #{ref.size} masked, #{sparse.size} sparse bytes"
    end
    raise 'Input alias accepted' if system(NGTOOL,'image','in.png','-o','./in.png',out:File::NULL,err:File::NULL)
    raise 'Source changed' unless File.binread('in.png') == indexed_png(t.l)
    File.binwrite('test.prg',[0x601a,2,0,80,0,0,0,1,0x4e75].pack('nN6nn'))
    system(NGTOOL,'inspect','test.prg',exception:true)
    File.binwrite('out.bin','saved')
    [indexed_png([[0]]),indexed_png([[16]*16],8),'bad',indexed_png(t.l)[0,80]].each do |bad|
      File.binwrite('in.png',bad)
      raise 'Invalid input accepted' if system(NGTOOL,'sprite','in.png','-o','out.bin',out:File::NULL,err:File::NULL)
      raise 'Output overwritten' unless File.binread('out.bin') == 'saved'
    end
  end
end
