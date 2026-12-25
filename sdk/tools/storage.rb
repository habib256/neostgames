# Plans de chargement pour les banques dont le jeu fournit déjà le lecteur.
# Les tailles sont en octets, les durées en ms. La recherche exhaustive
# convient aux petits lots partageant quelques réserves superposées.
module NgSelect
  module Storage
    module_function

    Placement = Struct.new(:parts, :used)
    Plan = Struct.new(:choices, :files, :allocated, :time, :placement)

    def align(n,unit)
      raise ArgumentError,'Invalid alignment' unless unit.positive? && n>=0
      n+(-n%unit)
    end

    # Les parts (réserve, décalage, longueur) suivent l'ordre du flux.
    # Une seule ressource peut être fragmentée. Remplir en dernier la
    # réserve variable, qui augmente la taille du programme résident.
    def place(sizes,limits,variable:nil,fragment:false)
      raise ArgumentError,'Invalid banks' if sizes.empty? || limits.empty? ||
        sizes.any?{|n|n<=0 || n.odd?} || limits.any?{|n|n<0 || n.odd?} ||
        (variable && !(0...limits.size).cover?(variable))
      return if sizes.sum>limits.sum
      best=score=nil
      order=limits.each_index.sort_by{|i|i==variable ? 1 : 0}
      splits=[nil]
      splits.concat(sizes.each_index.to_a) if fragment
      splits.each do |split|
        ids=sizes.each_index.reject{|i|i==split}
        order.repeated_permutation(ids.size) do |bins|
          used=Array.new(limits.size,0)
          parts=Array.new(sizes.size){[]}
          next unless ids.each_with_index.all? do |i,k|
            b=bins[k]
            parts[i] << [b,used[b],sizes[i]]
            (used[b]+=sizes[i])<=limits[b]
          end
          if split
            left=sizes[split]
            order.each do |b|
              n=[left,limits[b]-used[b]].min
              next if n.zero?
              parts[split] << [b,used[b],n]
              used[b]+=n
              left-=n
            end
            next unless left.zero?
          end
          key=[variable ? used[variable] : 0,parts.sum(&:size),
               -limits.each_index.map{|b|limits[b]-used[b]}.min]
          next if score && (key<=>score)>=0
          score=key
          best=Placement.new(parts,used)
        end
      end
      best
    end

    # Un fichier contient plusieurs lots [entête, noms]. Chaque nom
    # référence des variantes {bytes:, ms:, ...}. Compter chaque fichier
    # en grappes FAT après l'arrondi de chacun de ses lots en secteurs.
    # Le bloc valide les implantations selon les phases du programme.
    def select(variants,files:,sector:512,cluster:1024,weights:{},budget:nil)
      raise ArgumentError,'Invalid cluster' unless sector>0 && cluster>0 && cluster%sector==0
      names=variants.keys
      assets=files.values.flat_map{|lots|lots.flat_map(&:last)}
      raise ArgumentError,'Invalid assets' if names.empty? || !(weights.keys-names).empty? ||
        weights.values.any?(&:negative?) || !(assets-names).empty? || !(names-assets).empty?
      raise ArgumentError,'Invalid header' if files.values.any?{|lots|lots.any?{|header,_|header<0}}
      variants.each_value do |list|
        raise ArgumentError,'Invalid cost' if list.any?{|v|v.fetch(:bytes).negative? || v.fetch(:ms).negative?}
      end
      best=score=nil
      first,*rest=variants.values
      first.product(*rest) do |rows|
        choices=names.zip(rows).to_h
        bytes=files.transform_values do |lots|
          lots.sum{|header,keys|align(header+keys.sum{|k|choices.fetch(k).fetch(:bytes)},sector)}
        end
        size=bytes.values.sum{|n|align(n,cluster)}
        next if budget && size>budget
        time=choices.sum{|k,c|c.fetch(:ms)*weights.fetch(k,1)}
        key=budget ? [time,size,bytes.values.sum] : [size,time,bytes.values.sum]
        next if score && (key<=>score)>=0
        placement=block_given? ? yield(choices) : true
        next unless placement
        score=key
        best=Plan.new(choices,bytes,size,time,placement)
      end
      best
    end
  end
end
