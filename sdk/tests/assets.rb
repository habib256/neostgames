require_relative 'ngfixture'
require_relative '../tools/pack'
require 'open3'

def command(*args, status: 0)
  out, err, rc = Open3.capture3(NGTOOL,*args)
  raise "#{args.inspect}: #{err}" unless rc.exitstatus == status
  out
end

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    # Quatre cases asymétriques, deux rangées, zéro opaque.
    rows = Array.new(32){Array.new(32,-1)}
    4.times do |i|
      rows[i/2*16+6][i%2*16+4] = i
      rows[i/2*16+6][i%2*16+6] = 9
    end
    File.binwrite('grid.png',indexed_png(rows))
    args = %w[anim grid.png --frame 16x16 --pivot 4,6 -o walk.nga]
    command(*args,'--first','1','--count','2','--mirror','--steps','4','--shifts','8')
    data = File.binread('walk.nga')
    raise 'NGA header' unless data.unpack('a4n5CC') == ['NGA1',8,16,16,11,6,8,0]
    raise 'Inspection' unless command('inspect','walk.nga').include?('frames=8 size=16x16 pivot=11,6 shifts=8 format=masked')
    File.binwrite('short.nga',data[0,48])
    command('inspect','short.nga',status:1)
    offsets = data[16,32].unpack('N*') << data.size
    raise 'First offset' unless offsets.first == 48
    offsets.each_cons(2).with_index do |(a,b),i|
      t = Toile.new(16,16)
      t.p(11,6,1+i/4)
      t.p([9,11,13,11][i%4],[6,4,6,8][i%4],9)
      ref = StringIO.new(''.b)
      t.decalages(ref,pas:2)
      raise 'Pose mismatch' unless data[a...b] == ref.string
    end
    [%w[--frame 16x15],%w[--steps 0],%w[--pivot 16,0],%w[--count 5],%w[--first 4]].each do |bad|
      command(*args,*bad,status:1)
      raise 'Output changed' unless File.binread('walk.nga') == data
    end
    command(*args,'--rotate','-90','--format','sparse')
    bank = File.binread('walk.nga')
    raise 'Sparse header' unless bank.unpack('a4n5CC') == ['NGA1',4,16,16,4,6,16,1]
    starts = bank[16,16].unpack('N*') << bank.size
    starts.each_cons(2).with_index do |(a,b),i|
      t = Toile.new(16,16)
      t.p(4,6,i)
      t.p(4,4,9)
      File.binwrite('single.png',indexed_png(t.l))
      command('sprite','single.png','--format','sparse','-o','pose')
      raise 'Sparse pose mismatch' unless bank[a...b] == File.binread('pose')
    end
    rng = Random.new(42)
    [bank,data,'',rng.bytes(14),rng.bytes(15),rng.bytes(70000),'a'*150000,rng.bytes(8192)*12].each do |raw|
      File.binwrite('asset',raw)
      report = command('budget','asset')
      size = RaidPack.compresse(raw).size
      raise 'Packed size' unless report.lines.first == "asset ram=#{raw.size} disk=#{raw.size} raidpack=#{size}\n"
    end
    File.binwrite('demo.prg',[0x601a,2,0,80,0,0,0,1,0x4e75].pack('nN6nn'))
    raise 'RAM units' unless command('budget','--ram','1m','--reserve','64k','--prg','demo.prg').include?('Free bytes: 982702')
    params = %w[budget --prg demo.prg --reserve 64000 walk.nga --ram]
    total = 256+2+80+64000+bank.size
    raise 'RAM accounting' unless command(*params,total.to_s).include?("Total ram=#{total} ")
    command(*params,(total-1).to_s,status:2)
    puts 'NGTool: animation transforms, offsets, RaidPack sizes and RAM thresholds OK'
  end
end
