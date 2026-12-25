# Lire une banque réelle depuis AUTO sans accélération du lecteur.
# Le compteur VBL du TOS inclut GEMDOS et les interruptions. Garder les
# sorties dans des zones distinctes pour le contrôle intégral après coup.
require 'tmpdir'
require 'fileutils'

name,path,*args=ARGV
abort 'Usage: ruby benchmarks/bank_disk.rb Scene out/GAME ONE=one.bin TWO=two.bin' unless
  name&.match?(/\A[A-Za-z][A-Za-z0-9_]*\z/) && path && args.size.between?(1,128)
inputs=args.map do |spec|
  key,file=spec.split('=',2)
  abort 'Expected NAME=path' unless file && key.match?(/\A[A-Z_][A-Z_0-9]{0,14}\z/)
  [key,File.binread(file)]
end
root=ENV.fetch('NEOST_ROOT')
sdk=File.expand_path('..',__dir__)
frames=Integer(ENV.fetch('FRAMES',1800))
$stdout.sync=true
Dir.mktmpdir do |w|
  FileUtils.cp(path+'.PAK',"#{w}/LEVELS.PAK")
  FileUtils.cp(path+'.i',"#{w}/readers.i")
  zones=[]
  calls=inputs.each_with_index.map do |(key,expected),i|
    prefix="#{name}_#{key}"
    zones << <<~ASM
      Output#{i} ds.b #{prefix}_Bytes
          ifne #{prefix}_Bytes-#{expected.size}
          fail "Unexpected output size for #{key}"
          endc
          even
    ASM
    <<~ASM
      Entry#{i}
          lea Archive,a0
          move.l ##{prefix}_Index,d1
          bsr NgRessourceRapide
          tst.l d0
          bne Failed
          movea.l a1,a0
          move.l d1,d0
          lea Output#{i},a1
          lea Output#{i}+#{prefix}_Bytes,a4
          lea Work,a6
          jsr #{prefix}_Load
          tst.l d0
          bne Failed
          bsr Time
          move.l d0,Times+#{8+4*i}
    ASM
  end
  File.write("#{w}/test.s",<<~ASM)
    NG_BANK equ 1
        section text
    Entry
        bsr Time
        move.l d0,Times
        lea Filename,a0
        lea Archive,a1
        move.l ##{name}Stored,d0
        bsr NgChargeBanque
        cmp.l ##{name}Stored,d0
        bne Failed
        bsr Time
        move.l d0,Times+4
    #{calls.join}
        move.l #'NGOK',Report
        move.l #'DISK',Report+4
        pea Halt
        move.w #38,-(sp)
        trap #14
    Failed
        clr.w -(sp)
        trap #1
    Time
        pea Clock(pc)
        move.w #38,-(sp)
        trap #14
        addq.l #6,sp
        rts
    Clock
        move.l $466.w,d0
        rts
    Halt
        stop #\$2700
        bra.s Halt
    Filename dc.b 'A:',92,'LEVELS.PAK',0
        even
        include "include/asm/neost.i"
        include "#{w}/readers.i"
        section bss
    Archive ds.b #{name}Stored
    Work ds.b #{name}Work
    Report ds.l 2
    Times ds.l #{2+inputs.size}
    #{zones.join("\n")}
  ASM
  prg="#{w}/TEST.PRG"
  disk="#{w}/test.st"
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
         "-I#{sdk}",'-o',prg,"#{w}/test.s",exception:true)
  raise 'Split this test for 1 MiB' if File.binread(prg,12,2).unpack('N3').sum>750000
  system('sh',"#{sdk}/tools/disque.sh",disk,'NGBTEST',prg,"#{w}/LEVELS.PAK",exception:true)
  bytes=File.size("#{w}/LEVELS.PAK")
  puts "machine,bytes,read_vbl,read_KiB_per_s,decode_vbl,total_vbl,#{inputs.map(&:first).join(',')}"
  [['st',104],['ste',162]].each do |machine,rom|
    file="#{w}/#{machine}.ram"
    system("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",'--machine',machine,
           '--mem','1m','--disk',disk,'--disk-ro','--frames',frames.to_s,
           '--dump-at',(frames-1).to_s,'0','1048576',file,out:File::NULL,err:"#{w}/log",exception:true)
    ram=File.binread(file)
    marker=ram.rindex('NGOKDISK')
    raise "Incomplete boot on #{machine}, check the bank or increase FRAMES" unless marker
    pos=marker+8
    times=ram.unpack("N#{inputs.size+2}",offset:pos)
    pos+=times.size*4
    inputs.each do |key,expected|
      raise "Output mismatch on #{machine}: #{key}" unless ram.byteslice(pos,expected.size)==expected
      pos+=expected.size+expected.size%2
    end
    read=times[1]-times[0]
    raise 'Invalid VBL counter' unless read>0 && times==times.sort
    blocks=times.drop(1).each_cons(2).map{|a,b|b-a}
    puts [machine,bytes,read,(bytes*50.0/1024/read).round(2),blocks.sum,read+blocks.sum,*blocks].join(',')
  end
end
