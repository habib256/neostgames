require_relative '../tools/prg'
require 'tmpdir'

def refuse(message)
  yield
rescue RuntimeError => e
  raise unless e.message.include?(message)
else
  raise "Expected failure: #{message}"
end

# La BSS est nommée avant DATA. Les constantes restent absolues.
listing = <<~LIST
  Sections:
  00: "text" (0-108)
  01: "bss" (0-6)
  02: "data" (0-4)

  Symbols by name:
  Start       00:00000000
  Buffer      01:00000002
  Bank        02:00000000
  Expanded    02:00000008
  Count        E:0000000A
LIST
header = [0x601a,264,4,6,2,0,7,0].pack('nN6n')
body = "\0".b*268
body[4,4] = [32].pack('N')
body[264,4] = [0xfffffff0].pack('N')
table = [4,1,6,0].pack('NCCC')
raw = header+body+'xx'+table
prg = NgPrg.new(raw,listing)
raise 'Header' unless [prg.size,prg.ram,prg.flags,prg.symbols]==[268,274,7,2]
raise 'Relocation offsets' unless prg.relocations==[4,264] && prg.table==table
raise 'Labels' unless prg.labels=={'Start'=>0,'Buffer'=>270,'Bank'=>264,'Expanded'=>272}
raise 'Constants' unless prg.equ=={'Count'=>10}
raise 'Code labels' unless prg.text_labels=={'Start'=>0}
[0x10000,0x51000].each do |base|
  image=prg.image(base)
  raise 'Relocated image' unless image==[0,base+32].pack('N2')+"\0"*256+[base-16].pack('N')+"\0"*6
end
raise 'Modified source' unless raw==header+body+'xx'+table
raise 'Last legal load address' unless prg.image(0x1000000-prg.ram).size==prg.ram
refuse('24-bit'){prg.image(0x1000000-prg.ram+2)}
refuse('load address'){prg.image(0x101)}
refuse('load address'){prg.image(-2)}
empty=header+body+'xx'
raise 'Empty table' unless NgPrg.new(empty+"\0"*4).image(2)==body+"\0"*6
absolute=empty.dup
absolute[26,2]=[1].pack('n')
raise 'Absolute PRG' unless NgPrg.new(absolute).image(2)==body+"\0"*6
refuse('header'){NgPrg.new(raw[0,27])}
refuse('header'){NgPrg.new('xx'+raw[2..])}
refuse('segments'){NgPrg.new(header+body)}
refuse('Missing relocation'){NgPrg.new(empty)}
refuse('Truncated relocation'){NgPrg.new(raw[0...-1])}
refuse('Truncated relocation'){NgPrg.new(empty+[4,1].pack('NC'))}
refuse('Bad relocation'){NgPrg.new(empty+[3,0].pack('NC'))}
refuse('Bad relocation'){NgPrg.new(empty+[266,0].pack('NC'))}
refuse('Bad relocation'){NgPrg.new(empty+[4,1,8,0].pack('NCCC'))}
refuse('Overlapping'){NgPrg.new(empty+[4,2,0].pack('NCC'))}
refuse('Unfinished'){NgPrg.new(empty+[4,1,0].pack('NCC'))}
raise 'Adjacent relocations' unless NgPrg.new(empty+[4,4,0].pack('NCC')).relocations==[4,8]
refuse('section sizes'){NgPrg.new(raw,listing.sub('108','106'))}
refuse('Missing VASM sections'){NgPrg.new(raw,'')}
refuse('Missing VASM symbols'){NgPrg.new(raw,listing.split('Symbols').first)}
Dir.mktmpdir do |w|
  # DATA est absente et la BSS impaire. VASM numérote donc la BSS 01.
  File.write("#{w}/small.s",<<~ASM)
        section text
    Start
        move.l #Buffer,d0
        rts
        section bss
    Buffer
        ds.b 3
  ASM
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
    '-L',"#{w}/small.lst",'-o',"#{w}/small.prg","#{w}/small.s",exception:true)
  small=NgPrg.read("#{w}/small.prg","#{w}/small.lst")
  raise 'VASM padding' unless small.data.zero? && small.bss==4 && small.labels.fetch('Buffer')==small.text
  raise 'VASM relocation' unless small.image(0x10000).unpack1('@2N')==0x10000+small.text
end
puts 'TOS headers, VASM labels, constants and relocations OK'
