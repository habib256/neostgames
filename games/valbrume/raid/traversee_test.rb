# Parcours réactif sur ST ou STE 1 Mio. Les sondes ne modifient jamais la RAM.
require_relative 'sonde'
STDOUT.sync=true
VAGUES=[5,5,5,5,4,4,4,3,3,4,5].freeze
require_relative 'controle_ville'
disque=ARGV.first && File.expand_path(ARGV.first)
Dir.chdir(File.expand_path('..',__dir__))
machine=ENV.fetch('MACHINE','st')
SondeValbrume.essai(machine,disquette:disque) do |s|
  noms=%i[MilieuxManquants PhasesManquantes NiveauMax ReculEira Bilan Panneau Secteur Port Quartier Vague AvanceRaid
           Coeurs Reprises Mana Flacon FlaconX X Etat PV PV2 PV3 PV4 Mode A A2 A3 A4
           Couronne RoiTemps RoiVie ObjetPort ObstacleX RestePiste Capitaine FilmMer
           CoupsPhare AppelEira CleRade Generique PasScene PauseRecit Tempete Hauteur
           NoteLieu FaitLieu SansFaute Exploits Carambolages BombesJustes Salut P]
  paires=6.times.map{|i| :"Rangs#{i}"}
  bilan=6.times.map{|i| :"Bilan#{i}"}
  chiffres=3.times.map{|i| :"Chiffres#{i}"}
  noms+=%i[TotalFaits Medailles NombreFaits ScoreComplet Points]
  copie=s.disque_prive if disque
  if copie
    # Le parcours est calé sur le premier niveau de difficulté, que la
    # disquette ne propose plus par défaut : le poser dans un profil neuf.
    # Le jeu alterne les copies : il écrira donc VALBRM1.SAV, contrôlé plus bas.
    Dir.mktmpdir do |w|
      File.binwrite("#{w}/p.sav",SondeValbrume.profil(1,difficulte:0))
      system('mcopy','-o','-i',copie,"#{w}/p.sav",'::VALBRM2.SAV',exception:true)
    end
  end
  souvenir=nil
  s.serveur(noms+paires+bilan+chiffres) do |io|
    cmd=lambda do |line|
      io.puts line
      res=io.gets
      raise "#{line} #{res}" unless res && res.start_with?('ok')
      res
    end
    t=-s.origine
    run=lambda do |j,n|
      cmd.call('joy %02x'%j)
      t+=n
      cmd.call("run #{n}").scan(/(\w+)=0x(\h+)/).to_h do |k,v|
        # Les positions à gauche de l'écran sont des mots signés.
        valeur=v.hex
        [k.to_sym,valeur>=32768 ? valeur-65536 : valeur]
      end
    end
    if disque
      run.call(0,s.saut_prologue)
      run.call(128,8)
    end
    run.call(0,29-t)
    run.call(128,10)
    run.call(0,50)
    h=run.call(128,5)
    last=nil
    ville=false
    rencontres={}
    morts=defaites=niveau=0

    # Le profil garde les records, le générique ne récapitule que la
    # partie en cours. Vérifier également le bilan avant chaque Game Over.
    rangs={}
    partie='-'*11
    faits=0
    medailles=0
    verifie_bilan=lambda do |etat|
      obtenu=etat.values_at(*bilan).pack('n*').strip
      raise "Wrong ranks #{obtenu} vs #{partie}" unless obtenu==partie
      raise "Wrong feat tally #{etat[:TotalFaits]} vs #{faits}" unless etat[:TotalFaits]==faits
    end
    salut=[]
    roi=false
    capitaine=false
    reponses=recul=cloche=0
    while t<65000
      raise "Invalid health at #{t}" unless h[:Coeurs].between?(0,6)
      stage=h.values_at(:Port,:Secteur,:Quartier,:Vague,:Bilan,:FilmMer,:CleRade)
      if h[:Bilan]==0 && h[:Vague].between?(1,5) && h[:PasScene]==0 && h[:PauseRecit]==0
        niveau=h[:Port]==0 ? h[:Secteur] : h[:Quartier]+5
        if niveau==4 && !ville && h[:MilieuxManquants]==0 && h[:PhasesManquantes]==0
          verifie_ville(s,cmd)
          ville=true
        end
        rencontres[[niveau,h[:Vague]]]=true
        capitaine ||= h[:Capitaine]==2
      end
      # Lire le rang à la sortie, avant que le décor suivant ne réinitialise
      # les compteurs alors que la dernière image du raccord est visible.
      if [1,3,4].include?(h[:PasScene]) && h[:NoteLieu]>0 && partie[niveau-1]=='-'
        note=(h[:NoteLieu]>>8).chr
        attendu='CCCBBAASS'[5*h[:SansFaute]/VAGUES.fetch(niveau-1)+[3,h[:Exploits]].min]
        raise "Wrong rank in stage #{niveau} at #{t}: #{note} vs #{attendu}, #{h.inspect}" unless note==attendu
        if h[:FaitLieu]!=0
          faits+=1
          medailles|=1<<(niveau-1)
        end
        partie[niveau-1]=note
        rangs[niveau]=note
      end
      salut << h[:P] if h[:Salut].between?(1,23)
      roi ||= h[:Bilan]==1 && h[:RoiVie]==0
      if h[:Bilan]==2 && last!=stage
        puts "KO at tick #{t}, stage #{niveau}, wave #{h[:Vague]}"
        morts+=1
        if h[:Panneau]==3
          verifie_bilan.call(h)
          defaites+=1
          partie='-'*11
          faits=0
        end
      end
      if h[:Bilan]==4 && h[:Port]==1 && h[:Quartier]==6
        cloche=[cloche,h[:CoupsPhare]].max
        reponses=[reponses,h[:AppelEira]].max
        recul=[recul,h[:ReculEira]].max
      end
      if ENV['TRACE']
        p [t,stage,h.values_at(:Coeurs,:Reprises,:Mana,:X,:Etat,:AvanceRaid,:ObjetPort,:ObstacleX,
                               :A,:PV,:A2,:PV2,:A3,:PV3,:A4,:PV4,:PasScene,:PauseRecit)]
      elsif last!=stage && h[:Bilan]==0
        puts "Tick #{t}, wave #{h[:Vague]}, hearts #{h[:Coeurs]}, retries #{h[:Reprises]}"
      end
      last=stage
      x=h[:X]
      if h[:Generique]>0
        puts 'Credits'
        break
      elsif h[:Bilan]>0
        h=run.call(128,5)
        h=run.call(0,32)
      elsif [h[:PasScene],h[:PauseRecit],h[:Tempete]].any?(&:nonzero?)
        h=run.call(0,12)
      elsif h[:Couronne]>0 && h[:RoiVie]>0
        # Fermer la distance, parer au premier armé, charger entre les coups.
        approche=179-x
        duel=[[8,approche],[0,68-h[:RoiTemps]-approche],[2,7],[0,26],[128,28],[0,48],
              [128,38],[0,50],[128,30],[0,36],[2,6],[0,28],[128,38],[0,80]]
        duel.each do |j,n|
          next if n<1
          h=run.call(j,n)
          p [t,h.values_at(:RoiVie,:X,:Coeurs)] if ENV['TRACE']
          break if h[:RoiVie]==0 || h[:Bilan]!=0
        end
      elsif h[:AvanceRaid]==2
        h=run.call(0,5)
      elsif h[:AvanceRaid]>0
        delta=h[:FlaconX]-x
        if delta.abs<=12 && (h[:Flacon]==1 && h[:Coeurs]<6 || h[:Flacon]==2 && h[:Mana]<3)
          h=run.call(2,16)
        else
          h=run.call(8,6)
        end
      elsif h[:ObjetPort]>0 || h[:RestePiste]>0
        d=h[:ObstacleX]-x
        case h[:ObjetPort]
        when 1
          if d.between?(0,36)
            run.call(128,5)
            h=run.call(0,20)
          else
            h=run.call(8,4)
          end
        when 4,5
          h=run.call(d<43 ? 10 : 8,5)
        else
          h=d.between?(0,h[:ObjetPort]==6 ? 76 : 40) && h[:Hauteur]==0 ? run.call(9,14) : run.call(8,5)
        end
      else
        foes=[:A,:A2,:A3,:A4].zip([:PV,:PV2,:PV3,:PV4]).select{|a,v|h[v]>0}
        a,v=foes.min_by{|k,_|(h[k]-x).abs}
        if a.nil?
          h=run.call(0,8)
        elsif h[:Mana]>0 && foes.size>1
          cmd.call('key make 39')
          run.call(0,6)
          cmd.call('key break 39')
          h=run.call(0,8)
        elsif (h[a]-x).abs>46
          h=run.call(h[a]>x ? 8 : 4,5)
        else
          run.call(h[:Mode]==7 || v==:PV2 && h[:Port]>0 ? 130 : 128,h[:Couronne]>0 ? 40 : 5)
          h=run.call(0,10)
        end
      end
    end
    h=run.call(0,12)
    puts "Waves #{rencontres.size}/#{VAGUES.sum}, king #{roi}, captain #{capitaine}, KOs #{morts}, game overs #{defaites}, bell #{cloche}, replies #{reponses}, departure #{recul} ticks"
    attendues=VAGUES.each_with_index.flat_map{|n,i|(1..n).map{|v|[i+1,v]}}
    missing=attendues-rencontres.keys
    raise "Unexpected waves #{rencontres.keys-attendues}" unless (rencontres.keys-attendues).empty?
    raise "City layers never ready" unless ville
    raise "Missing waves #{missing.inspect}" unless missing.empty?
    puts "Stage ranks #{rangs.values.join}"
    raise "Missing rank #{rangs}" unless rangs.keys==(1..11).to_a
    records=h.values_at(*paires).pack('n*').bytes
    raise "Wrong session records #{records}" unless records==rangs.values.map{|r| ' CBAS'.index(r)}+[0]
    verifie_bilan.call(h)
    raise 'Wrong medal record' unless h[:Medailles]==medailles
    raise 'Wrong credit feats' unless [h[:NombreFaits]].pack('n')=='%02d'%faits
    score=(h[:ScoreComplet]<<16)+(h[:Points]&65535)
    raise 'Wrong credit score' unless h.values_at(*chiffres).pack('n*')=='%06d'%score
    raise "Missing salute #{salut}" unless (salut & [6,4])==[6,4]
    raise 'Boss skipped' unless roi && capitaine
    raise 'Ending incomplete' unless cloche==3 && reponses==12 && recul>=660 && h[:Generique]==2 && h[:NiveauMax]==11
    if disque
      souvenir=h.values_at(*paires,:Medailles,:NiveauMax)
      # Passer le générique, monter de Start Game à Quit et laisser
      # le TOS achever la sauvegarde avant de refermer le lecteur.
      run.call(128,12)
      menu=run.call(0,100)
      raise 'Missing menu' unless menu[:Panneau]==1
      run.call(1,12)
      run.call(0,25)
      run.call(128,10)
      run.call(0,1200)
    end
    cmd.call('quit')
  end
  if copie
    profil,etat=Open3.capture2('mtype','-i',copie,'::VALBRM1.SAV',binmode:true)
    raise 'Missing disk save' unless etat.success? && profil.bytesize==74
    raise 'Wrong disk CRC' unless Zlib.crc32(profil[0,70])==profil[70,4].unpack1('N')
    # Le nouveau démarrage peut être plus lent avec un fichier à lire.
    g={s.saut_prologue-s.origine=>128,s.saut_prologue-s.origine+8=>0}
    f=s.parcours(400,g,paires+%i[Medailles NiveauMax]).last
    raise "Disk restart lost progress #{f}" unless f.values==souvenir
    puts "Disk restart OK, feat mask #{f[:Medailles]}"
  end
end
