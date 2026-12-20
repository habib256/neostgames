# Une trame NgYm11. Pour un silence, passer nil et un volume nul.
module Instruments
  def self.trame(notes,volumes,bruit=0,voie=1)
    periodes=notes.map do |n|
      p=n ? (125000/(440*2**((n-69)/12.0))).round : 1
      raise 'Invalid YM period' unless p.between?(1,4095)
      p
    end
    mix=0x38
    if bruit>0
      mix ^= 9<<voie
    end
    raise 'Invalid YM level' unless volumes.all? { |v| v.between?(0,15) }
    periodes.pack('v3')+[bruit,mix,*volumes].pack('C5')
  end
end
