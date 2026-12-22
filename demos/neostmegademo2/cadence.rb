# Mesure sur trois secondes, hors chargement. Chaque PRG démarre directement
# au début du tableau. Les adresses GEMDOS désignent un dossier temporaire.
require 'tmpdir'
require 'digest'
Dir.chdir(__dir__)
root=ENV.fetch('NEOST_ROOT')
asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
dates=File.read('spectacle.h')[/^#define DATES (.*)$/,1].split(',').map(&:to_i)
Dir.mktmpdir do |w|
  disque="#{w}/empty.st"
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c")
  %w[Shifter Rotozoom Bobs].each_with_index do |nom,i|
    system(asm,'-quiet','-I../../sdk/','-DSUITE=1',"-DDEBUT=#{dates[i+6]}",
           '-m68000','-Ftos','-nosym','-no-opt','-o',"#{w}/c/TEST.PRG",'voyage.s',exception:true)
    [['st',104,551],['ste',162,1051]].each do |mode,rom,debut|
      system("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
             '--machine',mode,'--mem','1m','--disk',disque,'--disk-ro',
             '--gemdos',"#{w}/c",'--gemdos-ro','--auto','TEST.PRG',
             '--frames',(debut+150).to_s,'--shot-from',debut.to_s,'--shot-every','1',"#{w}/f",
             err:"#{w}/log",exception:true)
      images=(debut..debut+150).map do |k|
        f=format('%s/f%05d.ppm',w,k)
        rgb=File.binread(f).split("\n",4).last
        File.unlink(f)
        raise 'Invalid frame' unless rgb.bytesize==416*285*3
        # La silhouette des billes exclut les seuls changements de palette.
        if nom=='Bobs'
          rgb=rgb.gsub(/.../mn){|pixel|pixel.getbyte(0)==0 ? '0' : '1'}
        end
        Digest::SHA256.digest(rgb)
      end
      changements=images.each_cons(2).count{|x,y|x!=y}
      puts "#{mode} #{nom}: #{changements}/150"
      raise "Slow or frozen #{nom}" if changements < (nom=='Bobs' ? 145 : 45)
      if nom=='Bobs'
        raise 'Two-frame oscillation' if images.each_cons(3).any?{|x,_,z|x==z}
      end
    end
  end
end
