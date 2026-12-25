require_relative 'nga'

# Une routine spécialisée par pose. Le chemin de bord garde les données
# décalées d'origine et utilise Silhouette avec la phase déjà sélectionnée.
class CompiledPose
  attr_reader :width,:height,:px,:py,:masked,:groups,:shifts

  def initialize(bank,frame)
    anim = Nga.new(bank)
    raise 'Expected a masked NGA1, width <= 112' unless anim.sparse.zero? && anim.width<=112
    @shifts = anim.shifts
    @width,@height = anim.width,anim.height
    @px,@py = anim.px,anim.py
    @groups = width/16+1
    @masked = anim.pose(frame)
    @phases = masked.unpack('n*').each_slice(5).each_slice(groups*height).to_a
    @phases.each_with_index do |blocks,shift|
      blocks.each_with_index do |(mask,*planes),i|
        raise 'Nonzero transparent pixels' if planes.any?{|bits|bits&mask!=0}
        x = i%groups*16-shift*(16/shifts)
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
      offsets << 2*shifts+data.size
      bits = blocks.map{|block|block.first==65535 ? '0' : '1'}.join
      data << [bits.ljust((bits.size+15)/16*16,'0')].pack('B*')
      blocks.each{|block|data << block.pack('n5') unless block.first==65535}
    end
    raise 'Sparse phase offsets exceed 16 bits' if data.size+32>65536
    offsets.pack('n*')+data
  end

  def self.run(argv)
    inside = argv.delete('--inside')
    abort 'Usage: ruby tools/pose_compiler.rb [--inside] BANK.nga FRAME LABEL > pose.i' unless argv.size==3
    print new(File.binread(argv[0]),Integer(argv[1],10)).source(argv[2],inside:inside)
  end

  def source(label, inside: false)
    raise 'Invalid VASM label' unless /\A[A-Za-z][A-Za-z0-9_]*\z/.match?(label)
    phases = @phases.map{|blocks|compile_phase(blocks)}
    # Majorant pour -no-opt, huit octets par instruction au maximum.
    short = 32+phases.sum{|lines|lines.size*8}<32768
    size = short ? 'w' : 'l'
    edge = inside ? '.out' : '.clip'
    # En huit phases, X pair donne déjà le déplacement dans la table
    # de mots. L'arrondi se fait après la soustraction du pivot.
    scale = (short ? 2 : 4)*shifts/16
    index = {1=>'',2=>'add.w d3,d3',4=>'lsl.w #2,d3'}.fetch(scale)
    asm = <<~ASM
      ; A0 page, D0.W/D1.W coordonnées du pivot.
    ASM
    asm << <<~ASM unless inside
      ; A1 pose masquée pour les bords.
          #{shifts==8 ? 'ifnd' : 'ifd'} NG_SPRITE_PAIRS
          fail "Compiled pose expects #{shifts} shifts"
          endc
          iflt NG_SPRITE_GAUCHE-#{width}
          fail "Silhouette left clipping range too small"
          endc
    ASM
    asm << "#{label}\n"
    [px,py].each_with_index do |pivot,i|
      asm << "    sub.w ##{pivot},d#{i}\n    bvs.s .out\n" unless pivot.zero?
    end
    asm << "    and.w #-2,d0\n" if shifts==8
    asm << <<~ASM
          moveq ##{shifts==8 ? 14 : 15},d3
          and.w d0,d3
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
          #{index}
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
          mulu ##{groups*height*10*shifts/16},d3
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
    shifts.times{|i|asm << "    dc.#{size} .p#{i}-.table\n"}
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
    registers = allocate(ops)
    lines = []
    cursor = 0
    ops.each_with_index do |(op,value,offset),i|
      # Les deux longs de chaque groupe visible se suivent toujours.
      # Un seul LEA remplace tous les déplacements d'une suite, même si
      # le premier long demande AND puis OR sur la même destination.
      lines << "lea #{offset-cursor}(a0),a0" unless cursor==offset
      reg = registers[value]
      if reg && reg[1]==i
        signed = value>=0x80000000 ? value-0x100000000 : value
        lines << (signed.between?(-128,127) ? "moveq ##{signed},#{reg.first}" : "move.l ##{value},#{reg.first}")
      end
      advance = ops[i+1]&.last != offset
      src = reg ? reg.first : "##{value}"
      lines << "#{op}.l #{src},(a0)#{'+' if advance}"
      cursor = advance ? offset+4 : offset
    end
    lines << 'rts'
  end

  # Intervalles de vie des constantes. Une source immédiate coûte
  # quatre octets par accès, contre deux ou six pour charger le registre.
  # Conserver D6 et libérer chaque autre registre après son dernier usage.
  def allocate(ops)
    uses = {}
    ops.each_with_index do |(_,value,_),i|
      span = uses[value] ||= [i,i,0]
      span[1] = i
      span[2] += 4
    end
    free = %w[d7 d5 d4 d3 d2 d1 d0]
    live = {}
    assigned = {}
    uses.each do |value,(first,last,bytes)|
      gain = bytes - (value<=127 || value>=0xffffff80 ? 2 : 6)
      next unless gain>0
      live.delete_if do |reg,(_,finish,_)|
        next false unless finish<first
        free << reg
        true
      end
      if free.empty?
        reg,(other,_,saved) = live.min_by{|_,state|state.last}
        next if saved>=gain
        assigned.delete(other)
      else
        reg = free.pop
      end
      live[reg] = [value,last,gain]
      assigned[value] = [reg,first]
    end
    assigned
  end
end

CompiledPose.run(ARGV) if $PROGRAM_NAME==__FILE__
