# Vérifier sur l'hôte chaque flux destiné au chargeur TOS ou au décodeur
# borné NgDenseSafe pour les banques externes.
require 'tmpdir'
require 'open3'

module NgDense
  WORKSPACE=4096+1024+288
  BLOCK=16384
  module_function

  def with_encoder(deep:false)
    Dir.mktmpdir do |w|
      exe=File.join(w,'dense')
      system(ENV.fetch('HOSTCC','cc'),'-std=c99','-O3',File.join(__dir__,'dense.c'),'-o',exe,exception:true)
      yield lambda{|bytes|
        stream,log,status=Open3.capture3(exe,*(deep ? ['--deep'] : []),stdin_data:bytes,binmode:true)
        raise "Compression failed: #{log}" unless status.success?
        raise 'Dense verification failed' unless unpack(stream)==bytes.b
        stream
      }
    end
  end

  def compress(bytes,deep:false)
    with_encoder(deep:deep){|encode|encode.call(bytes)}
  end

  def table(src,width)
    codes=[]
    raise 'Invalid code length' if src.any?{|b|b>width}
    1.upto(width) do |b|
      src.each_with_index{|l,i|codes.concat([[i,b]]*(1<<(width-b))) if l==b}
    end
    raise 'Invalid code tree' unless codes.size==1<<width
    codes
  end

  def unpack(stream)
    stream=stream.b
    out=''.b
    pos=0
    base=1
    slots=32.times.map do |i|
      len=[0,i/2-1].max
      v=[base,len]
      base+=1<<len
      v
    end
    loop do
      raise 'Missing dense block header' if pos+2>stream.size
      n=stream.unpack1('n',offset:pos)
      pos+=2
      break if n.zero?
      raise 'Invalid dense block length' unless (n&0x7fff).between?(1,BLOCK)
      if n>=32768
        n-=32768
        raise 'Truncated raw block' if pos+n+n%2>stream.size
        raise 'Bad raw padding' if n.odd? && stream.getbyte(pos+n)!=0
        out << stream.byteslice(pos,n)
        pos+=n+n%2
        next
      end
      last=out.size+n
      # Chaque octet représente deux longueurs, poids fort en premier.
      raise 'Truncated dense tables' if pos+164>stream.size
      lit=table(stream.byteslice(pos,144).unpack1('H*').chars.map(&:hex),10)
      dist=table(stream.byteslice(pos+144,16).unpack1('H*').chars.map(&:hex),8)
      pos+=160
      word=stream.unpack1('N',offset:pos)
      pos+=4
      extra=16
      take=lambda do |len|
        bits=word>>(32-len)
        word=(word<<len)&0xffffffff
        extra-=len
        if extra<0
          raise 'Truncated dense code' if pos+2>stream.size
          word|=stream.unpack1('n',offset:pos)<<(-extra)
          extra+=16
          pos+=2
        end
        bits
      end
      while out.size<last
        i,len=lit.fetch(word>>22)
        take.call(len)
        if i<256
          out << i
        else
          l,b=slots.fetch(i-256)
          l+=2+take.call(b)
          j,len=dist.fetch(word>>24)
          take.call(len)
          d,b=slots.fetch(j)
          d+=take.call(b)
          raise 'Invalid dictionary distance' if d>65535 || d>out.size
          raise 'Invalid dense run length' if out.size+l>last
          l.times{out << out.getbyte(out.size-d)}
        end
      end
      raise 'Invalid end of block' unless out.size==last && word.zero?
    end
    raise 'Trailing data' unless pos==stream.size
    out
  end
end

if __FILE__==$PROGRAM_NAME
  deep = ARGV.first=='--deep'
  ARGV.shift if deep
  src,dest = ARGV
  abort 'Usage: ruby tools/dense.rb [--deep] input.bin output.dns' unless ARGV.size==2 && !File.identical?(src,dest)
  bytes = NgDense.compress(File.binread(src),deep:deep)
  File.binwrite(dest,bytes)
  puts "Dense: #{File.size(src)} -> #{bytes.size} bytes, workspace: #{NgDense::WORKSPACE}"
end
