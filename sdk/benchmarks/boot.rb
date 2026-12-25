# Chronométrer la disquette jusqu'à l'installation de la VBL d'un jeu.
# Vérifier les premiers octets du gestionnaire après relogement, pour ne
# pas confondre avec un vecteur intermédiaire du TOS ou du lanceur.
require_relative '../tools/prg'
require_relative '../tools/headless'
require 'open3'
require 'csv'

disk,prg,listing,handler,*banks=ARGV
abort 'Usage: ruby benchmarks/boot.rb game.st raw.prg raw.lst Vbl [Bank=raw.bin ...]' unless handler
timeout=Integer(ENV.fetch('FRAMES',5000))
program=NgPrg.read(prg,listing)
abort 'Expected a relocatable TOS executable without symbols' unless program.symbols.zero? && program.relocatable?
labels=program.labels
ram=program.ram
regions=banks.map do |spec|
  name,path=spec.split('=',2)
  abort 'Expected Label=path' unless path && labels.key?(name)
  size=File.size(path)
  abort 'Bank outside the program' unless size>0 && labels[name]+size<=ram
  [name,labels[name],File.binread(path)]
end

$stdout.sync=true
NgHeadless.with_disk(disk) do |copy,w|
  list,rc=Open3.capture2('mdir','-i',copy,'-b','::/AUTO/*.PRG')
  abort 'Expected one AUTO program' unless rc.success? && list.lines.size==1
  auto,rc=Open3.capture2('mtype','-i',copy,list.strip,binmode:true)
  abort 'AUTO and raw PRG memory sizes differ' unless rc.success? && auto.unpack1('n')==0x601a &&
    auto.unpack('@2N3').sum==ram
  puts 'machine,program,raw_bytes,auto_bytes,ram_bytes,vbl_frame,seconds,checked_bank_bytes'
  %w[st ste].each do |m|
    cmd=NgHeadless.command(m,'--disk',copy,'--disk-ro')
    log="#{w}/#{m}.log"
    NgHeadless.open(cmd,err:log) do |server|
      base,frame=server.wait_vbl(program,handler,frames:timeout)
      regions.each do |name,offset,expected|
        actual=server.peek(base+offset,expected.size)
        next if actual==expected
        i=expected.size.times.find{|pos|actual.getbyte(pos)!=expected.getbyte(pos)}
        raise "#{m}: mismatch in #{name} at #{i}"
      end
      puts CSV.generate_line([m,File.basename(prg),File.size(prg),auto.size,ram,frame,frame/50.0,regions.sum{|_,_,b|b.size}])
    end
  rescue StandardError
    warn File.readlines(log).last(5) if File.file?(log)
    raise
  end
end
