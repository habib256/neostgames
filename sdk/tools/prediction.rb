# Prédiction réversible sur des mots 68000, avant compression sans perte.
# Les intervalles en octets sont disjoints et ne changent jamais de taille.
class Prediction
  attr_reader :blocs

  # Le choix final dépend du PRG assemblé, décodeur et alignement inclus.
  # Sans région explicite, traiter DATA ou l'image sans relogements.
  def self.each_layout(bytes,ranges,text,data,auto:,workspace:)
    bytes = bytes.b
    layouts = {}
    layouts['requested'] = ranges unless ranges.empty?
    if auto
      areas = ranges.map{|offset,n,*_|[offset,n]}
      if areas.empty?
        areas = data>0 && text.even? ? [[text,data]] : [[0,text+data]]
      end
      [2,4,8,10,160].each do |stride|
        regions = areas.filter_map{|offset,n|[offset,n,stride,0] if n>stride}
        layouts["delta-#{stride}"] = regions unless regions.empty?
      end
      if !ranges.empty?
        [0,-5,4].each do |v|
          regions = ranges.filter_map{|o,n,s,_|[o,n,s,v] if s>2*v.abs}
          layouts["phase-#{v}"] = regions unless regions.empty?
        end
      end
    end
    seen = {}
    layouts.each do |name,zones|
      next if seen[zones]
      seen[zones] = true
      filter = new(bytes)
      zones.each{|args|filter.ajouter(*args)}
      delta = filter.encoder
      yield name,delta,filter.table,nil
      # Coordonnées et trajectoires en mots. Si les écarts sont petits,
      # séparer les octets de signe du reste après la prédiction.
      next unless auto && %w[requested delta-2 delta-8 delta-160].include?(name)
      block = [8192,2048].find{|b|b/2<=workspace && zones.any?{|_,n|n>=b}}
      next unless block
      split_layout(delta,zones,block) do |tag,data,layout|
        yield "#{name}+#{tag}",data,filter.table,layout
      end
    end
    return unless auto
    aligned = areas.filter_map{|o,n|[o,n-n%8] if n>=8}
    return if aligned.empty?
    paired = bytes.dup
    aligned.each{|o,n|paired[o,n]=pairs(bytes.byteslice(o,n))}
    yield 'pairs',paired,nil,{groups:aligned,unit:8}
    [2048,8192,16384].each do |block|
      next if block/2>workspace
      split_layout(bytes,areas,block){|tag,data,layout|yield tag,data,nil,layout}
    end
  end

  def self.split_layout(bytes,areas,block)
    groups = areas.filter_map{|o,n|[o,n-n%block] if n>=block}
    return if groups.empty?
    filtered = bytes.b
    groups.each{|o,n|filtered[o,n]=split_words(bytes.byteslice(o,n),block:block)}
    yield "split-#{block}",filtered,{groups:groups,unit:block}
  end

  # Rapprocher les octets de même poids. Conserver telle quelle toute
  # fin de région plus courte qu'un bloc, y compris un dernier octet seul.
  def self.split_words(bytes,block:2048)
    raise ArgumentError, 'Invalid block size' unless block.between?(32,32*65536) && block%32==0
    bytes = bytes.b
    out = ''.b
    (bytes.bytesize/block).times do |i|
      raw = bytes.byteslice(i*block,block)
      high,low = raw.bytes.each_slice(2).to_a.transpose
      raise 'Word split mismatch' unless high.zip(low).flatten.pack('C*')==raw
      out << high.pack('C*') << low.pack('C*')
    end
    out << bytes.byteslice(out.size..)
  end

  def self.pairs(bytes)
    raise ArgumentError, 'Partial planar group' unless bytes.bytesize%8==0
    output = ''.b
    bytes.unpack('n*').each_slice(4) do |a,b,c,d|
      15.step(1,-2) do |i|
        output << (16*a[i]+32*b[i]+64*c[i]+128*d[i]+a[i-1]+2*b[i-1]+4*c[i-1]+8*d[i-1])
      end
    end
    check = output.bytes.each_slice(8).flat_map do |row|
      4.times.map{|p|row.reduce(0){|v,c|(v<<2)|(c[p+4]<<1)|c[p]}}
    end
    raise 'Pair round trip failed' unless check.pack('n*')==bytes.b
    output
  end

  # Ne retirer que des octets qui existent à l'identique dans la banque
  # conservée en mémoire. Les deux intervalles peuvent avoir des bases distinctes.
  def self.shared(data,at,source,offset,n)
    data = data.b
    source = source.b
    raise ArgumentError,'Invalid shared region' if [at,offset,n].any?(&:negative?) ||
      at+n>data.size || offset+n>source.size || data.byteslice(at,n)!=source.byteslice(offset,n)
    data.byteslice(0,at)+data.byteslice(at+n..)
  end

  # Différences en mots, puis octets de même rang. Les deux opérations
  # s'inversent séparément en mémoire sur le 68000.
  def self.columns(data,width,delta:nil)
    data = data.b
    raise ArgumentError,'Incomplete record' unless width>0 && data.size%width==0
    if delta
      filter=new(data)
      filter.ajouter(0,data.size,delta,0)
      data=filter.encoder
    end
    rows=data.bytes.each_slice(width).to_a
    fields=rows.transpose
    raise 'Column round trip failed' unless fields.transpose==rows
    fields.flatten.pack('C*')
  end

  # Un masque et quatre plans par groupe. Les couleurs restent contiguës
  # pour le lecteur de paires, même lorsque les masques sont transposés.
  def self.masked_pairs(data,split:false)
    data = data.b
    raise ArgumentError,'Incomplete masked record' unless data.size%10==0
    masks=''.b
    colors=''.b
    (data.size/10).times do |i|
      masks << data.byteslice(i*10,2)
      colors << data.byteslice(i*10+2,8)
    end
    (split ? columns(masks,2) : masks)+pairs(colors)
  end

  def initialize(original)
    @original = original.b
    @flux = @original
    @blocs = []
    @zones = []
  end

  # Voisin en mots : positif pour un plan décalé à gauche, négatif à
  # droite, zéro pour des trajectoires codées par différence arithmétique.
  def ajouter(offset, taille, pas, voisin)
    fin = offset + taille
    raise 'Invalid predictor range' unless offset >= 0 && fin <= @original.size &&
      [offset, taille, pas].all?(&:even?) && pas.between?(2,65534) &&
      pas < taille && voisin.abs*2 < pas && voisin.abs <= 127
    raise 'Overlapping banks' if @zones.any? { |a,b| a < fin && offset < b }
    @zones << [offset,fin]
    # Les premiers mots sans voisin à gauche restent bruts.
    debut = offset + pas + [0,-2*voisin].max
    while debut < fin
      n = [(fin-debut)/2,65536].min
      @blocs << [debut,pas,voisin,n-1]
      debut += 2*n
    end
  end

  def transformer(inverse)
    # Un nouvel encodage repart des mêmes octets, même après ajout de zones.
    bytes = inverse ? @flux : @original
    # La fenêtre source peut recouvrir la cible déjà reconstruite.
    mots = bytes.unpack('n*')
    source = inverse ? mots : mots.dup
    @blocs.each do |offset,pas,voisin,dernier|
      debut = offset/2
      (debut..debut+dernier).each do |i|
        j = i-pas/2
        a = source[j]
        if voisin.zero?
          mots[i] = (mots[i] + (inverse ? a : -a)) & 65535
        else
          b = source[j+voisin]
          predit = voisin > 0 ? (a<<1)|(b>>15) : (a>>1)|(b<<15)
          mots[i] ^= predit & 65535
        end
      end
    end
    mots.pack('n*') + (bytes.size.odd? ? bytes[-1] : ''.b)
  end

  def encoder
    @flux = transformer(false)
    raise 'Predictor round-trip failed' unless transformer(true) == @original
    @flux
  end

  def table
    @blocs.map { |offset,pas,v,n| [offset,pas,2*v,n].pack('Nnnn') }.join.b + [0].pack('N')
  end
end
