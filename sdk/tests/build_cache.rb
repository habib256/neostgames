require_relative '../tools/build_cache'

Dir.mktmpdir('ng-cache-') do |dir|
  Dir.chdir(dir) do
    File.write('a.src','one')
    build = lambda do |expected,option:1,version:'v1',force:false|
      result = NgBuildCache.generate('sprites',sources:['*.src'],tools:[version],
                                     options:{mode:option},force:force) do |tmp|
        raise 'Unexpected generation' if expected==:cached
        File.write("#{tmp}/out/a.bin",File.read('a.src'))
        File.write("#{tmp}/out/b.bin",'two')
      end
      raise "Expected #{expected}, got #{result}" unless result==expected
    end
    build.call(:built)
    build.call(:cached)
    date = File.mtime('a.src')
    File.write('a.src','new')
    File.utime(date,date,'a.src')
    build.call(:built)
    File.write('extra.src','')
    build.call(:built)
    File.unlink('extra.src')
    build.call(:built)
    build.call(:built,option:2)
    build.call(:built,version:'v2',option:2)
    build.call(:built)
    build.call(:built,force:true)
    File.unlink('out/b.bin')
    build.call(:built)
    File.write('out/b.bin','bad')
    build.call(:built)
    File.write('out/.sprites.json','{')
    build.call(:built)
    begin
      NgBuildCache.generate('sprites',sources:['*.src'],force:true) do |tmp|
        File.write("#{tmp}/out/a.bin",'partial')
        raise 'Generator failed'
      end
    rescue RuntimeError => e
      raise unless e.message=='Generator failed'
    end
    raise 'Partial update' unless File.read('out/a.bin')=='new'
    build.call(:cached)
    raise 'Temporary files left behind' unless Dir.children('out').sort==%w[.sprites.json a.bin b.bin]
  end
end
puts 'Asset cache: sources, options, tools, damaged files and failed generation OK'
