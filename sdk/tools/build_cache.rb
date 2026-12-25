require 'digest'
require 'fileutils'
require 'json'
require 'open3'
require 'tmpdir'

# Un lot possède ses fichiers de sortie. Le générateur travaille dans un
# dossier vide et écrit ses fichiers directement dans le sous-dossier out.
module NgBuildCache
  module_function

  def version(executable,option='--version')
    text,status = Open3.capture2e(executable,option)
    raise "#{executable}: #{text}" unless status.success?
    text
  end

  def hashes(paths)
    paths.to_h{|path|[path,Digest::SHA256.file(path).hexdigest]}
  end

  def current?(manifest,key)
    return false unless File.file?(manifest)
    record = JSON.parse(File.read(manifest))
    return false unless record.is_a?(Hash) && record['source']==key
    files = record['outputs']
    return false unless files.is_a?(Hash) && !files.empty?
    files.all? do |name,digest|
      path = File.join(File.dirname(manifest),name)
      File.basename(name)==name && File.file?(path) && !File.symlink?(path) &&
        Digest::SHA256.file(path).hexdigest==digest
    end
  rescue JSON::ParserError
    false
  end

  def generate(name,sources:,options:{},tools:[],out:'out',force:ENV['FORCE']=='1')
    raise ArgumentError,'Invalid asset set name' unless name.match?(/\A[\w-]+\z/)
    FileUtils.mkdir_p(out)
    manifest = File.join(out,".#{name}.json")
    paths = Dir.glob(sources).uniq.sort
    raise ArgumentError,'No asset sources' if paths.empty?
    key = Digest::SHA256.hexdigest(JSON.generate([RUBY_DESCRIPTION,tools,options,hashes(paths)]))
    if !force && current?(manifest,key)
      puts "#{name}: cached assets"
      return :cached
    end

    # Même volume pour les renommages. Valider le lot entier avant le
    # premier remplacement et ne publier la fiche qu'en dernier.
    Dir.mktmpdir("#{name}-",File.expand_path(out)) do |tmp|
      stage = File.join(tmp,'out')
      Dir.mkdir(stage)
      yield tmp
      names = Dir.children(stage).sort
      raise "Empty asset set: #{name}" if names.empty?
      outputs = names.to_h do |file|
        path = File.join(stage,file)
        raise "Invalid asset: #{file}" if file.start_with?('.') || File.symlink?(path) || !File.file?(path)
        [file,Digest::SHA256.file(path).hexdigest]
      end
      record = File.join(tmp,'manifest')
      File.write(record,JSON.generate(source:key,outputs:outputs))
      names.each{|file|File.rename(File.join(stage,file),File.join(out,file))}
      File.rename(record,manifest)
    end
    :built
  end
end
