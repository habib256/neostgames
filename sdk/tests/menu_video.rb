require 'tmpdir'
require_relative '../tools/font'
settings = {}
Dir.mktmpdir do |w|
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  system({'COAST_MENU'=>'1','UI_OUT'=>"#{w}/c"},'ruby','examples/ui/build.rb',exception:true)
  root = ENV.fetch('NEOST_ROOT')
  [['st',104,270],['ste',162,770]].each do |m,rom,t|
    command = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
               '--machine',m,'--mem','1m','--disk',disk,'--disk-ro',
               '--gemdos',"#{w}/c",'--gemdos-ro','--auto','UI.PRG',
               '--frames',(t+1110).to_s,'--shot-from',t.to_s,'--shot-every','10',"#{w}/#{m}_",
               '--key-hold','5']
    # Maintien bas, feu très bref, retour, réouverture, validation de la scène 2.
    # La flèche bas pendant le maintien du manche ne doit pas avancer deux fois.
    # À +122 le feu tombe pendant Entrée. La seconde page doit rester ouverte.
    {10=>'02',48=>'00',60=>'80',61=>'00',122=>'80',123=>'00'}.each{|dt,b| command.push('--joy-at',(t+dt).to_s,b)}
    {12=>'50',90=>'01',120=>'1c',150=>'50',180=>'1c',1050=>'39'}.each{|dt,b| command.push('--scancode-at',(t+dt).to_s,b)}
    system(*command,out:File::NULL,err:"#{w}/log",exception:true)
    frames = Dir["#{w}/#{m}_*.ppm"].sort.map{|path| File.binread(path)}
    settings[m] = frames.first
    raise 'Navigation mismatch' unless frames[0]!=frames[3] && frames[3]==frames[5] &&
      frames[5]==frames[11] && frames[8]==frames[14] && frames[8]!=frames[17] &&
      frames.values_at(0,5,8,17).uniq.size==4
    # Comparer les chiffres affichés à la police, indépendamment de la couleur du fond.
    fixed = NgUI::Font.new(fixed:6).data
    digits = lambda do |frame,x,y,string|
      image = frames.fetch(frame)
      string.chars.reverse.each_with_index do |digit,i|
        fixed.byteslice(digit.to_i*8,8).bytes.each_with_index do |bits,row|
          6.times do |col|
            pixel = image.byteslice(15+3*((38+y+row)*416+48+x-i*6+col),3)
            raise "Bad score #{m} #{frame} #{string}" unless (pixel.bytes.first>200)==(bits[7-col]==1)
          end
        end
      end
    end
    digits.call(34,302,7,'002500')
    # Les clés DG, BL et CE redeviennent des numéros de scène à l'écran.
    %w[007500 006250 005000].each_with_index do |s,i|
      digits.call(102,48,80+22*i,format('%02d',6-i))
      digits.call(102,114,80+22*i,s)
    end
    raise 'Exit ignored' if frames[102]==frames.last
    puts "#{m}: held joystick, one-frame fire, overlapping Enter and fire, back, scene 2 and top three scores OK"
  end
  rows = ->(s,y,h){s.byteslice(15+3*(38+y)*416,3*h*416)}
  raise 'STE lock mismatch' unless rows.call(settings['st'],128,8)!=rows.call(settings['ste'],128,8) &&
    rows.call(settings['st'],0,128)==rows.call(settings['ste'],0,128)
end
