module NgUI
  class Font
    # Motifs originaux de cinq colonnes, du haut vers le bas.
    FIVE_BY_SEVEN = ('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ .,!?:-+/'.chars.zip(%w[
      0e11131519110e 040c040404040e 0e11010204081f 1e01010e01011e 02060a121f0202
      1f10101e01011e 0e10101e11110e 1f010204080808 0e11110e11110e 0e11110f01010e
      0e11111f111111 1e11111e11111e 0f10101010100f 1e11111111111e 1f10101e10101f
      1f10101e101010 0f10101711110f 1111111f111111 0e04040404040e 0702020212120c
      11121418141211 1010101010101f 111b1515111111 11191513111111 0e11111111110e
      1e11111e101010 0e11111115120d 1e11111e141211 0f10100e01011e 1f040404040404
      1111111111110e 11111111110a04 1111111515150a 11110a040a1111 11110a04040404
      1f01020408101f 00000000000000 00000000000004 00000000000408 04040404040004
      0e110102040004 00000400000400 0000001f000000 0004041f040400 01010204081010
    ]).to_h.transform_values{|s| [s].pack('H*').bytes.freeze }).freeze
    DEFAULT = FIVE_BY_SEVEN.transform_values{|rows|rows.map{|v|v<<3}.freeze}.freeze

    # Dessin fixe sur une matrice indexée. Le bit 4 est à gauche. Le fond
    # reste visible entre les traits et sous la colonne d'espacement.
    def self.draw_5x7(rows,x,y,text,ink,scale:1,glyphs:FIVE_BY_SEVEN)
      raise ArgumentError,'Invalid font scale' unless scale.is_a?(Integer) && scale.positive?
      text.each_char.with_index do |char,k|
        glyphs.fetch(char).each_with_index do |bits,j|
          scale.times do |dy|
            line = j*scale+dy
            color = ink.is_a?(Array) ? ink.fetch(line) : ink
            row = rows.fetch(y+line)
            5.times do |i|
              row.fill(color,x+(6*k+i)*scale,scale) if bits[4-i]==1
            end
          end
        end
      end
    end

    attr_reader :data, :advances

    # Les dix premiers indices restent réservés au score décimal.
    def initialize(glyphs:DEFAULT, fixed:nil, space:3)
      raise ArgumentError,'Invalid metrics' unless [fixed,space].compact.all?{|n|n.is_a?(Integer) && n.between?(1,9)}
      raise ArgumentError,'Expected at most 256 glyphs' if glyphs.size>256
      @data = ''.b
      @advances = {}
      @ids = {}
      keys = ('0'..'9').to_a | glyphs.keys
      keys.each_with_index do |char,id|
        rows = glyphs.fetch(char)
        raise ArgumentError,"Invalid glyph #{char}" unless char.size==1 && rows.size.between?(1,8) &&
          rows.all?{|v|v.is_a?(Integer) && v.between?(0,255)}
        bits = rows.reduce(:|)
        shift = 8-bits.bit_length
        width = bits.zero? ? 0 : bits.bit_length-(bits & -bits).bit_length+1
        raise ArgumentError,'Glyph exceeds cell' if fixed && width>fixed
        offset = fixed ? ([fixed,8].min-width)/2 : 0
        @data << rows.map{|v|(v<<shift)>>offset}.pack('C*').ljust(8,"\0")
        @ids[char] = id
        @advances[char] = fixed || (bits.zero? ? space : width+1)
      end
      @data.freeze
      @advances.freeze
    end

    def width(text)
      text.each_char.sum{|char| @advances.fetch(char)}
    end

    # Retour à la ligne aux espaces, puis par caractère pour les mots longs.
    def layout(text,x:0,y:0,width:320,center:false,leading:9)
      raise ArgumentError,'Invalid text area' unless [x,y,width,leading].all?{|n|n.is_a?(Integer)} &&
        x>=0 && width>0 && x+width<=320 && y.between?(0,192) && leading>=8
      lines = []
      text.split("\n",-1).each do |paragraph|
        line = ''
        paragraph.split.each do |word|
          unless line.empty?
            if self.width(line+' '+word)>width
              lines << line
              line = ''
            else
              line << ' '
            end
          end
          word.each_char do |char|
            raise ArgumentError,'Glyph wider than area' if @advances.fetch(char)>width
            if self.width(line)+@advances.fetch(char)>width
              lines << line
              line = ''
            end
            line << char
          end
        end
        lines << line
      end
      result = ''.b
      lines.each_with_index do |line,i|
        top = y+i*leading
        raise ArgumentError,'Text exceeds screen' if top>192
        left = x+(center ? (width-self.width(line))/2 : 0)
        line.each_char do |char|
          result << [left,top,@ids.fetch(char)].pack('nCC')
          left += @advances.fetch(char)
        end
      end
      result
    end
  end
end
