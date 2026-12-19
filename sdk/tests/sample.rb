require_relative 'ngfixture'

def wav(data, rate=6258, channels=1, bits=8)
  stride = channels*bits/8
  fmt = [1,channels,rate,rate*stride,stride,bits].pack('vvVVvv')
  body = 'WAVEfmt '+[16].pack('V')+fmt+'data'+[data.size].pack('V')+data
  body << "\0" if body.size.odd?
  'RIFF'+[body.size].pack('V')+body
end

def convert(w,data,hz=6258,valid=true)
  path = "#{w}/sound.wav"
  dst = "#{w}/sound.ngp"
  File.binwrite(path,data)
  ok = system(NGTOOL,'sample',path,'--rate',hz.to_s,'-o',dst,out:File::NULL,err:File::NULL)
  raise "Unexpected sample conversion: #{hz}" unless ok==valid
  return unless valid
  system(NGTOOL,'inspect',dst,out:File::NULL,exception:true)
  File.binread(dst)
end

if $PROGRAM_NAME==__FILE__
  Dir.mktmpdir do |w|
    [6258,12517,25033,50066].each_with_index do |hz,i|
      expected = ['NGP1',1,i,hz,4,-128,0,127,0].pack('a4CCnNc*')
      raise unless convert(w,wav([0,128,255].pack('C*'),hz),hz)==expected
    end
    raise unless convert(w,wav([-32768,32767,0,0].pack('s<*'),6258,2,16))[12..]=="\0\0"
    raise unless convert(w,wav([-32768,32767].pack('s<*'),6258,1,16))[12..].unpack('c*')==[-128,127]
    raise unless convert(w,wav([0,128].pack('C*'),3129))[12..].unpack('c*')==[-128,-64,0,0]
    raise unless convert(w,wav("\x80".b*524288))[12..]=="\0"*524288
    [wav(''),wav('x').chop,wav('x',6258,2),wav('x',0),wav('x'*524289),wav('abc',44100,1,24)].each do |bad|
      convert(w,bad,6258,false)
    end
    convert(w,wav('xy'),44100,false)
    good = convert(w,wav('ab'))
    [0,4,5,6,8,11].each do |i|
      bad = good.dup
      bad.setbyte(i,255)
      File.binwrite("#{w}/bad.ngp",bad)
      raise if system(NGTOOL,'inspect',"#{w}/bad.ngp",out:File::NULL,err:File::NULL)
    end
    puts 'NGTool: signed PCM, silence, peaks, rates, alignment and sample limits OK'
  end
end
