require_relative 'ngfixture'
require 'open3'

def asset_project(w)
  dir = "#{w}/c"
  Dir.mkdir(dir)
  # Le DMA emprunte directement les données de la banque A.
  sound = ['NGP1',1,0,6258,256].pack('a4CCnN')+[64,-64].pack('c*')*128
  banks = {'COMMON'=>{'COLORS'=>"\0"*32,'RARE'=>'abc'},'A'=>{'HALL'=>sound},
           'B'=>{'SHOP'=>'shop'},'C'=>{'EXIT'=>'exit'}}
  banks.each do |bank,assets|
    args = assets.map do |name,bytes|
      File.binwrite("#{w}/#{name}",bytes)
      "#{name}=#{w}/#{name}"
    end
    system(NGTOOL,'bank',*args,'-o',"#{dir}/#{bank}.NGB",out:File::NULL,exception:true)
  end
  list = "#{dir}/scene.txt"
  File.write(list,"# Bank, resource, type, scenes\nCOMMON COLORS PAL 7\nCOMMON RARE RAW 1\nA HALL NGP1 1\nB SHOP RAW 2\nC EXIT RAW 4\n")
  {'asm'=>'ids.i','c'=>'ids.h'}.each do |format,file|
    system(NGTOOL,'manifest',list,'--format',format,'-o',"#{w}/#{file}",out:File::NULL,exception:true)
  end
  list
end

if $PROGRAM_NAME==__FILE__
  Dir.mktmpdir do |w|
    list = asset_project(w)
    source = File.binread(list)
    asm = File.read("#{w}/ids.i")
    c = File.read("#{w}/ids.h")
    ids = asm.scan(/^(NG_\w+) equ \$(\h+)/).to_h
    raise 'C and VASM identifiers differ' unless ids==c.scan(/^#define (NG_\w+) 0x(\h+)u/).to_h
    raise 'Unexpected IDs' unless ids['NG_ID_SHOP'].hex==3 && ids['NG_OWNER_SHOP'].hex==2 &&
      ids['NG_CRC_RARE'].hex==Zlib.crc32('abc') && ids['NG_BANK_MASK_COMMON'].hex==7
    File.write("#{w}/check.c",%Q{#include "ids.h"\n#if NG_ID_EXIT != 4 || NG_SIZE_COLORS != 32\n#error Invalid IDs\n#endif\n})
    system(ENV.fetch('CC','cc'),'-fsyntax-only',"#{w}/check.c",exception:true)
    reject = lambda do |*args|
      raise "Unexpected success #{args}" if system(NGTOOL,*args,out:File::NULL,err:File::NULL)
    end
    [source.sub('RARE','COLORS'),source.sub('RAW','NGP1'),source.sub('PAL 7','PAL 0'),
     source.sub('PAL 7','PAL 4294967296'),source.sub('PAL','BAD'),source.sub('COMMON RARE RAW 1',''),
     source.sub("COMMON COLORS PAL 7\nCOMMON RARE RAW 1","COMMON RARE RAW 1\nCOMMON COLORS PAL 7"),
     source+"COMMON EXTRA RAW 4\n"].each do |bad|
      File.write(list,bad)
      reject.call('manifest',list,'--format','asm','-o',"#{w}/ids.i")
      raise 'Previous output overwritten' unless File.read("#{w}/ids.i")==asm
    end
    File.binwrite(list,source)
    reject.call('manifest',list,'--format','asm','-o',"#{w}/c/A.NGB")
    reject.call('manifest',list,'--format','c','-o',list)
    bytes = %w[COMMON A B].sum{|n|File.size("#{w}/c/#{n}.NGB")}
    args = [NGTOOL,'budget','--transition',list,'1','2','--reserve','128k','--ram']
    result,status = Open3.capture2(*args,(bytes+131072).to_s)
    raise 'Shared bank counted twice' unless status.success? && result.include?('Free bytes: 0')
    _,status = Open3.capture2e(*args,(bytes+131071).to_s)
    raise 'Peak not enforced' unless status.exitstatus==2
    logs = [[1,0,1,0,0],[6,0,0,2,4]].each_with_index.map do |masks,i|
      path = "#{w}/#{i}.log"
      File.binwrite(path,[Zlib.crc32(source),*masks].pack('N*'))
      path
    end
    report,status = Open3.capture2(NGTOOL,'audit',list,*logs)
    raise 'Audit merge' unless status.success? && report.lines.grep(/^unseen/)==["unseen RARE scenes=00000001\n"]
    File.binwrite(logs.first,[0,1,0,1,0,0].pack('N*'))
    reject.call('audit',list,*logs)
    File.binwrite(logs.first,'bad')
    reject.call('audit',list,*logs)
    # Les signatures seules ne suffisent pas pour les tables typées.
    {'NGF1'=>[1,0,1,4095,0],'NGS1'=>[1,0,0,1,0,0,0],
     'NGD1'=>[1,0,0,0,16,16],'NGR1'=>[0,0,50,1,1,0]}.each do |type,words|
      File.write(list,"T TABLE #{type} 2147483648\n")
      data = type+words.pack('n*')
      [data,data.chop].each do |bytes|
        File.binwrite("#{w}/table",bytes)
        system(NGTOOL,'bank',"TABLE=#{w}/table",'-o',"#{w}/c/T.NGB",out:File::NULL,exception:true)
        ok = system(NGTOOL,'manifest',list,'--format','asm','-o',"#{w}/table.i",out:File::NULL,err:File::NULL)
        raise "Typed record #{type}" unless ok==(bytes==data)
      end
    end
    puts 'NG_ASSET: identifiers, CRC, aliases, transition peak and replay logs OK'
  end
end
