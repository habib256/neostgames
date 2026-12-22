require_relative 'ngfixture'
require 'open3'

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    File.binwrite('first','one')
    File.binwrite('second','two')
    palette = Random.new(42).bytes(32)
    File.binwrite('colors',palette)
    args = %w[INTRO=first REPLY=second PAL=colors]
    system(NGTOOL,'bank',*args,'-o','A.NGB',out:File::NULL,exception:true)
    original = File.binread('A.NGB')
    check = lambda do |status,pattern,*entries|
      before = File.binread('A.NGB')
      out,err,rc = Open3.capture3(NGTOOL,'verify-bank','A.NGB',*(entries.empty? ? args : entries))
      raise "Unexpected verification #{rc}: #{out} #{err}" unless rc.exitstatus==status && pattern.match?(out+err)
      raise 'Verifier modified input' unless File.binread('A.NGB')==before
    end
    check.call(0,/Verified 3/)
    check.call(2,/INTRO mismatch at bank offset 84 .source offset 0/,*%w[INTRO=second REPLY=first PAL=colors])
    check.call(2,/expected REPLY, found INTRO/,*args.rotate)
    check.call(1,/count/,args.first)
    check.call(1,/cannot open/,*args.first(2),'PAL=missing')
    File.binwrite('colors',palette.chop)
    check.call(2,/PAL mismatch at bank offset 123/)
    File.binwrite('colors',palette+'x')
    check.call(2,/PAL mismatch at bank offset 124/)
    File.binwrite('colors',palette)
    {0=>[1,/expected NGB1/],87=>[1,/padding/],93=>[2,/PAL mismatch at bank offset 93/]}.each do |i,(code,pattern)|
      File.binwrite('A.NGB',original.dup.tap{|s|s.setbyte(i,s.getbyte(i)^1)})
      check.call(code,pattern)
    end
    File.binwrite('A.NGB',original.chop)
    check.call(1,/invalid bank size/)
    puts 'NGB1 verification: order, swapped texts, palette byte, padding and source lengths OK'
  end
end
