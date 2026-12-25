require_relative 'ngfixture'
require_relative '../tools/pose_compiler'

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
  %w[0 1].each do |inside|
    system({'FRAME'=>'1','PHASES'=>'1','INSIDE'=>inside},'ruby','benchmarks/compiled.rb',"#{w}/masked.nga",exception:true)
  end
end
