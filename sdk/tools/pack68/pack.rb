# Pack68 — compression de données et de programmes TOS.
require 'open3'
require 'tmpdir'
require 'json'
require 'digest'
require 'zlib'
require_relative '../prg'

module Pack68
  HOME = File.expand_path(ENV.fetch('PACK68_HOME'))
  TAGS = {'LPZ4'=>'lz4-normal','LPX0'=>'zx0','LPDE'=>'deflate'}
  module_function

  def run(*cmd)
    log,status=Open3.capture2e(*cmd)
    raise "#{cmd.first} failed: #{log[-600..] || log}" unless status.success?
    log
  end

  # Une archive créée pour une seule entrée. Refuser les extensions, les
  # archives multi-volumes et le mode stockage (données incompressibles).
  def arj(file,data)
    pos=0
    2.times do |index|
      magic,len=file.byteslice(pos,4).unpack('vv')
      raise 'Invalid ARJ header' unless magic==0xea60 && len>=30
      header=file.byteslice(pos+4,len)
      crc,ext=file.byteslice(pos+4+len,6).unpack('Vv')
      raise 'Invalid ARJ CRC or extension' unless crc==Zlib.crc32(header) && ext.zero?
      pos+=len+10
      next if index.zero?
      size,original,checksum=header.byteslice(12,12).unpack('VVV')
      raise 'Expected ARJ method 7' unless header.getbyte(5)==7
      raise 'Wrong ARJ entry' unless original==data.size && checksum==Zlib.crc32(data) &&
        file.byteslice(pos+size..)==[0xea60,0].pack('vv')
      return file.byteslice(pos,size)
    end
  end

  def encode(codec,data)
    case codec
    when 'arj7'
      run("#{HOME}/gup/unix/gup",'a','-m7','-e','out.arj','input')
      return codec,arj(File.binread('out.arj'),data)
    when 'strinkler'
      run("#{HOME}/STrinkler/src/STrinkler",'-1','-d','input','stream')
    when 'lzma'
      system('xz','-c','--format=raw','--lzma1=preset=9','input',out:'stream',exception:true)
    else
      algo=codec.split('-').first
      raise "Unknown codec #{codec}" unless %w[auto zx0 deflate lz4-normal lz4-fastest lz4-smallest].include?(codec)
      run("#{HOME}/lp/L-Packer",'input','out','-data',*(codec=='auto' ? [] : ["-#{algo}"]))
      file=File.binread('out')
      tag,original,len=file.unpack('a4NN')
      actual=TAGS.fetch(tag)
      raise 'Invalid LP data' unless original==data.size && len==file.size-12 &&
        (codec=='auto' || actual.split('-').first==algo)
      return codec=='auto' ? actual : codec,file.byteslice(12..)
    end
    [codec,File.binread('stream')]
  end

  def pack(codec,data,dir=nil)
    data=data.b
    raise 'Empty input' if data.empty?
    dest=File.expand_path(dir) if dir
    Dir.mktmpdir do |tmp|
      Dir.chdir(tmp) do
        File.binwrite('input',data)
        name,packed=encode(codec,data)
        decoder="#{HOME}/#{name}.bin"
        File.binwrite('block',packed)
        info={codec:name,original:data.size,packed:packed.size,decoder:File.size(decoder),
              sha256:Digest::SHA256.hexdigest(data)}
        if File.executable?("#{HOME}/probe")
          cycles,stack=run("#{HOME}/probe",decoder,'block','input').split.map(&:to_i)
          info.merge!(cycles:cycles,stack:stack)
        end
        if dest
          Dir.mkdir(dest)
          File.binwrite("#{dest}/data.bin",packed+"\0"*8)
          File.binwrite("#{dest}/decode.bin",File.binread(decoder))
          File.write("#{dest}/sizes.i","Pack68Size equ #{packed.size}\nPack68Output equ #{data.size}\n")
          File.write("#{dest}/manifest.json",JSON.pretty_generate(info)+"\n")
        end
        info
      end
    end
  end

  # Cache des blocs L-Packer à décodeur connu. Le fichier contient le
  # seul flux utile. Chaque chargeur fournit ses huit octets de garde.
  def cached_stream(codec,data,path)
    raise 'Expected a fixed L-Packer codec' unless %w[zx0 deflate lz4-normal lz4-fastest lz4-smallest].include?(codec)
    key=Digest::SHA256.new.update(codec).update(Digest::SHA256.digest(data))
    %W[lp/L-Packer #{codec}.bin].each{|name|key.update(Digest::SHA256.file("#{HOME}/#{name}").digest)}
    checksum="#{path}.sha256"
    if File.file?(path) && File.file?(checksum)
      stream=File.binread(path)
      return stream if key.dup.update(stream).hexdigest==File.read(checksum)
    end
    Dir.mktmpdir('pack68-',File.dirname(File.expand_path(path))) do |tmp|
      info=pack(codec,data,"#{tmp}/block")
      stream=File.binread("#{tmp}/block/data.bin",info.fetch(:packed))
      File.binwrite("#{tmp}/stream",stream)
      File.write("#{tmp}/checksum",key.update(stream).hexdigest)
      File.rename("#{tmp}/stream",path)
      File.rename("#{tmp}/checksum",checksum)
      stream
    end
  end

  # Image attendue à la base du banc, $10000.
  def image(data)
    program=NgPrg.new(data)
    raise 'Invalid TOS segments' if program.ram>8388608
    program.image(0x10000)
  end

  # Version figée de STrinkler. A4 et A5 pointent déjà après le
  # bootstrap. Les deux tailles absolues dépassent la zone de cette
  # longueur. Rendre les déplacements relatifs au début du flux.
  def adjust_strinkler(packed)
    size=packed[2,4].unpack1('N')
    total=size+packed[10,4].unpack1('N')
    header=0x4a+packed[0x4a,2].unpack1('n')-28
    raise 'Unexpected STrinkler bootstrap' unless header==276 && size.even? &&
      packed[0x48,20]==[0x4bfa,0xe6,0x284d,0x203c,size,0xdbc0,0xd9fc,total].pack('nnnnNnnN')
    packed[0x50,4]=[size-header].pack('N')
    packed[0x58,4]=[total-header].pack('N')
  end

  def prg(codec,input,output)
    data=File.binread(input)
    raise 'Expected a TOS program' unless data.size>=28 && data.start_with?("\x60\x1a".b)
    expected=image(data)
    info={original:data.size}
    cmd=case codec
        when 'auto','lz4','zx0','deflate'
          ["#{HOME}/lp/L-Packer",'source.prg','out.prg',*(codec=='auto' ? [] : ["-#{codec}"])]
        when 'strinkler'
          ["#{HOME}/STrinkler/src/STrinkler",'-1','source.prg','out.prg']
        else raise 'Unsupported PRG codec'
        end
    result=Dir.mktmpdir do |tmp|
      Dir.chdir(tmp) do
        File.binwrite('source.prg',data)
        run(*cmd)
        packed=File.binread('out.prg')
        if codec=='strinkler'
          adjust_strinkler(packed)
        else
          # La boucle de nettoyage de L-Packer efface par groupes de
          # huit octets et peut terminer un groupe au-delà de la BSS.
          packed[10,4]=[packed[10,4].unpack1('N')+8].pack('N')
        end
        if File.executable?("#{HOME}/probe")
          File.binwrite('expected',expected)
          File.binwrite('loaded',image(packed))
          cycles,stack=run("#{HOME}/probe",'--prg','loaded','expected').split.map(&:to_i)
          info.merge!(cycles:cycles,stack:stack)
        end
        packed
      end
    end
    raise 'Invalid packed PRG' unless result.start_with?("\x60\x1a".b) && result.size>=28+result[2,8].unpack('NN').sum
    File.open(output,'wbx'){|f| f.write(result)}
    info.merge(packed:result.size)
  end
end

if $PROGRAM_NAME==__FILE__
  mode,codec,input,dest=ARGV
  warn "No probe installed, output will be unverified" unless File.executable?("#{Pack68::HOME}/probe")
  abort 'Usage: pack.rb data|prg CODEC INPUT OUTPUT' unless ARGV.length==4 && %w[data prg].include?(mode)
  puts JSON.generate(mode=='data' ? Pack68.pack(codec,File.binread(input),dest) : Pack68.prg(codec,input,dest))
end
