# Comparer tout le prologue à une composition pixel par pixel, sans
# utiliser le dictionnaire, les listes de masques ni les décalages du ST.
require 'open3'
require_relative '../../../sdk/tools/headless'
require_relative 'generators/prologue'

class MatinTemoin < Matin
  RVB=Moulin::ENCRES.map{|c|[8,4,0].map{|s|((c>>s)&7)*34}.pack('C*')}.freeze

  def plan(lignes,x,y,palette=nil)
    lignes.each_with_index do |ligne,j|
      ligne.each_with_index do |c,i|
        next if c<0 || !(x+i).between?(0,319)
        @vue.p(x+i,y+j,palette ? palette.fetch(c) : c)
      end
    end
    # Une entrée par calque pour le contrôle du nombre de plans de Matin.
    @calques.concat([0,0,0])
  end

  def pixels(t)
    @vue=Toile.new(320,200)
    @fond.l.each_with_index{|l,y|@vue.l[y]=l.dup}
    if gros_plan?(t)
      @medaillon.l.each_with_index do |l,y|
        @vue.l[y+Bracelet::Y][Bracelet::X,Bracelet::LARGEUR]=l
      end
    end
    image(t)
    @vue.l.map{|l|l.map{|c|RVB.fetch(c)}.join}.join
  end
end

def ecran_pal(chemin)
  NgHeadless.region(NgHeadless.screen(chemin))
end

disque=File.expand_path(ARGV.fetch(0,File.join(__dir__,'../out/Continent.st')))
Dir.chdir(File.expand_path('..',__dir__))
NgHeadless.with_disk(disque) do |copie,dir|
  prefixe=File.join(dir,'matin')
  cmd=NgHeadless.command('st','--quartz','auto','--disk',copie,'--disk-ro',
    '--frames','5100','--shot-from','2600','--shot-every','1',prefixe)
  _,log,statut=Open3.capture3(*cmd)
  raise log unless statut.success? && log.include?('@ 50 Hz') && !log.include?('halted')
  vues=Dir["#{prefixe}*.ppm"].sort
  matin=MatinTemoin.new
  debut=nil
  Matin::DUREE.times do |t|
    attendu=matin.pixels(t)
    # La durée de lecture change avec la taille de l'exécutable comprimé.
    # Le bandeau du moulin sert de repère indépendant du numéro de VBL.
    debut||=vues.index{|vue|ecran_pal(vue).byteslice(0,12*960)==attendu.byteslice(0,12*960)}
    raise 'Missing windmill prologue' unless debut
    # La pose de départ est tenue un top de plus avant la première
    # foulée. Vérifier les deux extrémités de chaque pose de course.
    index=debut+4*t+[t-359,0].max
    obtenu=ecran_pal(vues.fetch(index))
    if t>=360 && t<Matin::DUREE-1
      raise "Short running pose #{t}" unless obtenu==ecran_pal(vues.fetch(index+4))
    end
    next if attendu==obtenu
    i=(0...64000).find{|k|attendu.byteslice(k*3,3)!=obtenu.byteslice(k*3,3)}
    raise "Prologue mismatch at step #{t}, pixel #{i%320},#{i/320}"
  end
  puts "st: #{Matin::DUREE} prologue frames match the original artwork on disk"
end
