require_relative '../tools/headless'
require_relative '../tools/prg'

# La suite hôte parle à un serveur factice, sans ROM ni installation NeoST.
fake = <<~'RUBY'
  STDOUT.sync=true
  abort 'Server mode missing' unless ARGV==['--server']
  probes=0
  while line=STDIN.gets
    case line.chomp
    when 'run 1' then puts 'ok frame=1 screen=abc'
    when 'run 3' then puts 'ok frame=3'
    when 'peek 70 4' then puts 'ok 00010002'
    when 'peek 10002 4'
      probes+=1
      puts(probes<3 ? 'ok 11111111' : 'ok 0001000e')
    when 'peek a0 2' then puts 'ok fffe'
    when 'peek a2 1' then puts 'ok 80'
    when 'peek a4 4' then puts 'ok 80000000'
    when 'peek a8 4' then puts 'ok ff'
    when 'peek 123 4096' then puts 'ok '+'00ff'*2048
    when 'peek 1123 4096' then puts 'ok '+'abcd'*2048
    when 'peek 2123 1' then puts 'ok 80'
    when 'peek 2123 2' then puts 'ok 80'
    when 'poke a0 fffe', 'poke a2 80', 'poke a4 80000000' then puts 'ok'
    when 'end' then break
    when 'bad' then puts 'okay'
    else puts 'err unknown command'
    end
  end
RUBY
def refuse(message)
  yield
rescue RuntimeError, ArgumentError, RangeError => e
  raise unless e.message.include?(message)
else
  raise "Expected failure: #{message}"
end

NgHeadless.open([RbConfig.ruby,'-e',fake,'--']) do |server|
  raise 'Incomplete reply' unless server.command('run 1')=="ok frame=1 screen=abc\n"
  raise 'Wrong byte order' unless server.peek(0x70,4)=="\0\1\0\2"
  raw=[0x601a,6,0,0,0,0,0,0,0,14,2,0].pack('nN6nnNNC')
  prg=NgPrg.new(raw,"00: \"text\" (0-6)\nVbl 00:00000002\n")
  refuse('not found'){server.wait_vbl(prg,'Vbl',frames:1)}
  raise 'VBL relocation or final step' unless server.wait_vbl(prg,'Vbl',frames:4,step:3)==[0x10000,4]
  [[0xa0,2,65534,-2],[0xa2,1,128,-128],[0xa4,4,0x80000000,-0x80000000]].each do |at,n,u,s|
    raise 'Unsigned read' unless server.read(at,n)==u
    raise 'Signed read' unless server.read(at,n,signed:true)==s
    server.write(at,s,n)
    server.write(at,u,n)
  end
  refuse('invalid peek'){server.read(0xa8,4)}
  expected="\x00\xff".b*2048+"\xab\xcd".b*2048+"\x80".b
  raise 'Split memory read' unless server.peek(0x123,8193)==expected
  refuse('invalid peek at 2123'){server.peek(0x123,8194)}
  refuse('read length'){server.peek(0,0)}
  refuse('memory range'){server.peek(0xffffffff,2)}
  refuse('memory range'){server.write(-1,0)}
  refuse('integer width'){server.read(0,3)}
  refuse('does not fit'){server.write(0,65536)}
  refuse('does not fit'){server.write(0,-129,1)}
  refuse('integer width'){server.write(0,1,3)}
  ["run 1\nrun 2",""," \t","#test"," \t# comment"].each do |line|
    refuse('one server command'){server.command(line)}
  end
  refuse('unknown command'){server.command('unknown')}
  refuse('okay'){server.command('bad')}
  refuse('unexpected EOF'){server.command('end')}
end
NgHeadless.open([RbConfig.ruby,'-e','STDIN.gets; print "ok"','--']) do |server|
  refuse('incomplete reply'){server.command('hello')}
end
raise 'ST command' unless NgHeadless.command('st',root:'x').include?('x/roms/tos104uk.img')
raise 'STE command' unless NgHeadless.command('ste',root:'x').include?('x/roms/tos162uk.img')
cmd = NgHeadless.program_command('ste','blank.st','tmp drive/GAME.PRG','--frames','30',root:'x',zone:'us')
raise 'Program mount' unless cmd==['x/build/neost-headless','x/roms/tos162us.img','--machine','ste','--mem','1m',
  '--disk','blank.st','--disk-ro','--gemdos','tmp drive','--gemdos-ro','--auto','GAME.PRG','--frames','30']
save = NgHeadless.program_command('st','blank.st','c/GAME.PRG',writable:true,root:'x')
raise 'Save mount' unless save.include?('--disk-ro') && !save.include?('--gemdos-ro')
refuse('Duplicate GEMDOS filename') { NgHeadless.with_program('a/GAME.PRG','b/game.prg'){} }
trace = <<~'RUBY'
  abort 'Missing cycles' unless ENV['NEOST_TRACE_CYC']=='1'
  puts '>>> IRQ niveau 4', 'message', 'cyc=112 0000ABCD: move.w'
  puts 'cyc=136 0000ABCF: nop', '>>> IRQ niveau 6', 'cyc=168 00003000: rte'
RUBY
events = []
status = NgHeadless.each_instruction([RbConfig.ruby,'-e',trace]) do |pc,cycle,irq,line|
  events << [pc,cycle,irq,line.split.last]
end
raise 'IRQ timing' unless status.success? && events==[
  [0xabcd,112,:vbl,'move.w'],[0xabcf,136,nil,'nop'],[0x3000,168,:irq,'rte']]
NgHeadless.with_disk(__FILE__) do |path,_|
  raise 'Disk copy' if File.identical?(__FILE__,path) || !FileUtils.compare_file(__FILE__,path)
  rgb = "\x10\x20\x30".b*(416*285)
  rgb[((38+1)*416+48+2)*3,6] = 'ABCDEF'
  rgb[((38+2)*416+48+2)*3,6] = 'GHIJKL'
  rgb[((38+199)*416+48+319)*3,3] = 'END'
  File.binwrite(path,"P6\n416 285\n255\n"+rgb)
  raise 'Lost screen borders' unless NgHeadless.screen(path)==rgb
  viewport = NgHeadless.region(rgb)
  raise 'Invalid viewport' unless viewport.size==320*200*3 && viewport.end_with?('END')
  raise 'RGB stride' unless NgHeadless.region(rgb,2,1,2,2)=='ABCDEFGHIJKL'
  raise 'Sampled rows' unless NgHeadless.lines(path,[199,1])==[viewport[-960,960],viewport[960,960]]
  raise 'RGB row' unless NgHeadless.line(rgb,2)==viewport[1920,960]
  refuse('viewport'){NgHeadless.region(rgb,319,0,2,1)}
  refuse('viewport'){NgHeadless.line(rgb,-1)}
  refuse('screen row'){NgHeadless.lines(path,[200])}
  refuse('screen size'){NgHeadless.region('')}
  File.truncate(path,rgb.size)
  refuse('PAL screen'){NgHeadless.screen(path)}
  refuse('PAL screen'){NgHeadless.lines(path,[0])}
  File.binwrite(path,"P6\n416 276\n255\n"+rgb.byteslice(9*416*3..))
  refuse('PAL screen'){NgHeadless.screen(path)}
  raise 'NTSC viewport' unless NgHeadless.region(NgHeadless.screen(path,ntsc:true))==viewport
  header = ['YM6!LeOnArD!',2,0,0,2000000,50,0,0].pack('a12NNnNnNn')
  dump = header+"title\0\0capture\0"+(0...32).to_a.pack('C*')+'End!'
  File.binwrite(path,dump)
  raise 'YM frames' unless NgHeadless.ym_frames(path)==[(0...16).to_a,(16...32).to_a]
  File.truncate(path,dump.size-1)
  refuse('Incomplete YM6'){NgHeadless.ym_frames(path)}
  File.binwrite(path,dump.sub('YM6','YM5'))
  refuse('raw PAL YM6'){NgHeadless.ym_frames(path)}
  File.binwrite(path,header.byteslice(0,22))
  refuse('raw PAL YM6'){NgHeadless.ym_frames(path)}
end
puts 'Headless commands, memory access, errors and private disk copies OK'
