require_relative 'ngfixture'

root = ENV.fetch('NEOST_ROOT')
Dir.mktmpdir do |w|
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f| f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  # La zone de la pose verte déborde des pixels visibles à gauche.
  rows = Array.new(32){|y| Array.new(16){|x| y<16 ? 2 : (x<5 ? -1 : 3)}}
  File.binwrite("#{w}/grid.png",indexed_png(rows))
  bank,seq,boxes = %w[grid.nga steps.ngs boxes.txt].map{|f| "#{w}/#{f}"}
  [['st',104,250,'masked','8'],['ste',162,750,'sparse','16']].each do |m,rom,t,format,shifts|
    File.write("#{w}/steps","1 8 0 4 2\n0 8 1 -4 -2\n")
    dir = "#{w}/#{m}"
    dest = "#{dir}/VIEW.PRG"
    system(NGTOOL,'anim',"#{w}/grid.png",'--frame','16x16','--format',format,
           '--shifts',shifts,'-o',bank,exception:true)
    system(NGTOOL,'sequence',"#{w}/steps",'--anim',bank,'--loop','-o',seq,exception:true)
    original = File.binread(seq)
    build = [{'PREVIEW_OUT'=>dest},'ruby','examples/preview/build.rb',bank,'',seq,boxes]
    File.write(boxes,"# pose x y width height\n1 2 2 10 10\n1 15 15 1 1\n")
    system(*build,exception:true)
    prg = File.binread(dest)
    [original.chop,original.dup.tap{|s|s[8,2]=[2].pack('n')},
     original.dup.tap{|s|s[10,2]="\0\0"}].each do |bad|
      File.binwrite(seq,bad)
      raise 'Bad sequence accepted' if system(*build,out:File::NULL,err:File::NULL)
    end
    File.binwrite(seq,original)
    ["2 0 0 1 1","0 0 0 17 2","0 0 0 0 1","0 -1 0 2 1","0 0 0 1 1\n"*9].each do |bad|
      File.write(boxes,bad)
      raise 'Bad box accepted' if system(*build,out:File::NULL,err:File::NULL)
    end
    raise 'Previous preview lost' unless File.binread(dest)==prg
    cmd = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
           '--machine',m,'--mem','1m','--disk',disk,'--disk-ro',
           '--gemdos',dir,'--auto','VIEW.PRG','--key-hold','4']
    keys = {20=>'47',30=>'23',40=>'23',50=>'50',60=>'0f',70=>'4e',80=>'26',90=>'1f'}
    system(*cmd,'--frames',(t+120).to_s,'--shot-from',t.to_s,'--shot-every','2',"#{w}/frame",
           *keys.flat_map{|dt,key| ['--scancode-at',(t+dt).to_s,key]},
           out:File::NULL,err:"#{w}/log",exception:true)
    frames = Dir["#{w}/frame*.ppm"].sort.map{|path| File.binread(path)}
    pixel = ->(dt,x,y=138){ frames.fetch(dt/2).byteslice(15+3*(y*416+48+x),3).bytes }
    green = [0,238,0]
    bg = pixel.call(10,20)
    # Deux changements séparés par huit trames, déplacement appliqué une fois.
    runs = (0..20).step(2).map{|dt|pixel.call(dt,164)}.chunk(&:itself).to_a
    raise "Timing #{runs.inspect}" unless runs.any?{|color,run|color==green && run.size==4}
    raise 'Missing movement' unless (0..20).step(2).any?{|dt|pixel.call(dt,170,147)==green}
    raise 'No panel' unless frames[14][15,416*3*50].count("\xee".b)>100
    raise 'Box not cleared' unless pixel.call(28,158)!=bg && pixel.call(38,158)==bg &&
      pixel.call(48,158)==pixel.call(28,158)
    raise 'Step ignored' unless pixel.call(58,164)==[238,0,0]
    file = Dir["#{dir}/*"].find{|f|File.basename(f).upcase=='EDIT.NGS'}
    expected = original.dup
    expected[6,2] = [0].pack('n')
    expected[20,2] = [9].pack('n')
    raise 'Incorrect saved sequence' unless file && File.binread(file)==expected
    system(*cmd,'--frames',(t+60).to_s,'--scancode-at',(t+10).to_s,'1f',
           '--console-log',"#{w}/console",out:File::NULL,err:"#{w}/log",exception:true)
    raise 'Overwrite guard failed' unless File.binread(file)==expected &&
      File.binread("#{w}/console").include?('Cannot save')
    # La pose quitte le cadre des deux côtés. Ses zones débordent sur le
    # fond transparent. Un trait horizontal ajouté au bord serait visible.
    File.write("#{w}/steps",[-100,200,32767,-32768,108].map{|dy|"1 12 0 0 #{dy}\n"}.join)
    File.write(boxes,"1 2 2 10 10\n")
    system(NGTOOL,'sequence',"#{w}/steps",'--anim',bank,'--loop','-o',seq,exception:true)
    system(*build,exception:true)
    system(*cmd,'--frames',(t+145).to_s,'--shot-from',t.to_s,'--shot-every','3',"#{w}/#{m}_edge",
           '--scancode-at',(t+134).to_s,'01',out:File::NULL,err:"#{w}/log",exception:true)
    positions = Dir["#{w}/#{m}_edge*.ppm"].sort.first(44).map do |path|
      image = File.binread(path)
      at = ->(x,y){image.byteslice(15+3*((38+y)*416+48+x),3).bytes}
      rows = (0...200).select{|y|at.call(160,y)!=bg}
      case rows
      when (0..7).to_a then edge=0
      when (192..199).to_a then edge=199
      when (92..107).to_a then edge=100
      when [] then edge=nil
      else raise "#{m}: unexpected clipped rows #{rows.inspect}"
      end
      [0,199,100].each do |y|
        raise "#{m}: stale or truncated outline" unless (at.call(154,y)!=bg)==(y==edge) && at.call(156,y)==bg
      end
      edge
    end
    runs = positions.chunk_while{|a,b|a==b}.map(&:first)
    raise "#{m}: clipped sequence #{runs.inspect}" unless runs.each_cons(5).include?([0,199,nil,100,0])
    puts "#{m} preview: timing, clipped movement and boxes, editor, save and overwrite guard OK"
  end
end
