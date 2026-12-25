# Mesure PAL via le vecteur VBL de chaque disque, sans accélération FDC.
require 'open3'
require_relative '../../../sdk/tools/headless'
disques=ARGV.empty? ? %w[Continent Iles].map{|n|File.expand_path("../out/#{n}.st",__dir__)} : ARGV
disques.each do |disk|
  iles=system('mdir','-i',disk,'::MER.PAK',out:File::NULL,err:File::NULL)
  entrees=iles ? [] : ['--joy-at','3600','80','--joy-at','3608','00']
  trace,log,statut=NgHeadless.with_disk(disk) do |copie|
    cmd=NgHeadless.command('st','--disk',copie,'--disk-ro','--frames','5450',
      *entrees,'--joy-at','4300',iles ? '80' : '88','--joy-at','4310','00',
      '--probe-every','1','--probe','v=70:4')
    Open3.capture3(*cmd)
  end
  raise log unless statut.success? && !log.include?('halted')
  trames=trace.scan(/^probe frame=(\d+) screen=(\h+) v=0x(\h+)/)
  changements=trames.chunk(&:last).map{|v,g|[g.first.first.to_i,v]}
  tos,titre,lecture,retour=changements.last(4)
  raise "Incomplete load #{disk}" unless retour && tos.last==lecture.last &&
    titre.last==retour.last && titre.first.between?(3500,4250) &&
    lecture.first.between?(4300,4350) && retour.first>lecture.first
  raise "Frozen #{disk}" unless trames.last(100).map{|t,s,v|s}.uniq.size>5
  attente=retour.first-lecture.first
  printf "%s: title %d VBL (%.2f s), transition %d VBL (%.2f s)\n",
         File.basename(disk),titre.first,titre.first/50.0,attente,attente/50.0
end
