# Sélection d'un bloc externe à la construction. Le programme garde le
# décodeur et tous les paramètres de l'inverse dans son TEXT de confiance.
require 'json'
require 'digest'
require 'tmpdir'
require_relative 'dense'
require_relative 'pack'
require_relative 'prediction'
require_relative 'storage'

module NgSelect
  CLOCK = 160256*50
  Layout = Struct.new(:name,:data,:inverse,:work,:table)
  Candidate = Struct.new(:layout,:codec,:stream,:stored,:code,:work,:stack,:cycles) do
    def total = stored+code.bytesize
    def ram = total+stored%2+layout.data.bytesize+layout.data.bytesize%2+work+stack
    def ms = cycles && cycles.values.max*1000.0/CLOCK
    def key
      Digest::SHA256.new.update([code.size,stream.size].pack('N2')).update(code).update(stream).hexdigest
    end
    def cost(rate)
      rate ? ms+1000.0*total/(1024*rate) : total
    end
    def metrics
      {filter:layout.name,codec:codec,packed:stream.size,stored:stored,code:code.size,total:total,
       workspace:work,stack:stack,ram:ram,cycles:cycles,ms:ms,key:key}
    end
  end
  module_function

  def words(bytes)
    bytes.unpack('n*').each_slice(8).map{|line|"    dc.w "+line.map{|w|"$%04x"%w}.join(',')}.join("\n")
  end

  # Une colonne est un groupe de huit octets par ligne. Borner la réserve
  # à 4 Kio et conserver telle quelle la dernière bande incomplète.
  def columns(data,pitch)
    raise ArgumentError,'Expected a pitch of 1..512 planar groups' unless pitch.between?(8,4096) && pitch%8==0
    rows = [4096/pitch,data.size/pitch].min
    return if rows<2 || pitch==8
    block = rows*pitch
    n = data.size/block
    packed = ''.b
    n.times do |i|
      start = i*block
      (pitch/8).times do |x|
        rows.times{|y|packed << data.byteslice(start+y*pitch+x*8,8)}
      end
    end
    packed << data.byteslice(packed.size..)
    inverse = <<~ASM
          move.l ##{n},d0
      .NextTile
          movea.l a0,a2
          movea.l a6,a3
          move.w ##{block/4-1},d1
      .KeepTile
          move.l (a2)+,(a3)+
          dbra d1,.KeepTile
          movea.l a6,a3
          move.w ##{pitch/8-1},d1
      .NextColumn
          movea.l a0,a4
          move.w ##{rows-1},d2
      .NextRow
          move.l (a3)+,(a4)+
          move.l (a3)+,(a4)+
          lea #{pitch-8}(a4),a4
          dbra d2,.NextRow
          addq.l #8,a0
          dbra d1,.NextColumn
          adda.l ##{block-pitch},a0
          subq.l #1,d0
          bne .NextTile
    ASM
    Layout.new("columns-#{pitch}",packed,inverse,block)
  end

  # Le pas et la taille sont connus. Garder la table dans la description
  # Ruby et ne lier qu'une seule boucle pour toute la banque sur le ST.
  def delta_inverse(n,stride)
    code = stride<32768 ? "    lea #{stride}(a0),a2\n" : "    movea.l a0,a2\n    adda.l ##{stride},a2\n"
    words = (n-stride)/2
    while words>0
      count = [words,4*65536].min
      code << "    move.w ##{(count-1)/4},d3\n    bsr NgDelta4+#{(-count%4)*4}\n"
      words -= count
    end
    code
  end

  def layouts(data,strides,pitch,filters:nil)
    wanted = ->(name){!filters || filters.include?(name)}
    list = []
    plain = Layout.new('plain',data,'',0)
    list << plain if wanted.call('plain')
    if pitch && (!filters || filters.any?{|name|name.end_with?("columns-#{pitch}")})
      column = columns(data,pitch)
      list << column if column && wanted.call(column.name)
    end
    if data.size%8==0 && data.size<=65536*8
      [plain,column].compact.each do |base|
        packed = nil
        [false,true].each do |wide|
          tag = (wide ? 'pairs-wide' : 'pairs')+(base==column ? '+'+base.name : '')
          next unless wanted.call(tag)
          packed ||= Prediction.pairs(base.data)
          code = <<-ASM
                movea.l a6,a2
                bsr NgPairsInit
                movea.l a0,a1
                move.w ##{data.size/8-1},d7
                bsr NgPairs
          ASM
          code << "    suba.l ##{data.size},a0\n"+base.inverse if base==column
          list << Layout.new(tag,packed,code,[base.work,wide ? 4096 : 1024].max)
        end
      end
    end
    # L'inverse fait avancer A0 de la longueur des blocs complets.
    # Le prédicteur éventuel doit repartir de l'origine, queue comprise.
    blocks=[2048,8192].select{|block|data.size>=block}
    interleave=lambda do |block|
      <<-ASM
            movea.l a6,a1
            move.w ##{block/32-1},d6
            move.w ##{data.size/block-1},d7
            bsr NgInterleave
      ASM
    end
    blocks.each do |block|
      next unless wanted.call("split-#{block}")
      list << Layout.new("split-#{block}",Prediction.split_words(data,block:block),interleave.call(block),block/2)
    end
    strides.uniq.each do |stride|
      raise ArgumentError,'Invalid word stride' unless stride.even? && stride.between?(2,65534)
      n=data.size-data.size%2
      tag="delta-#{stride}+bytes"
      split=data.size%stride==0 && data.size<=131072 && stride<=32766 && wanted.call(tag)
      combined=blocks.select{|b|wanted.call("delta-#{stride}+split-#{b}")}
      next unless n>stride && (wanted.call("delta-#{stride}") || split || !combined.empty?)
      filter=Prediction.new(data)
      filter.ajouter(0,n,stride,0)
      code=delta_inverse(n,stride)
      delta=filter.encoder
      list << Layout.new("delta-#{stride}",delta,code,0,filter.table) if wanted.call("delta-#{stride}")
      combined.each do |block|
        inverse=interleave.call(block)+"    suba.l ##{data.size-data.size%block},a0\n"+code
        list << Layout.new("delta-#{stride}+split-#{block}",Prediction.split_words(delta,block:block),
                           inverse,block/2,filter.table)
      end
      next unless split
      # Désentrelacer avant les sommes cumulées. Les compteurs DBRA
      # portent au plus sur 65536 mots et les adresses restent en 32 bits.
      inverse=<<~ASM
            movea.l a0,a1
            movea.l a6,a2
            move.w ##{data.size/2-1},d0
        .SaveFields
            move.w (a1)+,(a2)+
            dbra d0,.SaveFields
            movea.l a0,a1
            movea.l a6,a2
            move.w ##{stride-1},d1
        .Field
            movea.l a1,a3
            move.w ##{data.size/stride-1},d0
        .Scatter
            move.b (a2)+,(a3)
            adda.w ##{stride},a3
            dbra d0,.Scatter
            addq.l #1,a1
            dbra d1,.Field
      ASM
      list << Layout.new(tag,Prediction.columns(delta,stride),inverse+code,data.size,filter.table)
    end
    list
  end

  # Une variante partage ses routines avec les autres blocs de la banque.
  # Le premier symbole désigne le début du module assemblé.
  PARTS={
    raid:  ['pack',%w[NG_PACK_SAFE_ONLY],%w[DecompacteSur]],
    fast:  ['pack',%w[NG_PACK_SAFE_ONLY NG_PACK_FAST],%w[DecompacteSur]],
    direct:['pack',%w[NG_PACK NG_PACK_SAFE_ONLY NG_PACK_FAST],%w[DecompacteSur]],
    dense: ['dense_safe',[],%w[NgDenseSafe]],
    pairs: ['pairs',[],%w[NgPairsInit NgPairs]],
    wide:  ['pairs',%w[NG_PAIRS_WIDE],%w[NgPairsInit NgPairs]],
    split: ['interleave',[],%w[NgInterleave]],
    delta: ['prediction',%w[NG_DELTA4_ONLY],%w[NgDelta4]]
  }.freeze

  def parts(layout,codec)
    decoder=case codec
    when 'dense' then :dense
    when /-direct\z/ then :direct
    when /-fast\z/ then :fast
    else :raid
    end
    inverse=case layout.name
    when /^pairs-wide/ then :wide
    when /^pairs/ then :pairs
    when /^split/ then :split
    when /^delta-\d+\+split-/ then return [decoder,:split,:delta]
    when /^delta/ then :delta
    end
    [decoder,inverse].compact
  end

  def module_source(part)
    file,flags=PARTS.fetch(part)
    flags.map{|k|"#{k} equ 1\n"}.join+"    include \"#{file}.i\"\n"
  end

  def entry(layout,codec,stored,length,label='Load')
    # A0/D0 source et longueur physique, A1/A4 sortie exacte, A6 réserve.
    # Le programme ne suit aucune instruction ou adresse lue dans le fichier.
    <<~ASM
      #{label}
          cmp.l ##{stored},d0
          bne .BadSize
          move.l a1,d1
          btst #0,d1
          bne .BadSize
          add.l ##{layout.data.size},d1
          bcs .BadSize
          cmpa.l d1,a4
          bne .BadSize
          move.l ##{length},d0
          move.l a1,-(sp)
          bsr #{codec=='dense' ? 'NgDenseSafe' : 'DecompacteSur'}
          movea.l (sp)+,a0
          tst.l d0
          bne .BadSize
      #{layout.inverse}
          moveq #0,d0
          rts
      .BadSize
          moveq #-1,d0
          rts
    ASM
  end

  def assemble_source(w,src)
    File.write("#{w}/loader.s",src)
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Fbin','-no-opt',
           "-I#{File.expand_path('../asm/common',__dir__)}",'-o',"#{w}/loader.bin","#{w}/loader.s",exception:true)
    File.binread("#{w}/loader.bin")
  end

  def assemble(w,layout,codec,stored,length)
    assemble_source(w,entry(layout,codec,stored,length)+parts(layout,codec).map{|part|module_source(part)}.join)
  end

  # Une seule compilation des outils C pour toutes les entrées d'une banque.
  def with_encoders(deep:false,codecs:nil,&block)
    encoders={'raid'=>->(raw){RaidPack.compresse(raw)},
              'lazy'=>->(raw){RaidPack.compresse(raw,lazy:true,depth:256)}}
    run=lambda do |dense|
      if codecs && (codecs & %w[optimal optimal-fast optimal-direct]).empty?
        block.call(encoders.merge('dense'=>dense))
      else
        RaidPack.with_optimal{|optimal|block.call(encoders.merge('optimal'=>optimal,'dense'=>dense))}
      end
    end
    codecs && !codecs.include?('dense') ? run.call(nil) : NgDense.with_encoder(deep:deep,&run)
  end

  # Pour un chargeur intégré, limiter la recherche aux lecteurs et
  # inverses compatibles avec son plan mémoire avant de les assembler.
  def candidates(data,sector:1,strides:[2,8,160],pitch:nil,codecs:nil,filters:nil,encoders:nil)
    raise ArgumentError,'Empty asset or larger than 1 MiB' unless data.bytesize.between?(1,1048576)
    raise ArgumentError,'Invalid sector size' unless sector.between?(1,65536)
    unless encoders
      return with_encoders(codecs:codecs) do |set|
        candidates(data,sector:sector,strides:strides,pitch:pitch,codecs:codecs,filters:filters,encoders:set)
      end
    end
    # Un chargeur déjà publié peut imposer le lecteur historique -fast.
    # Les trois lecteurs consomment exactement le même flux RaidPack.
    variants=encoders.compact.keys.flat_map{|k|k=='dense' ? [k] : [k,k+'-fast',k+'-direct']}
    raise ArgumentError,'Unknown codec' if codecs && !(codecs-variants).empty?
    variants &= codecs if codecs
    streams={}
    result=[]
    Dir.mktmpdir do |w|
      layouts(data.b,strides,pitch,filters:filters).each do |layout|
        choices=streams[layout.data] ||= {}
        readers={}
        variants.each do |codec|
          format=codec.delete_suffix('-fast').delete_suffix('-direct')
          stream=choices[format] ||= encoders.fetch(format).call(layout.data)
          stored=stream.size+(-stream.size%sector)
          work=[layout.work,codec=='dense' ? NgDense::WORKSPACE : 0].max
          key=[parts(layout,codec),stream.size]
          code=readers[key] ||= assemble(w,layout,codec,stored,stream.size)
          result << Candidate.new(layout,codec,stream,stored,code,work,codec=='dense' ? 36 : 20)
        end
      end
    end
    result
  end

  # Deux parseurs peuvent produire le même flux. Ne mesurer qu'une fois
  # chaque couple code/flux. Les mesures précédentes sont facultatives.
  def timed(list,previous={})
    groups=list.group_by(&:key)
    groups.each do |key,variants|
      pair=previous[key]
      if pair.is_a?(Hash) && pair.keys.sort==%w[st ste] && pair.values.all?{|v|v.is_a?(Integer) && v>0}
        variants.first.cycles=pair
      end
    end
    fresh=groups.values.map(&:first).reject(&:cycles)
    yield fresh unless fresh.empty?
    groups.each_value{|variants|variants.each{|v|v.cycles=variants.first.cycles}}
  end

  def choose(list,ram:nil,max_ms:nil,rate:nil,fastest:false)
    valid=list.select{|c|!ram || c.ram<=ram}
    if max_ms || rate || fastest
      raise 'Missing cycle measurements' if valid.any?{|c|!c.ms}
      valid=valid.select{|c|c.ms<=max_ms} if max_ms
    end
    valid.min_by{|c|[fastest ? c.ms : c.cost(rate),c.total,c.ms || 0,c.ram]}
  end

  def write(candidate,path,name)
    raise ArgumentError,'Invalid assembly label' unless name.match?(/\A[A-Za-z][A-Za-z0-9_]*\z/)
    c=candidate
    File.binwrite(path+'.PAK',c.stream.ljust(c.stored,"\0"))
    File.write(path+'.i',<<~ASM)
      ; #{c.codec} / #{c.layout.name}. A0,D0.L fichier, A1,A4 sortie, A6 travail.
      #{name}Stored equ #{c.stored}
      #{name}Packed equ #{c.stream.size}
      #{name}Bytes equ #{c.layout.data.size}
      #{name}Work equ #{c.work}
      #{name}Stack equ #{c.stack}
          even
      #{name}Load
      #{words(c.code)}
    ASM
  end
end

if __FILE__==$PROGRAM_NAME
  require 'optparse'
  build={}
  policy={}
  bank=false
  deep=false
  measure=false
  name='Asset'
  report=nil
  reuse=nil
  options=OptionParser.new do |o|
    o.banner="Usage: ruby tools/select.rb [options] input.bin out/SCENE\n       ruby tools/select.rb --bank [options] TITLE=title.bin MAP=map.bin out/GAME"
    o.on('--bank','Build a resident NGB1 bank with shared loaders'){bank=true}
    o.on('--dense-deep','Try more Dense parses at build time'){deep=true}
    o.on('--name LABEL','Prefix for assembly labels'){|v|name=v}
    o.on('--sector N',Integer,'File alignment in bytes'){|v|build[:sector]=v}
    o.on('--codecs LIST',Array,'Only try these comma-separated codecs'){|v|build[:codecs]=v}
    o.on('--filters LIST',Array,'Only try these comma-separated layouts'){|v|build[:filters]=v}
    o.on('--columns PITCH',Integer,'Try vertical groups, row pitch in bytes'){|v|build[:pitch]=v}
    o.on('--stride BYTES',Integer,'Try this delta stride (repeatable)'){|v|(build[:strides]||=[])<<v}
    o.on('--ram BYTES',Integer,'Maximum live bytes including code and stack'){|v|policy[:ram]=v}
    o.on('--measure','Measure using emulated ST and STE'){measure=true}
    o.on('--max-ms N',Float,'Limit measured decode including inverse filter'){|v|measure=true;policy[:max_ms]=v}
    o.on('--limit-ms NAME=MS','Tighter decode limit for one bank entry (repeatable)') do |spec|
      key,value=spec.split('=',2)
      ms=Float(value,exception:false)
      abort 'Expected NAME=MS with a positive time' unless ms && ms.finite? && ms.positive?
      (policy[:limits]||={})[key]=ms
    end
    o.on('--read-kib N',Float,'Minimize load time at this many KiB/s'){|v|measure=true;policy[:rate]=v}
    o.on('--fastest','Minimize measured decoding time'){measure=true;policy[:fastest]=true}
    o.on('--report PATH','Write JSON for all variants'){|v|report=v}
    o.on('--reuse PATH','Reuse matching ST and STE measurements from this JSON report'){|v|reuse=v;measure=true}
  end
  options.parse!
  abort options.to_s unless bank ? ARGV.size>=2 : ARGV.size==2
  path=ARGV.pop
  sources=if bank
    require_relative 'selected_bank'
    pairs=ARGV.map{|spec|spec.split('=',2)}
    abort 'Expected unique NAME=path arguments' unless pairs.all?{|k,v|k.match?(/\A[A-Z_][A-Z_0-9]{0,14}\z/) && v && !v.empty?} &&
      pairs.map(&:first).uniq.size==pairs.size && pairs.size<=128
    pairs.to_h
  else
    {name=>ARGV.first}
  end
  if policy[:limits]
    abort 'Use --limit-ms with known bank entries' unless bank && (policy[:limits].keys-sources.keys).empty?
  end
  abort 'Choose one time objective' if policy[:rate] && policy[:fastest]
  abort 'Budgets and throughput must be positive' unless policy.values.grep(Numeric).all?{|v|v.positive? && v.finite?}
  outputs=[path+'.PAK',path+'.i',report].compact
  conflicts=outputs.combination(2).to_a+outputs.product(sources.values)
  abort 'Use distinct input and output files' if conflicts.any?{|a,b|File.expand_path(a)==File.expand_path(b) || File.identical?(a,b)}
  sector=build.delete(:sector) || 1 if bank
  cache={}
  if reuse
    prior=JSON.parse(File.read(reuse))
    cache=prior.fetch('candidates').to_h{|c|[c['key'],c['cycles']]} if prior['clock']==NgSelect::CLOCK
  end
  sizes={}
  groups=NgSelect.with_encoders(deep:deep,codecs:build[:codecs]) do |set|
    sources.to_h do |key,src|
      data=File.binread(src)
      sizes[key]=data.size
      list=NgSelect.candidates(data,encoders:set,**build)
      if measure || policy[:limits]&.key?(key)
        NgSelect.timed(list.select{|c|!policy[:ram] || c.ram<=policy[:ram]},cache) do |fresh|
          require_relative '../benchmarks/select'
          NgSelectBench.measure(data,fresh)
          fresh.each{|c|cache[c.key]=c.cycles}
        end
      end
      [key,list]
    end
  end
  list=groups.values.first
  best=bank ? NgSelect::Bank.new(groups,sector).select(**policy) : NgSelect.choose(list,**policy)
  if report
    details=bank ? groups.flat_map{|key,items|items.map{|c|c.metrics.merge(asset:key)}} : list.map(&:metrics)
    File.write(report,JSON.pretty_generate({input:bank ? sizes : sizes.values.first,clock:NgSelect::CLOCK,
      policy:policy,selected:best&.metrics,candidates:details})+"\n")
  end
  abort 'No candidate fits the requested budgets' unless best
  bank ? best.write(path,name) : NgSelect.write(best,path,name)
  puts JSON.generate(best.metrics)
end
