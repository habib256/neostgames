# Banque NGB1 résidente. Les décodeurs sont dans le programme, en un
# exemplaire par variante. Le jeu sélectionne le lecteur par indice connu.
require_relative 'select' unless defined?(NgSelect)

module NgSelect
  class Bank
    attr_reader :entries,:data,:code,:work,:stack,:output,:offsets,:total

    def initialize(groups,sector)
      raise ArgumentError,'Invalid bank sector size' unless sector.between?(1,65536)
      raise ArgumentError,'Expected 1..128 assets' unless groups.size.between?(1,128)
      raise ArgumentError,'Invalid asset name' unless groups.keys.all?{|k|k.match?(/\A[A-Z_][A-Z_0-9]{0,14}\z/)}
      @groups=groups
      @sector=sector
    end

    # Pour un même ensemble de modules, écarter seulement les solutions
    # dominées. Deux coûts disque égaux peuvent changer d'ordre quand le
    # bloc suivant fait franchir une frontière de secteur.
    Plan=Struct.new(:modules,:bytes,:text,:work,:stack,:time,:blocks) do
      def dominates?(other)
        bytes<=other.bytes && text<=other.text && work<=other.work && time<=other.time
      end
      def ram(output) = bytes+text+work+stack+output
      def size(sector) = bytes+(-bytes%sector)+text
    end

    def select(ram:nil,max_ms:nil,rate:nil,fastest:false,limits:{})
      raise ArgumentError,'Unknown asset in time limits' unless (limits.keys-@groups.keys).empty?
      return if @groups.values.any?(&:empty?)
      @output=@groups.values.map do |list|
        n=list.first.layout.data.size
        raise ArgumentError,'Expected one asset per group, sector 1' unless list.all? do |c|
          c.layout.data.size==n && c.stored==c.stream.size
        end
        n+n%2
      end.max
      Dir.mktmpdir do |w|
        @modules={}
        plans=[Plan.new([],12+24*@groups.size,0,0,0,0,[])]
        @groups.each do |name,list|
          limit=[max_ms,limits[name]].compact.min
          rows=Hash.new{|h,k|h[k]=[]}
          list.each do |c|
            # NgChargeBanque et ngtool inspect reconnaissent une animation
            # brute à sa signature. Écarter les flux qui l'imitent.
            next if c.stream.start_with?('NGA1')
            next if ram && c.ram>ram
            raise 'Missing cycle measurements' if (limit || rate || fastest) && !c.ms
            next if limit && c.ms>limit
            parts=NgSelect.parts(c.layout,c.codec)
            parts.each{|key| @modules[key] ||= compile(w,key)}
            body=c.code.size-parts.sum{|k|@modules[k].first.size}
            runtime=(rate || fastest) ? c.ms : 0
            plans.each do |p|
              keys=(p.modules|parts).sort
              text=p.text+body+(parts-p.modules).sum{|k|@modules[k].first.size}
              next if text>32766
              q=Plan.new(keys,p.bytes+c.stored+c.stored%2,text,[p.work,c.work].max,
                         [p.stack,c.stack].max,p.time+runtime,p.blocks+[c])
              next if q.bytes>67108864 || ram && q.ram(@output)>ram
              row=rows[keys]
              next if row.any?{|prev|prev.dominates?(q)}
              row.reject!{|prev|q.dominates?(prev)}
              row << q
            end
          end
          plans=rows.values.flatten(1)
          return if plans.empty?
        end
        best=plans.min_by do |p|
          total=p.size(@sector)
          cost=rate ? p.time+1000.0*total/(1024*rate) : (fastest ? p.time : total)
          [cost,total,p.ram(@output),p.bytes]
        end
        @entries=@groups.keys.zip(best.blocks).to_h
        @work,@stack,@total=best.work,best.stack,best.size(@sector)
        @code=link(w,best)
        @data=archive
        raise 'Bank size mismatch' unless @data.size==best.bytes && @code.size==best.text
      end
      self
    end

    # VASM donne les positions réelles des entrées, y compris NgPairs
    # après l'initialisation de sa table. Retirer ces mots du résultat.
    def compile(w,key)
      names=PARTS.fetch(key).last
      locations=names.map{|name|"    dc.w #{name}-Start\n"}.join
      bytes=NgSelect.assemble_source(w,"Start\n"+NgSelect.module_source(key)+locations)
      offsets=bytes.slice!(-2*names.size,2*names.size).unpack('n*')
      [bytes,names.zip(offsets).to_h]
    end

    def link(w,plan)
      @offsets={}
      routines=plan.modules.map do |key|
        raw,symbols=@modules.fetch(key)
        addresses=symbols.map{|sym,off|"#{key}_#{sym} equ *+#{off}\n"}.join
        addresses+NgSelect.words(raw)+"\n"
      end
      labels=[]
      loaders=@entries.values.each_with_index.map do |c,i|
        label="Load#{i}"
        labels << "    dc.w #{label}-Load0"
        calls={}
        NgSelect.parts(c.layout,c.codec).each do |key|
          @modules.fetch(key).last.each_key{|sym|calls[sym]="#{key}_#{sym}"}
        end
        NgSelect.entry(c.layout,c.codec,c.stored,c.stream.size,label).gsub(/\bbsr (\w+)/){"bsr "+calls.fetch($1)}
      end
      bin=NgSelect.assemble_source(w,loaders.join+routines.join+labels.join("\n")+"\n")
      n=2*labels.size
      @offsets=@entries.keys.zip(bin.slice!(-n,n).unpack('n*')).to_h
      bin
    end

    def archive
      pos=12+24*@entries.size
      payload=''.b
      index=@entries.map do |k,c|
        row=[k,pos+payload.size,c.stored].pack('a16N2')
        payload << c.stream
        payload << 0 if payload.size.odd?
        row
      end.join
      ['NGB1',@entries.size,pos+payload.size].pack('a4N2')+index+payload
    end

    def metrics
      times=entries.values.map(&:ms)
      {stored:data.size,sector:@sector,code:code.size,total:total,workspace:work,stack:stack,
       output:output,ram:data.size+code.size+output+work+stack,
       ms:times.all? ? times.sum : nil,
       entries:entries.transform_values{|c|c.metrics.slice(:codec,:filter,:packed,:cycles,:ms,:key)}}
    end

    def write(path,name)
      raise ArgumentError,'Invalid assembly label' unless name.match?(/\A[A-Za-z][A-Za-z0-9_]*\z/)
      File.binwrite(path+'.PAK',data)
      File.open(path+'.i','w') do |f|
        f.puts "#{name}Stored equ #{data.size}", "#{name}Bytes equ #{output}",
               "#{name}Work equ #{work}", "#{name}Stack equ #{stack}"
        entries.each_with_index do |(key,c),i|
          base="#{name}_#{key}"
          f.puts "; #{c.codec} / #{c.layout.name}", "#{base}_Index equ #{i}",
                 "#{base}_Bytes equ #{c.layout.data.size}", "#{base}_Packed equ #{c.stored}",
                 "#{base}_Load equ #{name}Code+#{offsets.fetch(key)}"
        end
        f.puts '    even', "#{name}Code", NgSelect.words(code)
      end
    end
  end
end
