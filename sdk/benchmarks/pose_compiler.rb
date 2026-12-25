require_relative '../tools/nga'

# Une routine spécialisée par pose. Le chemin de bord garde les données
# décalées d'origine et utilise Silhouette avec la phase déjà sélectionnée.
class CompiledPose
  attr_reader :width,:height,:px,:py,:masked,:groups

  def initialize(bank,frame)
    anim = Nga.new(bank)
    raise 'Expected a masked NGA1 with 16 shifts, width <= 112' unless
      anim.shifts==16 && anim.sparse.zero? && anim.width<=112
    @width,@height = anim.width,anim.height
    @px,@py = anim.px,anim.py
    @groups = width/16+1
    @masked = anim.pose(frame)
    @phases = masked.unpack('n*').each_slice(5).each_slice(groups*height).to_a
    @phases.each_with_index do |blocks,shift|
      blocks.each_with_index do |(mask,*planes),i|
        raise 'Nonzero transparent pixels' if planes.any?{|bits|bits&mask!=0}
        x = i%groups*16-shift
        outside = (0...16).sum{|b|(x+b).between?(0,width-1) ? 0 : 1<<(15-b)}
        raise 'Invalid phase padding' unless mask&outside==outside
      end
    end
  end

  def rows
    Nga.decode_rows(@phases.first,width)
  end

  def sparse
    offsets = []
    data = ''.b
    @phases.each do |blocks|
      offsets << 32+data.size
      bits = blocks.map{|block|block.first==65535 ? '0' : '1'}.join
      data << [bits.ljust((bits.size+15)/16*16,'0')].pack('B*')
      blocks.each{|block|data << block.pack('n5') unless block.first==65535}
    end
    raise 'Sparse phase offsets exceed 16 bits' if data.size+32>65536
    offsets.pack('n*')+data
  end

  def source(label, inside: false)
    raise 'Invalid VASM label' unless /\A[A-Za-z][A-Za-z0-9_]*\z/.match?(label)
    phases = @phases.map{|blocks|compile_phase(blocks)}
    # Majorant pour -no-opt, huit octets par instruction au maximum.
    short = 32+phases.sum{|lines|lines.size*8}<32768
    size = short ? 'w' : 'l'
    edge = inside ? '.out' : '.clip'
    asm = <<~ASM
      ; A0 page, D0.W/D1.W coordonnées du pivot.
    ASM
    asm << <<~ASM unless inside
      ; A1 pose masquée pour les bords.
          ifd NG_SPRITE_PAIRS
          fail "Compiled poses need 16 shifts"
          endc
          iflt NG_SPRITE_GAUCHE-#{width}
          fail "Silhouette left clipping range too small"
          endc
    ASM
    asm << <<~ASM
      #{label}
          sub.w ##{px},d0
          bvs.s .out
          sub.w ##{py},d1
          bvs.s .out
          move.w d0,d3
          and.w #15,d3
          ; Les deux comparaisons non signées écartent aussi X ou Y négatif.
          cmp.w ##{320-width},d0
          bhi.s #{edge}
          cmp.w ##{200-height},d1
          bhi.s #{edge}
          mulu #160,d1
          and.w #-16,d0
          lsr.w #1,d0
          add.w d0,d1
          adda.w d1,a0
          lea .table(pc),a1
          #{short ? 'add.w d3,d3' : 'lsl.w #2,d3'}
          move.#{size} (a1,d3.w),d3
          jmp (a1,d3.#{size})
      .out
          rts
    ASM
    asm << <<~ASM unless inside
      .clip
          cmp.w ##{-width},d0
          ble.s .out
          cmp.w #320,d0
          bge.s .out
          cmp.w ##{-height},d1
          ble.s .out
          cmp.w #200,d1
          bge.s .out
          move.w ##{height},d2
          mulu ##{groups*height*10},d3
          adda.l d3,a1
          and.w #-16,d0
          tst.w d1
          bpl.s .bottom
          add.w d1,d2
          neg.w d1
          mulu ##{groups*10},d1
          adda.w d1,a1
          bra.s .draw
      .bottom
          move.w #200,d3
          sub.w d1,d3
          cmp.w d3,d2
          bls.s .line
          move.w d3,d2
      .line
          mulu #160,d1
          adda.w d1,a0
      .draw
          moveq ##{groups},d1
          jmp Silhouette
    ASM
    asm << ".table\n"
    16.times{|i|asm << "    dc.#{size} .p#{i}-.table\n"}
    phases.each_with_index do |lines,i|
      asm << ".p#{i}\n"
      lines.each{|line|asm << "    #{line}\n"}
    end
    asm
  end

  private

  def compile_phase(blocks)
    ops = []
    blocks.each_with_index do |(mask,*planes),j|
      next if mask==65535
      offset = (j/groups)*160+j%groups*8
      mask *= 65537
      planes.each_slice(2) do |hi,lo|
        value = hi*65536+lo
        if mask.zero?
          ops << ['move',value,offset]
        else
          ops << ['and',mask,offset] unless (value|mask)==0xffffffff
          ops << ['or',value,offset] unless value.zero?
        end
        offset += 4
      end
    end
    # Après le saut de phase, les sept registres temporaires peuvent
    # remplacer les constantes longues. Préserver D6 chez l'appelant.
    regs = %w[d0 d1 d2 d3 d4 d5 d7]
    uses = ops.map{|_,value,_|value}.tally
    constants = uses.select{|_,n|n>=2}.sort_by{|value,n|[-n,value]}.take(regs.size)
    values = constants.map(&:first).zip(regs).to_h
    lines = values.map do |value,reg|
      signed = value>=0x80000000 ? value-0x100000000 : value
      signed.between?(-128,127) ? "moveq ##{signed},#{reg}" : "move.l ##{value},#{reg}"
    end
    ops.each do |op,value,offset|
      src = values.fetch(value){"##{value}"}
      lines << "#{op}.l #{src},#{offset unless offset.zero?}(a0)"
    end
    lines << 'rts'
  end
end

if $PROGRAM_NAME==__FILE__
  inside = ARGV.delete('--inside')
  abort 'Usage: ruby benchmarks/pose_compiler.rb [--inside] BANK.nga FRAME LABEL > pose.i' unless ARGV.size==3
  print CompiledPose.new(File.binread(ARGV[0]),Integer(ARGV[1],10)).source(ARGV[2],inside:inside)
end
