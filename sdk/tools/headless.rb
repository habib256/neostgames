require 'fileutils'
require 'tmpdir'

# Client facultatif pour les tests. Les commandes et les réponses restent
# accessibles pour les sondes propres à chaque programme.
class NgHeadless
  SIGNED = {1=>'c',2=>'s>',4=>'l>'}.freeze
  UNSIGNED = {1=>'C',2=>'n',4=>'N'}.freeze
  PEEK_LIMIT = 4096

  def self.rom(machine,zone:'uk',root:ENV.fetch('NEOST_ROOT'))
    version = {'st'=>104,'ste'=>162}.fetch(machine)
    "#{root}/roms/tos#{version}#{zone}.img"
  end

  def self.command(machine,*args,mem:'1m',zone:'uk',root:ENV.fetch('NEOST_ROOT'))
    ["#{root}/build/neost-headless",rom(machine,zone:zone,root:root),
     '--machine',machine,'--mem',mem,*args]
  end

  def self.with_disk(source)
    Dir.mktmpdir('ng-disk-') do |dir|
      path = "#{dir}/game.st"
      FileUtils.cp(source,path)
      yield path,dir
    end
  end

  # Le dossier temporaire de l'essai possède la disquette, même si
  # plusieurs sondes se succèdent dans le même dossier.
  def self.blank_disk(dir)
    path = File.join(Dir.mktmpdir('ng-empty-',dir),'empty.st')
    File.open(path,'wb'){|file|file.truncate(720*1024)}
    system('mformat','-i',path,'-a','-t','80','-h','2','-s','9','::',exception:true)
    path
  end

  # Ne rendre visibles à GEMDOS que le programme et ses fichiers de données.
  # Les noms ne doivent pas se masquer une fois réunis à la racine de C:.
  def self.with_program(source,*assets)
    files = [source,*assets]
    names = files.map{|path|File.basename(path).upcase}
    raise ArgumentError,'Duplicate GEMDOS filename' unless names.uniq.size==names.size
    Dir.mktmpdir('ng-program-') do |dir|
      drive = File.join(dir,'c')
      Dir.mkdir(drive)
      FileUtils.cp(files,drive)
      yield blank_disk(dir),drive
    end
  end

  # Plusieurs lancements peuvent partager la même copie privée pour tester
  # une sauvegarde. L'écriture explicite sur C: laisse A: en lecture seule.
  def self.program_command(machine,disk,program,*args,writable:false,**options)
    mounts = ['--disk',disk,'--disk-ro','--gemdos',File.dirname(program)]
    mounts << '--gemdos-ro' unless writable
    command(machine,*mounts,'--auto',File.basename(program),*args,**options)
  end

  # Les tests de sortie et de synchronisation lisent aussi les bordures.
  # Accepter les captures 60 Hz seulement si le scénario le demande.
  PAL = "P6\n416 285\n255\n".b.freeze
  NTSC = "P6\n416 276\n255\n".b.freeze
  STRIDE = 416*3
  TOP = {285*STRIDE=>38,276*STRIDE=>29}.freeze

  def self.screen(path,ntsc:false)
    File.open(path,'rb') do |file|
      header = file.read(PAL.size)
      height = 285 if header==PAL
      height = 276 if ntsc && header==NTSC
      rgb = file.read if height
      raise "Unexpected #{ntsc ? 'PAL/NTSC' : 'PAL'} screen: #{path}" unless rgb && rgb.size==height*STRIDE
      rgb
    end
  end

  # Coordonnées relatives à la zone utile basse résolution. Les deux modes
  # laissent 47 lignes sous cette zone et 48 pixels de chaque côté.
  def self.region(rgb,x=0,y=0,width=320,height=200)
    unless [x,y,width,height].all?{|v|v.is_a?(Integer)} && x>=0 && y>=0 &&
           width>0 && height>0 && x+width<=320 && y+height<=200
      raise ArgumentError,'Region outside 320x200 viewport'
    end
    top = TOP.fetch(rgb.bytesize){raise ArgumentError,'Invalid screen size'}
    at = (top+y)*STRIDE+(48+x)*3
    return rgb.byteslice(at,width*3) if height==1
    Array.new(height){|i|rgb.byteslice(at+i*STRIDE,width*3)}.join
  end

  def self.line(rgb,y)
    region(rgb,0,y,320,1)
  end

  # Pour les longues séries de captures PAL, ne lire que les lignes sondées.
  def self.lines(path,rows)
    File.open(path,'rb') do |file|
      raise "Unexpected PAL screen: #{path}" unless file.read(PAL.size)==PAL && file.size==PAL.size+285*STRIDE
      rows.map do |y|
        raise ArgumentError,'Invalid screen row' unless y.is_a?(Integer) && y.between?(0,199)
        file.seek(PAL.size+(38+y)*STRIDE+48*3)
        line = file.read(320*3)
        raise "Short screen: #{path}" unless line && line.size==320*3
        line
      end
    end
  end

  # La trace indique l'interruption juste avant la première instruction
  # du gestionnaire. Conserver la ligne brute pour les sondes de registres.
  def self.each_instruction(cmd,err:File::NULL)
    irq = nil
    IO.popen({'NEOST_TRACE_CYC'=>'1'},cmd,err:err) do |io|
      io.each_line do |line|
        if line.start_with?('>>> IRQ')
          irq = line.include?('niveau 4') ? :vbl : :irq
        elsif line.start_with?('cyc=')
          space = line.index(' ')
          yield line[space+1,8].hex,line[4...space].to_i,irq,line
          irq = nil
        end
      end
    end
    $?
  end

  def self.ym_frames(path)
    ym = File.binread(path)
    magic,n,flags,drums,clock,hz,_,extra = ym.unpack('a12NNnNnNn')
    raise "Expected raw PAL YM6: #{path}" unless ym.bytesize>=34 && magic=='YM6!LeOnArD!' && flags==0 && drums==0 &&
      clock>0 && hz==50 && extra==0
    data = ym.byteslice(34..).split("\0",4)[3]
    raise "Incomplete YM6 dump: #{path}" unless data && data.size==n*16+4 && data.end_with?('End!')
    data.byteslice(0,n*16).bytes.each_slice(16).to_a
  end

  def self.open(cmd,err:File::NULL)
    server = new(cmd,err:err)
    begin
      yield server
    ensure
      server.close
    end
  end

  def initialize(cmd,err:File::NULL)
    @machine = cmd.include?('--machine') ? cmd.fetch(cmd.index('--machine')+1) : 'NeoST'
    @io = IO.popen([*cmd,'--server'],'r+',err:err)
  end

  def command(line)
    # Le serveur ignore les commentaires et les lignes vides sans répondre.
    raise ArgumentError,'Expected one server command' if line.match?(/[\r\n]|\A[ \t]*(?:#|\z)/)
    @io.puts(line)
    reply = @io.gets
    raise "#{@machine}: #{line}: incomplete reply" if reply && !reply.end_with?("\n")
    raise "#{@machine}: #{line}: #{reply || 'unexpected EOF'}" unless reply&.match?(/\Aok(?:\s|\z)/)
    reply
  end

  def close
    return if @io.closed?
    @io.close
    raise "#{@machine}: emulator failed (#{$?})" unless $! || $?.success?
  end

  def peek(address,length)
    raise ArgumentError,'Invalid read length' unless length.is_a?(Integer) && length.positive?
    check_address(address,length)
    # Le serveur limite chaque réponse à 4 Kio. Ne pas avancer l'émulation
    # entre deux morceaux d'une même image ou banque.
    bytes = ''.b
    while bytes.size<length
      at = (address+bytes.size).to_s(16)
      n = [length-bytes.size,PEEK_LIMIT].min
      hex = command("peek #{at} #{n}")[/\Aok (\h+)\r?\n\z/,1]
      raise "#{@machine}: invalid peek at #{at} (#{n} bytes)" unless hex && hex.size==2*n
      bytes << [hex].pack('H*')
    end
    bytes
  end

  # Entiers 68000, octet de poids fort en premier.
  def read(address,width=2,signed:false)
    format = (signed ? SIGNED : UNSIGNED).fetch(width){raise ArgumentError,'Invalid integer width'}
    peek(address,width).unpack1(format)
  end

  def write(address,value,width=2)
    raise ArgumentError,'Invalid integer width' unless UNSIGNED.key?(width)
    check_address(address,width)
    limit = 1 << (8*width)
    raise RangeError,'Integer does not fit' unless value.between?(-limit/2,limit-1)
    command("poke #{address.to_s(16)} #{format('%0*x',2*width,value & (limit-1))}")
  end

  # Une VBL intermédiaire du chargeur peut aussi pointer en RAM. Reloger
  # le programme avant de comparer les premiers octets du gestionnaire,
  # y compris les longs qui chevauchent un bord de la signature.
  def wait_vbl(program,handler,frames:5000,step:1,ram:1048576)
    vbl = program.text_labels.fetch(handler)
    raise 'Expected an even handler address in TEXT' unless vbl.even? && vbl+4<=program.text
    raise ArgumentError,'Invalid frame step' unless step.positive?
    length = [16,program.text-vbl].min
    candidate = signature = nil
    frame = 0
    while frame<frames
      n = [step,frames-frame].min
      command("run #{n}")
      frame += n
      target = read(0x70,4)
      base = target-vbl
      next unless base.even? && base>=0x100 && base+program.ram<=ram
      if candidate!=base
        candidate = base
        signature = program.image(base).byteslice(vbl,length)
      end
      return [base,frame] if peek(target,length)==signature
    end
    raise "#{@machine}: #{handler} not found within #{frames} frames"
  end

  private

  def check_address(address,length)
    raise RangeError,'Invalid memory range' unless address.is_a?(Integer) && address>=0 && address+length<=0x100000000
  end
end

if __FILE__==$PROGRAM_NAME
  machine,mode,source,*args = ARGV
  abort 'Usage: headless.rb st|ste disk|prg FILE [OPTIONS]' unless %w[st ste].include?(machine) &&
    %w[disk prg].include?(mode) && source
  if mode=='disk'
    NgHeadless.with_disk(source) do |disk|
      system(*NgHeadless.command(machine,'--disk',disk,'--disk-ro',*args),exception:true)
    end
  else
    NgHeadless.with_program(source) do |disk,drive|
      program = File.join(drive,File.basename(source))
      system(*NgHeadless.program_command(machine,disk,program,*args),exception:true)
    end
  end
end
