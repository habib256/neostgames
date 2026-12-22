require 'fileutils'

module SDKFiles
  ROOT = File.expand_path('..',__dir__)
  VERSION = '1.0.0'
  module_function

  def paths
    File.readlines(File.join(__dir__,'FILES'),chomp:true)
  end

  def stage(target)
    files = paths
    raise 'Duplicate paths' unless files.map(&:downcase).uniq.size==files.size
    files.each do |name|
      raise "Invalid file #{name}" unless name.match?(%r{\A[\w-]+(?:/[\w-]+)*(?:\.(?:rb|js|html|sh|c|h|S|s|i|txt|md))?\z}) &&
        !name.split('/').include?('out')
      src = File.join(ROOT,name)
      raise "Invalid source #{name}" unless File.file?(src) && File.realpath(src)==File.join(File.realpath(ROOT),name)
      dst = File.join(target,name)
      FileUtils.mkdir_p(File.dirname(dst))
      FileUtils.cp(src,dst)
    end
  end
end
