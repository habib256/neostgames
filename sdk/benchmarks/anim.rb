# La mesure porte sur une pose de la banque réelle. Isoler la pose permet
# de tester aussi des animations qui ne tiendraient pas en entier en RAM.
require 'tmpdir'
require_relative '../tests/probe'
require_relative 'phases'

path = ARGV.fetch(0)
frame = Integer(ENV.fetch('FRAME','0'),10)
require_relative '../tools/nga'
anim = Nga.new(File.binread(path))
pose = anim.pose(frame)
width,height,shifts,sparse = anim.width,anim.height,anim.shifts,anim.sparse
groups = (width/16+1)*height
report = PhaseReport.new(path,frame) if ENV['PHASES']=='1'
columns = ENV['COLUMNS']=='1'
strips = ENV['STRIPS']=='1'
cache = ENV['CACHE']=='1'
compact = ENV['COMPACT']=='1'
full = ENV['FULL']=='1'
abort 'CACHE requires STRIPS=1' if cache && !strips
abort 'COMPACT requires STRIPS=1 without CACHE' if compact && (!strips || cache)
unroll = Integer(ENV.fetch('UNROLL','0'),10)
abort 'FULL requires STRIPS=1, height up to 32 and no UNROLL' if full && (!strips || height>32 || unroll!=0)
abort 'UNROLL expects 0..32 with STRIPS=1' unless unroll.zero? || (strips && unroll.between?(1,32))
strip_flags = {}
strip_flags['NG_STRIPS_CACHE']=1 if cache
strip_flags['NG_STRIPS_COMPACT']=1 if compact
strip_flags['NG_STRIPS_FULL']=height if full
strip_flags['NG_STRIPS_UNROLL']=unroll if unroll>0
profiles = {'Masked'=>[pose,0]}
if columns || strips
  require_relative '../tools/pack'
  abort 'Columns and strips require a masked animation' unless sparse.zero?
end
if columns
  require_relative '../tools/columns'
  direct = NgColumns.encode([pose],width,height,shifts:shifts)
  packed,bytes = NgColumns.pack(direct,shifts:shifts)
  profiles['Columns'] = [direct,0]
  profiles['Packed columns'] = [packed,bytes]
end
if strips
  require_relative '../tools/strips'
  source,reserve,save = NgStrips.encode([pose],width,height,shifts:shifts,cache:cache,compact:compact)
  profiles['Strips'] = [source,reserve]
  puts "Optional strip save per draw: #{save} bytes"
end
if columns || strips
  profiles.each do |name,(data,bss)|
    puts "#{name}: frame=#{data.size} raidpack=#{RaidPack.compresse(data).size} bss=#{bss} ram=#{data.size+bss}"
  end
end

Dir.mktmpdir do |w|
  # Mesurer le TEXT réellement émis. Le programme de sonde réunit les
  # moteurs, alors qu'un jeu ne paie normalement que celui qu'il choisit.
  totals = {}
  if columns || strips
    require_relative '../tools/pack'
    profiles.each do |name,(data,bss)|
      flags = shifts==8 ? %w[-DNG_SPRITE_PAIRS=1] : []
      code = case name
             when 'Strips'
               strip_flags.each{|k,v|flags << "-D#{k}=#{v}"}
               'strips'
             when 'Columns','Packed columns'
               flags << '-DNG_COLUMNS_PACKED=1' if name=='Packed columns'
               'columns'
             else
               flags << '-DNG_SPRITE=1'
               'silhouette'
             end
      system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Fbin','-no-opt',*flags,
             '-o',"#{w}/renderer","asm/common/#{code}.i",exception:true)
      text = File.binread("#{w}/renderer")
      image = text+data
      totals[name] = [text.size,image.size,RaidPack.compresse(image).size,image.size+bss]
    end
  end
  File.binwrite("#{w}/frame.bin",pose)
  File.binwrite("#{w}/columns.bin",packed) if columns
  File.binwrite("#{w}/strips.bin",source) if strips
  File.write("#{w}/test.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    #{sparse==1 ? 'NG_SPARSE' : 'NG_SPRITE'} equ 1
    #{shifts==8 ? 'NG_SPRITE_PAIRS equ 1' : ''}
    #{columns ? "NG_COLUMNS equ 1\nNG_COLUMNS_PACKED equ 1" : ''}
    #{strips ? 'NG_STRIPS equ 1' : ''}
    #{strip_flags.map{|k,v|"#{k} equ #{v}"}.join("\n")}
        section text
        include "include/asm/neost.i"
    Demarre
        NgEntreePAL Retour
        move.l #Vertical,$70.w
        move.w #119,d7
    Attend
        stop #\$2300
        dbra d7,Attend
        move.w #\$2700,sr
        ifd NG_COLUMNS
        lea Dictionary,a0
        lea Bank,a1
    Init
        bsr NgColumnsInit
    FinInit
        endc
        ifd NG_STRIPS
        lea Stream,a0
        lea Source,a1
    Expand
        bsr NgStripsInit
    FinExpand
        endc
        moveq #0,d0
        move.w d0,Phase
    Boucle
        lea Pixels,a0
        lea Pose,a1
        move.w Phase,d0
        move.w ##{width/16+1},d1
        move.w ##{height},d2
    Dessin
        bsr #{sparse==1 ? 'NgSparse' : 'Silhouette'}
    FinDessin
        ifd NG_COLUMNS
        lea Pixels,a0
        lea Bank,a1
        move.w Phase,d0
        moveq #0,d1
    Cols
        bsr NgColumns
    FinCols
        endc
        ifd NG_STRIPS
        lea Pixels,a0
        lea Source,a1
        move.w Phase,d0
        moveq #0,d1
        ifd NG_STRIPS_CACHE
        subq.w ##{16/shifts},d0
        moveq ##{16/shifts},d2
    Predict
        bsr NgStripsPredict
    FinPredict
        move.w Phase,d0
        endc
    Strips
        bsr NgStrips
    FinStrips
        endc
        addq.w ##{16/shifts},Phase
        cmp.w #16,Phase
        blo Boucle
    Succes
        nop
    Echec
        NgSortiePAL
    Retour
        rts
    Vertical
        rte
        section data
    Pose incbin "#{w}/frame.bin"
        ifd NG_COLUMNS
    Bank incbin "#{w}/columns.bin"
        endc
        ifd NG_STRIPS
    Source incbin "#{w}/strips.bin"
        endc
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    Phase ds.w 1
    Pixels ds.b 32000
        ifd NG_COLUMNS
    Dictionary ds.b #{bytes}
        endc
        ifd NG_STRIPS
    Stream ds.b #{reserve}
        endc
  ASM
  labels = %w[Dessin FinDessin]
  labels += %w[Init FinInit Cols FinCols] if columns
  labels += %w[Expand FinExpand Strips FinStrips] if strips
  labels += %w[Predict FinPredict] if cache
  duration = 150+groups*shifts/(columns ? 200 : 400)
  duration += groups*shifts/200 if strips
  probe(w,labels,duration) do |m,times|
    draws = {'Dessin'=>sparse==1 ? 'Sparse' : 'Masked'}
    if columns
      puts "#{m} column init cycles=#{times.fetch('FinInit').first-times.fetch('Init').first}"
      draws['Cols'] = 'Columns'
    end
    if strips
      puts "#{m} strip init cycles=#{times.fetch('FinExpand').first-times.fetch('Expand').first}"
      draws['Predict'] = 'Predict' if cache
      draws['Strips'] = 'Strips'
    end
    cycles = draws.to_h do |label,kind|
      start,finish = times.fetch(label),times.fetch("Fin#{label}")
      raise 'Incomplete timing' unless start.size==shifts && finish.size==shifts
      samples = finish.zip(start).map{|a,b|a-b}
      prefix = columns || strips ? "#{kind} " : ''
      puts "#{m} #{prefix}frame=#{frame} shifts=#{shifts} cycles min=#{samples.min} mean=#{samples.sum.to_f/shifts} max=#{samples.max}"
      [kind,samples]
    end
    report&.print_cycles(m,cycles)
    unless totals.empty?
      puts 'machine,renderer,text,raw,raidpack,ram,init_cycles,draw_mean,draw_max,prepare_mean,tick_percent'
      totals.each do |name,sizes|
        samples = cycles.fetch(name=='Packed columns' ? 'Columns' : name)
        key = {'Packed columns'=>'Init','Strips'=>'Expand'}[name]
        init = key ? times.fetch('Fin'+key).first-times.fetch(key).first : 0
        draw = samples.sum.fdiv(shifts)
        prep = cache && name=='Strips' ? cycles.fetch('Predict').sum.fdiv(shifts) : 0
        puts [m,name,*sizes,init,draw,samples.max,prep,((draw+prep)*100/160256).round(2)].join(',')
      end
    end
  end
end
