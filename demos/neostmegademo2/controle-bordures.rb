# Rejouer l'entrée 17 depuis la disquette et contrôler chaque trame
# entre les deux fondus. Un retard du timer B peut n'affecter que deux VBL.
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
root=ENV.fetch('NEOST_ROOT')
# Le premier raster intervient à la trame 26 après le fondu.
depart=File.read('spectacle.h')[/^#define DATES (.*)$/,1].split(',')[15].to_i+26
notes=File.binread('out/notes')
partition=File.binread('out/partition2')
Dir.mktmpdir do |w|
  disque="#{w}/test.st"
  FileUtils.cp('out/NeoST Megademo II.st',disque)
  [['st',104,500],['ste',162,1000]].each do |mode,rom,t|
    system("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
           '--machine',mode,'--mem','1m','--disk',disque,'--disk-ro',
           '--frames',(t+3050).to_s,'--shot-from',(t+1000).to_s,'--shot-every','1',"#{w}/f",
           '--scancode-at',(t+50).to_s,'4d','--scancode-at',(t+100).to_s,'4d',
           '--scancode-at',(t+150).to_s,'4d','--scancode-at',(t+250).to_s,'03',
           err:"#{w}/log",exception:true)
    precedent=nil
    debut=nil
    vis=nil
    texte=nil
    titres=0
    dernier=nil
    total=0
    Dir["#{w}/f*.ppm"].sort.each do |f|
      n=File.basename(f)[1..5].to_i
      entete,taille,max,rgb=File.binread(f).split("\n",4)
      File.unlink(f)
      next if !debut && taille!='416 285'
      raise "#{mode}: image #{n} #{entete} #{taille} #{max} #{rgb&.bytesize}" unless rgb && rgb.bytesize==416*285*3
      bandes=[8,408].map{|x| (12..252).map{|y| rgb.byteslice((y*416+x)*3,3)}}
      active=bandes.all?{|b| b.uniq.size>=8}
      next unless debut || active
      debut ||= n
      break if n-debut>=1470
      raise "#{mode}: frozen raster at #{n}" unless active && bandes!=precedent
      precedent=bandes
      [20,250].each do |y|
        ligne=rgb.byteslice((y*416+48)*3,320*3)
        raise "#{mode}: closed border at #{n}, y=#{y}" if ligne==ligne.byteslice(0,3)*320
      end
      # Compter les quatre pixels du centre de chaque segment allumé.
      date=depart+total
      adresse=partition.byteslice((date/6)*8+6,2).unpack1('n')+6*(date%6)
      attendu=notes.byteslice(adresse+2,3).bytes
      niveaux=[48,160,272].map do |x|
        rgb.byteslice((12*416+x)*3,96*3).scan(/\x88\xee\xee/n).size
      end
      raise "#{mode}: YM mismatch at #{n}" unless niveaux==attendu.map{|v| 4*v}
      lignes=(259..265).map{|y| rgb.byteslice((y*416+48)*3,320*3)}
      if texte && !texte.zip(lignes).all?{|a,b| a.byteslice(6,954)==b.byteslice(0,954)}
        raise "#{mode}: uneven scroll at #{n}"
      end
      texte=lignes
      # Les positions du cuivre (indice 8) isolent la géométrie des
      # deux torsades, même quand deux phases ont autant de pixels.
      formes=[16,210].map do |y|
        zone=rgb.byteslice(y*416*3,48*416*3)
        zone.enum_for(:scan,/\xcc\x22\x44/n).filter_map do
          octet=Regexp.last_match.begin(0)
          octet/3 if octet%3==0
        end
      end
      raise "#{mode}: missing copper at #{n}" if formes.any?(&:empty?)
      if vis
        # Comparer la partie commune aux deux images. Seules les deux
        # colonnes qui viennent d'entrer dans le cadre sont inconnues.
        [-2,2].each_with_index do |pas,i|
          avant=vis[i].map{|x| x+pas}.select{|x| (48...368).cover?(x%416)}
          apres=formes[i].select{|x| (48...368).cover?((x-pas)%416)}
          raise "#{mode}: uneven motion at #{n}, spiral #{i}" unless avant==apres
        end
      end
      vis=formes
      # Mesurer les positions de l'ombre pour voir aussi le déplacement
      # horizontal quand la surface du titre reste constante.
      zone=rgb.byteslice(82*416*3,110*416*3)
      ombre=zone.enum_for(:scan,/\x44\x22\x66/n).map { Regexp.last_match.begin(0) }
      titres+=1 if dernier && ombre!=dernier
      dernier=ombre
      total+=1
    end
    Dir["#{w}/f*.ppm"].each{|f| File.unlink(f)}
    raise "#{mode}: short scene or slow title" unless total==1470 && titres>=1200
    puts "#{mode}: #{total} frames, YM levels, scroll, spirals and rasters at 50 Hz, #{titres} title changes OK"
  end
end
