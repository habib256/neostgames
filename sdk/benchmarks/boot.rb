# Chronométrer la disquette jusqu'à l'installation de la VBL d'un jeu.
# Vérifier les premiers octets du gestionnaire après relogement, pour ne
# pas confondre avec un vecteur intermédiaire du TOS ou du lanceur.
require 'tmpdir'
require 'open3'
require 'fileutils'
require 'csv'

disk,prg,listing,handler,*banks=ARGV
abort 'Usage: ruby benchmarks/boot.rb game.st raw.prg raw.lst Vbl [Bank=raw.bin ...]' unless handler
root=ENV.fetch('NEOST_ROOT')
timeout=Integer(ENV.fetch('FRAMES',5000))
raw=File.binread(prg)
magic,text,data,bss,symbols,_,_,absolute=raw.unpack('nN6n')
abort 'Expected a relocatable TOS executable without symbols' unless magic==0x601a &&
  symbols==0 && absolute==0 && raw.size>=28+text+data+4
labels=File.binread(listing).scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |name,section,offset|
  [name,offset.hex+[0,text,text+data][section.to_i]]
end
vbl=labels.fetch(handler)
ram=text+data+bss
abort 'Expected an even handler address in TEXT' unless vbl.even? && vbl+4<=text
regions=banks.map do |spec|
  name,path=spec.split('=',2)
  abort 'Expected Label=path' unless path && labels.key?(name)
  size=File.size(path)
  abort 'Bank outside the program' unless size>0 && labels[name]+size<=ram
  [name,labels[name],File.binread(path)]
end

# Le PC se rapporte au PRG brut. Une adresse absolue peut traverser
# n'importe lequel des deux bords de la signature.
length=[16,text-vbl].min
start=[vbl-4,0].max
signature=raw.byteslice(28+start,[vbl+length+4,text+data].min-start)
relocs=[]
pos=28+text+data
at=raw.unpack1('N',offset:pos)
pos+=4
unless at.zero?
  loop do
    abort 'Invalid TOS relocation' unless at.even? && at+4<=text+data
    break if at>=vbl+length
    relocs << at-start if at+4>vbl
    byte=loop do
      byte=raw.getbyte(pos) or abort 'Truncated TOS relocation'
      pos+=1
      break byte if byte!=1
      at+=254
    end
    break if byte.zero?
    at+=byte
  end
end

$stdout.sync=true
Dir.mktmpdir do |w|
  copy="#{w}/boot.st"
  FileUtils.cp(disk,copy)
  list,rc=Open3.capture2('mdir','-i',copy,'-b','::/AUTO/*.PRG')
  abort 'Expected one AUTO program' unless rc.success? && list.lines.size==1
  auto,rc=Open3.capture2('mtype','-i',copy,list.strip,binmode:true)
  abort 'AUTO and raw PRG memory sizes differ' unless rc.success? && auto.unpack1('n')==0x601a &&
    auto.unpack('@2N3').sum==ram
  puts 'machine,program,raw_bytes,auto_bytes,ram_bytes,vbl_frame,seconds,checked_bank_bytes'
  [['st',104],['ste',162]].each do |m,rom|
    cmd=["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
         '--machine',m,'--mem','1m','--disk',copy,'--disk-ro','--server']
    IO.popen(cmd,'r+',err:"#{w}/log") do |io|
      send_cmd=lambda do |line|
        io.puts line
        reply=io.gets
        raise "#{m}: failed #{line} (#{reply})" unless reply&.start_with?('ok')
        reply.split.last
      end
      read=lambda{|addr,n|[send_cmd.call("peek #{addr.to_s(16)} #{n}")].pack('H*')}
      frame=0
      base=nil
      while frame<timeout
        send_cmd.call('run 1')
        frame+=1
        target=read.call(0x70,4).unpack1('N')
        addr=target-vbl
        next unless target.even? && addr>=0x100 && addr+ram<=1048576
        sample=signature.dup
        relocs.each{|i|sample[i,4]=[sample.unpack1('N',offset:i)+addr].pack('N')}
        next unless read.call(target,length)==sample.byteslice(vbl-start,length)
        base=addr
        break
      end
      raise "#{m}: VBL handler not found within #{timeout} frames" unless base
      regions.each do |name,offset,expected|
        (0...expected.size).step(128) do |i|
          block=expected.byteslice(i,128)
          raise "#{m}: mismatch in #{name} at #{i}" unless read.call(base+offset+i,block.size)==block
        end
      end
      io.puts 'quit'
      io.close_write
      io.read
      puts CSV.generate_line([m,File.basename(prg),raw.size,auto.size,ram,frame,frame/50.0,regions.sum{|_,_,b|b.size}])
    end
    raise "Emulator failed on #{m}: #{$?} #{File.read("#{w}/log").lines.last}" unless $?.success?
  end
end
