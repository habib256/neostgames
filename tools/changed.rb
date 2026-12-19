# Inclure les modifications locales et les nouveaux fichiers.
require 'open3'
def git(*args)
  data,status=Open3.capture2('git',*args)
  abort 'Invalid Git revision' unless status.success?
  data.split("\0")
end
base=ENV.fetch('BASE','HEAD')
paths=git('diff','--name-only','--no-renames','-z',base,'--')+
      git('ls-files','--others','--exclude-standard','-z')
targets=paths.flat_map do |path|
  case path
  when %r{^games/valbrume/} then 'test-valbrume'
  when %r{^games/etincelle/} then 'test-etincelle'
  when %r{^demos/} then 'test-demos'
  when %r{^assets/valbrume/} then %w[test-demos test-valbrume]
  when %r{^docs/}, /\.md$/ then []
  else 'test'
  end
end.uniq
targets=['test'] if targets.include?('test')
targets=['test-long'] if !targets.empty? && ENV['LONG']=='1'
if targets.empty?
  puts 'No affected build targets'
else
  exec('make',*targets)
end
