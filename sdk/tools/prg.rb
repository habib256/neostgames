# PRG TOS et listing VASM. Les adresses sont relatives au début de TEXT.
# Le lecteur n'a besoin ni du compresseur ni d'une installation de NeoST.
class NgPrg
  HEADER = 28
  attr_reader :text, :data, :bss, :symbols, :flags, :relocations, :labels, :text_labels, :equ

  def self.read(prg, listing)
    new(File.binread(prg), File.binread(listing))
  end

  def initialize(bytes, listing=nil)
    @bytes = bytes.b
    magic,@text,@data,@bss,@symbols,_,@flags,@absolute = @bytes.unpack('nN6n')
    raise 'Invalid TOS header' unless magic==0x601a && @absolute
    raise 'Invalid TOS segments' unless size>0 && HEADER+size+symbols<=@bytes.bytesize
    @relocations = relocatable? ? read_relocations : []
    @labels = {}
    @text_labels = {}
    @equ = {}
    read_listing(listing) if listing
  end

  def size = text+data
  def ram = size+bss
  def relocatable? = @absolute.zero?

  # Pour les chargeurs qui conservent les octets de la table d'origine.
  def table = relocatable? ? @bytes.byteslice(HEADER+size+symbols..) : ''.b

  def image(base)
    raise 'Invalid TOS load address' unless base.is_a?(Integer) && base>=0 && base.even?
    raise 'TOS image exceeds 24-bit address space' if base+ram>0x1000000
    bytes = @bytes.byteslice(HEADER,size)
    relocations.each do |at|
      bytes[at,4] = [bytes.unpack1('N',offset:at)+base].pack('N')
    end
    bytes << "\0"*bss
  end

  private

  # Le premier long vaut zéro si la table est vide. Un octet égal à 1
  # avance de 254 sans reloger le long à cette position intermédiaire.
  def read_relocations
    stream = table
    at = stream.unpack1('N')
    raise 'Missing relocation table' unless at
    return [] if at.zero?
    offsets = []
    pos = 4
    loop do
      raise 'Bad relocation offset' unless at.even? && at+4<=size
      raise 'Overlapping TOS relocations' if !offsets.empty? && at<offsets.last+4
      offsets << at
      while stream.getbyte(pos)==1
        at += 254
        pos += 1
      end
      delta = stream.getbyte(pos)
      raise 'Truncated relocation table' unless delta
      if delta.zero?
        raise 'Unfinished relocation extension' if at!=offsets.last
        return offsets
      end
      at += delta
      pos += 1
    end
  end

  def read_listing(listing)
    # La numérotation dépend de l'ordre des sections. Un EQU relatif
    # peut désigner la fin d'une banque dépliée au-delà de DATA.
    sections = {'text'=>[0,text], 'data'=>[text,data], 'bss'=>[size,bss]}
    bases = {}
    text_id = nil
    listing.scan(/^(\h{2}): "\.?(text|data|bss)" \(0-(\h+)\)\r?$/i) do |id,name,length|
      base,n = sections.delete(name.downcase)
      # VASM arrondit les tailles impaires au mot dans l'en-tête TOS.
      raise 'PRG and VASM section sizes differ' unless n==length.hex+length.hex%2 && !bases.key?(id)
      bases[id] = base
      text_id = id if name.downcase=='text'
    end
    raise 'Missing VASM sections' if sections.values.any?{|_,n|n>0}
    listing.scan(/^(\w+)[ \t]+(E|\h{2}):(\h{8})\r?$/) do |name,id,hex|
      if id=='E'
        @equ[name] = hex.hex
      else
        @labels[name] = bases.fetch(id)+hex.hex
        @text_labels[name] = hex.hex if id==text_id
      end
    end
    raise 'Missing VASM symbols' if labels.empty?
  end
end
