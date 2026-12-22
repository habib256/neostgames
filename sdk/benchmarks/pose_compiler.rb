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
    @px,@py = bank.unpack('@10n2')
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
    @phases.first.each_slice(groups).map do |line|
      line.flat_map do |mask,*planes|
        15.downto(0).map{|b|mask[b]==1 ? -1 : planes.each_with_index.sum{|v,p|v[b]<<p}}
      end.take(width)
    end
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

  def source(label)
    raise 'Invalid VASM label' unless /\A[A-Za-z][A-Za-z0-9_]*\z/.match?(label)
    asm = <<~ASM
      ; A0 page, A1 pose masquée, D0.W/D1.W coordonnées du pivot.
          ifd NG_SPRITE_PAIRS
          fail "Compiled poses need 16 shifts"
          endc
          iflt NG_SPRITE_GAUCHE-#{width}
          fail "Silhouette left clipping range too small"
          endc
      #{label}
          sub.w ##{px},d0
          bvs .out
          sub.w ##{py},d1
          bvs .out
          cmp.w ##{-width},d0
          ble .out
          cmp.w #320,d0
          bge .out
          cmp.w ##{-height},d1
          ble .out
          cmp.w #200,d1
          bge .out
          move.w d0,d3
          and.w #15,d3
          move.w ##{height},d2
          cmp.w ##{320-width},d0
          bhi.s .clip
          cmp.w ##{200-height},d1
          bhi.s .clip
          mulu #160,d1
          and.w #-16,d0
          lsr.w #1,d0
          add.w d0,d1
          adda.w d1,a0
          lea .table(pc),a1
          lsl.w #2,d3
          move.l (a1,d3.w),d3
          jmp (a1,d3.l)
      .clip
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
      .out
          rts
      .table
    ASM
    16.times{|i|asm << "    dc.l .p#{i}-.table\n"}
    @phases.each_with_index do |blocks,i|
      asm << ".p#{i}\n"
      blocks.each_with_index do |(mask,*planes),j|
        next if mask==65535
        offset = (j/groups)*160+j%groups*8
        mask *= 65537
        planes.each_slice(2) do |hi,lo|
          value = hi*65536+lo
          if mask.zero?
            asm << "    move.l ##{value},#{offset}(a0)\n"
          else
            asm << "    and.l ##{mask},#{offset}(a0)\n" unless (value|mask)==0xffffffff
            asm << "    or.l ##{value},#{offset}(a0)\n" unless value.zero?
          end
          offset += 4
        end
      end
      asm << "    rts\n"
    end
    asm
  end
end

if $PROGRAM_NAME==__FILE__
  abort 'Usage: ruby benchmarks/pose_compiler.rb BANK.nga FRAME LABEL > pose.i' unless ARGV.size==3
  print CompiledPose.new(File.binread(ARGV[0]),Integer(ARGV[1],10)).source(ARGV[2])
end
