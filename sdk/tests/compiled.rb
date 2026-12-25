require_relative 'ngfixture'
require_relative '../tools/pose_compiler'
require 'json'

def reject
  yield
rescue RuntimeError, ArgumentError
  return
else
  raise 'Invalid compiled pose accepted'
end

Dir.mktmpdir do |w|
  t = fixture
  t.r(0,0,16,2,0)
  t.r(16,3,16,1,14)
  File.binwrite("#{w}/grid.png",indexed_png(fixture.l+t.l))
  %w[masked sparse].each do |format|
    system(NGTOOL,'anim',"#{w}/grid.png",'--frame','32x13','--pivot','7,8',
           '--format',format,'-o',"#{w}/#{format}.nga",exception:true)
  end
  bank = File.binread("#{w}/masked.nga")
  sparse = File.binread("#{w}/sparse.nga")
  pose = CompiledPose.new(bank,1)
  raise 'Incorrect pixels' unless pose.rows==t.l
  raise 'Sparse encoder mismatch' unless pose.sparse==Nga.new(sparse).pose(1)
  raise 'Missing opaque store' unless pose.source('Hero').include?('move.l #')
  # Une paire de plans uniformes opposés doit être traitée mot par mot.
  asm=pose.source('Hero')
  raise 'Missing word masks' unless %w[and or].all?{|op|asm.match?(/#{op}\.w [^,]+,\(a0\)\+/)}
  %w[benchmarks tools].each do |dir|
    code=IO.popen([RbConfig.ruby,"#{dir}/pose_compiler.rb",'--inside',"#{w}/masked.nga",'1','Hero'], &:read)
    raise 'Inconsistent pose compiler' unless $?.success? && code==pose.source('Hero',inside:true)
  end
  reject{CompiledPose.new(sparse,1)}
  reject{CompiledPose.new(bank,2)}
  reject{CompiledPose.new(bank.chop,1)}
  reject{CompiledPose.new(bank.dup.tap{|s|s.setbyte(14,8)},1)}
  reject{CompiledPose.new(bank.dup.tap{|s|s.setbyte(-1,1)},1)}
  reject{pose.source("Hero\n    rts")}
  puts 'Compiled: NGA1 validation, opacity, frame index, pivot and sparse reference OK'
  %w[masked sparse].each do |format|
    system(NGTOOL,'anim',"#{w}/grid.png",'--frame','32x13','--pivot','7,8','--shifts','8',
           '--format',format,'-o',"#{w}/#{format}8.nga",exception:true)
  end
  paired = CompiledPose.new(File.binread("#{w}/masked8.nga"),1)
  raise 'Paired phases mismatch' unless paired.rows==pose.rows && paired.shifts==8 &&
    paired.sparse==Nga.new(File.binread("#{w}/sparse8.nga")).pose(1)
  %w[0 1].each do |inside|
    path="#{w}/poses#{inside}.json"
    previous=inside=='1' ? "#{w}/poses0.json" : nil
    system({'FRAME'=>'1','PHASES'=>'1','INSIDE'=>inside,'POSE_REPORT'=>path,'POSE_BASELINE'=>previous},
           'ruby','benchmarks/compiled.rb',
           "#{w}/masked.nga","#{w}/masked8.nga",exception:true)
    rows=JSON.parse(File.read(path)).fetch('poses')
    raise 'Missing sprite measurements' unless rows.size==12 && rows.all? do |r|
      r['ram_bytes']==r['code_bytes']+r['data_bytes'] && r['raid_bytes']>0 &&
        r['max_cycles']>=r['mean_cycles'] && r['max_frame_pct']==100.0*r['max_cycles']/160256
    end
    # Budgets mesurés sur la pose de référence avec et sans cadrage.
    # La version avec cadrage inclut les pixels des phases masquées.
    rows.select{|r|r['renderer']=='Compiled'}.each do |r|
      raise "Drawing regression #{r}" unless r['max_cycles']<=2100
      limit = r['shifts']==8 ? 3000 : 5600
      raise "Compiled code too large #{r}" if r['code_bytes']>limit
    end
    next unless previous
    rows.each do |r|
      if r['renderer']=='Compiled'
        raise 'Invalid standalone comparison' unless r['delta']['ram_bytes']<0 && r['edge_mean_cycles'].nil?
      else
        raise 'Unexpected reference difference' unless r.fetch('delta').values.all?(&:zero?)
      end
    end
  end
end
