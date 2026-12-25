# Charger les archives avec les routines 68000 du jeu, puis contrôler
# les plans et les dictionnaires avant de laisser entrer les acteurs.
require_relative 'sonde'
require_relative 'controle_quais'
Dir.chdir(File.expand_path('..',__dir__))

# La phase zéro de la rue est répartie de part et d'autre des sept
# autres phases. Le sol conserve 64 octets utiles sur chaque ligne de 96.
def paysage(blocs,verifie)
  ciel,rue,rive,pont,sol=blocs
  verifie.call(ciel.size==13440 ? 'Horizon' : 'Horizon+2560',ciel)
  verifie.call('Village',rue[0,4608])
  verifie.call('Village+36864',rue[4608..])
  verifie.call('Berges',rive)
  verifie.call('PontBrut',pont)
  verifie.call('Muret',sol.scan(/.{96}/mn).map{|l|l[0,64]}.join)
end

Dir.mktmpdir do |w|
  disque="#{w}/empty.st"
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
  SondeValbrume.amorce(w,disque,asm)
  Dir.mkdir("#{w}/c")
  FileUtils.cp(%w[out/PORT.PAK out/continent/VAL.PAK],"#{w}/c")
  attendus=[]
  appels=+''
  verifie=lambda do |nom,brut|
    attendus << [nom,brut]
    appels << "    lea #{nom},a0\n    move.l ##{brut.size},d0\n    bsr EcritLot\n"
  end
  charge=->(n){appels << "    move.w ##{n},Transition\n    jsr Embarque\n    tst.l d0\n    bne FinLot\n"}
  charge.call(4)
  verifie.call('Intact',File.binread('out/quais.dat').ljust(18560,"\0"))
  verifie.call('Village+59520',File.binread('out/val.vue',22400,18560))
  verifie.call('Berges+26624',File.binread('out/val.vue',20480,40960))
  port=14.times.map{|i|ControleQuais.bloc_quai(i)}
  {5=>'horde.dat',6=>'horde.blc',8=>'chute.dat',9=>'chute.simple',12=>'raid-hud.dat'}.each do |i,nom|
    raise "Host mismatch #{nom}" unless port[i]==File.binread("out/port/#{nom}")
  end
  2.times do
    charge.call(1)
    paysage(port,verifie)
    %w[Horde Motifs BanqueRaid Chutes BlocsChutes Paysages BanqueRoi Bandeau Musique].each_with_index do |nom,i|
      verifie.call(nom,port[i+5])
    end
  end
  %w[market yard forge grotto lock beacon].each_with_index do |nom,i|
    appels << "    moveq ##{i},d0\n    jsr InstalleQuartier\n    tst.l d0\n    bne FinLot\n"
    vue=File.binread("out/port/#{nom}.dat")
    paysage([vue[0,10880],vue[10880,8448],vue[19328,3328],vue[22656,3312],vue[25968..]],verifie)
  end
  charge.call(6)
  donnees=File.binread('out/PORT.PAK')
  debut=512+((donnees.unpack1('@116N')+511)/512)*512
  plans=donnees[debut,20].unpack('n*').each_slice(2).map{|p,n|RaidPack.verifie(donnees[debut+p,n])}
  verifie.call('Motifs',ControleQuais.entrelace(plans[4],2))
  taille=File.read('out/adieux.i')[/FluxAdieux equ (\d+)/,1].to_i
  portraits=ControleQuais.plans(RaidPack.verifie(donnees[debut+File.read('out/phare.i')[/TaillePhare equ (\d+)/,1].to_i,taille]))
  verifie.call('VisagesMotifs',portraits[0,11200])
  verifie.call('Horde+TaillePhare',portraits[11200..])
  4.times do |i|
    appels << "    moveq ##{4*i},d0\n    jsr PlanPhare\n"
    vue=ControleQuais.plans(plans[i])
    if i==1
      inverse=File.binread('out/inverse.dat').bytes
      vue=vue.scan(/.{80}/mn).map do |r|
        r+r.scan(/.{8}/mn).reverse.join.bytes.each_slice(2).flat_map{|a,b|[inverse[b],inverse[a]]}.pack('C*')
      end.join
    end
    verifie.call(i==3 ? 'Intact' : 'Arches',vue)
  end
  File.write("#{w}/test.s",<<~ASM)
        section text
        clr.w -(sp)
        pea NomLot(pc)
        move.w #\$3c,-(sp)
        trap #1
        addq.l #8,sp
        move.w d0,CanalLot
    #{appels}
    FinLot
        move.w CanalLot,-(sp)
        move.w #\$3e,-(sp)
        trap #1
        addq.l #4,sp
        clr.w -(sp)
        trap #1
    EcritLot
        move.l a0,-(sp)
        move.l d0,-(sp)
        move.w CanalLot,-(sp)
        move.w #\$40,-(sp)
        trap #1
        lea 12(sp),sp
        rts
    CanalLot dc.w 0
    NomLot dc.b 'C:\\LOTS.BIN',0
        even
        include "salle/salle.s"
  ASM
  system(asm,'-quiet','-DROUTE=1','-DRAID=1','-DCONTINENT=1','-m68000','-Ftos','-nosym','-no-opt',
         '-o',"#{w}/c/RAID.PRG","#{w}/test.s",exception:true)
  root=ENV.fetch('NEOST_ROOT')
  _,log,status=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos104uk.img",
    '--machine','st','--mem','1m','--disk',disque,'--disk-ro','--gemdos',"#{w}/c",'--frames','2100')
  raise log unless status.success? && !log.include?('halted')
  File.open("#{w}/c/LOTS.BIN",'rb') do |f|
    attendus.each_with_index do |(nom,brut),i|
      charge=f.read(brut.size)
      next if charge==brut
      pos=(0...brut.size).find{|j|charge&.getbyte(j)!=brut.getbyte(j)}
      raise "Transfer #{i} #{nom} differs at #{pos} (#{charge&.size}/#{brut.size})"
    end
    raise 'Unexpected transfer' unless f.eof?
  end
  puts "ST: #{attendus.size} transfers verified, valley, repeated harbor, six districts and finale OK"
end
