require_relative 'ngfixture'
require_relative '../tools/nga'

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    File.binwrite('first','one')
    File.binwrite('second','two!')
    run = lambda do |*args|
      system(NGTOOL,*args,out:File::NULL,err:File::NULL)
    end
    args = %w[bank FIRST=first SECOND=second -o scene.ngb]
    raise 'Bank build' unless run.call(*args)
    expected = ['NGB1',2,68,'FIRST',60,3,'SECOND',64,4].pack('a4N2a16N2a16N2')+"one\0two!"
    raise 'Directory or padding' unless File.binread('scene.ngb')==expected
    raise 'Inspection' unless run.call('inspect','scene.ngb')
    [%w[bank FIRST=first FIRST=second],%w[bank BAD=missing],%w[bank 0BAD=second],
     %w[bank TOOLONG012345678=first],%w[bank FIRST=first -o second]].each do |bad|
      raise 'Unexpected success' if run.call(*bad,'-o','scene.ngb')
      raise 'Previous bank lost' unless File.binread('scene.ngb')==expected
    end
    raise 'Input alias accepted' if run.call('bank','FIRST=first','-o','./first')
    raise 'Source lost' unless File.binread('first')=='one'
    [expected[0...-1], expected+"x",expected.dup.tap{|s|s[28,4]=[62].pack('N')},
     expected.dup.tap{|s|s[56,4]=[-1].pack('N')}].each do |bad|
      File.binwrite('bad.ngb',bad)
      raise 'Malformed bank accepted' if run.call('inspect','bad.ngb')
    end
    File.binwrite('fixture.png',indexed_png(fixture.l))
    raise 'Animation build' unless run.call('anim','fixture.png','--frame','32x13','--format','sparse','-o','pose.nga')
    pose = File.binread('pose.nga')
    Nga.new(pose).pose(0)
    pose[20,2] = [1].pack('n')
    begin
      Nga.new(pose).pose(0)
    rescue RuntimeError => e
      raise unless e.message=='Invalid phase offsets'
    else
      raise 'Corrupt preview accepted'
    end
    puts 'NGTool: bank layout, bounds, aliases and preview validation OK'
  end
end
