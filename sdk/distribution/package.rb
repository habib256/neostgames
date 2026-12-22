require 'tmpdir'
require 'digest'
require_relative 'files'

# Aucun balayage du dossier de travail. La liste est commune à la
# vérification isolée et aux trois paquets avec convertisseur.
Dir.chdir(SDKFiles::ROOT)
targets = {'source'=>nil,'macos-universal'=>'Mach-O universal binary',
           'linux-x86_64'=>'ELF 64-bit LSB executable, x86-64','windows-x86_64'=>'PE32+ executable'}
output = File.expand_path('out/distribution')
FileUtils.mkdir_p(output)
Dir.mktmpdir('package-',File.dirname(output)) do |work|
  digests = []
  targets.each do |target,magic|
    name = "neostgames-sdk-#{SDKFiles::VERSION}-#{target}"
    dir = File.join(work,name)
    SDKFiles.stage(dir)
    list = SDKFiles.paths
    if magic
      binary = target.start_with?('windows') ? 'bin/ngtool.exe' : 'bin/ngtool'
      src = "out/dist-tools/#{target}/#{binary}"
      info = IO.popen(['file','-b',src], &:read)
      bytes = File.binread(src)
      raise "Wrong converter for #{target}" unless info.include?(magic) &&
        bytes.include?("NGTool #{SDKFiles::VERSION}") && !bytes.include?(SDKFiles::ROOT)
      if target=='macos-universal'
        system('lipo',src,'-verify_arch','arm64','x86_64',exception:true)
        system('ruby','tests/compat.rb',src,exception:true)
      end
      FileUtils.mkdir_p("#{dir}/bin")
      FileUtils.cp(src,"#{dir}/#{binary}")
      list << binary
    end
    archive = "#{work}/#{name}.zip"
    files = list.sort.map{|path|"#{name}/#{path}"}
    files.each do |path|
      file = File.join(work,path)
      File.chmod(path.include?('/bin/') || path.end_with?('.sh') ? 0755 : 0644,file)
      File.utime(946684800,946684800,file)
    end
    system({'TZ'=>'UTC','ZIPOPT'=>nil},'zip','-Xq',archive,*files,chdir:work,exception:true)
    actual = IO.popen(['unzip','-Z1',archive], &:read).lines(chomp:true)
    raise 'Unexpected archive contents' unless actual==files
    system('unzip','-tqq',archive,exception:true)
    digests << "#{Digest::SHA256.file(archive).hexdigest}  #{name}.zip"
  end
  File.write("#{work}/SHA256SUMS",digests.join("\n")+"\n")
  (Dir["#{work}/*.zip"]+["#{work}/SHA256SUMS"]).each{|file|FileUtils.mv(file,output)}
  puts digests
end
